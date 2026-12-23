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
import 'day_star.dart';
import 'month_frieze.dart';
import 'what_if.dart';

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
      child: Scaffold(
        bottomNavigationBar: const _AddBar(),
        body: ListView(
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
                      if (attention.isNotEmpty) _AttentionList(attention),
                      const _MonthTotals(),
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
                            for (final e in recent)
                              EntryTile(e, showDate: true),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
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
    final dark = Theme.of(context).brightness == Brightness.dark;
    final loaded = ref.watch(entriesProvider.select((e) => e.hasValue));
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
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name.isEmpty ? l.appName : l.hello(name),
                            style: context.text.titleLarge!.copyWith(
                              color: Glaze.onPanel,
                            ),
                          ),
                        ),
                        IconButton(
                          color: Glaze.onPanel,
                          tooltip: dark ? l.themeLight : l.themeDark,
                          icon: Icon(
                            dark
                                ? Icons.light_mode_outlined
                                : Icons.dark_mode_outlined,
                          ),
                          onPressed: () => ref
                              .read(settingsProvider.notifier)
                              .change(
                                ref
                                    .read(settingsProvider)
                                    .copyWith(
                                      theme: dark
                                          ? ThemeChoice.light
                                          : ThemeChoice.dark,
                                    ),
                              ),
                        ),
                      ],
                    ),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 12,
                      children: [
                        Text(f.hijri(now), style: muted),
                        Text(prayer, style: muted),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (!loaded)
                      const SizedBox(height: 256)
                    else if (!a.hasIncome)
                      Text(
                        l.noIncomeYet,
                        style: context.text.titleLarge!.copyWith(
                          color: Glaze.onPanel,
                        ),
                      )
                    else ...[
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: context.text.titleMedium!.copyWith(
                          color: bad ? Glaze.panelBole : Glaze.onPanel,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Whole units only: nobody plans a day's spending to the piastre.
                      Center(
                        child: DayStar(
                          amount: value.wholeUnits,
                          format: f,
                          left: a.leftToday.ratioOf(a.perDay),
                          over: bad,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 16,
                        children: [
                          Text(
                            l.spentTodayLine(f.money(a.spentToday)),
                            style: muted,
                          ),
                          Text(l.daysLeftInMonth(a.daysLeft), style: muted),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Center(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Glaze.onPanel,
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: .5),
                            ),
                          ),
                          onPressed: () => showWhatIf(context),
                          icon: const Icon(Icons.shopping_bag_outlined),
                          label: Text(l.whatIf),
                        ),
                      ),
                    ],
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

/// Adding an entry is the most frequent task, so it stays in reach of the
/// thumb however far the page is scrolled.
class _AddBar extends ConsumerWidget {
  const _AddBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final g = context.glaze;
    // Income first: without it there is nothing to work a daily figure from.
    // Until entries load, assume there is some, so the buttons do not swap.
    final loaded = ref.watch(entriesProvider.select((e) => e.hasValue));
    final hasIncome =
        !loaded || ref.watch(allowanceProvider.select((a) => a.hasIncome));

    Widget button(String label, EntryKind kind, {required bool lead}) {
      void open() => showEntrySheet(context, kind: kind);
      final text = Text(label, textAlign: TextAlign.center);
      return Expanded(
        flex: lead ? 3 : 2,
        child: lead
            ? FilledButton.icon(
                onPressed: open,
                icon: const Icon(Icons.add),
                label: text,
              )
            : OutlinedButton(onPressed: open, child: text),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: g.surface,
        border: Border(top: BorderSide(color: g.line)),
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Row(
              children: [
                button(l.addExpense, EntryKind.expense, lead: hasIncome),
                const SizedBox(width: 10),
                button(l.addIncome, EntryKind.income, lead: !hasIncome),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The most urgent items first; the rest open on request.
class _AttentionList extends StatefulWidget {
  const _AttentionList(this.items);
  final List<Attention> items;

  @override
  State<_AttentionList> createState() => _AttentionListState();
}

class _AttentionListState extends State<_AttentionList> {
  static const _short = 3;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final folded = !_all && widget.items.length > _short;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          l.comingUp,
          action: folded
              ? TextButton(
                  onPressed: () => setState(() => _all = true),
                  child: Text('${l.seeAll} (${widget.items.length})'),
                )
              : null,
        ),
        TileGroup(
          children: [
            for (final item
                in folded ? widget.items.take(_short) : widget.items)
              AttentionTile(item),
          ],
        ),
      ],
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
    final hasIncome = ref.watch(allowanceProvider.select((a) => a.hasIncome));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(f.month(now)),
        TileGroup(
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
            if (hasIncome)
              const Padding(
                padding: EdgeInsets.fromLTRB(12, 16, 12, 16),
                child: MonthFrieze(),
              ),
          ],
        ),
      ],
    );
  }
}
