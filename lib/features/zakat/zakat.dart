import '../../core/dates.dart';
import '../../core/money.dart';

enum NisabBasis { gold, silver }

/// Price per gram of pure (24k) gold and pure silver, in the user's currency.
class MetalPrices {
  const MetalPrices({required this.gold, required this.silver, this.fetchedAt});

  final double gold;
  final double silver;

  /// Null when the user typed the prices in.
  final DateTime? fetchedAt;

  double goldAt(int karat) => gold * karat / 24;

  Map<String, Object?> toJson() => {
    'gold': gold,
    'silver': silver,
    'fetchedAt': fetchedAt?.toIso8601String(),
  };

  static MetalPrices? fromJson(Map<String, Object?> json) {
    final gold = json['gold'];
    final silver = json['silver'];
    if (gold is! num || silver is! num) return null;
    return MetalPrices(
      gold: gold.toDouble(),
      silver: silver.toDouble(),
      fetchedAt: DateTime.tryParse('${json['fetchedAt']}'),
    );
  }
}

/// What the user owns, as entered on the zakat screen.
class ZakatAssets {
  const ZakatAssets({
    this.cash = Money.zero,
    this.goldGrams = const {},
    this.silverGrams = 0,
    this.tradeGoods = Money.zero,
    this.owedToMe = Money.zero,
    this.debtsDue = Money.zero,
    this.basis = NisabBasis.gold,
    this.hawlStart,
  });

  final Money cash;

  /// Grams by karat: 24, 21, 18.
  final Map<int, double> goldGrams;
  final double silverGrams;
  final Money tradeGoods;
  final Money owedToMe;
  final Money debtsDue;
  final NisabBasis basis;
  final DateTime? hawlStart;

  ZakatAssets copyWith({
    Money? cash,
    Map<int, double>? goldGrams,
    double? silverGrams,
    Money? tradeGoods,
    Money? owedToMe,
    Money? debtsDue,
    NisabBasis? basis,
    DateTime? hawlStart,
  }) => ZakatAssets(
    cash: cash ?? this.cash,
    goldGrams: goldGrams ?? this.goldGrams,
    silverGrams: silverGrams ?? this.silverGrams,
    tradeGoods: tradeGoods ?? this.tradeGoods,
    owedToMe: owedToMe ?? this.owedToMe,
    debtsDue: debtsDue ?? this.debtsDue,
    basis: basis ?? this.basis,
    hawlStart: hawlStart ?? this.hawlStart,
  );

  Map<String, Object?> toJson() => {
    'cash': cash.milli,
    'goldGrams': {for (final e in goldGrams.entries) '${e.key}': e.value},
    'silverGrams': silverGrams,
    'tradeGoods': tradeGoods.milli,
    'owedToMe': owedToMe.milli,
    'debtsDue': debtsDue.milli,
    'basis': basis.name,
    'hawlStart': hawlStart?.toIso8601String(),
  };

  factory ZakatAssets.fromJson(Map<String, dynamic> json) => ZakatAssets(
    cash: Money(json['cash'] as int? ?? 0),
    goldGrams: {
      for (final e in (json['goldGrams'] as Map? ?? {}).entries)
        int.parse(e.key as String): (e.value as num).toDouble(),
    },
    silverGrams: (json['silverGrams'] as num? ?? 0).toDouble(),
    tradeGoods: Money(json['tradeGoods'] as int? ?? 0),
    owedToMe: Money(json['owedToMe'] as int? ?? 0),
    debtsDue: Money(json['debtsDue'] as int? ?? 0),
    basis: json['basis'] == 'silver' ? NisabBasis.silver : NisabBasis.gold,
    hawlStart: DateTime.tryParse('${json['hawlStart']}'),
  );
}

class ZakatResult {
  const ZakatResult({
    required this.zakatable,
    required this.nisab,
    required this.metals,
  });

  final Money zakatable;
  final Money nisab;

  /// Value of the gold and silver alone, shown in the breakdown.
  final Money metals;

  bool get reachesNisab => zakatable >= nisab;

  /// A quarter of a tenth: 2.5%, for one lunar year.
  Money get due => reachesNisab ? zakatable.dividedBy(40) : Money.zero;
}

const goldNisabGrams = 85;
const silverNisabGrams = 595;

ZakatResult calculateZakat(ZakatAssets assets, MetalPrices prices) {
  final gold = assets.goldGrams.entries.fold<double>(
    0,
    (sum, e) => sum + e.value * prices.goldAt(e.key),
  );
  final metals = Money.fromDouble(gold + assets.silverGrams * prices.silver);
  final total =
      assets.cash +
      metals +
      assets.tradeGoods +
      assets.owedToMe -
      assets.debtsDue;
  return ZakatResult(
    zakatable: total.isNegative ? Money.zero : total,
    nisab: Money.fromDouble(switch (assets.basis) {
      NisabBasis.gold => goldNisabGrams * prices.gold,
      NisabBasis.silver => silverNisabGrams * prices.silver,
    }),
    metals: metals,
  );
}

/// The lunar year (hawl) that must pass before zakat falls due.
class Hawl {
  Hawl(this.start, this.today);

  final DateTime start;
  final DateTime today;

  /// The next anniversary on or after today.
  late final DateTime dueDate = () {
    final from = HijriDate.fromGregorian(start);
    var years = 1;
    while (daysBetween(from.plusYears(years).toGregorian(), today) > 0) {
      years++;
    }
    return from.plusYears(years).toGregorian();
  }();

  int get daysLeft => daysBetween(today, dueDate);

  /// Lunar months completed in the current year, 0 to 12.
  int get monthsDone => (12 - (daysLeft / 29.53).ceil()).clamp(0, 12);
}
