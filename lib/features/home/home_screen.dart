import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/format.dart';
import '../../core/khatam.dart';
import '../../core/widgets.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../prayer/prayer.dart';
import '../transactions/entry_sheet.dart';
import '../transactions/entry_tile.dart';
import 'attention.dart';
import 'month_frieze.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final entries = ref.watch(entriesProvider);
    if (entries.hasError) {
      return Scaffold(
        body: SafeArea(
          child: PageBody(
            children: [
              const SizedBox(height: 48),
              EmptyState(title: l.loadFailed),
            ],
          ),
        ),
      );
    }
    final recent = (entries.value ?? const <Entry>[]).take(5).toList();
    final attention = ref.watch(attentionProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const _TodayPanel(),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _MonthTotals(),
                    if (attention.isNotEmpty) ...[
                      SectionTitle(l.comingUp),
                      TileGroup(
                        children: [
                          for (final item in attention) AttentionTile(item),
                        ],
                      ),
                    ],
                    SectionTitle(
                      l.recentEntries,
                      action: recent.isEmpty
                          ? null
                          : TextButton(
                              onPressed: () => context.go('/entries'),
                              child: Text(l.seeAll),
                            ),
                    ),
                    if (entries.hasValue && recent.isEmpty)
                      EmptyState(title: l.noEntries, hint: l.noEntriesHint)
                    else
                      TileGroup(
                        children: [
                          for (final e in recent) EntryTile(e, showDate: true),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayPanel extends ConsumerWidget {
  const _TodayPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formatProvider);
    final now = ref.watch(nowProvider);
    final name = ref.watch(settingsProvider.select((s) => s.name));
    final a = ref.watch(allowanceProvider);
    final (next, at) = nextPrayer(
      ref.watch(settingsProvider.select((s) => s.city)),
      now,
    );
    final prayer = l.nextPrayer(switch (next) {
      Prayer.fajr => l.fajr,
      Prayer.dhuhr => l.dhuhr,
      Prayer.asr => l.asr,
      Prayer.maghrib => l.maghrib,
      Prayer.isha => l.isha,
    }, f.time(at));

    final muted = context.text.bodyMedium!.copyWith(color: Glaze.onPanelMuted);
    final (label, value) = a.monthRemaining.isNegative
        ? (l.monthShort, -a.monthRemaining)
        : a.leftToday.isNegative
        ? (l.overToday, -a.leftToday)
        : (l.safeToday, a.leftToday);
    final bad = a.monthRemaining.isNegative || a.leftToday.isNegative;

    // Income first: without it there is nothing to work a daily figure from.
    final lead = a.hasIncome ? EntryKind.expense : EntryKind.income;

    return ColoredBox(
      color: context.glaze.panel,
      child: CustomPaint(
        painter: KhatamLattice(color: Colors.white.withValues(alpha: .08)),
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      name.isEmpty ? l.appName : l.hello(name),
                      style: context.text.titleLarge!.copyWith(
                        color: Glaze.onPanel,
                      ),
                    ),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 12,
                      children: [
                        Text(f.hijri(now), style: muted),
                        Text(prayer, style: muted),
                      ],
                    ),
                    const SizedBox(height: 28),
                    if (!a.hasIncome) ...[
                      Text(
                        l.noIncomeYet,
                        style: context.text.titleLarge!.copyWith(
                          color: Glaze.onPanel,
                        ),
                      ),
                    ] else ...[
                      Text(
                        label,
                        style: context.text.bodyLarge!.copyWith(
                          color: bad ? Glaze.panelBole : Glaze.onPanel,
                        ),
                      ),
                      // Whole units only: nobody plans a day's spending to the piastre.
                      Headline(value.wholeUnits, format: f, size: 64),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 16,
                        children: [
                          Text(
                            l.spentTodayLine(f.money(a.spentToday)),
                            style: muted,
                          ),
                          Text(l.daysLeftInMonth(a.daysLeft), style: muted),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const MonthFrieze(),
                    ],
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        for (final (label, kind) in [
                          (l.addExpense, EntryKind.expense),
                          (l.addIncome, EntryKind.income),
                        ])
                          Expanded(
                            child: Padding(
                              padding: EdgeInsetsDirectional.only(
                                end: kind == EntryKind.expense ? 10 : 0,
                              ),
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: kind == lead
                                      ? Glaze.onPanel
                                      : Colors.white.withValues(alpha: .16),
                                  foregroundColor: kind == lead
                                      ? Glaze.light.panel
                                      : Glaze.onPanel,
                                ),
                                onPressed: () =>
                                    showEntrySheet(context, kind: kind),
                                child: Text(label, textAlign: TextAlign.center),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthTotals extends ConsumerWidget {
  const _MonthTotals();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formatProvider);
    final now = ref.watch(nowProvider);
    final ledger = ref.watch(ledgerProvider);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: TileGroup(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                for (final (label, kind) in [
                  (l.income, EntryKind.income),
                  (l.spending, EntryKind.expense),
                  (l.setAside, EntryKind.setAside),
                ])
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: context.text.bodySmall),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            f.number(ledger.totalFor(kind, now)),
                            style: context.text.titleMedium,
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
    );
  }
}
