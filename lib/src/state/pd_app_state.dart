import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import '../backend/pd_auth_service.dart';
import '../backend/pd_firebase_service.dart';
import '../backend/pd_notification_service.dart';
import '../config/pd_admin_config.dart';
import '../data/pd_demo_data.dart';
import '../models/pd_notification.dart';
import '../models/pd_tank_order.dart';
import '../models/pd_tank_package.dart';
import '../models/pd_transaction.dart';
import '../models/pd_user.dart';
import '../models/pd_user_profile.dart';
import '../storage/pd_local_storage.dart';

class PDAppState extends ChangeNotifier {
  PDUser? _user;
  PDUserProfile? _userProfile;

  List<PDTankOrder> _orders = [];
  List<PDTransaction> _transactions = [];
  List<PDUserProfile> _userProfiles = [];
  List<PDNotification> _notifications = [];
  List<PDTankPackage> _tankPackages = PDDemoData.tankPackages;

  StreamSubscription<List<PDTankOrder>>? _ordersSubscription;
  StreamSubscription<List<PDTransaction>>? _transactionsSubscription;
  StreamSubscription<List<PDUserProfile>>? _usersSubscription;
  StreamSubscription<List<PDNotification>>? _notificationsSubscription;
  StreamSubscription<List<PDTankPackage>>? _packagesSubscription;
  StreamSubscription<dynamic>? _foregroundMessageSubscription;

  bool _isLoaded = false;
  bool _isSyncing = false;
  bool _isDisposed = false;
  String? _syncError;

  PDUser? get user => _user;
  PDUserProfile? get userProfile => _userProfile;

  List<PDTankOrder> get orders => List.unmodifiable(_orders);
  List<PDTransaction> get transactions => List.unmodifiable(_transactions);
  List<PDUserProfile> get userProfiles => List.unmodifiable(_userProfiles);
  List<PDNotification> get notifications => List.unmodifiable(_notifications);
  List<PDTankPackage> get tankPackages => List.unmodifiable(_tankPackages);

  List<PDTankPackage> get pendingPriceSuggestions {
    return _tankPackages.where((p) => p.hasPendingSuggestion).toList();
  }

  bool get isLoaded => _isLoaded;
  bool get isLoggedIn => _user != null;
  bool get isSyncing => _isSyncing;
  String? get syncError => _syncError;

  String get currentUserId => _user?.normalizedPhone ?? '';

  bool get isPendingApproval {
    if (_userProfile == null) return false;
    return !_userProfile!.isApproved;
  }

  String get pendingApprovalMessage {
    if (_userProfile == null) {
      return 'Your account is waiting for approval.';
    }

    if (_userProfile!.isDriver) {
      return 'Your driver account has been created. Admin approval is required before you can accept deliveries.';
    }

    if (_userProfile!.isAdmin) {
      return 'Your admin account is not approved. Add your phone number in admin config or approve this user from Firebase.';
    }

    return 'Your account is waiting for approval.';
  }

  bool orderBelongsToCurrentCustomer(PDTankOrder order) {
    final String userId = currentUserId;

    if (userId.isEmpty) {
      return false;
    }

    final String orderCustomerId = PDTankOrder.normalizePhone(order.customerId);
    final String orderCustomerPhone = PDTankOrder.normalizePhone(
      order.customerPhone,
    );

    return orderCustomerId == userId || orderCustomerPhone == userId;
  }

  List<PDTankOrder> get customerOrders {
    if (_user == null) return [];
    if (!_user!.isCustomer) return [];

    return _orders.where(orderBelongsToCurrentCustomer).toList();
  }

  List<PDNotification> get currentUserNotifications {
    final PDUser? currentUser = _user;

    if (currentUser == null) {
      return [];
    }

    final String userId = currentUser.normalizedPhone;

    final List<PDNotification> filtered = _notifications.where((notification) {
      if (currentUser.isAdmin) {
        return notification.recipientRole == PDNotification.roleAdmin;
      }

      if (currentUser.isDriver) {
        return notification.recipientRole == PDNotification.roleDriver &&
            (notification.recipientUserId.isEmpty ||
                notification.recipientUserId == 'all' ||
                notification.recipientUserId == userId);
      }

      return notification.recipientRole == PDNotification.roleCustomer &&
          notification.recipientUserId == userId;
    }).toList();

    filtered.sort((a, b) {
      return b.createdAtIso.compareTo(a.createdAtIso);
    });

    return filtered;
  }

  int get unreadNotificationCount {
    return currentUserNotifications.where((item) => !item.isRead).length;
  }

  List<PDUserProfile> get pendingUserProfiles {
    return _userProfiles.where((profile) => !profile.isApproved).toList();
  }

  List<PDUserProfile> get driverProfiles {
    return _userProfiles.where((profile) => profile.isDriver).toList();
  }

  List<PDUserProfile> get approvedDriverProfiles {
    return _userProfiles.where((profile) {
      return profile.isDriver && profile.isApproved;
    }).toList();
  }

  List<PDUserProfile> get pendingDriverProfiles {
    return _userProfiles.where((profile) {
      return profile.isDriver && !profile.isApproved;
    }).toList();
  }

  List<PDUserProfile> get customerProfiles {
    return _userProfiles.where((profile) => profile.isCustomer).toList();
  }

  List<PDUserProfile> get adminProfiles {
    return _userProfiles.where((profile) => profile.isAdmin).toList();
  }

  int get totalOrders => _orders.length;

  List<PDTankOrder> get pendingOrders {
    return _orders
        .where((order) => order.status == PDTankOrder.statusPending)
        .toList();
  }

  List<PDTankOrder> get deliveredOrders {
    return _orders
        .where((order) => order.status == PDTankOrder.statusDelivered)
        .toList();
  }

