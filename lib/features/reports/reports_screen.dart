import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/format.dart';
import '../../core/money.dart';
import '../../core/widgets.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import 'recap.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  late final _now = ref.read(nowProvider);
  late var _month = DateTime(_now.year, _now.month);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final g = context.glaze;
    final f = ref.watch(formatProvider);
    final ledger = ref.watch(ledgerProvider);
    final byCategory = ledger.spendingByCategory(_month);
    final total = byCategory.values.sum;
    final largest = byCategory.values.firstOrNull ?? Money.zero;
    final isLatest = _month.year == _now.year && _month.month == _now.month;

    return Scaffold(
      appBar: AppBar(title: Text(l.reports)),
      body: PageBody(
        children: [
          SectionTitle(l.sixMonths),
          TileGroup(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: _MonthsChart(
                  selected: _month,
                  onSelect: (m) => setState(() => _month = m),
                ),
              ),
            ],
          ),
          SectionTitle(
            f.month(_month),
            action: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: MaterialLocalizations.of(context)
                      .previousMonthTooltip,
                  onPressed: () => setState(
                    () => _month = DateTime(_month.year, _month.month - 1),
                  ),
                  icon: const Icon(Icons.chevron_left),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).nextMonthTooltip,
                  onPressed: isLatest
                      ? null
                      : () => setState(
                          () =>
                              _month = DateTime(_month.year, _month.month + 1),
                        ),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
          if (byCategory.isEmpty)
            EmptyState(title: l.noSpending)
          else ...[
            TileGroup(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l.whereItWent, style: context.text.bodySmall),
                      Text(f.money(total), style: context.text.headlineMedium),
                      const SizedBox(height: 12),
                      for (final MapEntry(:key, :value) in byCategory.entries)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      key.label(l),
                                      style: context.text.bodyMedium,
                                    ),
                                  ),
                                  Text(
                                    f.number(value),
                                    style: context.text.titleSmall,
                                  ),
                                  SizedBox(
                                    width: 48,
                                    child: Text(
                                      '${(value.ratioOf(total) * 100).round()}%',
                                      textAlign: TextAlign.end,
                                      style: context.text.bodySmall,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              FractionallySizedBox(
                                widthFactor: math.max(
                                  value.ratioOf(largest),
                                  .01,
                                ),
                                child: Container(
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: g.cobalt,
                                    borderRadius:
                                        const BorderRadiusDirectional.horizontal(
                                          end: Radius.circular(4),
                                        ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => showRecap(context, _month),
              icon: const Icon(Icons.ios_share),
              label: Text(l.recap),
            ),
          ],
        ],
      ),
    );
  }
}

/// Income beside spending for six months. Tapping a month selects it, and its
/// exact figures appear under the chart.
class _MonthsChart extends ConsumerWidget {
  const _MonthsChart({required this.selected, required this.onSelect});
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  static const _height = 140.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final g = context.glaze;
    final f = ref.watch(formatProvider);
    final now = ref.watch(nowProvider);
    final ledger = ref.watch(ledgerProvider);
    final months = [
      for (var i = 5; i >= 0; i--) DateTime(now.year, now.month - i),
    ];
    Money inOf(DateTime m) => ledger.totalFor(EntryKind.income, m);
    Money outOf(DateTime m) => ledger.totalFor(EntryKind.expense, m);
    final top = months
        .expand((m) => [inOf(m), outOf(m)])
        .fold(const Money(1), (a, b) => b > a ? b : a);

    Widget bar(Money value, Color color) => Container(
      width: 14,
      height: value.isZero ? 0 : math.max(3, _height * value.ratioOf(top)),
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
      ),
    );
    Widget figure(String label, Money value, [Color? color]) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (color != null) ...[
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Flexible(child: Text(label, style: context.text.bodySmall)),
            ],
          ),
          Text(
            '${value.isNegative ? '\u2212' : ''}${f.number(value.isNegative ? -value : value)}',
            textDirection: TextDirection.ltr,
            style: context.text.titleMedium,
          ),
        ],
      ),
    );

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final m in months)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: m == selected,
                  label:
                      '${f.month(m)}: ${l.income} ${f.money(inOf(m))}, ${l.spending} ${f.money(outOf(m))}',
                  excludeSemantics: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => onSelect(m),
                    child: Column(
                      children: [
                        SizedBox(
                          height: _height,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              bar(inOf(m), g.turquoise),
                              const SizedBox(width: 2),
                              bar(outOf(m), g.cobalt),
                            ],
                          ),
                        ),
                        Divider(color: g.line),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            f.shortMonth(m),
                            maxLines: 1,
                            style: context.text.labelSmall!.copyWith(
                              color: m == selected ? g.ink : g.muted,
                              fontWeight: m == selected
                                  ? FontWeight.w600
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            figure(l.income, inOf(selected), g.turquoise),
            figure(l.spending, outOf(selected), g.cobalt),
            figure(l.kept, inOf(selected) - outOf(selected)),
          ],
        ),
      ],
    );
  }
}
