class FormattersTemplate {
  const FormattersTemplate._();

  static const String content = r'''
import 'package:intl/intl.dart';

/// Common formatting utilities for strings, numbers,
/// currencies, dates, and file sizes.
class Formatters {
  const Formatters._();

  /// Capitalizes the first character of a string.
  ///
  /// Example:
  /// Formatters.capitalize('hello') -> Hello
  static String capitalize(String value) {
    if (value.isEmpty) return value;

    return value[0].toUpperCase() + value.substring(1);
  }

  /// Capitalizes the first character of every word.
  ///
  /// Example:
  /// Formatters.titleCase('john doe') -> John Doe
  static String titleCase(String value) {
    if (value.trim().isEmpty) return '';

    return value
        .trim()
        .split(RegExp(r'\s+'))
        .map((word) => capitalize(word.toLowerCase()))
        .join(' ');
  }

  /// Truncates a string to the specified maximum length,
  /// including the suffix.
  ///
  /// Example:
  /// Formatters.truncate('Hello World', maxLength: 8)
  /// -> Hello...
  static String truncate(
    String value, {
    required int maxLength,
    String suffix = '...',
  }) {
    if (maxLength < 0) {
      throw ArgumentError('Maximum length cannot be negative.');
    }

    if (value.length <= maxLength) return value;

    if (maxLength <= suffix.length) {
      return suffix.substring(0, maxLength);
    }

    return value.substring(
      0,
      maxLength - suffix.length,
    ) + suffix;
  }

  /// Formats a number as currency.
  ///
  /// Example:
  /// Formatters.currency(1500.50, symbol: '₱')
  /// -> ₱1,500.50
  static String currency(
    num value, {
    String? locale,
    String? currencyCode,
    String? symbol,
    int? decimalDigits,
  }) {
    return NumberFormat.currency(
      locale: locale,
      name: currencyCode,
      symbol: symbol,
      decimalDigits: decimalDigits,
    ).format(value);
  }

  /// Formats a number using localized grouping separators.
  ///
  /// Example:
  /// Formatters.number(1500000) -> 1,500,000
  static String number(
    num value, {
    String? locale,
    int? decimalDigits,
  }) {
    final formatter = NumberFormat.decimalPattern(locale);

    if (decimalDigits != null) {
      formatter.minimumFractionDigits = decimalDigits;
      formatter.maximumFractionDigits = decimalDigits;
    }

    return formatter.format(value);
  }

  /// Formats a large number into a compact representation.
  ///
  /// Example (en_US):
  /// Formatters.compactNumber(1500) -> 1.5K
  /// Formatters.compactNumber(1000000) -> 1M
  static String compactNumber(
    num value, {
    String? locale,
  }) {
    return NumberFormat.compact(
      locale: locale,
    ).format(value);
  }

  /// Formats a fractional value as a percentage.
  ///
  /// Example:
  /// Formatters.percentage(0.75) -> 75%
  /// Formatters.percentage(0.756, decimalDigits: 1)
  /// -> 75.6%
  static String percentage(
    num value, {
    String? locale,
    int decimalDigits = 0,
  }) {
    final formatter = NumberFormat.percentPattern(locale)
      ..minimumFractionDigits = decimalDigits
      ..maximumFractionDigits = decimalDigits;

    return formatter.format(value);
  }

  /// Formats a DateTime object as a date.
  ///
  /// Example:
  /// Formatters.date(DateTime(2026, 12, 19))
  /// -> Dec 19, 2026
  static String date(
    DateTime value, {
    String pattern = 'MMM d, yyyy',
    String? locale,
  }) {
    return DateFormat(pattern, locale).format(value);
  }

  /// Formats a DateTime object as a date and time.
  ///
  /// Example:
  /// Formatters.dateTime(DateTime(2026, 12, 19, 15, 30))
  /// -> Dec 19, 2026 3:30 PM
  static String dateTime(
    DateTime value, {
    String pattern = 'MMM d, yyyy h:mm a',
    String? locale,
  }) {
    return DateFormat(pattern, locale).format(value);
  }

  /// Formats the time portion of a DateTime object.
  ///
  /// Example:
  /// Formatters.time(DateTime(2026, 12, 19, 15, 30))
  /// -> 3:30 PM
  static String time(
    DateTime value, {
    String pattern = 'h:mm a',
    String? locale,
  }) {
    return DateFormat(pattern, locale).format(value);
  }

  /// Converts bytes into a human-readable file size.
  ///
  /// Uses binary units (1 KiB = 1024 bytes).
  ///
  /// Examples:
  /// Formatters.fileSize(1024) -> 1 KiB
  /// Formatters.fileSize(1048576) -> 1 MiB
  static String fileSize(
    int bytes, {
    int decimalPlaces = 2,
  }) {
    if (bytes < 0) {
      throw ArgumentError('File size cannot be negative.');
    }

    if (decimalPlaces < 0 || decimalPlaces > 20) {
      throw ArgumentError('Decimal places must be from 0 to 20.');
    }

    const units = [
      'B',
      'KiB',
      'MiB',
      'GiB',
      'TiB',
      'PiB',
    ];

    double size = bytes.toDouble();
    int unitIndex = 0;

    while (size >= 1024 && unitIndex < units.length - 1) {
      size /= 1024;
      unitIndex++;
    }

    String formatted = unitIndex == 0
        ? bytes.toString()
        : size.toStringAsFixed(decimalPlaces);

    if (formatted.contains('.')) {
      formatted = formatted.replaceFirst(
        RegExp(r'0+$'),
        '',
      );

      formatted = formatted.replaceFirst(
        RegExp(r'\.$'),
        '',
      );
    }

    return '$formatted ${units[unitIndex]}';
  }
}
''';
}