  List<PDTankOrder> get cancelledOrders {
    return _orders
        .where((order) => order.status == PDTankOrder.statusCancelled)
        .toList();
  }

  List<PDTankOrder> get activeOrders {
    return _orders.where((order) {
      return order.status != PDTankOrder.statusDelivered &&
          order.status != PDTankOrder.statusCancelled;
    }).toList();
  }

  List<PDTankOrder> get activeDriverOrders {
    final String driverId = _user?.normalizedPhone ?? '';

    return _orders.where((order) {
      final String orderDriverId = PDTankOrder.normalizePhone(
        order.driverPhone,
      );

      final bool assignedToCurrentDriver = orderDriverId == driverId;
      final bool notCompleted = order.status != PDTankOrder.statusDelivered &&
          order.status != PDTankOrder.statusCancelled;

      return assignedToCurrentDriver && notCompleted;
    }).toList();
  }

  List<PDTankOrder> get completedDriverOrders {
    final String driverId = _user?.normalizedPhone ?? '';

    return _orders.where((order) {
      final String orderDriverId = PDTankOrder.normalizePhone(
        order.driverPhone,
      );

      return orderDriverId == driverId &&
          order.status == PDTankOrder.statusDelivered;
    }).toList();
  }

  int get totalCustomerPayments {
    return _orders.fold(
      0,
          (previousValue, order) => previousValue + order.customerTotalAmount,
    );
  }

  int get totalAdminCustomerCommission {
    return 0;
  }

  int get totalAdminDriverCommission {
    return _transactions
        .where((transaction) {
          return transaction.type == PDTransaction.typeAdminDriverCommission;
        })
        .fold(0, (previousValue, transaction) {
          return previousValue + transaction.amount;
        });
  }

  int get totalAdminEarning {
    return totalAdminDriverCommission;
  }

  int get totalDriverGrossEarning {
    return _orders.fold(
      0,
          (previousValue, order) => previousValue + order.driverGrossAmount,
    );
  }

  int get totalDriverNetEarning {
    return _orders.fold(
      0,
          (previousValue, order) => previousValue + order.driverNetAmount,
    );
  }

  int get currentDriverNetEarning {
    return completedDriverOrders.fold(
      0,
          (previousValue, order) => previousValue + order.driverNetAmount,
    );
  }

  int get currentDriverGrossEarning {
    return completedDriverOrders.fold(
      0,
          (previousValue, order) => previousValue + order.driverGrossAmount,
    );
  }

  int get currentDriverAdminCommission {
    return completedDriverOrders.fold(
      0,
          (previousValue, order) => previousValue + order.adminDriverCommission,
    );
  }

  int get adminWalletBalance {
    return _transactions.fold(0, (previousValue, transaction) {
      if (transaction.isCredit) {
        return previousValue + transaction.amount;
      }

      if (transaction.isDebit) {
        return previousValue - transaction.amount;
      }

      return previousValue;
    });
  }

  int get adminWalletCredits {
    return _transactions
        .where((transaction) => transaction.isCredit)
        .fold(0, (previousValue, transaction) {
      return previousValue + transaction.amount;
    });
  }

  int get adminWalletDebits {
    return _transactions
        .where((transaction) => transaction.isDebit)
        .fold(0, (previousValue, transaction) {
      return previousValue + transaction.amount;
    });
  }

  int get adminWalletInfoTotal {
    return _transactions
        .where((transaction) => transaction.isInfo)
        .fold(0, (previousValue, transaction) {
      return previousValue + transaction.amount;
    });
  }

  PDTankOrder? findOrderById(String orderId) {
    for (final order in _orders) {
      if (order.id == orderId) {
        return order;
      }
    }

    return null;
  }

  PDUserProfile? findUserProfileById(String userId) {
    for (final profile in _userProfiles) {
      if (profile.id == userId) {
        return profile;
      }
    }

    return null;
  }

  PDNotification? findNotificationById(String notificationId) {
    for (final notification in _notifications) {
      if (notification.id == notificationId) {
        return notification;
      }
    }

    return null;
  }

  List<PDTransaction> transactionsForOrder(String orderId) {
    return _transactions
        .where((transaction) => transaction.orderId == orderId)
        .toList();
  }

  Future<void> load() async {
    if (_isLoaded) return;

    _setSyncing(true);

    try {
      _user = await PDLocalStorage.getUser();

      final bool firebaseAuthSignedIn = PDAuthService.currentUser != null;

      if (_user != null && !firebaseAuthSignedIn) {
        _user = null;
        _userProfile = null;

        _orders = [];
        _transactions = [];
        _userProfiles = [];
        _notifications = [];

        await PDLocalStorage.clearUser();
        await PDLocalStorage.clearOrders();
        await PDLocalStorage.clearTransactions();

        _isLoaded = true;
        _syncError = null;

        return;
      }

      if (_user != null && firebaseAuthSignedIn) {
        await _loadOrCreateProfileForSavedUser();

        final PDUser currentUser = _user!;

        final List<PDTankOrder> localOrders = await PDLocalStorage.getOrders();
        final List<PDTransaction> localTransactions =
        await PDLocalStorage.getTransactions();

        final List<PDTankOrder> firebaseOrders =
        await PDFirebaseService.getOrdersForUser(currentUser);
        final List<PDTransaction> firebaseTransactions =
        await PDFirebaseService.getTransactionsForUser(currentUser);
        final List<PDUserProfile> firebaseUsers =
        await PDFirebaseService.getUserProfilesForUser(currentUser);
        final List<PDNotification> firebaseNotifications =
        await PDFirebaseService.getNotificationsForUser(currentUser);
        final List<PDTankPackage> firebasePackages =
        await PDFirebaseService.getTankPackages();

        if (firebasePackages.isEmpty) {
          await PDFirebaseService.seedDefaultTankPackages(
            PDDemoData.tankPackages,
          );

          _tankPackages = PDDemoData.tankPackages;
        } else {
          _tankPackages = firebasePackages;
        }

        _orders = _mergeOrders(
          localOrders: localOrders,
          firebaseOrders: firebaseOrders,
        );

        _transactions = _mergeTransactions(
          localTransactions: localTransactions,
          firebaseTransactions: firebaseTransactions,
        );

        _userProfiles = firebaseUsers;
        _notifications = firebaseNotifications;

        await _repairMissingDeliveredTransactions();

        await PDLocalStorage.saveOrders(_orders);
        await PDLocalStorage.saveTransactions(_transactions);

        await _setupNotificationTokenForCurrentUser();

        _startRealtimeSync();
      } else {
        _orders = [];
        _transactions = [];
        _userProfiles = [];
        _notifications = [];
      }

      _isLoaded = true;
      _syncError = null;
    } catch (error) {
      _syncError = 'Firebase sync failed. Pull to refresh or check internet.';
      debugPrint('PDAppState load error: $error');
    } finally {
      _setSyncing(false);
      _notifySafely();
    }
  }

