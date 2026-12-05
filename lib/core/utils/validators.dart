class AppValidators {
  /// One @, no spaces, and a dot in the domain with a 2+ letter ending.
  static final _emailPattern = RegExp(
    r"^[\w.!#$%&'*+/=?^`{|}~-]+@[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?"
    r'(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?)*\.[A-Za-z]{2,}$',
  );

  static String? requiredField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  static String? email(String? value) {
    final requiredError = requiredField(value);

    if (requiredError != null) {
      return requiredError;
    }

    if (!_emailPattern.hasMatch(value!.trim())) {
      return 'Enter a valid email like name@university.edu';
    }

    return null;
  }

  static String? password(String? value) {
    final requiredError = requiredField(value);

    if (requiredError != null) {
      return requiredError;
    }

    if (value!.length < 6) {
      return 'Password must be at least 6 characters';
    }

    return null;
  }

  static String? name(String? value) {
    final requiredError = requiredField(value);
    if (requiredError != null) return requiredError;
    if (value!.trim().length < 3) return 'Name is too short';
    return null;
  }

  static String? strongPassword(String? value) {
    final requiredError = requiredField(value);
    if (requiredError != null) return requiredError;
    if (value!.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  static String? nationalId(String? value) {
    final requiredError = requiredField(value);
    if (requiredError != null) return requiredError;
    if (!RegExp(r'^\d{14}$').hasMatch(value!.trim())) {
      return 'National ID must be 14 digits';
    }
    return null;
  }

  /// 11 digits starting with 01 (10 digits starting with 1 is also accepted
  /// and normalized by [normalizePhone]).
  static String? phone(String? value) {
    final requiredError = requiredField(value);
    if (requiredError != null) return requiredError;
    if (!RegExp(r'^(01\d{9}|1\d{9})$').hasMatch(value!.trim())) {
      return 'Enter a valid number like 01234567890';
    }
    return null;
  }

  static String normalizePhone(String value) {
    final v = value.trim();
    return v.startsWith('1') ? '0$v' : v;
  }
}
