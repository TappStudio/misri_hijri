/// Misri Hijri calendar engine: a fixed tabular (arithmetical) calculation
/// using a 30-year cycle with a deterministic leap-year pattern. Unlike
/// [UmmAlQuraCalendar], it needs no lookup table and is valid for any
/// year, past or future.
///
/// The Julian Day Number conversion approach is adapted from the `hijri`
/// package (BSD-2-Clause) — see this package's NOTICE file for
/// attribution.
library;

import 'digits_converter.dart';
import 'hijri_array.dart';
import 'hijri_common.dart';

/// A date in the Misri Hijri calendar. See [HijriCalendarBase] for the
/// shared API also implemented by [UmmAlQuraCalendar].
///
/// ```dart
/// final today = MisriHijriCalendar.now();
/// print(today.format('DDDD, dd MMMM yyyy'));
///
/// final fromGregorian = MisriHijriCalendar.fromDate(DateTime(2025, 3, 20));
/// final gregorian = MisriHijriCalendar(1446, 9, 1).toDateTime();
/// ```
class MisriHijriCalendar implements HijriCalendarBase {
  /// Creates a Misri Hijri date from explicit [year], [month], and [day].
  /// Throws [ArgumentError] if [month] or [day] is out of range.
  MisriHijriCalendar(int year, int month, int day, {String? locale})
      : _year = year,
        _month = month,
        _day = day,
        _locale = locale ?? defaultLocale {
    _requireRegistered(_locale);
    _validate();
  }

  /// Creates a [MisriHijriCalendar] for the current system date.
  factory MisriHijriCalendar.now({String? locale}) =>
      MisriHijriCalendar.fromDate(DateTime.now(), locale: locale);

  /// Creates a [MisriHijriCalendar] for the day before the current system
  /// date.
  factory MisriHijriCalendar.yesterday({String? locale}) =>
      MisriHijriCalendar.fromDate(
        DateTime.now().subtract(const Duration(days: 1)),
        locale: locale,
      );

  /// Creates a [MisriHijriCalendar] for the day after the current system
  /// date.
  factory MisriHijriCalendar.tomorrow({String? locale}) =>
      MisriHijriCalendar.fromDate(
        DateTime.now().add(const Duration(days: 1)),
        locale: locale,
      );

  /// Converts a Gregorian [date] into its Misri Hijri equivalent.
  factory MisriHijriCalendar.fromDate(DateTime date, {String? locale}) {
    final jdn = _gregorianToJdn(date.year, date.month, date.day);
    final ymd = _jdnToHijri(jdn);
    return MisriHijriCalendar(ymd[0], ymd[1], ymd[2], locale: locale);
  }

  /// Alias for the default constructor, for readability when the values
  /// are already known to be Hijri.
  factory MisriHijriCalendar.fromHijri(int year, int month, int day,
          {String? locale}) =>
      MisriHijriCalendar(year, month, day, locale: locale);

  final int _year;
  final int _month;
  final int _day;
  String _locale;

  // ---------------------------------------------------------------------
  // Locale management (mirrors UmmAlQuraCalendar's API for consistency)
  // ---------------------------------------------------------------------

  static const HijriLocale _enLocale = HijriLocale(
    longMonths: misriMonthNamesEn,
    shortMonths: misriMonthNamesShortEn,
    days: misriWeekdayNamesEn,
    shortDays: misriWeekdayNamesShortEn,
  );

  static const HijriLocale _arLocale = HijriLocale(
    longMonths: misriMonthNamesAr,
    shortMonths: misriMonthNamesShortAr,
    days: misriWeekdayNamesAr,
    shortDays: misriWeekdayNamesShortAr,
    digits: DigitsConverter.arabicIndicNumerals,
    defaultFormat: 'yyyy/mm/dd',
  );

  static final Map<String, HijriLocale> _local = <String, HijriLocale>{
    'en': _enLocale,
    'ar': _arLocale,
  };