  Future<void> _loadOrCreateProfileForSavedUser() async {
    final PDUser? savedUser = _user;

    if (savedUser == null) return;

    final PDUserProfile? firebaseProfile =
    await PDFirebaseService.getUserProfile(savedUser.phone);

    if (firebaseProfile != null) {
      _userProfile = firebaseProfile;
      _user = firebaseProfile.toUser();

      await PDLocalStorage.saveUser(_user!);
      return;
    }

    final bool isApproved = _approvalStatusForRole(
      role: savedUser.role,
      phone: savedUser.phone,
    );

    final PDUserProfile newProfile = PDUserProfile.create(
      name: savedUser.name,
      phone: savedUser.phone,
      role: savedUser.role,
      isApproved: isApproved,
    );

    _userProfile = newProfile;
    _user = newProfile.toUser();

    await PDFirebaseService.saveUserProfile(newProfile);
    await PDLocalStorage.saveUser(_user!);
  }

  bool _approvalStatusForRole({
    required String role,
    required String phone,
  }) {
    if (role == PDUser.customerRole) {
      return true;
    }

    if (role == PDUser.adminRole) {
      return PDAdminConfig.isAllowedAdminPhone(phone);
    }

    return false;
  }

  Future<void> _setupNotificationTokenForCurrentUser() async {
    final PDUser? currentUser = _user;

    if (currentUser == null) {
      return;
    }

    final String? token = await PDNotificationService.setupAndGetToken();

    if (token == null || token.trim().isEmpty) {
      return;
    }

    await PDFirebaseService.saveUserFcmToken(
      userId: currentUser.normalizedPhone,
      token: token,
      platform: kIsWeb ? 'web' : 'mobile',
    );
  }

  void _startRealtimeSync() {
    _stopRealtimeSync();

    final PDUser? currentUser = _user;

    if (currentUser == null) {
      return;
    }

    _ordersSubscription = PDFirebaseService.watchOrdersForUser(
      currentUser,
    ).listen(
          (firebaseOrders) async {
        _orders = _mergeOrders(
          localOrders: _orders,
          firebaseOrders: firebaseOrders,
        );

        await _repairMissingDeliveredTransactions();

        await PDLocalStorage.saveOrders(_orders);
        await PDLocalStorage.saveTransactions(_transactions);

        _syncError = null;
        _notifySafely();
      },
      onError: (error) {
        _syncError = 'Orders real-time sync failed.';
        debugPrint('Orders stream error: $error');
        _notifySafely();
      },
    );

    _transactionsSubscription = PDFirebaseService.watchTransactionsForUser(
      currentUser,
    ).listen(
          (firebaseTransactions) async {
        _transactions = _mergeTransactions(
          localTransactions: _transactions,
          firebaseTransactions: firebaseTransactions,
        );

        await _repairMissingDeliveredTransactions();

        await PDLocalStorage.saveTransactions(_transactions);

        _syncError = null;
        _notifySafely();
      },
      onError: (error) {
        _syncError = 'Transactions real-time sync failed.';
        debugPrint('Transactions stream error: $error');
        _notifySafely();
      },
    );

    _usersSubscription = PDFirebaseService.watchUserProfilesForUser(
      currentUser,
    ).listen(
          (firebaseUsers) async {
        _userProfiles = firebaseUsers;

        if (_user != null) {
          final String currentUserProfileId = PDUserProfile.normalizePhone(
            _user!.phone,
          );

          final PDUserProfile? latestCurrentProfile =
          findUserProfileById(currentUserProfileId);

          if (latestCurrentProfile != null) {
            _userProfile = latestCurrentProfile;
            _user = latestCurrentProfile.toUser();

            await PDLocalStorage.saveUser(_user!);
          }
        }

        _syncError = null;
        _notifySafely();
      },
      onError: (error) {
        _syncError = 'Users real-time sync failed.';
        debugPrint('Users stream error: $error');
        _notifySafely();
      },
    );

    _notificationsSubscription = PDFirebaseService.watchNotificationsForUser(
      currentUser,
    ).listen(
          (firebaseNotifications) {
        _notifications = firebaseNotifications;

        _syncError = null;
        _notifySafely();
      },
      onError: (error) {
        _syncError = 'Notifications real-time sync failed.';
        debugPrint('Notifications stream error: $error');
        _notifySafely();
      },
    );

    _packagesSubscription = PDFirebaseService.watchTankPackages().listen(
      (firebasePackages) {
        if (firebasePackages.isNotEmpty || _tankPackages.isEmpty) {
          _tankPackages = firebasePackages;
        }

        _syncError = null;
        _notifySafely();
      },
      onError: (error) {
        debugPrint('Tank packages stream error: $error');
        _notifySafely();
      },
    );

    _foregroundMessageSubscription =
        PDNotificationService.foregroundMessages.listen((message) {
          debugPrint('Foreground FCM message received: ${message.messageId}');
        });
  }

