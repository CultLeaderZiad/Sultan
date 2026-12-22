/// An exact amount of money, stored as integer thousandths.
///
/// Thousandths, not hundredths, because the Kuwaiti, Bahraini, Omani, Jordanian,
/// Iraqi and Tunisian currencies have three decimal places. No `double` ever
/// holds a balance, so sums cannot drift.
extension type const Money(int milli) {
  static const zero = Money(0);

  /// Rounds half away from zero. Use only at the edges: prices and percentages.
  factory Money.fromDouble(double value) => Money((value * 1000).round());

  /// Parses user input, accepting Latin, Arabic and Persian digits and both
  /// styles of decimal separator. Returns null for anything that isn't a
  /// non-negative number with at most three decimals.
  static Money? tryParse(String input) {
    final text = normalizeDigits(input)
        .trim()
        .replaceAll(RegExp('[,٬\\s]'), '')
        .replaceAll('٫', '.');
    final match = RegExp(r'^(\d{1,12})?(?:\.(\d{0,3}))?$').firstMatch(text);
    if (match == null) return null;
    final whole = match.group(1);
    final fraction = match.group(2);
    if ((whole ?? '').isEmpty && (fraction ?? '').isEmpty) return null;
    return Money(
      int.parse(whole ?? '0') * 1000 +
          int.parse((fraction ?? '').padRight(3, '0')),
    );
  }

  double toDouble() => milli / 1000;

  /// Drops the fraction, for headline figures.
  Money get wholeUnits => Money(milli ~/ 1000 * 1000);

  bool get isZero => milli == 0;
  bool get isNegative => milli < 0;
  bool get isPositive => milli > 0;

  Money operator +(Money other) => Money(milli + other.milli);
  Money operator -(Money other) => Money(milli - other.milli);
  Money operator -() => Money(-milli);
  bool operator <(Money other) => milli < other.milli;
  bool operator >(Money other) => milli > other.milli;
  bool operator >=(Money other) => milli >= other.milli;
  bool operator <=(Money other) => milli <= other.milli;

  Money times(int n) => Money(milli * n);
  Money dividedBy(int n) => Money((milli / n).round());

  /// This amount as a share of [whole]; 0 when [whole] is not positive.
  double ratioOf(Money whole) => whole.milli <= 0 ? 0 : milli / whole.milli;
}

extension SumMoney on Iterable<Money> {
  Money get sum => fold(Money.zero, (a, b) => a + b);
}

String normalizeDigits(String input) =>
    input.replaceAllMapped(RegExp('[٠-٩۰-۹]'), (m) {
      final code = m[0]!.codeUnitAt(0);
      return '${code - (code >= 0x06F0 ? 0x06F0 : 0x0660)}';
    });

/// Currencies the app can display. Each profile uses one at a time.
enum Currency {
  egp('EGP', 'ج.م', 2),
  sar('SAR', 'ر.س', 2),
  aed('AED', 'د.إ', 2),
  kwd('KWD', 'د.ك', 3),
  qar('QAR', 'ر.ق', 2),
  bhd('BHD', 'د.ب', 3),
  omr('OMR', 'ر.ع', 3),
  jod('JOD', 'د.أ', 3),
  iqd('IQD', 'د.ع', 0),
  mad('MAD', 'د.م', 2),
  dzd('DZD', 'د.ج', 2),
  tnd('TND', 'د.ت', 3),
  lyd('LYD', 'د.ل', 3),
  sdg('SDG', 'ج.س', 2),
  usd('USD', r'$', 2);

  const Currency(this.code, this.arabicSymbol, this.decimals);

  final String code;
  final String arabicSymbol;
  final int decimals;
}