  /// The locale code used when a [MisriHijriCalendar] is constructed
  /// without an explicit `locale` parameter. Defaults to `'en'`.
  static String defaultLocale = 'en';

  /// The list of currently registered locale codes.
  static List<String> get supportedLocales => _local.keys.toList();

  /// Sets the global [defaultLocale]. Throws [ArgumentError] if [locale]
  /// is not registered.
  static void setLocal(String locale) {
    _requireRegistered(locale);
    defaultLocale = locale;
  }

  /// Registers a new locale (or replaces an existing one).
  static void addLocale(String code, HijriLocale localeData) {
    _local[code] = localeData;
  }

  static void _requireRegistered(String locale) {
    if (!_local.containsKey(locale)) {
      throw ArgumentError.value(
        locale,
        'locale',
        'Locale is not registered. Supported locales: '
            '${_local.keys.join(', ')}. '
            'Register a new one first with MisriHijriCalendar.addLocale().',
      );
    }
  }

  /// This instance's locale code.
  String get locale => _locale;
  set locale(String value) {
    _requireRegistered(value);
    _locale = value;
  }

  HijriLocale get _activeLocale => _local[_locale]!;

  // ---------------------------------------------------------------------
  // Calendar tables
  // ---------------------------------------------------------------------

  /// Number of days in each of the 12 Hijri months for a common
  /// (non-leap) year, in order.
  static const List<int> _monthLengths = <int>[
    30, 29, 30, 29, 30, 29, 30, 29, 30, 29, 30, 29,
  ];

  /// Years (mod 30) that are leap years within the 30-year Hijri cycle.
  static const List<int> _leapYearsInCycle = <int>[
    2, 5, 8, 10, 13, 16, 19, 21, 24, 27, 29,
  ];

  /// Julian Day Number corresponding to 1 Muharram, 1 AH (16 July 622 CE).
  static const int _hijriEpochJdn = 1948439;

  // Locale name maps live in hijri_array.dart alongside the Umm al-Qura
  // tables (see `misriMonthNames*` / `misriWeekdayNames*`).

  void _validate() {
    if (_month < 1 || _month > 12) {
      throw ArgumentError.value(_month, 'month', 'Must be between 1 and 12');
    }
    if (_day < 1 || _day > daysInMonth) {
      throw ArgumentError.value(
        _day,
        'day',
        'Must be between 1 and $daysInMonth for month $_month/$_year',
      );
    }
  }

  // ---------------------------------------------------------------------
  // HijriCalendarBase implementation
  // ---------------------------------------------------------------------

  @override
  HijriCalendarType get calendarType => HijriCalendarType.misri;

  @override
  int get year => _year;

  @override
  int get month => _month;

  @override
  int get day => _day;

  /// Whether [year] is a leap year in the 30-year Hijri cycle (the 12th
  /// month gains an extra day).
  @override
  bool get isLeapYear => _leapYearsInCycle.contains(_year % 30);

