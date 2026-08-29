/// Utility for rendering Western (0-9) numerals in another digit system,
/// e.g. Arabic-Indic or Extended Arabic-Indic (used for Urdu/Persian).
library;

class DigitsConverter {
  /// Arabic-Indic digits (٠١٢٣٤٥٦٧٨٩), used by Arabic locales.
  static const List<String> arabicIndicNumerals = <String>[
    '٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩',
  ];

  /// Extended Arabic-Indic digits (۰۱۲۳۴۵۶۷۸۹), used by Urdu/Persian
  /// locales.
  static const List<String> extendedArabicIndicNumerals = <String>[
    '۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹',
  ];

  /// Renders [number] using the 10-character [digits] set, mapping each
  /// Western digit 0-9 to `digits[0..9]` in order. [digits] must have
  /// exactly 10 entries.
  static String convert(int number, List<String> digits) {
    assert(digits.length == 10, 'digits must contain exactly 10 entries');
    final western = number.toString();
    final buffer = StringBuffer();
    for (final rune in western.runes) {
      final char = String.fromCharCode(rune);
      if (char == '-') {
        buffer.write('-');
        continue;
      }
      buffer.write(digits[int.parse(char)]);
    }
    return buffer.toString();
  }

  /// Kept for compatibility with code migrating from the original `hijri`
  /// package's `DigitsConverter.convertWesternNumberToEastern`.
  static String convertWesternNumberToEastern(int number) =>
      convert(number, arabicIndicNumerals);
}