  void _stopRealtimeSync() {
    _ordersSubscription?.cancel();
    _transactionsSubscription?.cancel();
    _usersSubscription?.cancel();
    _notificationsSubscription?.cancel();
    _packagesSubscription?.cancel();
    _foregroundMessageSubscription?.cancel();

    _ordersSubscription = null;
    _transactionsSubscription = null;
    _usersSubscription = null;
    _notificationsSubscription = null;
    _packagesSubscription = null;
    _foregroundMessageSubscription = null;
  }

  List<PDTankOrder> _mergeOrders({
    required List<PDTankOrder> localOrders,
    required List<PDTankOrder> firebaseOrders,
  }) {
    final Map<String, PDTankOrder> map = {};

    for (final order in localOrders) {
      map[order.id] = order;
    }

    for (final order in firebaseOrders) {
      map[order.id] = order;
    }

    final List<PDTankOrder> merged = map.values.toList();

    merged.sort((a, b) {
      final String aDate = a.createdAtIso ?? '';
      final String bDate = b.createdAtIso ?? '';

      return bDate.compareTo(aDate);
    });

    return merged;
  }

  List<PDTransaction> _mergeTransactions({
    required List<PDTransaction> localTransactions,
    required List<PDTransaction> firebaseTransactions,
  }) {
    final Map<String, PDTransaction> map = {};

    for (final transaction in localTransactions) {
      map[transaction.id] = transaction;
    }

    for (final transaction in firebaseTransactions) {
      map[transaction.id] = transaction;
    }

    final List<PDTransaction> merged = map.values.toList();

    merged.sort((a, b) {
      final String aDate = a.createdAtIso ?? '';
      final String bDate = b.createdAtIso ?? '';

      return bDate.compareTo(aDate);
    });

    return merged;
  }

  Future<void> login({
    required String name,
    required String phone,
    required String role,
  }) async {
    _stopRealtimeSync();

    _orders = [];
    _transactions = [];
    _userProfiles = [];
    _notifications = [];

    await PDLocalStorage.clearOrders();
    await PDLocalStorage.clearTransactions();

    final String trimmedName =
    name.trim().isEmpty ? 'Paani Dost User' : name.trim();

    final String trimmedPhone =
    phone.trim().isEmpty ? '0300 0000000' : phone.trim();

    final PDUserProfile? existingProfile =
    await PDFirebaseService.getUserProfile(trimmedPhone);

    if (existingProfile != null) {
      String effectiveRole = existingProfile.role;
      bool effectiveApproval = existingProfile.isApproved;

      final bool adminAllowed = role == PDUser.adminRole &&
          PDAdminConfig.isAllowedAdminPhone(trimmedPhone);

      if (adminAllowed) {
        effectiveRole = PDUser.adminRole;
        effectiveApproval = true;
      } else if (role == PDUser.driverRole && existingProfile.isCustomer) {
        effectiveRole = PDUser.driverRole;
        effectiveApproval = false;
      }

      final PDUserProfile updatedProfile = existingProfile.copyWith(
        name: trimmedName,
        phone: trimmedPhone,
        role: effectiveRole,
        isApproved: effectiveApproval,
        updatedAtIso: DateTime.now().toIso8601String(),
      );

      await PDFirebaseService.saveUserProfile(updatedProfile);

      _userProfile = updatedProfile;
      _user = updatedProfile.toUser();
    } else {
      final bool isApproved = _approvalStatusForRole(
        role: role,
        phone: trimmedPhone,
      );

      final PDUserProfile newProfile = PDUserProfile.create(
        name: trimmedName,
        phone: trimmedPhone,
        role: role,
        isApproved: isApproved,
      );

      await PDFirebaseService.saveUserProfile(newProfile);

      _userProfile = newProfile;
      _user = newProfile.toUser();
    }

    await PDLocalStorage.saveUser(_user!);

    await refreshFromFirebase();
    await _setupNotificationTokenForCurrentUser();

    final existingPackages = await PDFirebaseService.getTankPackages();

    if (existingPackages.isEmpty) {
      await PDFirebaseService.seedDefaultTankPackages(
        PDDemoData.tankPackages,
      );
    }

    _tankPackages = PDDemoData.tankPackages;

    _startRealtimeSync();

    _notifySafely();
  }

  Future<void> logout() async {
    _stopRealtimeSync();

    await PDAuthService.signOut();
    await PDNotificationService.deleteToken();

    _user = null;
    _userProfile = null;

    _orders = [];
    _transactions = [];
    _userProfiles = [];
    _notifications = [];

    await PDLocalStorage.clearUser();
    await PDLocalStorage.clearOrders();
    await PDLocalStorage.clearTransactions();

    _notifySafely();
  }

  Future<void> approveUserProfile(String userId) async {
    final PDUserProfile? profile = findUserProfileById(userId);

    if (profile == null) return;

    final PDUserProfile updatedProfile = profile.copyWith(
      isApproved: true,
      updatedAtIso: DateTime.now().toIso8601String(),
    );

    await _saveUpdatedUserProfile(updatedProfile);

    await _createNotification(
      PDNotification.create(
        title: 'Driver Approved',
        message: '${profile.name} can now accept water tank delivery jobs.',
        type: PDNotification.typeDriverApproved,
        recipientRole: PDNotification.roleDriver,
        recipientUserId: profile.id,
        orderId: '',
      ),
    );
  }