  @override
  int getDaysInMonth(int year, int month) {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'Must be between 1 and 12');
    }
    if (month == 12 && _leapYearsInCycle.contains(year % 30)) return 30;
    return _monthLengths[month - 1];
  }

  @override
  int lengthOfYear({int? year}) =>
      _leapYearsInCycle.contains((year ?? _year) % 30) ? 355 : 354;

  @override
  int get daysInMonth => getDaysInMonth(_year, _month);

  /// Map of day-of-month (1-based) to weekday name, in the active locale,
  /// for the given Hijri [month]/[year].
  @override
  Map<int, String> getMonthDays(int month, int year) {
    final calendar = <int, String>{};
    var d = hijriToGregorian(year, month, 1).weekday;
    final days = getDaysInMonth(year, month);
    for (var i = 1; i <= days; i++) {
      calendar.putIfAbsent(i, () => _activeLocale.days[d]!);
      d = d < 7 ? d + 1 : 1;
    }
    return calendar;
  }

  /// This date as `[year, month, day]`.
  @override
  List<int> toList() => <int>[_year, _month, _day];

  /// Whether this instance's (year, month, day) form a valid Misri date.
  /// A constructed [MisriHijriCalendar] is always valid; this exists for
  /// interface parity with [UmmAlQuraCalendar].
  @override
  bool isValid() {
    if (_month < 1 || _month > 12) return false;
    if (_day < 1 || _day > daysInMonth) return false;
    return true;
  }

  /// Full-sentence formatting, e.g. "Thursday, Ramazanul Moazzam 12, 1447".
  @override
  String fullDate() => format('DDDD, MMMM dd, yyyy');

  @override
  int get weekday => toDateTime().weekday;

  @override
  String get monthName => _activeLocale.longMonths[_month]!;

  @override
  String get monthNameShort => _activeLocale.shortMonths[_month]!;

  @override
  String get weekdayName => _activeLocale.days[weekday]!;

  @override
  String get weekdayNameShort => _activeLocale.shortDays[weekday]!;

  /// This date expressed as `yyyy-mm-dd`, useful for storage or sorting.
  @override
  String get isoFormat =>
      '$_year-${_month.toString().padLeft(2, '0')}-${_day.toString().padLeft(2, '0')}';

  @override
  DateTime toDateTime() => hijriToGregorian(_year, _month, _day);

  @override
  DateTime hijriToGregorian(int year, int month, int day) {
    var totalDays = 0;
    for (var y = 1; y < year; y++) {
      totalDays += 354 + (_leapYearsInCycle.contains(y % 30) ? 1 : 0);
    }
    for (var m = 0; m < month - 1; m++) {
      totalDays += _monthLengths[m];
    }
    totalDays += day - 1;

    final jdn = _hijriEpochJdn + totalDays;
    return _jdnToGregorian(jdn);
  }

  static int _gregorianToJdn(int year, int month, int day) {
    final a = ((14 - month) / 12).floor();
    final y = year + 4800 - a;
    final m = month + 12 * a - 3;
    return day +
        ((153 * m + 2) / 5).floor() +
        365 * y +
        (y / 4).floor() -
        (y / 100).floor() +
        (y / 400).floor() -
        32045;
  }

  static List<int> _jdnToHijri(int jdn) {
    var remainingDays = jdn - _hijriEpochJdn;

    var hijriYear = 1;
    while (true) {
      final daysInYear =
          354 + (_leapYearsInCycle.contains(hijriYear % 30) ? 1 : 0);
      if (remainingDays < daysInYear) break;
      remainingDays -= daysInYear;
      hijriYear++;
    }

    // Walk months 1..11 only; whatever is left belongs to month 12 (Dhu
    // al-Hijja), which is 29 or 30 days depending on the leap year. Capping
    // the loop at index 11 avoids reading past the 12-entry table when the
    // date is the 30th of a leap-year Dhu al-Hijja.
    var hijriMonthIndex = 0;
    while (hijriMonthIndex < 11 &&
        remainingDays >= _monthLengths[hijriMonthIndex]) {
      remainingDays -= _monthLengths[hijriMonthIndex];
      hijriMonthIndex++;
    }

    return <int>[hijriYear, hijriMonthIndex + 1, remainingDays + 1];
  }

  static DateTime _jdnToGregorian(int jdn) {
    final f = jdn + 1401 + (((4 * jdn + 274277) ~/ 146097) * 3) ~/ 4 - 38;
    final e = 4 * f + 3;
    final g = (e % 1461) ~/ 4;
    final h = 5 * g + 2;

    final day = (h % 153) ~/ 5 + 1;
    final month = ((h ~/ 153 + 2) % 12) + 1;
    final year = (e ~/ 1461) - 4716 + (12 + 2 - month) ~/ 12;

    return DateTime(year, month, day);
  }

  @override
  MisriHijriCalendar addDays(int days) =>
      MisriHijriCalendar.fromDate(toDateTime().add(Duration(days: days)),
          locale: _locale);

  @override
  MisriHijriCalendar addMonths(int months) {
    final totalMonths = (_year - 1) * 12 + (_month - 1) + months;
    final newYearIndex =
        totalMonths >= 0 ? totalMonths ~/ 12 : -((-totalMonths + 11) ~/ 12);
    final newYear = newYearIndex + 1;
    final newMonth = totalMonths - newYearIndex * 12 + 1;
    final maxDay = MisriHijriCalendar(newYear, newMonth, 1, locale: _locale)
        .daysInMonth;
    final newDay = _day > maxDay ? maxDay : _day;
    return MisriHijriCalendar(newYear, newMonth, newDay, locale: _locale);
  }

  // Token regex for format(). Longest-first ordering ensures e.g. "DDDD"
  // takes precedence over "DD", and "yyyy" over "yy".
  static final RegExp _formatTokenRegex =
      RegExp(r'DDDD|DD|MMMM|MM|yyyy|yy|mm|m|dd|d');

  String _digits(int n, {int width = 0}) {
    final western = n.toString().padLeft(width, '0');
    final d = _activeLocale.digits;
    if (d == null) return western;
    final buffer = StringBuffer();
    for (final rune in western.runes) {
      final char = String.fromCharCode(rune);
      buffer.write(char == '-' ? '-' : d[int.parse(char)]);
    }
    return buffer.toString();
  }

  @override
  String format(String pattern) => formatDate(_year, _month, _day, pattern);

  /// Alias for [format], kept for code migrating from the original `hijri`
  /// package's `toFormat`.
  @override
  String toFormat(String pattern) => format(pattern);

  /// Formats an arbitrary Hijri ([year], [month], [day]) triple using this
  /// instance's active locale, without constructing a new instance.
  @override
  String formatDate(int year, int month, int day, String pattern) {
    final loc = _activeLocale;
    final wd = hijriToGregorian(year, month, day).weekday;
    final yearString = _digits(year);

    return pattern.replaceAllMapped(_formatTokenRegex, (Match match) {
      switch (match.group(0)) {
        case 'DDDD':
          return loc.days[wd] ?? '';
        case 'DD':
          return loc.shortDays[wd] ?? '';
        case 'MMMM':
          return loc.longMonths[month] ?? '';
        case 'MM':
          return loc.shortMonths[month] ?? '';
        case 'yyyy':
          return yearString;
        case 'yy':
          return yearString.length >= 2
              ? yearString.substring(yearString.length - 2)
              : yearString;
        case 'mm':
          return _digits(month, width: 2);
        case 'm':
          return _digits(month);
        case 'dd':
          return _digits(day, width: 2);
        case 'd':
          return _digits(day);
        default:
          return match.group(0)!;
      }
    });
  }

  @override
  String toString() => format(_activeLocale.defaultFormat);

  @override
  int compareTo(HijriCalendarBase other) =>
      toDateTime().compareTo(other.toDateTime());

  @override
  bool isBefore(HijriCalendarBase other) => compareTo(other) < 0;

  @override
  bool isAfter(HijriCalendarBase other) => compareTo(other) > 0;

  @override
  bool isAtSameMomentAs(HijriCalendarBase other) => compareTo(other) == 0;

  /// Equality is by calendar type + Hijri (year, month, day) — i.e. "is
  /// this the same Misri date", not "does this fall on the same Gregorian
  /// day". Use [isAtSameMomentAs] to compare across calendar types.
  @override
  bool operator ==(Object other) =>
      other is MisriHijriCalendar &&
      other._year == _year &&
      other._month == _month &&
      other._day == _day;

  @override
  int get hashCode => Object.hash(_year, _month, _day);
}
