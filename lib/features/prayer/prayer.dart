import 'package:adhan_dart/adhan_dart.dart' as adhan;
import 'package:adhan_dart/adhan_dart.dart' show CalculationMethodParameters;

import '../../core/money.dart';

enum Prayer { fajr, dhuhr, asr, maghrib, isha }

/// Cities offered for prayer times, each with its country's official method.
enum City {
  cairo('القاهرة', 'Cairo', 30.0444, 31.2357),
  alexandria('الإسكندرية', 'Alexandria', 31.2001, 29.9187),
  makkah('مكة المكرمة', 'Makkah', 21.4225, 39.8262),
  madinah('المدينة المنورة', 'Madinah', 24.4672, 39.6111),
  riyadh('الرياض', 'Riyadh', 24.7136, 46.6753),
  jeddah('جدة', 'Jeddah', 21.4858, 39.1925),
  dubai('دبي', 'Dubai', 25.2048, 55.2708),
  abuDhabi('أبوظبي', 'Abu Dhabi', 24.4539, 54.3773),
  kuwait('الكويت', 'Kuwait City', 29.3759, 47.9774),
  doha('الدوحة', 'Doha', 25.2854, 51.5310),
  manama('المنامة', 'Manama', 26.2285, 50.5860),
  muscat('مسقط', 'Muscat', 23.5880, 58.3829),
  amman('عمّان', 'Amman', 31.9539, 35.9106),
  jerusalem('القدس', 'Jerusalem', 31.7683, 35.2137),
  baghdad('بغداد', 'Baghdad', 33.3152, 44.3661),
  casablanca('الدار البيضاء', 'Casablanca', 33.5731, -7.5898),
  algiers('الجزائر', 'Algiers', 36.7538, 3.0588),
  tunis('تونس', 'Tunis', 36.8065, 10.1815),
  tripoli('طرابلس', 'Tripoli', 32.8872, 13.1913),
  khartoum('الخرطوم', 'Khartoum', 15.5007, 32.5599);

  const City(this.ar, this.en, this.latitude, this.longitude);

  final String ar;
  final String en;
  final double latitude;
  final double longitude;

  static City capitalFor(Currency currency) => switch (currency) {
    Currency.egp || Currency.usd => cairo,
    Currency.sar => riyadh,
    Currency.aed => abuDhabi,
    Currency.kwd => kuwait,
    Currency.qar => doha,
    Currency.bhd => manama,
    Currency.omr => muscat,
    Currency.jod => amman,
    Currency.iqd => baghdad,
    Currency.mad => casablanca,
    Currency.dzd => algiers,
    Currency.tnd => tunis,
    Currency.lyd => tripoli,
    Currency.sdg => khartoum,
  };

  adhan.CalculationParameters get _method => switch (this) {
    makkah ||
    madinah ||
    riyadh ||
    jeddah => CalculationMethodParameters.ummAlQura(),
    dubai || abuDhabi => CalculationMethodParameters.dubai(),
    kuwait => CalculationMethodParameters.kuwait(),
    doha => CalculationMethodParameters.qatar(),
    manama || muscat => CalculationMethodParameters.gulfRegion(),
    amman || jerusalem => CalculationMethodParameters.jordan(),
    casablanca => CalculationMethodParameters.morocco(),
    algiers => CalculationMethodParameters.algerian(),
    tunis => CalculationMethodParameters.tunisia(),
    baghdad => CalculationMethodParameters.muslimWorldLeague(),
    cairo ||
    alexandria ||
    tripoli ||
    khartoum => CalculationMethodParameters.egyptian(),
  };
}

/// Today's prayers in the device's time zone. Worked out on the device, so it
/// needs neither a connection nor the user's location.
Map<Prayer, DateTime> prayerTimes(City city, DateTime day) {
  final t = adhan.PrayerTimes(
    coordinates: adhan.Coordinates(city.latitude, city.longitude),
    date: DateTime(day.year, day.month, day.day),
    calculationParameters: city._method,
  );
  return {
    Prayer.fajr: t.fajr.toLocal(),
    Prayer.dhuhr: t.dhuhr.toLocal(),
    Prayer.asr: t.asr.toLocal(),
    Prayer.maghrib: t.maghrib.toLocal(),
    Prayer.isha: t.isha.toLocal(),
  };
}

(Prayer, DateTime) nextPrayer(City city, DateTime now) {
  for (final MapEntry(:key, :value) in prayerTimes(city, now).entries) {
    if (value.isAfter(now)) return (key, value);
  }
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  return (Prayer.fajr, prayerTimes(city, tomorrow)[Prayer.fajr]!);
}
