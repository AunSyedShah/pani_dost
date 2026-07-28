import 'pd_user.dart';

class PDUserProfile {
  const PDUserProfile({
    required this.id,
    required this.name,
    required this.phone,
    required this.normalizedPhone,
    required this.role,
    required this.isApproved,
    required this.createdAtIso,
    required this.updatedAtIso,
    this.tankLicenseNumber = '',
    this.tankNumberPlate = '',
    this.tankCapacityLabel = '',
    this.tankType = '',
    this.tankDriverImageUrl = '',
    this.tankImageUrl = '',
    this.isTankVerified = false,
    this.driverDepositBalance = 0,
  });

  final String id;
  final String name;
  final String phone;
  final String normalizedPhone;
  final String role;
  final bool isApproved;
  final String createdAtIso;
  final String updatedAtIso;

  final String tankLicenseNumber;
  final String tankNumberPlate;
  final String tankCapacityLabel;
  final String tankType;
  final String tankDriverImageUrl;
  final String tankImageUrl;
  final bool isTankVerified;
  final int driverDepositBalance;

  bool get isCustomer => role == PDUser.customerRole;
  bool get isDriver => role == PDUser.driverRole;
  bool get isAdmin => role == PDUser.adminRole;

  bool get isTankRegistered {
    if (!isDriver) return false;

    return tankLicenseNumber.trim().isNotEmpty &&
        tankNumberPlate.trim().isNotEmpty &&
        tankCapacityLabel.trim().isNotEmpty &&
        tankType.trim().isNotEmpty;
  }

  bool get canAcceptOrders {
    return isDriver && isApproved && isTankRegistered && isTankVerified;
  }

  String get roleLabel {
    if (isDriver) return 'Driver';
    if (isAdmin) return 'Admin';
    return 'Customer';
  }

  String get approvalLabel {
    return isApproved ? 'Approved' : 'Pending Approval';
  }

  String get tankRegistrationLabel {
    if (!isDriver) return 'Not Required';
    return isTankRegistered ? 'Tank Registered' : 'Tank Not Registered';
  }

  String get tankVerificationLabel {
    if (!isDriver) return 'Not Required';
    if (!isTankRegistered) return 'Waiting For Tank Details';
    return isTankVerified ? 'Tank Verified' : 'Tank Verification Pending';
  }

  String get formattedDriverDepositBalance {
    return 'Rs. $driverDepositBalance';
  }

  static String normalizePhone(String phone) {
    return phone.replaceAll(RegExp(r'[^0-9]'), '');
  }

  PDUser toUser() {
    return PDUser(
      name: name,
      phone: phone,
      role: role,
    );
  }

  PDUserProfile copyWith({
    String? id,
    String? name,
    String? phone,
    String? normalizedPhone,
    String? role,
    bool? isApproved,
    String? createdAtIso,
    String? updatedAtIso,
    String? tankLicenseNumber,
    String? tankNumberPlate,
    String? tankCapacityLabel,
    String? tankType,
    String? tankDriverImageUrl,
    String? tankImageUrl,
    bool? isTankVerified,
    int? driverDepositBalance,
  }) {
    return PDUserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      normalizedPhone: normalizedPhone ?? this.normalizedPhone,
      role: role ?? this.role,
      isApproved: isApproved ?? this.isApproved,
      createdAtIso: createdAtIso ?? this.createdAtIso,
      updatedAtIso: updatedAtIso ?? this.updatedAtIso,
      tankLicenseNumber: tankLicenseNumber ?? this.tankLicenseNumber,
      tankNumberPlate: tankNumberPlate ?? this.tankNumberPlate,
      tankCapacityLabel: tankCapacityLabel ?? this.tankCapacityLabel,
      tankType: tankType ?? this.tankType,
      tankDriverImageUrl: tankDriverImageUrl ?? this.tankDriverImageUrl,
      tankImageUrl: tankImageUrl ?? this.tankImageUrl,
      isTankVerified: isTankVerified ?? this.isTankVerified,
      driverDepositBalance:
          driverDepositBalance ?? this.driverDepositBalance,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'normalizedPhone': normalizedPhone,
      'role': role,
      'isApproved': isApproved,
      'createdAtIso': createdAtIso,
      'updatedAtIso': updatedAtIso,
      'tankLicenseNumber': tankLicenseNumber,
      'tankNumberPlate': tankNumberPlate,
      'tankCapacityLabel': tankCapacityLabel,
      'tankType': tankType,
      'tankDriverImageUrl': tankDriverImageUrl,
      'tankImageUrl': tankImageUrl,
      'isTankRegistered': isTankRegistered,
      'isTankVerified': isTankVerified,
      'driverDepositBalance': driverDepositBalance,
    };
  }

  factory PDUserProfile.fromJson(Map<String, dynamic> json) {
    return PDUserProfile(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      normalizedPhone: json['normalizedPhone']?.toString() ?? '',
      role: json['role']?.toString() ?? PDUser.customerRole,
      isApproved: json['isApproved'] == true,
      createdAtIso: json['createdAtIso']?.toString() ?? '',
      updatedAtIso: json['updatedAtIso']?.toString() ?? '',
      tankLicenseNumber: json['tankLicenseNumber']?.toString() ?? '',
      tankNumberPlate: json['tankNumberPlate']?.toString() ?? '',
      tankCapacityLabel: json['tankCapacityLabel']?.toString() ?? '',
      tankType: json['tankType']?.toString() ?? '',
      tankDriverImageUrl: json['tankDriverImageUrl']?.toString() ?? '',
      tankImageUrl: json['tankImageUrl']?.toString() ?? '',
      isTankVerified: json['isTankVerified'] == true,
      driverDepositBalance:
          int.tryParse(json['driverDepositBalance']?.toString() ?? '') ?? 0,
    );
  }

  factory PDUserProfile.create({
    required String name,
    required String phone,
    required String role,
    required bool isApproved,
  }) {
    final DateTime now = DateTime.now();
    final String normalizedPhone = normalizePhone(phone);

    return PDUserProfile(
      id: normalizedPhone,
      name: name.trim(),
      phone: phone.trim(),
      normalizedPhone: normalizedPhone,
      role: role,
      isApproved: isApproved,
      createdAtIso: now.toIso8601String(),
      updatedAtIso: now.toIso8601String(),
    );
  }
}