  Future<void> suspendUserProfile(String userId) async {
    final PDUserProfile? profile = findUserProfileById(userId);

    if (profile == null) return;

    final PDUserProfile updatedProfile = profile.copyWith(
      isApproved: false,
      updatedAtIso: DateTime.now().toIso8601String(),
    );

    await _saveUpdatedUserProfile(updatedProfile);
  }

  Future<void> updateUserRole({
    required String userId,
    required String role,
  }) async {
    final PDUserProfile? profile = findUserProfileById(userId);

    if (profile == null) return;

    final bool autoApprove = role == PDUser.customerRole;

    final PDUserProfile updatedProfile = profile.copyWith(
      role: role,
      isApproved: autoApprove ? true : profile.isApproved,
      updatedAtIso: DateTime.now().toIso8601String(),
    );

    await _saveUpdatedUserProfile(updatedProfile);
  }

  Future<void> _saveUpdatedUserProfile(PDUserProfile updatedProfile) async {
    _userProfiles = _userProfiles.map((profile) {
      if (profile.id == updatedProfile.id) {
        return updatedProfile;
      }

      return profile;
    }).toList();

    if (_userProfile?.id == updatedProfile.id) {
      _userProfile = updatedProfile;
      _user = updatedProfile.toUser();

      await PDLocalStorage.saveUser(_user!);
    }

    await PDFirebaseService.updateUserProfile(updatedProfile);

    _notifySafely();
  }

  Future<void> updateDriverTankDetails({
    required String userId,
    required String tankLicenseNumber,
    required String tankNumberPlate,
    required String tankCapacityLabel,
    required String tankType,
    String tankDriverImageUrl = '',
    String tankImageUrl = '',
  }) async {
    final PDUserProfile? profile = findUserProfileById(userId);

    if (profile == null) return;

    final PDUserProfile updatedProfile = profile.copyWith(
      tankLicenseNumber: tankLicenseNumber.trim(),
      tankNumberPlate: tankNumberPlate.trim(),
      tankCapacityLabel: tankCapacityLabel.trim(),
      tankType: tankType.trim(),
      tankDriverImageUrl: tankDriverImageUrl.trim(),
      tankImageUrl: tankImageUrl.trim(),
      isTankVerified: false,
      updatedAtIso: DateTime.now().toIso8601String(),
    );

    await _saveUpdatedUserProfile(updatedProfile);
  }

  Future<void> verifyDriverTank({
    required String userId,
    required bool isVerified,
  }) async {
    final PDUserProfile? profile = findUserProfileById(userId);

    if (profile == null) return;

    if (!profile.isDriver) {
      _syncError = 'Only driver tank details can be verified.';
      _notifySafely();
      return;
    }

    if (isVerified && !profile.isTankRegistered) {
      _syncError = 'Driver must register tank details before verification.';
      _notifySafely();
      return;
    }

    final PDUserProfile updatedProfile = profile.copyWith(
      isTankVerified: isVerified,
      updatedAtIso: DateTime.now().toIso8601String(),
    );

    await _saveUpdatedUserProfile(updatedProfile);

    _syncError = null;
  }

  Future<void> addDriverDeposit({
    required String userId,
    required int amount,
  }) async {
    if (amount <= 0) {
      _syncError = 'Deposit amount must be greater than zero.';
      _notifySafely();
      return;
    }

    final PDUserProfile? profile = findUserProfileById(userId);

    if (profile == null) return;

    if (!profile.isDriver) {
      _syncError = 'Deposit can only be added to driver accounts.';
      _notifySafely();
      return;
    }

    final int newDepositBalance = profile.driverDepositBalance + amount;

    final PDUserProfile updatedProfile = profile.copyWith(
      driverDepositBalance: newDepositBalance,
      updatedAtIso: DateTime.now().toIso8601String(),
    );

    await _saveUpdatedUserProfile(updatedProfile);

    _addTransaction(
      PDTransaction.create(
        orderId: 'DEPOSIT-${profile.id}-${DateTime.now().microsecondsSinceEpoch}',
        title: 'Driver Deposit Added - ${profile.name}',
        type: PDTransaction.typeDriverDepositTopUp,
        amount: amount,
        direction: PDTransaction.directionInfo,
      ),
    );

    await PDLocalStorage.saveTransactions(_transactions);
    await PDFirebaseService.saveTransactions(_transactions);

    _syncError = null;
    _notifySafely();
  }

  Future<PDTankOrder> placeTankOrder({
    required PDTankPackage tankPackage,
    required int tankCount,
    required String pickupAddress,
    required String deliveryAddress,
    required String deliverySlot,
    required String paymentMethod,
    String? paymentTxnRef,
    double? customerLatitude,
    double? customerLongitude,
  }) async {
    final int customerTotalAmount = tankPackage.basePrice * tankCount;

    final PDUser? currentUser = _user;

    final String customerName = currentUser?.name ?? 'Guest Customer';
    final String customerPhone = currentUser?.phone ?? '';
    final String customerId = currentUser?.normalizedPhone ?? '';

    PDTankOrder order = PDTankOrder.create(
      tankTitle: tankPackage.title,
      capacityLabel: tankPackage.capacityLabel,
      tankCount: tankCount,
      customerTotalAmount: customerTotalAmount,
      pickupAddress: pickupAddress,
      deliveryAddress: deliveryAddress,
      deliverySlot: deliverySlot,
      paymentMethod: paymentMethod,
      customerName: customerName,
      customerPhone: customerPhone,
      customerId: customerId,
      customerLatitude: customerLatitude,
      customerLongitude: customerLongitude,
    );

    if (paymentTxnRef != null) {
      order = order.copyWith(paymentTxnRef: paymentTxnRef);
    }

    _orders = [order, ..._orders];

    final PDTransaction customerPayment = PDTransaction.create(
      orderId: order.id,
      title: 'Customer Payment Record',
      type: PDTransaction.typeCustomerPayment,
      amount: order.customerTotalAmount,
      direction: PDTransaction.directionInfo,
    );

    _addTransaction(customerPayment);

    await _saveAll();

    await _createNotification(
      PDNotification.create(
        title: 'Booking Received',
        message:
        'Your ${order.tankTitle} booking has been received and is waiting for a driver.',
        type: PDNotification.typeNewOrder,
        recipientRole: PDNotification.roleCustomer,
        recipientUserId: order.customerId,
        orderId: order.id,
      ),
    );

    await _createNotification(
      PDNotification.create(
        title: 'New Customer Order',
        message:
        '${order.customerName} placed a ${order.tankTitle} order worth ${order.formattedCustomerTotal}.',
        type: PDNotification.typeNewOrder,
        recipientRole: PDNotification.roleAdmin,
        recipientUserId: 'all',
        orderId: order.id,
      ),
    );

    await _createNotification(
      PDNotification.create(
        title: 'New Delivery Job',
        message:
        'A new ${order.tankTitle} delivery job is available for drivers.',
        type: PDNotification.typeNewOrder,
        recipientRole: PDNotification.roleDriver,
        recipientUserId: 'all',
        orderId: order.id,
      ),
    );

    _notifySafely();

    return order;
  }

