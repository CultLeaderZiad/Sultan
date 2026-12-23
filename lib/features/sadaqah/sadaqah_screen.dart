import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/dates.dart';
import '../../core/format.dart';
import '../../core/khatam.dart';
import '../../core/money.dart';
import '../../core/widgets.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../transactions/entry_sheet.dart';
import '../transactions/entry_tile.dart';

/// Voluntary giving: charity entries, less the zakat and purified income the
/// app records in the same category. Those are recognised by the note the app
/// gives them, in either language.
List<Entry> sadaqahEntries(Iterable<Entry> entries) {
  final owed = {
    for (final locale in AppLocalizations.supportedLocales) ...[
      lookupAppLocalizations(locale).zakatNote,
      lookupAppLocalizations(locale).purifyNote,
    ],
  };
  return entries
      .where(
        (e) =>
            e.kind == EntryKind.expense &&
            e.category == Category.charity &&
            !owed.contains(e.note),
      )
      .toList();
}

class SadaqahScreen extends ConsumerWidget {
  const SadaqahScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formatProvider);
    final now = ref.watch(nowProvider);
    final given = sadaqahEntries(ref.watch(ledgerProvider).entries);
    final months = [
      for (var i = 11; i >= 0; i--) DateTime(now.year, now.month - i),
    ];
    Money total(DateTime month) =>
        given.where((e) => sameMonth(e.date, month)).map((e) => e.amount).sum;

    return Scaffold(
      appBar: AppBar(title: Text(l.sadaqah)),
      body: PageBody(
        children: [
          TilePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.sadaqahMonth,
                  style: context.text.bodyMedium!.copyWith(
                    color: Glaze.onPanel,
                  ),
                ),
                Headline(total(now), format: f),
                Text(
                  l.sadaqahYear(f.money(months.map(total).sum)),
                  style: context.text.bodyMedium!.copyWith(
                    color: Glaze.onPanelMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () =>
                showEntrySheet(context, category: Category.charity),
            icon: const Icon(Icons.add),
            label: Text(l.sadaqahAdd),
          ),
          SectionTitle(l.sadaqahMonths),
          TileGroup(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: _Months(months, total),
              ),
            ],
          ),
          SectionTitle(l.recentEntries),
          if (given.isEmpty)
            EmptyState(title: l.sadaqahEmpty)
          else
            TileGroup(
              children: [
                for (final e in given.take(10)) EntryTile(e, showDate: true),
              ],
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 0),
            child: Text(l.sadaqahNote, style: context.text.bodySmall),
          ),
        ],
      ),
    );
  }
}

/// A star per month, filled when something was given.
class _Months extends ConsumerWidget {
  const _Months(this.months, this.total);
  final List<DateTime> months;
  final Money Function(DateTime) total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = context.glaze;
    final f = ref.watch(formatProvider);
    return LayoutBuilder(
      builder: (context, box) => Wrap(
        runSpacing: 12,
        children: [
          for (final month in months)
            Semantics(
              label: '${f.month(month)}: ${f.money(total(month))}',
              excludeSemantics: true,
              child: SizedBox(
                width: box.maxWidth / 4,
                child: Column(
                  children: [
                    KhatamStar(
                      size: 38,
                      color: total(month).isPositive
                          ? g.turquoiseInk
                          : g.muted.withValues(alpha: .5),
                      filled: total(month).isPositive,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      f.shortMonth(month),
                      textAlign: TextAlign.center,
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
