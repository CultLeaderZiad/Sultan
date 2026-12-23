import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/format.dart';
import '../../core/money.dart';
import '../../core/widgets.dart';
import '../../data/database.dart';
import '../../data/ledger.dart';
import '../../data/providers.dart';
import '../transactions/entry_sheet.dart';
import 'day_star.dart';

/// What buying something today would do to the allowance. Reads the figures
/// the home screen already shows and saves nothing.
class PurchaseEffect {
  PurchaseEffect(this.now, this.price);

  final DailyAllowance now;
  final Money price;

  Money get leftToday => now.leftToday - price;
  Money get monthRemaining => now.monthRemaining - price;
  bool get fitsToday => !leftToday.isNegative && !monthRemaining.isNegative;

  /// The daily figure from tomorrow, or null on the last day of the month.
  /// Spending exactly what is left today keeps it at [DailyAllowance.perDay].
  Money? get perDayFromTomorrow =>
      now.daysLeft <= 1 ? null : monthRemaining.dividedBy(now.daysLeft - 1);
}

Future<void> showWhatIf(BuildContext context) async {
  final bought = await showFormSheet<Money>(
    context,
    title: context.l10n.whatIf,
    child: const _WhatIf(),
  );
  if (bought != null && context.mounted) {
    await showEntrySheet(context, amount: bought);
  }
}

class _WhatIf extends ConsumerStatefulWidget {
  const _WhatIf();

  @override
  ConsumerState<_WhatIf> createState() => _WhatIfState();
}

class _WhatIfState extends ConsumerState<_WhatIf> {
  final _price = TextEditingController();

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formatProvider);
    final allowance = ref.watch(allowanceProvider);
    final price = Money.tryParse(_price.text) ?? Money.zero;
    final effect = PurchaseEffect(allowance, price);
    final left = effect.leftToday;
    final tomorrow = effect.perDayFromTomorrow;
    final muted = context.text.bodyMedium!.copyWith(color: Glaze.onPanelMuted);

    final verdict = price.isZero
        ? l.whatIfStart
        : effect.monthRemaining.isNegative
        ? l.whatIfShort(f.money(-effect.monthRemaining.wholeUnits))
        : effect.fitsToday
        ? l.whatIfFits
        : tomorrow == null
        ? l.whatIfLastDay(f.money(effect.monthRemaining.wholeUnits))
        : l.whatIfDaily(
            f.money(tomorrow.wholeUnits),
            f.money(allowance.perDay.wholeUnits),
          );

    final ledger = ref.watch(ledgerProvider);
    final goal = (ref.watch(goalsProvider).value ?? const <Goal>[])
        .where((g) => ledger.savedInGoal(g.id) < g.target)
        .firstOrNull;
    int percent(Money saved) =>
        (saved.ratioOf(goal!.target).clamp(0.0, 1.0) * 100).floor();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MoneyField(
          controller: _price,
          label: l.whatIfPrice,
          suffix: f.symbol,
          autofocus: true,
          large: true,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        TilePanel(
          child: Column(
            children: [
              Text(
                left.isNegative ? l.whatIfOver : l.whatIfLeft,
                textAlign: TextAlign.center,
                style: context.text.titleMedium!.copyWith(
                  color: left.isNegative ? Glaze.panelBole : Glaze.onPanel,
                ),
              ),
              const SizedBox(height: 10),
              DayStar(
                amount: (left.isNegative ? -left : left).wholeUnits,
                format: f,
                left: left.ratioOf(allowance.perDay),
                over: left.isNegative,
                maxSize: 176,
              ),
              const SizedBox(height: 14),
              Semantics(
                liveRegion: true,
                child: Text(
                  verdict,
                  textAlign: TextAlign.center,
                  style: context.text.bodyLarge!.copyWith(color: Glaze.onPanel),
                ),
              ),
              if (goal != null && price.isPositive) ...[
                const SizedBox(height: 8),
                Text(
                  l.whatIfGoal(
                    goal.name,
                    percent(ledger.savedInGoal(goal.id) + price),
                    percent(ledger.savedInGoal(goal.id)),
                  ),
                  textAlign: TextAlign.center,
                  style: muted,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: price.isPositive
              ? () => Navigator.pop(context, price)
              : null,
          child: Text(l.whatIfRecord),
        ),
      ],
    );
  }
}
