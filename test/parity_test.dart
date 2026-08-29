import 'package:misri_hijri/misri_hijri.dart';
import 'package:test/test.dart';

/// Every member exercised here is declared on [HijriCalendarBase], so the
/// same block of assertions has to pass for whichever engine builds `d`.
void _checkSharedApi(HijriCalendarBase d) {
  // Component accessors.
  expect(d.year, greaterThan(0));
  expect(d.month, inInclusiveRange(1, 12));
  expect(d.day, inInclusiveRange(1, 30));
  expect(d.weekday, inInclusiveRange(1, 7));
  expect(d.daysInMonth, inInclusiveRange(29, 30));
  expect(d.isLeapYear, isA<bool>());

  // Conversions without constructing a new instance.
  expect(d.hijriToGregorian(d.year, d.month, d.day), equals(d.toDateTime()));
  expect(d.getDaysInMonth(d.year, d.month), equals(d.daysInMonth));
  expect(d.lengthOfYear(), anyOf(equals(354), equals(355)));
  expect(d.lengthOfYear(year: d.year), equals(d.lengthOfYear()));

  // Collections / string forms.
  expect(d.toList(), equals(<int>[d.year, d.month, d.day]));
  expect(d.isoFormat, matches(RegExp(r'^\d+-\d{2}-\d{2}$')));
  expect(d.isValid(), isTrue);

  final monthDays = d.getMonthDays(d.month, d.year);
  expect(monthDays.length, equals(d.daysInMonth));
  expect(monthDays[d.day], equals(d.weekdayName));

  // Formatting.
  expect(d.format('yyyy-m-d'), equals('${d.year}-${d.month}-${d.day}'));
  expect(
    d.format('yyyy-mm-dd'),
    equals('${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}'),
  );
  expect(d.toFormat('yyyy-mm-dd'), equals(d.format('yyyy-mm-dd')));
  expect(
    d.formatDate(d.year, d.month, d.day, 'DDDD dd MMMM yyyy'),
    equals(d.format('DDDD dd MMMM yyyy')),
  );
  expect(d.fullDate(), equals(d.format('DDDD, MMMM dd, yyyy')));

  // Arithmetic returns the same engine type.
  expect(d.addDays(10).calendarType, equals(d.calendarType));
  expect(d.addMonths(2).calendarType, equals(d.calendarType));
}

void main() {
  final gregorian = DateTime(2025, 3, 20);

  group('shared HijriCalendarBase API works identically on both engines', () {
    test('Misri', () {
      _checkSharedApi(MisriHijriCalendar.fromDate(gregorian));
      _checkSharedApi(Hijri.fromDate(gregorian, type: HijriCalendarType.misri));
    });

    test('Umm al-Qura', () {
      _checkSharedApi(UmmAlQuraCalendar.fromDate(gregorian));
      _checkSharedApi(
        Hijri.fromDate(gregorian, type: HijriCalendarType.ummAlQura),
      );
    });
  });

  group('yesterday / tomorrow factories exist for both engines', () {
    test('engine classes', () {
      expect(
        MisriHijriCalendar.tomorrow().toDateTime().difference(
              MisriHijriCalendar.yesterday().toDateTime(),
            ),
        equals(const Duration(days: 2)),
      );
      expect(
        UmmAlQuraCalendar.tomorrow().toDateTime().difference(
              UmmAlQuraCalendar.yesterday().toDateTime(),
            ),
        equals(const Duration(days: 2)),
      );
    });

    test('Hijri factory', () {
      for (final type in HijriCalendarType.values) {
        final y = Hijri.yesterday(type: type);
        final t = Hijri.tomorrow(type: type);
        expect(t.toDateTime().difference(y.toDateTime()),
            equals(const Duration(days: 2)));
        expect(y.calendarType, equals(type));
      }
    });
  });

  group('formatDate resolves the weekday from its argument, not the receiver',
      () {
    test('Misri', () {
      final d = MisriHijriCalendar(1446, 1, 1);
      final other = d.addDays(3);
      expect(
        d.formatDate(other.year, other.month, other.day, 'DDDD'),
        equals(other.format('DDDD')),
      );
    });

    test('Umm al-Qura', () {
      final d = UmmAlQuraCalendar.fromHijri(1446, 1, 1);
      final other = d.addDays(3);
      expect(
        d.formatDate(other.year, other.month, other.day, 'DDDD'),
        equals(other.format('DDDD')),
      );
    });
  });

  test('isLeapYear agrees with lengthOfYear on both engines', () {
    for (var y = 1440; y <= 1460; y++) {
      final misri = MisriHijriCalendar(y, 1, 1);
      expect(misri.isLeapYear, equals(misri.lengthOfYear() == 355));

      final uaq = UmmAlQuraCalendar.fromHijri(y, 1, 1);
      expect(uaq.isLeapYear, equals(uaq.lengthOfYear() == 355));
    }
  });
}
