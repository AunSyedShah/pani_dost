class PDAdminConfig {
  PDAdminConfig._();

  static const String adminEmail = 'aunsyedsyed@gmail.com';

  static const List<String> allowedAdminPhones = [
    '0300000000',
    '03000000000',
    '03332396714',
  ];

  static String normalizePhone(String phone) {
    return phone.replaceAll(RegExp(r'[^0-9]'), '');
  }

  static bool isAllowedAdminPhone(String phone) {
    final String normalizedPhone = normalizePhone(phone);

    return allowedAdminPhones.any((allowedPhone) {
      return normalizePhone(allowedPhone) == normalizedPhone;
    });
  }
}