  Future<void> acceptOrder(String orderId) async {
    final PDUser? currentUser = _user;

    if (currentUser == null) return;

    final PDTankOrder? currentOrder = findOrderById(orderId);

    if (currentOrder == null) return;

    final PDUserProfile? driverProfile = findUserProfileById(
      currentUser.normalizedPhone,
    );

    if (driverProfile == null || !driverProfile.isDriver) {
      _syncError = 'Driver profile was not found. Please login again.';
      _notifySafely();
      return;
    }

    if (!driverProfile.isApproved) {
      _syncError = 'Your driver account is waiting for admin approval.';
      _notifySafely();
      return;
    }

    if (!driverProfile.isTankRegistered) {
      _syncError =
          'Please register your water tank details before accepting orders.';
      _notifySafely();
      return;
    }

    if (!driverProfile.isTankVerified) {
      _syncError =
          'Your water tank details are waiting for admin verification.';
      _notifySafely();
      return;
    }

    final int requiredCommission = currentOrder.adminDriverCommission;

    if (driverProfile.driverDepositBalance < requiredCommission) {
      _syncError =
          'Insufficient driver deposit. Required commission is Rs. $requiredCommission.';
      _notifySafely();
      return;
    }

    final int newDepositBalance =
        driverProfile.driverDepositBalance - requiredCommission;

    final PDUserProfile updatedDriverProfile = driverProfile.copyWith(
      driverDepositBalance: newDepositBalance,
      updatedAtIso: DateTime.now().toIso8601String(),
    );

    await _saveUpdatedUserProfile(updatedDriverProfile);

    _addTransaction(
      PDTransaction.create(
        orderId: currentOrder.id,
        title: 'Admin 2% Driver Acceptance Commission',
        type: PDTransaction.typeAdminDriverCommission,
        amount: requiredCommission,
        direction: PDTransaction.directionCredit,
      ),
    );

    _addTransaction(
      PDTransaction.create(
        orderId: currentOrder.id,
        title: 'Driver Deposit Deducted',
        type: PDTransaction.typeDriverDepositDeduction,
        amount: requiredCommission,
        direction: PDTransaction.directionInfo,
      ),
    );

    await _updateOrder(
      orderId,
      (order) => order.copyWith(
        status: PDTankOrder.statusAccepted,
        driverName: currentUser.name,
        driverPhone: currentUser.phone,
      ),
      notify: false,
    );

    await PDLocalStorage.saveTransactions(_transactions);
    await PDFirebaseService.saveTransactions(_transactions);

    final PDTankOrder? order = findOrderById(orderId);

    if (order != null) {
      await _notifyCustomerOrderUpdate(
        order: order,
        title: 'Driver Accepted',
        message: '${order.driverName} accepted your water tank delivery.',
        type: PDNotification.typeOrderAccepted,
      );

      await _notifyAdminOrderUpdate(
        order: order,
        title: 'Order Accepted',
        message:
            '${order.driverName} accepted ${order.customerName}\'s order. Rs. $requiredCommission commission was deducted from driver deposit.',
        type: PDNotification.typeOrderAccepted,
      );
    }

    _syncError = null;
    _notifySafely();
  }

  Future<void> markOrderPickedUp(String orderId) async {
    await _updateOrder(
      orderId,
          (order) => order.copyWith(
        status: PDTankOrder.statusPickedUp,
      ),
      notify: false,
    );

    final PDTankOrder? order = findOrderById(orderId);

    if (order != null) {
      await _notifyCustomerOrderUpdate(
        order: order,
        title: 'Tank Picked Up',
        message: 'Your water tank delivery has been picked up by the driver.',
        type: PDNotification.typeOrderPickedUp,
      );
    }

    _notifySafely();
  }

  Future<void> markOrderOnTheWay(String orderId) async {
    await _updateOrder(
      orderId,
          (order) => order.copyWith(
        status: PDTankOrder.statusOnTheWay,
      ),
      notify: false,
    );

    final PDTankOrder? order = findOrderById(orderId);

    if (order != null) {
      await _notifyCustomerOrderUpdate(
        order: order,
        title: 'Driver On The Way',
        message: 'Your water tank delivery is on the way.',
        type: PDNotification.typeOrderOnTheWay,
      );
    }

    _notifySafely();
  }

