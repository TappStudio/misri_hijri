# Changelog

## 0.1.0

Initial release.

- Full feature parity between the two engines: `HijriCalendarBase` now
  declares `isLeapYear`, `hijriToGregorian`, `getDaysInMonth`,
  `lengthOfYear`, `getMonthDays`, `toList`, `isoFormat`, `isValid`,
  `formatDate`, `toFormat`, and `fullDate`, all implemented by both
  `MisriHijriCalendar` and `UmmAlQuraCalendar`.
- `UmmAlQuraCalendar.yesterday()` / `.tomorrow()` and
  `Hijri.yesterday()` / `Hijri.tomorrow()` to match `MisriHijriCalendar`.
- `formatDate` now resolves the weekday token (`DDDD`/`DD`) from the date
  passed to it rather than the receiver's date.
- All locale name maps for both engines now live together in
  `lib/src/hijri_array.dart` under a consistent
  `<engine>MonthNames<Locale>` / `<engine>WeekdayNames<Locale>` naming.

- Two Hijri calendar engines behind one `HijriCalendarBase` interface:
  - `MisriHijriCalendar` — fixed tabular (arithmetical) calculation using a
    30-year leap cycle; valid for any year, past or future.
  - `UmmAlQuraCalendar` — Saudi Arabia's official calendar, backed by an
    astronomical month-start lookup table valid ~1356–1500 AH
    (14 March 1937 – 16 November 2077 CE), with support for manual
    moon-sighting adjustments.
- `Hijri` factory (`now`, `fromDate`, `fromHijri`) for choosing the engine
  with a single `type` parameter.
- Gregorian <-> Hijri conversion, `toDateTime()`, `addDays`, `addMonths`
  (with day clamping), and chronological comparison across engine types.
- `format()` with `dd`/`d`, `mm`/`m`, `MMMM`/`MM`, `yyyy`/`yy`, `DDDD`/`DD`
  tokens.
- Built-in `en`, `ar` (Umm al-Qura also `tr`) locales, custom locale
  registration, and Arabic-Indic digit rendering.
- Fixed an out-of-range crash in the Misri engine when converting a
  Gregorian date that maps to the 30th of Dhu al-Hijja in a leap year.
