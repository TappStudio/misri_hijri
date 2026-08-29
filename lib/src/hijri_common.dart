/// Shared types used by both Hijri calendar engines
/// ([MisriHijriCalendar] and [UmmAlQuraCalendar]) so application code can
/// depend on a single interface and switch calendar systems with a single
/// parameter.
library;

/// Identifies which Hijri calculation system a [HijriCalendarBase] instance
/// uses.
///
/// - [misri] — fixed tabular (arithmetical) calculation: a 30-year cycle
///   with a predictable leap-year pattern. Deterministic for any date, past
///   or future, with no real-world moon-sighting adjustments.
/// - [ummAlQura] — Saudi Arabia's official Umm al-Qura calendar, based on
///   an astronomical lookup table valid roughly 1937–2077 CE, and
///   supporting manual [HijriCalendarBase]-level adjustments for regional
///   moon-sighting differences.
enum HijriCalendarType { misri, ummAlQura }

/// Per-locale configuration: month and weekday names, plus optional digit
/// substitution and a default format string.
///
/// Shared by both calendar engines. Register a custom locale with each
/// engine's own `addLocale` and activate it via `setLocal` (global default)
/// or the `locale` constructor parameter (per instance).
class HijriLocale {
  /// 1-based map of long month names (1 = Muharram .. 12 = Dhu al-Hijja).
  final Map<int, String> longMonths;

  /// 1-based map of short month names.
  final Map<int, String> shortMonths;

  /// Weekday names. Uses Dart's `DateTime.weekday` convention with
  /// 1 = Monday .. 6 = Saturday, and 7 = Sunday.
  final Map<int, String> days;

  /// Short weekday names. Same key convention as [days].
  final Map<int, String> shortDays;

  /// Optional 10-character digit set used to render numeric tokens
  /// (`dd`, `mm`, `yyyy`). When null, Western 0-9 digits are used.
  final List<String>? digits;

  /// Default format string used by an engine's `toString()`. Defaults to
  /// `dd/mm/yyyy`. Use `yyyy/mm/dd` for right-to-left locales that prefer
  /// year-first ordering.
  final String defaultFormat;

  const HijriLocale({
    required this.longMonths,
    required this.shortMonths,
    required this.days,
    required this.shortDays,
    this.digits,
    this.defaultFormat = 'dd/mm/yyyy',
  });
}

/// Common contract implemented by every Hijri calendar engine in this
/// package ([MisriHijriCalendar], [UmmAlQuraCalendar]).
///
/// Write code against this type when you want callers to be able to pass
/// either calendar system interchangeably:
///
/// ```dart
/// void printDate(HijriCalendarBase date) {
///   print(date.format('DDDD, dd MMMM yyyy'));
/// }
///
/// printDate(Hijri.now(type: HijriCalendarType.misri));
/// printDate(Hijri.now(type: HijriCalendarType.ummAlQura));
/// ```
abstract class HijriCalendarBase implements Comparable<HijriCalendarBase> {
  /// Which calculation system produced this date.
  HijriCalendarType get calendarType;

  /// The Hijri year (AH).
  int get year;

  /// The Hijri month, 1 (Muharram) through 12 (Dhu al-Hijja).
  int get month;

  /// The day of the month, 1-based.
  int get day;

  /// ISO-8601-style weekday number: 1 = Monday ... 7 = Sunday.
  int get weekday;

  /// Number of days in the current [month] of the current [year].
  int get daysInMonth;

  /// Long name of the current month in the active locale.
  String get monthName;

  /// Short name of the current month in the active locale.
  String get monthNameShort;

  /// Long name of the weekday for this date in the active locale.
  String get weekdayName;

  /// Short name of the weekday for this date in the active locale.
  String get weekdayNameShort;

  /// Whether this date's [year] is a leap year — its final month (Dhu
  /// al-Hijja) has 30 days instead of 29 and the year runs 355 days.
  bool get isLeapYear;

  /// The Gregorian [DateTime] equivalent of this date.
  DateTime toDateTime();

  /// The Gregorian [DateTime] for an arbitrary Hijri [year], [month],
  /// [day] in this engine, without constructing a new instance.
  DateTime hijriToGregorian(int year, int month, int day);

  /// This date as `[year, month, day]`.
  List<int> toList();

  /// This date as an ISO-8601-style `yyyy-mm-dd` string (zero-padded,
  /// Western digits) — useful for storage, sorting, or logging.
  String get isoFormat;

  /// Number of days in Hijri [month] of Hijri [year], without needing to
  /// construct that date.
  int getDaysInMonth(int year, int month);

  /// Total number of days in the given Hijri [year], or this date's
  /// [year] when omitted (354 in a common year, 355 in a leap year).
  int lengthOfYear({int? year});

  /// Map of day-of-month (1-based) to weekday name, in the active locale,
  /// for the given Hijri [month]/[year].
  Map<int, String> getMonthDays(int month, int year);

  /// Whether this instance's ([year], [month], [day]) form a valid date
  /// in this engine.
  bool isValid();

  /// Formats this date using [pattern]. Supported tokens: `dd` (zero-padded
  /// day) / `d` (day), `mm` (zero-padded month) / `m` (month), `MMMM`/`MM`,
  /// `yyyy`/`yy`, `DDDD` (full weekday name), `DD` (short weekday name).
  String format(String pattern);

  /// Formats an arbitrary Hijri ([year], [month], [day]) triple using
  /// this instance's active locale, without constructing a new instance.
  /// Supports the same tokens as [format].
  String formatDate(int year, int month, int day, String pattern);

  /// Alias for [format], kept for code migrating from the original
  /// `hijri` package's `toFormat`.
  String toFormat(String pattern);

  /// Full-sentence formatting, e.g. `Thursday, Ramadan 12, 1447`.
  String fullDate();

  /// Returns a new instance of the same calendar type, [days] days after
  /// this one. Pass a negative value to go backwards.
  HijriCalendarBase addDays(int days);

  /// Returns a new instance of the same calendar type, [months] months
  /// after this one. Pass a negative value to go backwards. Days are
  /// clamped to the destination month's length.
  HijriCalendarBase addMonths(int months);

  /// True if this date is chronologically before [other]. Works correctly
  /// even when [other] uses a different [calendarType], since comparison
  /// is done via [toDateTime].
  bool isBefore(HijriCalendarBase other);

  /// True if this date is chronologically after [other].
  bool isAfter(HijriCalendarBase other);

  /// True if this date represents the same Gregorian day as [other],
  /// regardless of [calendarType].
  bool isAtSameMomentAs(HijriCalendarBase other);
}
