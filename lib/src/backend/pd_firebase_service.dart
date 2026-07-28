import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/pd_commission_config.dart';
import '../models/pd_notification.dart';
import '../models/pd_tank_order.dart';
import '../models/pd_tank_package.dart';
import '../models/pd_transaction.dart';
import '../models/pd_user.dart';
import '../models/pd_user_profile.dart';
import 'pd_auth_service.dart';

class PDFirebaseService {
  PDFirebaseService._();

  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get _ordersCollection {
    return _firestore.collection('orders');
  }

  static CollectionReference<Map<String, dynamic>> get _transactionsCollection {
    return _firestore.collection('transactions');
  }

  static CollectionReference<Map<String, dynamic>> get _usersCollection {
    return _firestore.collection('users');
  }

  static CollectionReference<Map<String, dynamic>> get _authUsersCollection {
    return _firestore.collection('authUsers');
  }

  static CollectionReference<Map<String, dynamic>> get _notificationsCollection {
    return _firestore.collection('notifications');
  }

  static CollectionReference<Map<String, dynamic>> get _tankPackagesCollection {
    return _firestore.collection('tankPackages');
  }

  static String get _currentAuthUid {
    return PDAuthService.currentUser?.uid ?? '';
  }

  static String get _currentPhoneE164 {
    final String? phone = PDAuthService.currentUser?.phoneNumber;

    if (phone != null && phone.trim().isNotEmpty) {
      return phone;
    }

    final String? uid = PDAuthService.currentUser?.uid;

    if (uid != null && uid.startsWith('phone_')) {
      final String local = uid.substring(6);

      return '+92${local.substring(1)}';
    }

    return '';
  }

  static bool get _hasFirebaseAuth {
    return _currentAuthUid.trim().isNotEmpty;
  }

  static String _digitsOnly(String value) {
    return value.replaceAll(RegExp(r'[^0-9]'), '');
  }

  static String _pakistanLocalPhoneFromAuthPhone(String phone) {
    final String digits = _digitsOnly(phone);

    if (digits.startsWith('92') && digits.length == 12) {
      return '0${digits.substring(2)}';
    }

    return digits;
  }

  static String get _currentLocalPhone {
    return _pakistanLocalPhoneFromAuthPhone(_currentPhoneE164);
  }

  static bool _samePhoneAsCurrentUser(String phone) {
    final String value = _digitsOnly(phone);
    final String local = _currentLocalPhone;
    final String e164Digits = _digitsOnly(_currentPhoneE164);

    if (value.isEmpty) return false;

    return value == local || value == e164Digits;
  }

  static bool _isCurrentUserProfile(PDUserProfile profile) {
    return _samePhoneAsCurrentUser(profile.id) ||
        _samePhoneAsCurrentUser(profile.phone);
  }

  static Map<String, dynamic> _userProfileJsonWithAuth(
    PDUserProfile profile, {
    String existingAuthUid = '',
    String existingPhoneE164 = '',
  }) {
    final Map<String, dynamic> data = profile.toJson();

    final bool isOwnProfile = _isCurrentUserProfile(profile);

    if (_hasFirebaseAuth && isOwnProfile) {
      data['authUid'] = _currentAuthUid;
      data['phoneE164'] = _currentPhoneE164;
      return data;
    }

    if (existingAuthUid.trim().isNotEmpty) {
      data['authUid'] = existingAuthUid;
    }

    if (existingPhoneE164.trim().isNotEmpty) {
      data['phoneE164'] = existingPhoneE164;
    }

    return data;
  }

  static Map<String, dynamic> _orderJsonWithAuth(PDTankOrder order) {
    final Map<String, dynamic> data = order.toJson();
    final String authUid = _currentAuthUid;
    final String phoneE164 = _currentPhoneE164;

    if (authUid.isEmpty) {
      return data;
    }

    final String orderCustomerId = PDTankOrder.normalizePhone(
      order.customerId,
    );
    final String orderCustomerPhone = PDTankOrder.normalizePhone(
      order.customerPhone,
    );
    final String orderDriverPhone = PDTankOrder.normalizePhone(
      order.driverPhone,
    );

    final bool currentUserIsCustomerForOrder =
        _samePhoneAsCurrentUser(orderCustomerId) ||
            _samePhoneAsCurrentUser(orderCustomerPhone);

    final bool currentUserIsDriverForOrder =
        _samePhoneAsCurrentUser(orderDriverPhone);

    if (currentUserIsCustomerForOrder) {
      data['customerAuthUid'] = authUid;
      data['customerPhoneE164'] = phoneE164;
    }

    if (currentUserIsDriverForOrder) {
      data['driverAuthUid'] = authUid;
      data['driverPhoneE164'] = phoneE164;
    }

    return data;
  }

