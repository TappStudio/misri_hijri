# misri_hijri examples

```sh
dart pub get
dart run misri_hijri_example.dart
```

See [`misri_hijri_example.dart`](misri_hijri_example.dart) for:

- getting today's date in the Misri and Umm al-Qura systems
- converting to/from Gregorian `DateTime`
- constructing a date from explicit Hijri year/month/day
- `addDays` / `addMonths` arithmetic
- localised formatting (Arabic month names and digits)
- writing functions that accept either calendar system via `HijriCalendarBase`
