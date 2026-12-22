import 'package:hijri/hijri_calendar.dart';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime addMonths(DateTime d, int months) {
  final first = DateTime(d.year, d.month + months);
  final lastDay = DateTime(first.year, first.month + 1, 0).day;
  return DateTime(first.year, first.month, d.day > lastDay ? lastDay : d.day);
}

int daysInMonth(DateTime d) => DateTime(d.year, d.month + 1, 0).day;

bool sameMonth(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month;

/// Whole calendar days from [a] to [b], unaffected by daylight saving.
int daysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// A date in the Umm al-Qura calendar.
class HijriDate {
  const HijriDate(this.year, this.month, this.day);

  factory HijriDate.fromGregorian(DateTime date) {
    final h = HijriCalendar.fromDate(date);
    return HijriDate(h.hYear, h.hMonth, h.hDay);
  }

  final int year;
  final int month;
  final int day;

  DateTime toGregorian() =>
      dateOnly(HijriCalendar().hijriToGregorian(year, month, day));

  /// The same day one lunar year on. The 30th falls back to the 29th when the
  /// target month is short.
  HijriDate plusYears(int years) {
    final length = HijriCalendar().getDaysInMonth(year + years, month);
    return HijriDate(year + years, month, day > length ? length : day);
  }

  String format({required bool arabic}) {
    final names = arabic ? _monthsAr : _monthsEn;
    return '$day ${names[month - 1]} $year${arabic ? ' هـ' : ' AH'}';
  }

  static const _monthsAr = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];
  static const _monthsEn = [
    'Muharram',
    'Safar',
    'Rabi I',
    'Rabi II',
    'Jumada I',
    'Jumada II',
    'Rajab',
    'Shaban',
    'Ramadan',
    'Shawwal',
    'Dhu al-Qadah',
    'Dhu al-Hijjah',
  ];
}
