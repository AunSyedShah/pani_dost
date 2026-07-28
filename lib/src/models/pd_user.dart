class PDUser {
  const PDUser({
    required this.name,
    required this.phone,
    this.role = customerRole,
  });

  static const String customerRole = 'customer';
  static const String driverRole = 'driver';
  static const String adminRole = 'admin';

  final String name;
  final String phone;
  final String role;

  bool get isCustomer => role == customerRole;
  bool get isDriver => role == driverRole;
  bool get isAdmin => role == adminRole;

  String get normalizedPhone {
    return phone.replaceAll(RegExp(r'[^0-9]'), '');
  }

  String get roleLabel {
    if (isDriver) return 'Driver';
    if (isAdmin) return 'Admin';
    return 'Customer';
  }

  PDUser copyWith({
    String? name,
    String? phone,
    String? role,
  }) {
    return PDUser(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'role': role,
    };
  }

  factory PDUser.fromJson(Map<String, dynamic> json) {
    return PDUser(
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      role: json['role']?.toString() ?? customerRole,
    );
  }
}