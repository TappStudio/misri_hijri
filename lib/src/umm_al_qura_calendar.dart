/// Umm al-Qura Hijri calendar engine: Saudi Arabia's official calendar,
/// based on an astronomical lookup table valid roughly 14 March 1937 to
/// 16 November 2077 CE.
///
/// Adapted from the `hijri` package (BSD-2-Clause) — see this package's
/// NOTICE file for attribution. The Julian-day conversion in this file
/// is itself adapted from R.H. van Gent's work; see
/// http://www.staff.science.uu.nl/~gent0113/islam/ummalqura.htm.
///
/// Requires `hijri_array.dart` to supply [ummAlQuraDateArray] and the
/// built-in `en`/`ar`/`tr` name maps (`ummAlQuraMonthNames*` /
/// `ummAlQuraWeekdayNames*`).
library;

import 'digits_converter.dart';
import 'hijri_array.dart';
import 'hijri_common.dart';

/// A date in the Umm al-Qura Hijri calendar. See [HijriCalendarBase] for
/// the shared API also implemented by [MisriHijriCalendar].
///
/// ```dart
/// final today = UmmAlQuraCalendar.now();
/// print(today.format('DDDD, dd MMMM yyyy'));
///
/// final fromGregorian = UmmAlQuraCalendar.fromDate(DateTime(2025, 3, 20));
/// final gregorian = UmmAlQuraCalendar.fromHijri(1446, 9, 1).toDateTime();
/// ```
class UmmAlQuraCalendar implements HijriCalendarBase {
  // ===== Built-in locales =====

  static const HijriLocale _enLocale = HijriLocale(
    longMonths: ummAlQuraMonthNamesEn,
    shortMonths: ummAlQuraMonthNamesShortEn,
    days: ummAlQuraWeekdayNamesEn,
    shortDays: ummAlQuraWeekdayNamesShortEn,
  );

  static const HijriLocale _arLocale = HijriLocale(
    longMonths: ummAlQuraMonthNamesAr,
    shortMonths: ummAlQuraMonthNamesShortAr,
    days: ummAlQuraWeekdayNamesAr,
    shortDays: ummAlQuraWeekdayNamesShortAr,
    digits: DigitsConverter.arabicIndicNumerals,
    defaultFormat: 'yyyy/mm/dd',
  );

  static const HijriLocale _trLocale = HijriLocale(
    longMonths: ummAlQuraMonthNamesTr,
    shortMonths: ummAlQuraMonthNamesShortTr,
    days: ummAlQuraWeekdayNamesTr,
    shortDays: ummAlQuraWeekdayNamesShortTr,
  );

  static final Map<String, HijriLocale> _local = <String, HijriLocale>{
    'en': _enLocale,
    'ar': _arLocale,
    'tr': _trLocale,
  };

  /// The locale code used when a [UmmAlQuraCalendar] is constructed
  /// without an explicit `locale` parameter. Defaults to `'en'`.
  static String defaultLocale = 'en';

  /// This instance's locale code. Each instance carries its own locale so
  /// changing the global default doesn't affect existing instances.
  String get locale => _locale;
  set locale(String value) {
    _requireRegistered(value);
    _locale = value;
  }

  late String _locale;

  // ===== Instance state =====

  late int lengthOfMonth;
  int hDay = 1;
  late int hMonth;
  late int hYear;
  int? wkDay;
  late String longMonthName;
  late String shortMonthName;
  late String dayWeName;

  /// Manual overrides for specific month-start indices, keyed by the same
  /// index convention as [ummAlQuraDateArray] (`hijriYearMonthIndex + 16260`).
  /// Use to correct for regional moon-sighting differences.
  Map<int, int>? adjustments;

  // ===== Locale management =====

  /// The list of currently registered locale codes (built-in plus any
  /// added via [addLocale]).
  static List<String> get supportedLocales => _local.keys.toList();