  Future<void> markOrderDelivered(String orderId) async {
    final PDTankOrder? currentOrder = findOrderById(orderId);

    if (currentOrder == null) return;

    await _updateOrder(
      orderId,
          (order) => order.copyWith(
        status: PDTankOrder.statusDelivered,
      ),
      notify: false,
    );

    final PDTankOrder? deliveredOrder = findOrderById(orderId);

    if (deliveredOrder != null) {
      _ensureDeliveredOrderTransactions(deliveredOrder);

      await _notifyCustomerOrderUpdate(
        order: deliveredOrder,
        title: 'Order Delivered',
        message: 'Your water tank delivery has been completed.',
        type: PDNotification.typeOrderDelivered,
      );

      await _notifyAdminOrderUpdate(
        order: deliveredOrder,
        title: 'Order Delivered',
        message:
        '${deliveredOrder.driverName} delivered ${deliveredOrder.customerName}\'s order.',
        type: PDNotification.typeOrderDelivered,
      );
    }

    await _saveAll();

    _notifySafely();
  }

  Future<void> cancelOrder(String orderId) async {
    await _updateOrder(
      orderId,
          (order) => order.copyWith(
        status: PDTankOrder.statusCancelled,
      ),
      notify: false,
    );

    final PDTankOrder? order = findOrderById(orderId);

    if (order != null) {
      await _notifyCustomerOrderUpdate(
        order: order,
        title: 'Order Cancelled',
        message: 'Your water tank delivery order has been cancelled.',
        type: PDNotification.typeOrderCancelled,
      );

      await _notifyAdminOrderUpdate(
        order: order,
        title: 'Order Cancelled',
        message: '${order.customerName}\'s order has been cancelled.',
        type: PDNotification.typeOrderCancelled,
      );
    }

    _notifySafely();
  }

  Future<void> resetOrderToPending(String orderId) async {
    await _updateOrder(
      orderId,
          (order) => order.copyWith(
        status: PDTankOrder.statusPending,
        driverName: 'Not assigned',
        driverPhone: '',
      ),
    );
  }

  Future<void> _notifyCustomerOrderUpdate({
    required PDTankOrder order,
    required String title,
    required String message,
    required String type,
  }) async {
    await _createNotification(
      PDNotification.create(
        title: title,
        message: message,
        type: type,
        recipientRole: PDNotification.roleCustomer,
        recipientUserId: order.customerId,
        orderId: order.id,
      ),
    );
  }

  Future<void> _notifyAdminOrderUpdate({
    required PDTankOrder order,
    required String title,
    required String message,
    required String type,
  }) async {
    await _createNotification(
      PDNotification.create(
        title: title,
        message: message,
        type: type,
        recipientRole: PDNotification.roleAdmin,
        recipientUserId: 'all',
        orderId: order.id,
      ),
    );
  }

  Future<void> _createNotification(PDNotification notification) async {
    _notifications = [notification, ..._notifications];

    await PDFirebaseService.saveNotification(notification);
  }

  Future<void> markNotificationRead(String notificationId) async {
    final PDNotification? notification = findNotificationById(notificationId);

    if (notification == null || notification.isRead) {
      return;
    }

    final PDNotification updatedNotification = notification.copyWith(
      isRead: true,
    );

    _notifications = _notifications.map((item) {
      if (item.id == notificationId) {
        return updatedNotification;
      }

      return item;
    }).toList();

    await PDFirebaseService.updateNotification(updatedNotification);

    _notifySafely();
  }

  Future<void> markAllNotificationsRead() async {
    final List<PDNotification> visibleNotifications = currentUserNotifications;

    for (final notification in visibleNotifications) {
      if (!notification.isRead) {
        final PDNotification updatedNotification = notification.copyWith(
          isRead: true,
        );

        _notifications = _notifications.map((item) {
          if (item.id == updatedNotification.id) {
            return updatedNotification;
          }

          return item;
        }).toList();

        await PDFirebaseService.updateNotification(updatedNotification);
      }
    }

    _notifySafely();
  }

  Future<void> _updateOrder(
      String orderId,
      PDTankOrder Function(PDTankOrder order) update, {
        bool notify = true,
      }) async {
    PDTankOrder? updatedOrder;

    _orders = _orders.map((order) {
      if (order.id == orderId) {
        updatedOrder = update(order);

        return updatedOrder!;
      }

      return order;
    }).toList();

    await PDLocalStorage.saveOrders(_orders);

    if (updatedOrder != null) {
      await PDFirebaseService.saveOrder(updatedOrder!);
    }

    if (notify) {
      _notifySafely();
    }
  }

  Future<void> _repairMissingDeliveredTransactions() async {
    bool repairedMissingTransactions = false;

    for (final order in _orders) {
      if (order.isDelivered) {
        final int beforeCount = _transactions.length;

        _ensureDeliveredOrderTransactions(order);

        if (_transactions.length > beforeCount) {
          repairedMissingTransactions = true;
        }
      }
    }

    if (repairedMissingTransactions) {
      await PDFirebaseService.saveTransactions(_transactions);
      await PDLocalStorage.saveTransactions(_transactions);
    }
  }

  void _ensureDeliveredOrderTransactions(PDTankOrder deliveredOrder) {
    _addTransaction(
      PDTransaction.create(
        orderId: deliveredOrder.id,
        title: 'Driver Direct Earning Record',
        type: PDTransaction.typeDriverDirectEarning,
        amount: deliveredOrder.driverNetAmount,
        direction: PDTransaction.directionInfo,
      ),
    );
  }

  void _addTransaction(PDTransaction transaction) {
    final bool alreadyExists = _transactions.any((item) {
      return item.orderId == transaction.orderId &&
          item.type == transaction.type;
    });

    if (alreadyExists) return;

    _transactions = [transaction, ..._transactions];
  }

  Future<void> _saveAll() async {
    await PDLocalStorage.saveOrders(_orders);
    await PDLocalStorage.saveTransactions(_transactions);

    await PDFirebaseService.saveOrders(_orders);
    await PDFirebaseService.saveTransactions(_transactions);
  }

