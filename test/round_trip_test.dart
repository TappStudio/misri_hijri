import 'package:misri_hijri/misri_hijri.dart';
import 'package:test/test.dart';

/// Every date from [start] to [end] (inclusive) stepped by [stepDays],
/// built component-wise so each value is local midnight — adding a
/// `Duration` instead would drift off midnight across DST / historical
/// UTC-offset changes and break exact `DateTime` equality.
Iterable<DateTime> _gregorianRange(
  DateTime start,
  DateTime end, {
  int stepDays = 1,
}) sync* {
  for (var i = 0;; i += stepDays) {
    final d = DateTime(start.year, start.month, start.day + i);
    if (d.isAfter(end)) break;
    yield d;
  }
}

void main() {
  group('Misri round-trip', () {
    test('Gregorian -> Hijri -> Gregorian is identity over a wide range', () {
      // The Misri engine has no lookup table, so it is valid for any date.
      for (final g in _gregorianRange(
        DateTime(1900, 1, 1),
        DateTime(2200, 1, 1),
        stepDays: 17,
      )) {
        final h = MisriHijriCalendar.fromDate(g);
        expect(h.toDateTime(), equals(g),
            reason: 'failed for $g -> ${h.year}-${h.month}-${h.day}');
      }
    });

    test('Hijri -> Gregorian -> Hijri is identity, incl. leap-year day 30', () {
      final triples = <List<int>>[
        [1, 1, 1],
        [1356, 1, 2],
        [1420, 9, 25],
        [1445, 12, 30], // 30 Dhu al-Hijja of a leap year
        [1446, 1, 1],
        [1500, 6, 15],
        [1600, 12, 29],
      ];
      for (final t in triples) {
        final h = MisriHijriCalendar(t[0], t[1], t[2]);
        final back = MisriHijriCalendar.fromDate(h.toDateTime());
        expect([back.year, back.month, back.day], equals(t));
      }
    });

    test('consecutive days advance by exactly one Gregorian day', () {
      var h = MisriHijriCalendar(1445, 12, 25);
      for (var i = 0; i < 40; i++) {
        final next = h.addDays(1);
        expect(next.toDateTime().difference(h.toDateTime()),
            equals(const Duration(days: 1)));
        h = next;
      }
    });
  });

  group('Umm al-Qura round-trip', () {
    test('Gregorian -> Hijri -> Gregorian is identity within table range', () {
      for (final g in _gregorianRange(
        DateTime(1938, 1, 1),
        DateTime(2076, 1, 1),
        stepDays: 13,
      )) {
        final h = UmmAlQuraCalendar.fromDate(g);
        expect(h.toDateTime(), equals(g),
            reason: 'failed for $g -> ${h.year}-${h.month}-${h.day}');
      }
    });

    test('Hijri -> Gregorian -> Hijri is identity', () {
      final triples = <List<int>>[
        [1358, 11, 21],
        [1400, 1, 1],
        [1446, 9, 1],
        [1446, 12, 29],
        [1490, 6, 15],
      ];
      for (final t in triples) {
        final h = UmmAlQuraCalendar.fromHijri(t[0], t[1], t[2]);
        expect([h.year, h.month, h.day], equals(t));
      }
    });

    test('throws outside the supported table range', () {
      expect(() => UmmAlQuraCalendar.fromHijri(1200, 1, 1), throwsArgumentError);
      expect(() => UmmAlQuraCalendar.fromHijri(1600, 1, 1), throwsArgumentError);
    });
  });

  test('both engines agree on the same Gregorian day via comparison', () {
    final g = DateTime(2025, 3, 20);
    final misri = MisriHijriCalendar.fromDate(g);
    final uaq = UmmAlQuraCalendar.fromDate(g);
    expect(misri.isAtSameMomentAs(uaq), isTrue);
    expect(uaq.isAtSameMomentAs(misri), isTrue);
    expect(misri.compareTo(uaq), equals(0));
  });
}