  static Future<void> _saveAuthUserMirror({
    required String authUid,
    required Map<String, dynamic> profileData,
  }) async {
    if (authUid.trim().isEmpty) return;

    try {
      await _authUsersCollection.doc(authUid).set(
        {
          'authUid': authUid,
          'userId': profileData['id']?.toString() ?? '',
          'name': profileData['name']?.toString() ?? '',
          'phone': profileData['phone']?.toString() ?? '',
          'phoneE164': profileData['phoneE164']?.toString() ?? '',
          'role': profileData['role']?.toString() ?? PDUser.customerRole,
          'isApproved': profileData['isApproved'] == true,
          'tankLicenseNumber':
              profileData['tankLicenseNumber']?.toString() ?? '',
          'tankNumberPlate': profileData['tankNumberPlate']?.toString() ?? '',
          'tankCapacityLabel':
              profileData['tankCapacityLabel']?.toString() ?? '',
          'tankType': profileData['tankType']?.toString() ?? '',
          'tankDriverImageUrl':
              profileData['tankDriverImageUrl']?.toString() ?? '',
          'tankImageUrl': profileData['tankImageUrl']?.toString() ?? '',
          'isTankRegistered': profileData['isTankRegistered'] == true,
          'isTankVerified': profileData['isTankVerified'] == true,
          'driverDepositBalance': int.tryParse(
                profileData['driverDepositBalance']?.toString() ?? '',
              ) ??
              0,
          'updatedAtIso': DateTime.now().toIso8601String(),
        },
        SetOptions(merge: true),
      );
    } catch (error) {
      debugPrint('Firebase _saveAuthUserMirror error: $error');
    }
  }

