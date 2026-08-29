import 'package:misri_hijri/misri_hijri.dart';
import 'package:test/test.dart';

void main() {
  // 1446-09-05 AH (Umm al-Qura) == Wednesday, 2025-03-05 CE.
  final uaq = UmmAlQuraCalendar.fromHijri(1446, 9, 5);

  group('format() token parsing', () {
    test('dd/mm are zero-padded, d/m are not', () {
      expect(uaq.format('yyyy/mm/dd'), equals('1446/09/05'));
      expect(uaq.format('d-m-yyyy'), equals('5-9-1446'));
      expect(uaq.format('yy'), equals('46'));
    });

    test('dd/mm zero-pad single digits, leave two digits alone', () {
      expect(uaq.format('dd'), equals('05'));
      expect(uaq.format('d'), equals('5'));
      expect(uaq.format('mm'), equals('09'));
      expect(uaq.format('m'), equals('9'));
      final twoDigit = UmmAlQuraCalendar.fromHijri(1446, 12, 25);
      expect(twoDigit.format('dd/mm'), equals('25/12'));
    });

    test('name tokens use the active locale', () {
      expect(uaq.format('MMMM'), equals('Ramadan'));
      expect(uaq.format('MM'), equals('Ram'));
      expect(uaq.format('DDDD'), equals('Wednesday'));
      expect(uaq.format('DD'), equals('Wed'));
    });

    test('longest matching token wins (DDDD over DD, yyyy over yy)', () {
      expect(uaq.format('DDDD'), equals('Wednesday'));
      expect(uaq.format('yyyy'), equals('1446'));
      // A pattern combining several: greedy alternation must not leave "DD".
      expect(uaq.format('DDDD dd MMMM yyyy'),
          equals('Wednesday 05 Ramadan 1446'));
    });

    test('separators between tokens are preserved verbatim', () {
      expect(uaq.format('dd.mm.yyyy'), equals('05.09.1446'));
      expect(uaq.format('yyyy-mm-dd'), equals('1446-09-05'));
      expect(uaq.format('DDDD, dd MMMM yyyy'),
          equals('Wednesday, 05 Ramadan 1446'));
    });

    test('an unknown token character is left as-is', () {
      // "Q" is not a token; digits letters d/m/y still substitute.
      expect(uaq.format('Q yyyy'), equals('Q 1446'));
    });

    test('Arabic locale renders Arabic-Indic digits and names', () {
      final ar = UmmAlQuraCalendar.fromHijri(1446, 9, 1, locale: 'ar');
      expect(ar.format('dd MMMM yyyy'), equals('٠١ رمضان ١٤٤٦'));
      expect(ar.format('d MMMM yyyy'), equals('١ رمضان ١٤٤٦'));
      expect(ar.format('yyyy'), equals('١٤٤٦'));
    });
  });

  group('format() on the Misri engine', () {
    // 1446-09-05 AH (Misri) == Tuesday, 2025-03-04 CE.
    final misri = MisriHijriCalendar(1446, 9, 5);

    test('shares the same token grammar', () {
      expect(misri.format('dd-mm-yyyy'), equals('05-09-1446'));
      expect(misri.format('d-m-yyyy'), equals('5-9-1446'));
      expect(misri.format('yy'), equals('46'));
      expect(misri.format('MMMM'), equals('Ramazanul Moazzam'));
      expect(misri.format('DDDD'), equals('Tuesday'));
      expect(misri.format('DD'), equals('Tue'));
    });

    test('toString() uses the locale default format', () {
      expect(misri.toString(), equals(misri.format('dd/mm/yyyy')));
    });
  });
}
