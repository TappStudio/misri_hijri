import 'package:misri_hijri/misri_hijri.dart';
import 'package:test/test.dart';

void main() {
  group('Misri leap years (30-year tabular cycle)', () {
    // The canonical leap years within one 30-year cycle.
    const leapInCycle = <int>[2, 5, 8, 10, 13, 16, 19, 21, 24, 27, 29];

    test('isLeapYear follows the year % 30 pattern', () {
      for (var year = 1; year <= 300; year++) {
        final expected = leapInCycle.contains(year % 30);
        expect(MisriHijriCalendar(year, 1, 1).isLeapYear, equals(expected),
            reason: 'year $year (mod 30 = ${year % 30})');
      }
    });

    test('there are exactly 11 leap years per 30-year cycle', () {
      var count = 0;
      for (var year = 1; year <= 30; year++) {
        if (MisriHijriCalendar(year, 1, 1).isLeapYear) count++;
      }
      expect(count, equals(11));
    });

    test('a few explicit anchors', () {
      expect(MisriHijriCalendar(1445, 1, 1).isLeapYear, isTrue); // 1445 % 30 = 5
      expect(MisriHijriCalendar(1446, 1, 1).isLeapYear, isFalse); // = 6
      expect(MisriHijriCalendar(1447, 1, 1).isLeapYear, isFalse); // = 7
      expect(MisriHijriCalendar(1442, 1, 1).isLeapYear, isTrue); // = 2
    });

    test('Dhu al-Hijja gains a 30th day only in a leap year', () {
      expect(MisriHijriCalendar(1445, 12, 1).daysInMonth, equals(30));
      expect(MisriHijriCalendar(1446, 12, 1).daysInMonth, equals(29));
      // 30 Dhu al-Hijja constructs in a leap year and rejects otherwise.
      expect(() => MisriHijriCalendar(1445, 12, 30), returnsNormally);
      expect(() => MisriHijriCalendar(1446, 12, 30), throwsArgumentError);
    });

    test('non-final months keep their fixed 30/29 alternation', () {
      const expected = <int>[30, 29, 30, 29, 30, 29, 30, 29, 30, 29, 30];
      final leap = MisriHijriCalendar(1445, 1, 1);
      final common = MisriHijriCalendar(1446, 1, 1);
      for (var m = 1; m <= 11; m++) {
        expect(MisriHijriCalendar(leap.year, m, 1).daysInMonth,
            equals(expected[m - 1]));
        expect(MisriHijriCalendar(common.year, m, 1).daysInMonth,
            equals(expected[m - 1]));
      }
    });

    test('a leap year is 355 days long, a common year 354', () {
      expect(MisriHijriCalendar(1446, 1, 1).toDateTime().difference(
              MisriHijriCalendar(1445, 1, 1).toDateTime()),
          equals(const Duration(days: 355)));
      expect(MisriHijriCalendar(1447, 1, 1).toDateTime().difference(
              MisriHijriCalendar(1446, 1, 1).toDateTime()),
          equals(const Duration(days: 354)));
    });
  });

  group('Umm al-Qura year length', () {
    test('lengthOfYear always equals the sum of its months', () {
      for (var year = 1357; year <= 1499; year++) {
        final cal = UmmAlQuraCalendar.fromHijri(year, 1, 1);
        var sum = 0;
        for (var m = 1; m <= 12; m++) {
          sum += cal.getDaysInMonth(year, m);
        }
        expect(cal.lengthOfYear(year: year), equals(sum), reason: 'year $year');
      }
    });

    test('common (354) and leap (355) years both occur', () {
      final lengths = <int>{
        for (var year = 1357; year <= 1499; year++)
          UmmAlQuraCalendar.fromHijri(year, 1, 1).lengthOfYear(year: year),
      };
      expect(lengths.contains(354), isTrue);
      expect(lengths.contains(355), isTrue);
    });

    test('month lengths stay within 29..30 and years within 354..355, '
        'apart from the two table entries flagged in hijri_array.dart', () {
      // lib/src/hijri_array.dart flags two "corrected" MCJDN entries whose
      // net effect is a single 28-day month (1364-8) and a single 353-day
      // year (1401). Everything else is a normal lunar 29/30 - 354/355.
      final oddMonths = <String>[];
      final oddYears = <int>[];
      for (var year = 1357; year <= 1499; year++) {
        final cal = UmmAlQuraCalendar.fromHijri(year, 1, 1);
        for (var m = 1; m <= 12; m++) {
          final d = cal.getDaysInMonth(year, m);
          if (d < 29 || d > 30) oddMonths.add('$year-$m=$d');
        }
        final len = cal.lengthOfYear(year: year);
        if (len < 354 || len > 355) oddYears.add(year);
      }
      expect(oddMonths, equals(['1364-8=28']));
      expect(oddYears, equals([1401]));
    });
  });
}
