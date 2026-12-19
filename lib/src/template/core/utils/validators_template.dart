class ValidatorsTemplate {
  const ValidatorsTemplate._();

  static const String content = r'''
/// Common validation utilities for Flutter forms.
///
/// Every validator returns null when the input is valid,
/// or an error message when the input is invalid.
class Validators {
  const Validators._();

  /// Checks whether a value is empty.
  ///
  /// Usage:
  /// validator: Validators.required
  static String? required(
    String? value, {
    String message = 'This field is required.',
  }) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }

    return null;
  }

  /// Validates the basic format of an email address.
  ///
  /// Usage:
  /// validator: Validators.email
  static String? email(
    String? value, {
    String message = 'Enter a valid email address.',
  }) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final pattern = RegExp(
      r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
    );

    return pattern.hasMatch(value.trim()) ? null : message;
  }

  /// Validates a password with configurable requirements.
  ///
  /// Usage:
  /// validator: (value) => Validators.password(
  ///   value,
  ///   minLength: 8,
  ///   requireNumber: true,
  /// )
  static String? password(
    String? value, {
    int minLength = 8,
    bool requireUppercase = false,
    bool requireLowercase = false,
    bool requireNumber = false,
    bool requireSpecialCharacter = false,
    String? message,
  }) {
    if (value == null || value.isEmpty) {
      return null;
    }

    if (value.length < minLength) {
      return message ??
          'Password must have at least $minLength characters.';
    }

    if (requireUppercase &&
        !RegExp(r'[A-Z]').hasMatch(value)) {
      return message ??
          'Password must contain an uppercase letter.';
    }

    if (requireLowercase &&
        !RegExp(r'[a-z]').hasMatch(value)) {
      return message ??
          'Password must contain a lowercase letter.';
    }

    if (requireNumber &&
        !RegExp(r'[0-9]').hasMatch(value)) {
      return message ??
          'Password must contain a number.';
    }

    if (requireSpecialCharacter &&
        !RegExp(r'[^A-Za-z0-9\s]').hasMatch(value)) {
      return message ??
          'Password must contain a special character.';
    }

    return null;
  }

  /// Checks whether two passwords match.
  ///
  /// Usage:
  /// validator: (value) => Validators.confirmPassword(
  ///   value,
  ///   passwordController.text,
  /// )
  static String? confirmPassword(
    String? value,
    String password, {
    String message = 'Passwords do not match.',
  }) {
    return value == password ? null : message;
  }

  /// Checks the basic format of a phone number.
  ///
  /// Supports configurable digit counts and international
  /// prefixes without enforcing a specific country's format.
  ///
  /// Usage:
  /// validator: Validators.phone
  static String? phone(
    String? value, {
    int minDigits = 7,
    int maxDigits = 15,
    String message = 'Enter a valid phone number.',
  }) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final normalized = value.trim().replaceAll(
      RegExp(r'[\s()-]'),
      '',
    );

    if (!RegExp(r'^\+?[0-9]+$').hasMatch(normalized)) {
      return message;
    }

    final digits = normalized.replaceFirst(
      RegExp(r'^\+'),
      '',
    );

    if (digits.length < minDigits ||
        digits.length > maxDigits) {
      return message;
    }

    return null;
  }

  /// Checks the minimum length of a value.
  ///
  /// Usage:
  /// validator: (value) => Validators.minLength(value, 3)
  static String? minLength(
    String? value,
    int length, {
    String? message,
  }) {
    if (value == null || value.isEmpty) {
      return null;
    }

    return value.length < length
        ? message ?? 'Must contain at least $length characters.'
        : null;
  }

  /// Checks the maximum length of a value.
  ///
  /// Usage:
  /// validator: (value) => Validators.maxLength(value, 50)
  static String? maxLength(
    String? value,
    int length, {
    String? message,
  }) {
    if (value == null || value.isEmpty) {
      return null;
    }

    return value.length > length
        ? message ?? 'Must not exceed $length characters.'
        : null;
  }

  /// Checks whether a value is a finite number.
  ///
  /// Supports integers, decimals, and negative numbers.
  ///
  /// Usage:
  /// validator: Validators.numeric
  static String? numeric(
    String? value, {
    String message = 'Enter a valid number.',
  }) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final number = num.tryParse(value.trim());

    return number == null || !number.isFinite
        ? message
        : null;
  }

  /// Checks whether a number is within a given range.
  ///
  /// Usage:
  /// validator: (value) => Validators.numberRange(
  ///   value,
  ///   min: 18,
  ///   max: 100,
  /// )
  static String? numberRange(
    String? value, {
    required num min,
    required num max,
    String? message,
  }) {
    if (min > max) {
      throw ArgumentError('Minimum cannot exceed maximum.');
    }

    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final number = num.tryParse(value.trim());

    if (number == null || !number.isFinite) {
      return 'Enter a valid number.';
    }

    return number < min || number > max
        ? message ?? 'Value must be between $min and $max.'
        : null;
  }

  /// Checks whether a value is an HTTP or HTTPS URL.
  ///
  /// Usage:
  /// validator: Validators.url
  static String? url(
    String? value, {
    String message = 'Enter a valid URL.',
  }) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final uri = Uri.tryParse(value.trim());

    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return message;
    }

    return null;
  }

  /// Combines validators and returns the first error found.
  ///
  /// Usage:
  /// validator: Validators.combine([
  ///   Validators.required,
  ///   Validators.email,
  /// ])
  static String? Function(String?) combine(
    List<String? Function(String?)> validators,
  ) {
    return (value) {
      for (final validator in validators) {
        final error = validator(value);

        if (error != null) {
          return error;
        }
      }

      return null;
    };
  }
}
''';
}
