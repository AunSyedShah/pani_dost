class PDValidators {
  PDValidators._();

  static String? requiredField(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }

    return null;
  }

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required';
    }

    if (value.trim().length < 3) {
      return 'Name must be at least 3 characters';
    }

    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }

    final String cleaned = value.replaceAll(RegExp(r'[\s\-]'), '');

    if (!RegExp(r'^[0-9]+$').hasMatch(cleaned)) {
      return 'Phone number can contain digits only';
    }

    if (cleaned.length < 10 || cleaned.length > 15) {
      return 'Enter a valid phone number';
    }

    return null;
  }

  static String? otp(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'OTP code is required';
    }

    if (!RegExp(r'^[0-9]{4,6}$').hasMatch(value.trim())) {
      return 'Enter a valid 4 to 6 digit OTP';
    }

    return null;
  }

  static String? address(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Delivery address is required';
    }

    if (value.trim().length < 10) {
      return 'Please enter complete delivery address';
    }

    return null;
  }
}