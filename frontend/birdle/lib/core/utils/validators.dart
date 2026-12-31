/// Input normalization and validation utilities in Modern Standard Arabic.
abstract final class AppValidators {
  static const Map<String, String> _arabicDigits = {
    '٠': '0',
    '١': '1',
    '٢': '2',
    '٣': '3',
    '٤': '4',
    '٥': '5',
    '٦': '6',
    '٧': '7',
    '٨': '8',
    '٩': '9',
  };

  /// Converts Arabic-Indic digits to Western digits and trims spaces.
  static String normalizeDigits(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final char = String.fromCharCode(rune);
      buffer.write(_arabicDigits[char] ?? char);
    }
    return buffer.toString();
  }

  /// Normalizes a valid Algerian mobile number to `+213XXXXXXXXX`.
  /// Returns `null` when the input does not match a valid Algerian mobile number.
  static String? normalizeAlgerianMobile(String raw) {
    final cleaned = normalizeDigits(raw).replaceAll(RegExp(r'[\s\-\(\)\.]'), '');
    if (cleaned.isEmpty) return null;

    String localNineDigits;
    if (cleaned.startsWith('+213')) {
      localNineDigits = cleaned.substring(4);
    } else if (cleaned.startsWith('00213')) {
      localNineDigits = cleaned.substring(5);
    } else if (cleaned.startsWith('213') && cleaned.length == 12) {
      localNineDigits = cleaned.substring(3);
    } else if (cleaned.startsWith('0') && cleaned.length == 10) {
      localNineDigits = cleaned.substring(1);
    } else if (cleaned.length == 9) {
      localNineDigits = cleaned;
    } else {
      return null;
    }

    if (localNineDigits.startsWith('0') && localNineDigits.length == 10) {
      localNineDigits = localNineDigits.substring(1);
    }

    final validMobile = RegExp(r'^[567]\d{8}$');
    if (!validMobile.hasMatch(localNineDigits)) {
      return null;
    }

    return '+213$localNineDigits';
  }

  static String? validateAlgerianPhone(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) {
      return 'يرجى إدخال رقم الهاتف.';
    }
    if (normalizeAlgerianMobile(raw) == null) {
      return 'يرجى إدخال رقم هاتف جزائري صحيح (مثال: 0550 12 34 56).';
    }
    return null;
  }

  static String? validateName(String? value, {String label = 'هذا الحقل'}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'يرجى إدخال $label.';
    }
    if (text.length < 2) {
      return 'يجب أن يحتوي $label على حرفين على الأقل.';
    }
    return null;
  }

  static String? validateAssociationName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'يرجى إدخال اسم الجمعية.';
    }
    if (text.length < 3) {
      return 'يجب أن يحتوي اسم الجمعية على 3 أحرف على الأقل.';
    }
    return null;
  }

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );

  static String? validateEmail(String? value, {bool required = true}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return required ? 'يرجى إدخال البريد الإلكتروني.' : null;
    }
    if (!_emailRegex.hasMatch(text)) {
      return 'يرجى إدخال بريد إلكتروني صحيح (مثال: example@domain.dz).';
    }
    return null;
  }

  static String? validateIdentifier(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'يرجى إدخال رقم الهاتف أو البريد الإلكتروني.';
    }
    if (text.contains('@')) {
      return _emailRegex.hasMatch(text)
          ? null
          : 'يرجى إدخال بريد إلكتروني صحيح.';
    }
    return normalizeAlgerianMobile(text) != null
        ? null
        : 'أدخل رقم هاتف جزائري صحيح أو بريداً إلكترونياً صحيحاً.';
  }

  static String? validatePassword(String? value, {bool isLogin = false}) {
    final text = value ?? '';
    if (text.isEmpty) {
      return 'يرجى إدخال كلمة المرور.';
    }
    if (!isLogin && text.length < 8) {
      return 'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل.';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    final text = value ?? '';
    if (text.isEmpty) {
      return 'يرجى تأكيد كلمة المرور.';
    }
    if (text != password) {
      return 'كلمتا المرور غير متطابقتين.';
    }
    return null;
  }

  static String? validateOtpCode(String? value, {int length = 4}) {
    final normalized = normalizeDigits(value?.trim() ?? '');
    if (normalized.isEmpty) {
      return 'يرجى إدخال رمز التحقق المكون من $length أرقام.';
    }
    final pattern = RegExp('^\\d{$length}\$');
    if (!pattern.hasMatch(normalized)) {
      return 'يجب أن يتكون رمز التحقق من $length أرقام.';
    }
    return null;
  }
}
