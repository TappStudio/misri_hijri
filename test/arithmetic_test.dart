import 'package:misri_hijri/misri_hijri.dart';
import 'package:test/test.dart';

void main() {
  group('MisriHijriCalendar.addDays', () {
    test('adding then subtracting the same count is a no-op', () {
      final start = MisriHijriCalendar(1446, 3, 14);
      expect(start.addDays(200).addDays(-200), equals(start));
      expect(start.addDays(-75).addDays(75), equals(start));
    });

    test('rolls over month and year boundaries', () {
      // 1446 is a common year; month 1 has 30 days, month 12 has 29.
      final endOfMonth = MisriHijriCalendar(1446, 1, 30);
      final next = endOfMonth.addDays(1);
      expect([next.year, next.month, next.day], equals([1446, 2, 1]));

      final endOfYear = MisriHijriCalendar(1446, 12, 29);
      final rollover = endOfYear.addDays(1);
      expect([rollover.year, rollover.month, rollover.day],
          equals([1447, 1, 1]));
    });

    test('matches Gregorian day arithmetic', () {
      final start = MisriHijriCalendar(1446, 6, 10);
      expect(start.addDays(100).toDateTime(),
          equals(start.toDateTime().add(const Duration(days: 100))));
    });

    test('preserves the instance locale', () {
      final ar = MisriHijriCalendar(1446, 1, 1, locale: 'ar');
      expect(ar.addDays(5).locale, equals('ar'));
    });
  });

  group('MisriHijriCalendar.addMonths', () {
    test('adding 12 months moves forward one year, same month/day', () {
      final d = MisriHijriCalendar(1446, 5, 12);
      final y = d.addMonths(12);
      expect([y.year, y.month, y.day], equals([1447, 5, 12]));
    });

    test('negative months go backwards across a year boundary', () {
      final d = MisriHijriCalendar(1446, 1, 15);
      final back = d.addMonths(-1);
      expect([back.year, back.month], equals([1445, 12]));
    });

    test('day is clamped to the destination month length', () {
      // From 30 Muharram into Safar, which only has 29 days.
      final d = MisriHijriCalendar(1446, 1, 30);
      final moved = d.addMonths(1);
      expect([moved.year, moved.month, moved.day], equals([1446, 2, 29]));
    });

    test('round-trips when the day is not clamped', () {
      final d = MisriHijriCalendar(1446, 3, 10);
      expect(d.addMonths(7).addMonths(-7), equals(d));
    });
  });

  group('UmmAlQuraCalendar.addDays', () {
    test('adding then subtracting the same count is a no-op', () {
      final start = UmmAlQuraCalendar.fromHijri(1446, 3, 14);
      expect(start.addDays(123).addDays(-123), equals(start));
    });

    test('rolls over a month boundary using the lookup-table length', () {
      final start = UmmAlQuraCalendar.fromHijri(1446, 2, 1);
      final lastDay = start.daysInMonth;
      final end = UmmAlQuraCalendar.fromHijri(1446, 2, lastDay);
      final next = end.addDays(1);
      expect([next.year, next.month, next.day], equals([1446, 3, 1]));
    });

    test('matches Gregorian day arithmetic', () {
      final start = UmmAlQuraCalendar.fromHijri(1446, 6, 10);
      expect(start.addDays(60).toDateTime(),
          equals(start.toDateTime().add(const Duration(days: 60))));
    });

    test('preserves the instance locale', () {
      final tr = UmmAlQuraCalendar.fromHijri(1446, 1, 1, locale: 'tr');
      expect(tr.addDays(3).locale, equals('tr'));
    });
  });

  group('UmmAlQuraCalendar.addMonths', () {
    test('adding 12 months moves forward one year', () {
      final d = UmmAlQuraCalendar.fromHijri(1446, 5, 10);
      final y = d.addMonths(12);
      expect([y.year, y.month, y.day], equals([1447, 5, 10]));
    });

    test('negative months cross a year boundary', () {
      final d = UmmAlQuraCalendar.fromHijri(1446, 2, 5);
      final back = d.addMonths(-3);
      expect([back.year, back.month], equals([1445, 11]));
    });

    test('day is clamped to the destination month length', () {
      // Find a 30-day month followed by a 29-day month in the table.
      var year = 1446;
      var month = 1;
      UmmAlQuraCalendar probe(int y, int m) =>
          UmmAlQuraCalendar.fromHijri(y, m, 1);
      while (!(probe(year, month).daysInMonth == 30 &&
          probe(year, month + 1).daysInMonth == 29)) {
        month++;
        if (month >= 12) {
          month = 1;
          year++;
        }
      }
      final start = UmmAlQuraCalendar.fromHijri(year, month, 30);
      final moved = start.addMonths(1);
      expect([moved.year, moved.month, moved.day], equals([year, month + 1, 29]));
    });

    test('addMonths(0) is identity', () {
      final d = UmmAlQuraCalendar.fromHijri(1446, 7, 8);
      expect(d.addMonths(0), equals(d));
    });
  });
}
