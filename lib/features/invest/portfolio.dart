import '../../core/money.dart';
import '../../data/database.dart';
import '../zakat/zakat.dart';

extension HoldingValue on Holding {
  bool get isMetal => kind == HoldingKind.gold || kind == HoldingKind.silver;

  /// What it is worth now, or null for metals when prices aren't known yet.
  Money? valueAt(MetalPrices? prices) {
    if (!isMetal) return worth;
    final perGram = kind == HoldingKind.gold
        ? prices?.goldAt(karat ?? 24)
        : prices?.silver;
    if (perGram == null || perGram <= 0) return null;
    return Money.fromDouble((grams ?? 0) * perGram);
  }
}

class Portfolio {
  Portfolio(List<Holding> holdings, MetalPrices? prices)
    : values = {for (final h in holdings) h: h.valueAt(prices)};

  final Map<Holding, Money?> values;

  /// Counts only holdings whose value is known, on both sides, so a missing
  /// price never looks like a loss.
  Money get worth => values.values.map((v) => v ?? Money.zero).sum;
  Money get cost =>
      values.entries.where((e) => e.value != null).map((e) => e.key.cost).sum;
  Money get gain => worth - cost;
}