  static Future<Map<String, dynamic>?> getAuthUserByUid(String uid) async {
    try {
      final DocumentSnapshot<Map<String, dynamic>> snapshot =
      await _authUsersCollection.doc(uid).get();

      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }

      return snapshot.data();
    } catch (error) {
      debugPrint('Firebase getAuthUserByUid error: $error');
      return null;
    }
  }

  static Future<PDUserProfile?> getUserProfile(String phone) async {
    try {
      final String userId = PDUserProfile.normalizePhone(phone);

      if (userId.isEmpty) {
        return null;
      }

      final DocumentSnapshot<Map<String, dynamic>> snapshot =
      await _usersCollection.doc(userId).get();

      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }

      return PDUserProfile.fromJson(snapshot.data()!);
    } catch (error) {
      debugPrint('Firebase getUserProfile error: $error');
      return null;
    }
  }

  static Future<List<PDUserProfile>> getUserProfiles() async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot =
      await _usersCollection.get();

      return _usersFromSnapshot(snapshot);
    } catch (error) {
      debugPrint('Firebase getUserProfiles error: $error');
      return [];
    }
  }

  static Future<List<PDUserProfile>> getUserProfilesForUser(PDUser user) async {
    try {
      if (user.isAdmin) {
        return getUserProfiles();
      }

      if (!_hasFirebaseAuth) {
        return [];
      }

      final QuerySnapshot<Map<String, dynamic>> snapshot =
      await _usersCollection
          .where('authUid', isEqualTo: _currentAuthUid)
          .get();

      return _usersFromSnapshot(snapshot);
    } catch (error) {
      debugPrint('Firebase getUserProfilesForUser error: $error');
      return [];
    }
  }

  static Stream<List<PDUserProfile>> watchUserProfiles() {
    return _usersCollection.snapshots().map(_usersFromSnapshot);
  }

  static Stream<List<PDUserProfile>> watchUserProfilesForUser(PDUser user) {
    if (user.isAdmin) {
      return watchUserProfiles();
    }

    if (!_hasFirebaseAuth) {
      return const Stream.empty();
    }

    return _usersCollection
        .where('authUid', isEqualTo: _currentAuthUid)
        .snapshots()
        .map(_usersFromSnapshot);
  }

  static List<PDUserProfile> _usersFromSnapshot(
      QuerySnapshot<Map<String, dynamic>> snapshot,
      ) {
    final List<PDUserProfile> users = [];

    for (final doc in snapshot.docs) {
      try {
        users.add(PDUserProfile.fromJson(doc.data()));
      } catch (error) {
        debugPrint('Firebase user parse error: $error');
      }
    }

    users.sort((a, b) {
      return b.updatedAtIso.compareTo(a.updatedAtIso);
    });

    return users;
  }

  static Future<void> saveUserProfile(PDUserProfile profile) async {
    try {
      String existingAuthUid = '';
      String existingPhoneE164 = '';

      try {
        final DocumentSnapshot<Map<String, dynamic>> existingSnapshot =
            await _usersCollection.doc(profile.id).get();

        final Map<String, dynamic>? existingData = existingSnapshot.data();

        if (existingData != null) {
          existingAuthUid = existingData['authUid']?.toString() ?? '';
          existingPhoneE164 = existingData['phoneE164']?.toString() ?? '';
        }
      } catch (error) {
        debugPrint('Firebase saveUserProfile existing lookup error: $error');
      }

      final Map<String, dynamic> data = _userProfileJsonWithAuth(
        profile,
        existingAuthUid: existingAuthUid,
        existingPhoneE164: existingPhoneE164,
      );

      await _usersCollection.doc(profile.id).set(
        data,
        SetOptions(merge: true),
      );

      final String targetAuthUid = data['authUid']?.toString() ?? '';

      if (targetAuthUid.trim().isNotEmpty) {
        await _saveAuthUserMirror(
          authUid: targetAuthUid,
          profileData: data,
        );
      }
    } catch (error) {
      debugPrint('Firebase saveUserProfile error: $error');
    }
  }

  static Future<void> updateUserProfile(PDUserProfile profile) async {
    await saveUserProfile(profile);
  }

  static Future<void> saveUserFcmToken({
    required String userId,
    required String token,
    required String platform,
  }) async {
    try {
      if (userId.trim().isEmpty || token.trim().isEmpty) {
        return;
      }

      final Map<String, dynamic> data = {
        'fcmToken': token,
        'fcmPlatform': platform,
        'fcmUpdatedAtIso': DateTime.now().toIso8601String(),
      };

      if (_hasFirebaseAuth) {
        data['authUid'] = _currentAuthUid;
        data['phoneE164'] = _currentPhoneE164;
      }

      await _usersCollection.doc(userId).set(
        data,
        SetOptions(merge: true),
      );

      if (_hasFirebaseAuth) {
        await _authUsersCollection.doc(_currentAuthUid).set(
          {
            'authUid': _currentAuthUid,
            'userId': userId,
            'phoneE164': _currentPhoneE164,
            'fcmToken': token,
            'fcmPlatform': platform,
            'fcmUpdatedAtIso': DateTime.now().toIso8601String(),
          },
          SetOptions(merge: true),
        );
      }
    } catch (error) {
      debugPrint('Firebase saveUserFcmToken error: $error');
    }
  }

  static Future<List<PDTankOrder>> getOrders() async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot =
      await _ordersCollection.get();

      return _ordersFromSnapshot(snapshot);
    } catch (error) {
      debugPrint('Firebase getOrders error: $error');
      return [];
    }
  }

  static Future<List<PDTankOrder>> getOrdersForUser(PDUser user) async {
    try {
      if (user.isAdmin) {
        return getOrders();
      }

      if (!_hasFirebaseAuth) {
        return [];
      }

      if (user.isCustomer) {
        final QuerySnapshot<Map<String, dynamic>> snapshot =
        await _ordersCollection
            .where('customerAuthUid', isEqualTo: _currentAuthUid)
            .get();

        return _ordersFromSnapshot(snapshot);
      }

      if (user.isDriver) {
        final QuerySnapshot<Map<String, dynamic>> pendingSnapshot =
        await _ordersCollection
            .where('status', isEqualTo: PDTankOrder.statusPending)
            .get();

        final QuerySnapshot<Map<String, dynamic>> assignedSnapshot =
        await _ordersCollection
            .where('driverAuthUid', isEqualTo: _currentAuthUid)
            .get();

        return _mergeOrderLists(
          _ordersFromSnapshot(pendingSnapshot),
          _ordersFromSnapshot(assignedSnapshot),
        );
      }

      return [];
    } catch (error) {
      debugPrint('Firebase getOrdersForUser error: $error');
      return [];
    }
  }

  static Stream<List<PDTankOrder>> watchOrders() {
    return _ordersCollection.snapshots().map(_ordersFromSnapshot);
  }

  static Stream<List<PDTankOrder>> watchOrdersForUser(PDUser user) {
    if (user.isAdmin) {
      return watchOrders();
    }

    if (!_hasFirebaseAuth) {
      return const Stream.empty();
    }

    if (user.isCustomer) {
      return _ordersCollection
          .where('customerAuthUid', isEqualTo: _currentAuthUid)
          .snapshots()
          .map(_ordersFromSnapshot);
    }

    if (user.isDriver) {
      return _watchDriverOrders();
    }

    return const Stream.empty();
  }

  static Stream<List<PDTankOrder>> _watchDriverOrders() {
    final StreamController<List<PDTankOrder>> controller =
    StreamController<List<PDTankOrder>>.broadcast();

    List<PDTankOrder> pendingOrders = [];
    List<PDTankOrder> assignedOrders = [];

    void emitMerged() {
      if (controller.isClosed) return;

      controller.add(
        _mergeOrderLists(
          pendingOrders,
          assignedOrders,
        ),
      );
    }

    final StreamSubscription<QuerySnapshot<Map<String, dynamic>>>
    pendingSubscription = _ordersCollection
        .where('status', isEqualTo: PDTankOrder.statusPending)
        .snapshots()
        .listen(
          (snapshot) {
        pendingOrders = _ordersFromSnapshot(snapshot);
        emitMerged();
      },
      onError: controller.addError,
    );

    final StreamSubscription<QuerySnapshot<Map<String, dynamic>>>
    assignedSubscription = _ordersCollection
        .where('driverAuthUid', isEqualTo: _currentAuthUid)
        .snapshots()
        .listen(
          (snapshot) {
        assignedOrders = _ordersFromSnapshot(snapshot);
        emitMerged();
      },
      onError: controller.addError,
    );

    controller.onCancel = () async {
      await pendingSubscription.cancel();
      await assignedSubscription.cancel();
    };

    return controller.stream;
  }

  static List<PDTankOrder> _ordersFromSnapshot(
      QuerySnapshot<Map<String, dynamic>> snapshot,
      ) {
    final List<PDTankOrder> orders = [];

    for (final doc in snapshot.docs) {
      try {
        orders.add(PDTankOrder.fromJson(doc.data()));
      } catch (error) {
        debugPrint('Firebase order parse error: $error');
      }
    }

    orders.sort((a, b) {
      final String aDate = a.createdAtIso ?? '';
      final String bDate = b.createdAtIso ?? '';
      return bDate.compareTo(aDate);
    });

    return orders;
  }

  static List<PDTankOrder> _mergeOrderLists(
      List<PDTankOrder> first,
      List<PDTankOrder> second,
      ) {
    final Map<String, PDTankOrder> map = {};

    for (final order in first) {
      map[order.id] = order;
    }

    for (final order in second) {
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

  static Future<void> saveOrder(PDTankOrder order) async {
    try {
      await _ordersCollection.doc(order.id).set(
        _orderJsonWithAuth(order),
        SetOptions(merge: true),
      );
    } catch (error) {
      debugPrint('Firebase saveOrder error: $error');
    }
  }

  static Future<void> saveOrders(List<PDTankOrder> orders) async {
    for (final order in orders) {
      await saveOrder(order);
    }
  }

  static Future<List<PDTransaction>> getTransactions() async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot =
      await _transactionsCollection.get();

      return _transactionsFromSnapshot(snapshot);
    } catch (error) {
      debugPrint('Firebase getTransactions error: $error');
      return [];
    }
  }

  static Future<List<PDTransaction>> getTransactionsForUser(PDUser user) async {
    if (!user.isAdmin) {
      return [];
    }

    return getTransactions();
  }

  static Stream<List<PDTransaction>> watchTransactions() {
    return _transactionsCollection.snapshots().map(_transactionsFromSnapshot);
  }

  static Stream<List<PDTransaction>> watchTransactionsForUser(PDUser user) {
    if (!user.isAdmin) {
      return const Stream.empty();
    }

    return watchTransactions();
  }

  static List<PDTransaction> _transactionsFromSnapshot(
      QuerySnapshot<Map<String, dynamic>> snapshot,
      ) {
    final List<PDTransaction> transactions = [];

    for (final doc in snapshot.docs) {
      try {
        transactions.add(PDTransaction.fromJson(doc.data()));
      } catch (error) {
        debugPrint('Firebase transaction parse error: $error');
      }
    }

    transactions.sort((a, b) {
      final String aDate = a.createdAtIso ?? '';
      final String bDate = b.createdAtIso ?? '';
      return bDate.compareTo(aDate);
    });

    return transactions;
  }

  static Future<void> saveTransaction(PDTransaction transaction) async {
    try {
      await _transactionsCollection.doc(transaction.id).set(
        transaction.toJson(),
        SetOptions(merge: true),
      );
    } catch (error) {
      debugPrint('Firebase saveTransaction error: $error');
    }
  }

  static Future<void> saveTransactions(
      List<PDTransaction> transactions,
      ) async {
    for (final transaction in transactions) {
      await saveTransaction(transaction);
    }
  }

  static Future<List<PDNotification>> getNotifications() async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot =
      await _notificationsCollection.get();

      return _notificationsFromSnapshot(snapshot);
    } catch (error) {
      debugPrint('Firebase getNotifications error: $error');
      return [];
    }
  }

  static Future<List<PDNotification>> getNotificationsForUser(
      PDUser user,
      ) async {
    try {
      if (!_hasFirebaseAuth) {
        return [];
      }

      if (user.isAdmin) {
        final QuerySnapshot<Map<String, dynamic>> snapshot =
        await _notificationsCollection
            .where('recipientRole', isEqualTo: PDNotification.roleAdmin)
            .get();

        return _notificationsFromSnapshot(snapshot);
      }

      if (user.isDriver) {
        final QuerySnapshot<Map<String, dynamic>> snapshot =
        await _notificationsCollection
            .where('recipientRole', isEqualTo: PDNotification.roleDriver)
            .get();

        return _notificationsFromSnapshot(snapshot);
      }

      final QuerySnapshot<Map<String, dynamic>> snapshot =
      await _notificationsCollection
          .where('recipientAuthUid', isEqualTo: _currentAuthUid)
          .get();

      return _notificationsFromSnapshot(snapshot);
    } catch (error) {
      debugPrint('Firebase getNotificationsForUser error: $error');
      return [];
    }
  }

  static Stream<List<PDNotification>> watchNotifications() {
    return _notificationsCollection.snapshots().map(_notificationsFromSnapshot);
  }

  static Stream<List<PDNotification>> watchNotificationsForUser(PDUser user) {
    if (!_hasFirebaseAuth) {
      return const Stream.empty();
    }

    if (user.isAdmin) {
      return _notificationsCollection
          .where('recipientRole', isEqualTo: PDNotification.roleAdmin)
          .snapshots()
          .map(_notificationsFromSnapshot);
    }

    if (user.isDriver) {
      return _notificationsCollection
          .where('recipientRole', isEqualTo: PDNotification.roleDriver)
          .snapshots()
          .map(_notificationsFromSnapshot);
    }

    return _notificationsCollection
        .where('recipientAuthUid', isEqualTo: _currentAuthUid)
        .snapshots()
        .map(_notificationsFromSnapshot);
  }

  static List<PDNotification> _notificationsFromSnapshot(
      QuerySnapshot<Map<String, dynamic>> snapshot,
      ) {
    final List<PDNotification> notifications = [];

    for (final doc in snapshot.docs) {
      try {
        notifications.add(PDNotification.fromJson(doc.data()));
      } catch (error) {
        debugPrint('Firebase notification parse error: $error');
      }
    }

    notifications.sort((a, b) {
      return b.createdAtIso.compareTo(a.createdAtIso);
    });

    return notifications;
  }

  static Future<Map<String, dynamic>> _notificationJsonWithRecipientAuth(
      PDNotification notification,
      ) async {
    final Map<String, dynamic> data = notification.toJson();

    if (notification.recipientRole == PDNotification.roleCustomer &&
        notification.orderId.trim().isNotEmpty) {
      try {
        final DocumentSnapshot<Map<String, dynamic>> orderSnapshot =
        await _ordersCollection.doc(notification.orderId).get();

        final Map<String, dynamic>? orderData = orderSnapshot.data();

        if (orderData != null) {
          data['recipientAuthUid'] =
              orderData['customerAuthUid']?.toString() ?? '';
          data['recipientPhoneE164'] =
              orderData['customerPhoneE164']?.toString() ?? '';
        }
      } catch (error) {
        debugPrint('Firebase notification recipient auth error: $error');
      }
    }

    if (notification.recipientRole == PDNotification.roleDriver &&
        notification.recipientUserId != 'all' &&
        notification.recipientUserId.trim().isNotEmpty) {
      try {
        final DocumentSnapshot<Map<String, dynamic>> userSnapshot =
        await _usersCollection.doc(notification.recipientUserId).get();

        final Map<String, dynamic>? userData = userSnapshot.data();

        if (userData != null) {
          data['recipientAuthUid'] = userData['authUid']?.toString() ?? '';
          data['recipientPhoneE164'] = userData['phoneE164']?.toString() ?? '';
        }
      } catch (error) {
        debugPrint('Firebase driver notification auth error: $error');
      }
    }

    return data;
  }

  static Future<void> saveNotification(PDNotification notification) async {
    try {
      await _notificationsCollection.doc(notification.id).set(
        await _notificationJsonWithRecipientAuth(notification),
        SetOptions(merge: true),
      );
    } catch (error) {
      debugPrint('Firebase saveNotification error: $error');
    }
  }

  static Future<void> updateNotification(PDNotification notification) async {
    try {
      await _notificationsCollection.doc(notification.id).set(
        notification.toJson(),
        SetOptions(merge: true),
      );
    } catch (error) {
      debugPrint('Firebase updateNotification error: $error');
    }
  }

  static Future<void> clearOrdersAndTransactions() async {
    try {
      final QuerySnapshot<Map<String, dynamic>> ordersSnapshot =
      await _ordersCollection.get();

      final QuerySnapshot<Map<String, dynamic>> transactionsSnapshot =
      await _transactionsCollection.get();

      WriteBatch batch = _firestore.batch();
      int operationCount = 0;

      for (final doc in ordersSnapshot.docs) {
        batch.delete(doc.reference);
        operationCount++;

        if (operationCount >= 450) {
          await batch.commit();
          batch = _firestore.batch();
          operationCount = 0;
        }
      }

      for (final doc in transactionsSnapshot.docs) {
        batch.delete(doc.reference);
        operationCount++;

        if (operationCount >= 450) {
          await batch.commit();
          batch = _firestore.batch();
          operationCount = 0;
        }
      }

      if (operationCount > 0) {
        await batch.commit();
      }
    } catch (error) {
      debugPrint('Firebase clearOrdersAndTransactions error: $error');
    }
  }

  static Future<List<PDTankPackage>> getTankPackages() async {
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot =
      await _tankPackagesCollection.get();

      return _tankPackagesFromSnapshot(snapshot);
    } catch (error) {
      debugPrint('Firebase getTankPackages error: $error');
      return [];
    }
  }

  static Stream<List<PDTankPackage>> watchTankPackages() {
    return _tankPackagesCollection
        .snapshots()
        .map(_tankPackagesFromSnapshot);
  }

  static List<PDTankPackage> _tankPackagesFromSnapshot(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    final List<PDTankPackage> packages = [];

    for (final doc in snapshot.docs) {
      try {
        packages.add(PDTankPackage.fromJson(doc.id, doc.data()));
      } catch (error) {
        debugPrint('Firebase tank package parse error: $error');
      }
    }

    return packages;
  }

  static Future<void> saveTankPackage(PDTankPackage package) async {
    try {
      await _tankPackagesCollection.doc(package.id).set(
        package.toJson(),
        SetOptions(merge: true),
      );
    } catch (error) {
      debugPrint('Firebase saveTankPackage error: $error');
    }
  }

  static Future<void> seedDefaultTankPackages(
      List<PDTankPackage> packages) async {
    try {
      for (final package in packages) {
        final doc = await _tankPackagesCollection.doc(package.id).get();

        if (!doc.exists) {
          await _tankPackagesCollection.doc(package.id).set(
            package.toJson(),
          );
        }
      }
    } catch (error) {
      debugPrint('Firebase seedDefaultTankPackages error: $error');
    }
  }

  static Future<PDCommissionConfig> getCommissionConfig() async {
    try {
      final DocumentSnapshot<Map<String, dynamic>> doc =
          await _firestore.collection('config').doc('commission').get();

      if (!doc.exists) return PDCommissionConfig.defaultConfig;

      return PDCommissionConfig.fromMap(doc.data());
    } catch (error) {
      debugPrint('Firebase getCommissionConfig error: $error');
      return PDCommissionConfig.defaultConfig;
    }
  }

  static Future<void> saveCommissionConfig(PDCommissionConfig config) async {
    try {
      await _firestore
          .collection('config')
          .doc('commission')
          .set(config.toJson());
    } catch (error) {
      debugPrint('Firebase saveCommissionConfig error: $error');
      rethrow;
    }
  }
}