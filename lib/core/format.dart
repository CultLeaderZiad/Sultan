import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../data/providers.dart';
import '../l10n/app_localizations.dart';
import 'dates.dart';
import 'money.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

final formatProvider = Provider<Format>((ref) {
  final s = ref.watch(settingsProvider);
  return Format(arabic: s.arabic, currency: s.currency);
});

/// Formats money and dates for the current language and currency.
///
/// Digits are Latin in both languages, as on Arab banking apps and cards.
class Format {
  const Format({required this.arabic, required this.currency});

  final bool arabic;
  final Currency currency;

  String get symbol => arabic ? currency.arabicSymbol : currency.code;

  /// Digits only. Decimals appear only when the amount has them.
  String number(Money m) {
    final value = m.toDouble();
    final scale = currency.decimals;
    final hasFraction = scale > 0 && m.milli % 1000 != 0;
    return NumberFormat.currency(
      locale: 'en',
      symbol: '',
      decimalDigits: hasFraction ? scale : 0,
    ).format(value).trim();
  }

  /// The number and its currency, isolated so that neither the minus sign nor
  /// the symbol jumps sides inside a right-to-left sentence.
  String money(Money m) {
    final sign = m.isNegative ? '\u2212' : '';
    final digits = number(m.isNegative ? -m : m);
    return arabic
        ? '\u2067\u2066$sign$digits\u2069 $symbol\u2069'
        : '\u2066$sign$symbol $digits\u2069';
  }

  String _date(String pattern, DateTime d) =>
      _latin(DateFormat(pattern, arabic ? 'ar' : 'en').format(d));

  static String _latin(String s) => normalizeDigits(s);

  String day(DateTime d) => _date('d MMMM', d);
  String fullDate(DateTime d) => _date('d MMMM y', d);
  String time(DateTime d) => _date('h:mm a', d);
  String month(DateTime d) => _date('MMMM y', d);
  String shortMonth(DateTime d) => _date('MMM', d);
  String weekday(DateTime d) => _date('EEEE d MMMM', d);
  String hijri(DateTime d) => HijriDate.fromGregorian(d).format(arabic: arabic);

  /// A plain number for editing in a text field.
  String editable(num value) {
    if (value == 0) return '';
    final text = value.toStringAsFixed(3);
    return text.replaceFirst(RegExp(r'\.?0+$'), '');
  }
}
