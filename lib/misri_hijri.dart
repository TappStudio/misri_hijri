/// A Dart/Flutter library supporting two Hijri calendar systems behind one
/// interface: the [HijriCalendarType.misri] fixed tabular calculation, and
/// the [HijriCalendarType.ummAlQura] Saudi official calendar.
///
/// Use the [Hijri] factory when you want callers to choose the calendar
/// type with a single parameter and get back a [HijriCalendarBase] they
/// can use identically either way:
///
/// ```dart
/// import 'package:misri_hijri/misri_hijri.dart';
///
/// final date = Hijri.now(type: HijriCalendarType.misri);
/// print(date.format('DDDD, dd MMMM yyyy'));
/// // e.g. Saturday, 17 Rabiul Awwal 1448   (depends on today's date)
///
/// final other = Hijri.fromDate(
///   DateTime(2025, 3, 20),
///   type: HijriCalendarType.ummAlQura,
/// );
/// print(other.format('DDDD, dd MMMM yyyy')); // Thursday, 20 Ramadan 1446
/// ```
///
/// Or import [MisriHijriCalendar] / [UmmAlQuraCalendar] directly if you
/// always know which calendar type you need.
library;

import 'src/hijri_common.dart';
import 'src/misri_hijri_calendar.dart';
import 'src/umm_al_qura_calendar.dart';

export 'src/hijri_common.dart' show HijriCalendarBase, HijriCalendarType, HijriLocale;
export 'src/misri_hijri_calendar.dart';
export 'src/umm_al_qura_calendar.dart';

/// Unified entry point for creating [HijriCalendarBase] instances without
/// importing calendar-specific classes directly. Every method takes a
/// [type] parameter (defaulting to [HijriCalendarType.ummAlQura]) that
/// selects which engine builds the date.
class Hijri {
  Hijri._();

  /// Today's date in the given [type] calendar.
  static HijriCalendarBase now({
    HijriCalendarType type = HijriCalendarType.ummAlQura,
    String? locale,
  }) {
    switch (type) {
      case HijriCalendarType.misri:
        return MisriHijriCalendar.now(locale: locale);
      case HijriCalendarType.ummAlQura:
        return UmmAlQuraCalendar.now(locale: locale);
    }
  }

  /// Yesterday's date in the given [type] calendar.
  static HijriCalendarBase yesterday({
    HijriCalendarType type = HijriCalendarType.ummAlQura,
    String? locale,
  }) {
    switch (type) {
      case HijriCalendarType.misri:
        return MisriHijriCalendar.yesterday(locale: locale);
      case HijriCalendarType.ummAlQura:
        return UmmAlQuraCalendar.yesterday(locale: locale);
    }
  }

  /// Tomorrow's date in the given [type] calendar.
  static HijriCalendarBase tomorrow({
    HijriCalendarType type = HijriCalendarType.ummAlQura,
    String? locale,
  }) {
    switch (type) {
      case HijriCalendarType.misri:
        return MisriHijriCalendar.tomorrow(locale: locale);
      case HijriCalendarType.ummAlQura:
        return UmmAlQuraCalendar.tomorrow(locale: locale);
    }
  }

  /// Converts a Gregorian [date] into the given [type] calendar.
  static HijriCalendarBase fromDate(
    DateTime date, {
    HijriCalendarType type = HijriCalendarType.ummAlQura,
    String? locale,
  }) {
    switch (type) {
      case HijriCalendarType.misri:
        return MisriHijriCalendar.fromDate(date, locale: locale);
      case HijriCalendarType.ummAlQura:
        return UmmAlQuraCalendar.fromDate(date, locale: locale);
    }
  }

  /// Creates a date from explicit Hijri [year], [month], [day] values in
  /// the given [type] calendar.
  static HijriCalendarBase fromHijri(
    int year,
    int month,
    int day, {
    HijriCalendarType type = HijriCalendarType.ummAlQura,
    String? locale,
  }) {
    switch (type) {
      case HijriCalendarType.misri:
        return MisriHijriCalendar(year, month, day, locale: locale);
      case HijriCalendarType.ummAlQura:
        return UmmAlQuraCalendar.fromHijri(year, month, day, locale: locale);
    }
  }
}