  Future<void> refreshFromFirebase() async {
    _setSyncing(true);

    try {
      final bool firebaseAuthSignedIn = PDAuthService.currentUser != null;

      if (!firebaseAuthSignedIn || _user == null) {
        _user = null;
        _userProfile = null;

        _orders = [];
        _transactions = [];
        _userProfiles = [];
        _notifications = [];

        await PDLocalStorage.clearUser();
        await PDLocalStorage.clearOrders();
        await PDLocalStorage.clearTransactions();

        _syncError = null;
        return;
      }

      final PDUser currentUser = _user!;

      final List<PDTankOrder> firebaseOrders =
      await PDFirebaseService.getOrdersForUser(currentUser);
      final List<PDTransaction> firebaseTransactions =
      await PDFirebaseService.getTransactionsForUser(currentUser);
      final List<PDUserProfile> firebaseUsers =
      await PDFirebaseService.getUserProfilesForUser(currentUser);
      final List<PDNotification> firebaseNotifications =
      await PDFirebaseService.getNotificationsForUser(currentUser);

      _orders = _mergeOrders(
        localOrders: _orders,
        firebaseOrders: firebaseOrders,
      );

      _transactions = _mergeTransactions(
        localTransactions: _transactions,
        firebaseTransactions: firebaseTransactions,
      );

      _userProfiles = firebaseUsers;
      _notifications = firebaseNotifications;

      final PDUserProfile? latestProfile =
      await PDFirebaseService.getUserProfile(currentUser.phone);

      if (latestProfile != null) {
        _userProfile = latestProfile;
        _user = latestProfile.toUser();

        await PDLocalStorage.saveUser(_user!);
      }

      await _repairMissingDeliveredTransactions();

      await PDLocalStorage.saveOrders(_orders);
      await PDLocalStorage.saveTransactions(_transactions);

      _syncError = null;
    } catch (error) {
      _syncError = 'Refresh failed. Check internet and Firebase rules.';
      debugPrint('PDAppState refreshFromFirebase error: $error');
    } finally {
      _setSyncing(false);
      _notifySafely();
    }
  }

  Future<void> clearOrderHistory() async {
    _orders = [];
    _transactions = [];

    await PDLocalStorage.clearOrders();
    await PDLocalStorage.clearTransactions();

    await PDFirebaseService.clearOrdersAndTransactions();

    _notifySafely();
  }

  PDTankPackage? findTankPackageById(String packageId) {
    for (final p in _tankPackages) {
      if (p.id == packageId) return p;
    }

    return null;
  }

  Future<void> suggestPrice({
    required String packageId,
    required int newPrice,
  }) async {
    final driverId = _user?.normalizedPhone ?? '';
    final driverName = _user?.name ?? 'Driver';
    final now = DateTime.now().toIso8601String();

    final PDTankPackage? package = findTankPackageById(packageId);

    if (package == null) return;

    final PDTankPackage updated = package.copyWith(
      basePrice: package.basePrice,
      suggestedPrice: newPrice,
      suggestedByDriverId: driverId,
      suggestedByDriverName: driverName,
      suggestedAtIso: now,
      status: 'pending',
    );

    _tankPackages = _tankPackages.map((p) {
      return p.id == packageId ? updated : p;
    }).toList();

    _notifySafely();

    await PDFirebaseService.saveTankPackage(updated);
  }

  Future<void> approvePriceSuggestion(String packageId) async {
    final PDTankPackage? package = findTankPackageById(packageId);

    if (package == null || !package.hasPendingSuggestion) return;

    final PDTankPackage updated = package.copyWith(
      basePrice: package.suggestedPrice,
      suggestedPrice: null,
      suggestedByDriverId: null,
      suggestedByDriverName: null,
      suggestedAtIso: null,
      status: 'approved',
    );

    _tankPackages = _tankPackages.map((p) {
      return p.id == packageId ? updated : p;
    }).toList();

    _notifySafely();

    await PDFirebaseService.saveTankPackage(updated);
  }

  Future<void> rejectPriceSuggestion(String packageId) async {
    final PDTankPackage? package = findTankPackageById(packageId);

    if (package == null) return;

    final PDTankPackage updated = package.copyWith(
      suggestedPrice: null,
      suggestedByDriverId: null,
      suggestedByDriverName: null,
      suggestedAtIso: null,
      status: 'rejected',
    );

    _tankPackages = _tankPackages.map((p) {
      return p.id == packageId ? updated : p;
    }).toList();

    _notifySafely();

    await PDFirebaseService.saveTankPackage(updated);
  }

  Future<void> setBasePrice({
    required String packageId,
    required int newPrice,
  }) async {
    final PDTankPackage? package = findTankPackageById(packageId);

    if (package == null) return;

    final PDTankPackage updated = package.copyWith(
      basePrice: newPrice,
      suggestedPrice: null,
      suggestedByDriverId: null,
      suggestedByDriverName: null,
      suggestedAtIso: null,
      status: 'approved',
    );

    _tankPackages = _tankPackages.map((p) {
      return p.id == packageId ? updated : p;
    }).toList();

    _notifySafely();

    await PDFirebaseService.saveTankPackage(updated);
  }

  void _setSyncing(bool value) {
    _isSyncing = value;
    _notifySafely();
  }

  void _notifySafely() {
    if (_isDisposed) return;

    final SchedulerPhase phase = SchedulerBinding.instance.schedulerPhase;

    if (phase == SchedulerPhase.idle ||
        phase == SchedulerPhase.postFrameCallbacks) {
      notifyListeners();
      return;
    }

    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!_isDisposed) {
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    _stopRealtimeSync();
    super.dispose();
  }
}