  /// Sets the global [defaultLocale] used by new instances that don't
  /// supply their own. Throws [ArgumentError] if [locale] isn't registered.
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
            'Register a new one first with UmmAlQuraCalendar.addLocale().',
      );
    }
  }

  HijriLocale get _activeLocale => _local[_locale]!;

  // ===== Constructors =====

  /// Creates an instance with only its locale set. Prefer [now],
  /// [fromDate], or [fromHijri] — this is exposed mainly for internal use.
  UmmAlQuraCalendar({String? locale}) {
    this.locale = locale ?? defaultLocale;
  }

  /// Converts a Gregorian [date] into its Umm al-Qura equivalent.
  UmmAlQuraCalendar.fromDate(DateTime date, {String? locale}) {
    this.locale = locale ?? defaultLocale;
    _gregorianToHijri(date.year, date.month, date.day);
  }

  /// Creates a [UmmAlQuraCalendar] for the current system date.
  UmmAlQuraCalendar.now({String? locale}) {
    this.locale = locale ?? defaultLocale;
    _now();
  }

  /// Creates a [UmmAlQuraCalendar] for the day before the current system
  /// date.
  UmmAlQuraCalendar.yesterday({String? locale}) {
    this.locale = locale ?? defaultLocale;
    final d = DateTime.now().subtract(const Duration(days: 1));
    _gregorianToHijri(d.year, d.month, d.day);
  }

  /// Creates a [UmmAlQuraCalendar] for the day after the current system
  /// date.
  UmmAlQuraCalendar.tomorrow({String? locale}) {
    this.locale = locale ?? defaultLocale;
    final d = DateTime.now().add(const Duration(days: 1));
    _gregorianToHijri(d.year, d.month, d.day);
  }

  /// Creates a [UmmAlQuraCalendar] from explicit Hijri [year], [month],
  /// [day] values.
  factory UmmAlQuraCalendar.fromHijri(int year, int month, int day,
      {String? locale}) {
    final blank = UmmAlQuraCalendar(locale: locale);
    final gregorian = blank.hijriToGregorian(year, month, day);
    return UmmAlQuraCalendar.fromDate(gregorian, locale: locale);
  }

  void _now() {
    final today = DateTime.now();
    _gregorianToHijri(today.year, today.month, today.day);
  }

  // ===== Calendar math =====

  /// Number of days in Hijri [month] of Hijri [year] according to the
  /// Umm al-Qura table.
  @override
  int getDaysInMonth(int year, int month) {
    final i = _getNewMoonMJDNIndex(year, month);
    return _ummalquraDataIndex(i)! - _ummalquraDataIndex(i - 1)!;
  }

  int _gMod(int n, int m) {
    // generalized modulo function (n mod m), also valid for negative n
    return ((n % m) + m) % m;
  }

  int _getNewMoonMJDNIndex(int hy, int hm) {
    final cYears = hy - 1;
    final totalMonths = (cYears * 12) + 1 + (hm - 1);
    return totalMonths - 16260;
  }

  /// Total number of days in Hijri [year] (defaults to this instance's
  /// [hYear] if not supplied).
  @override
  int lengthOfYear({int? year}) {
    var total = 0;
    final y = year ?? hYear;
    for (var m = 1; m <= 12; m++) {
      total += getDaysInMonth(y, m);
    }
    return total;
  }

  /// Converts an Umm al-Qura Hijri date to its Gregorian equivalent.
  @override
  DateTime hijriToGregorian(int year, int month, int day) {
    final ii = year - 1;
    final iln = (ii * 12) + 1 + (month - 1);
    final i = iln - 16260;
    final mcjdn = day + _ummalquraDataIndex(i - 1)! - 1;
    final cjdn = mcjdn + 2400000;
    return _julianToGregorian(cjdn);
  }

  DateTime _julianToGregorian(int julianDate) {
    // source: http://keith-wood.name/calendars.html
    final z = (julianDate + 0.5).floor();
    var a = ((z - 1867216.25) / 36524.25).floor();
    a = z + 1 + a - (a / 4).floor();
    final b = a + 1524;
    final c = ((b - 122.1) / 365.25).floor();
    final d = (365.25 * c).floor();
    final e = ((b - d) / 30.6001).floor();
    final day = b - d - (e * 30.6001).floor();
    final month = e - (e > 13.5 ? 13 : 1);
    var year = c - (month > 2.5 ? 4716 : 4715);
    if (year <= 0) year--; // no year zero
    return DateTime(year, month, day);
  }

  void _gregorianToHijri(int pYear, int pMonth, int pDay) {
    // Adapted from R.H. van Gent's code:
    // http://www.staff.science.uu.nl/~gent0113/islam/ummalqura.htm
    var day = pDay;
    var month = pMonth;
    var year = pYear;

    var m = month;
    var y = year;

    if (m < 3) {
      y -= 1;
      m += 12;
    }

    var a = (y / 100).floor();
    var jgc = a - (a / 4.0).floor() - 2;

    var cjdn = (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day -
        jgc -
        1524;

    a = ((cjdn - 1867216.25) / 36524.25).floor();
    jgc = a - (a / 4.0).floor() + 1;
    final b = cjdn + jgc + 1524;
    final c = ((b - 122.1) / 365.25).floor();
    final d = (365.25 * c).floor();
    month = ((b - d) / 30.6001).floor();
    day = (b - d) - (30.6001 * month).floor();

    var cAdj = c;
    if (month > 13) {
      cAdj += 1;
      month -= 12;
    }

    month -= 1;
    year = cAdj - 4716;

    final mcjdn = cjdn - 2400000;

    var i = 0;
    for (i = 0; i < ummAlQuraDateArray.length; i++) {
      if (_ummalquraDataIndex(i)! > mcjdn) break;
    }

    final iln = i + 16260;
    final ii = ((iln - 1) / 12).floor();
    final iy = ii + 1;
    final im = iln - 12 * ii;
    final id = mcjdn - _ummalquraDataIndex(i - 1)! + 1;
    final ml = _ummalquraDataIndex(i)! - _ummalquraDataIndex(i - 1)!;
    lengthOfMonth = ml;
    final wd = _gMod(cjdn + 1, 7);

    wkDay = wd == 0 ? 7 : wd;
    _setHijriDate(iy, im, id);
  }

  void _setHijriDate(int year, int month, int day) {
    final loc = _activeLocale;
    hYear = year;
    hMonth = month;
    longMonthName = loc.longMonths[month]!;
    dayWeName = loc.days[wkDay]!;
    shortMonthName = loc.shortMonths[month]!;
    hDay = day;
  }

  int? _ummalquraDataIndex(int index) {
    if (index < 0 || index >= ummAlQuraDateArray.length) {
      throw ArgumentError(
        'Valid date should be between 1356 AH (14 March 1937 CE) to '
        '1500 AH (16 November 2077 CE)',
      );
    }
    if (adjustments != null && adjustments!.containsKey(index + 16260)) {
      return adjustments![index + 16260];
    }
    return ummAlQuraDateArray[index];
  }

  /// Registers manual [adj]ustments for specific month-start indices to
  /// correct for regional moon-sighting differences.
  void setAdjustments(Map<int, int> adj) {
    adjustments = adj;
  }

  int _computeWeekday() => hijriToGregorian(hYear, hMonth, hDay).weekday;

  // ===== HijriCalendarBase implementation =====

  @override
  HijriCalendarType get calendarType => HijriCalendarType.ummAlQura;

  @override
  int get year => hYear;

  @override
  int get month => hMonth;

  @override
  int get day => hDay;

  @override
  int get weekday => wkDay ?? _computeWeekday();

  @override
  int get daysInMonth => getDaysInMonth(hYear, hMonth);

  /// Whether this date's [year] is a leap year (355 days long — its Dhu
  /// al-Hijja has 30 days).
  @override
  bool get isLeapYear => lengthOfYear(year: hYear) == 355;

  /// This date expressed as `yyyy-mm-dd`, useful for storage or sorting.
  @override
  String get isoFormat =>
      '$hYear-${hMonth.toString().padLeft(2, '0')}-${hDay.toString().padLeft(2, '0')}';

  @override
  String get monthName => longMonthName;

  @override
  String get monthNameShort => shortMonthName;

  @override
  String get weekdayName => dayWeName;

  @override
  String get weekdayNameShort => _activeLocale.shortDays[weekday]!;

  @override
  DateTime toDateTime() => hijriToGregorian(hYear, hMonth, hDay);

  /// This date expressed as `[year, month, day]`.
  @override
  List<int> toList() => <int>[hYear, hMonth, hDay];

  /// Full-sentence formatting, e.g. "Thursday, Ramazanul Moazzam 12, 1447".
  @override
  String fullDate() => format('DDDD, MMMM dd, yyyy');

  /// Whether the current (hYear, hMonth, hDay) values represent a valid
  /// Umm al-Qura date.
  @override
  bool isValid() {
    if (hMonth < 1 || hMonth > 12) return false;
    if (hDay < 1 || hDay > 30) return false;
    return hDay <= getDaysInMonth(hYear, hMonth);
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

  /// Formats an arbitrary Hijri ([year], [month], [day]) triple using
  /// this instance's active locale — useful for formatting a date without
  /// constructing a new instance.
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
  String format(String pattern) => formatDate(hYear, hMonth, hDay, pattern);

  /// Kept for compatibility with code migrating from the original `hijri`
  /// package's `toFormat`.
  @override
  String toFormat(String pattern) => format(pattern);

  @override
  String toString() => format(_activeLocale.defaultFormat);

  @override
  UmmAlQuraCalendar addDays(int days) {
    final greg = hijriToGregorian(hYear, hMonth, hDay).add(Duration(days: days));
    return UmmAlQuraCalendar.fromDate(greg, locale: _locale);
  }

  @override
  UmmAlQuraCalendar addMonths(int months) {
    final am = (hYear - 1) * 12 + (hMonth - 1) + months;
    final newYearIndex = am >= 0 ? am ~/ 12 : -((-am + 11) ~/ 12);
    final yr = newYearIndex + 1;
    final mn = am - newYearIndex * 12 + 1;
    final maxDay = getDaysInMonth(yr, mn);
    final newDay = hDay > maxDay ? maxDay : hDay;
    return UmmAlQuraCalendar.fromDate(
      hijriToGregorian(yr, mn, newDay),
      locale: _locale,
    );
  }

  /// Map of day-number -> day name for a given Hijri [month]/[year].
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
  /// this the same Umm al-Qura date", not "does this fall on the same
  /// Gregorian day". Use [isAtSameMomentAs] to compare across calendar
  /// types.
  @override
  bool operator ==(Object other) =>
      other is UmmAlQuraCalendar &&
      other.hYear == hYear &&
      other.hMonth == hMonth &&
      other.hDay == hDay;

  @override
  int get hashCode => Object.hash(hYear, hMonth, hDay);
}
