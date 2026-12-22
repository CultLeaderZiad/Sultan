import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/dates.dart';
import '../../core/format.dart';
import '../../core/money.dart';
import '../../core/widgets.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import 'entry_sheet.dart';
import 'entry_tile.dart';

enum _Filter { all, expense, income, setAside }

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  var _filter = _Filter.all;
  var _query = '';

  bool _matches(Entry e) {
    final kindOk = switch (_filter) {
      _Filter.all => true,
      _Filter.expense => e.kind == EntryKind.expense,
      _Filter.income => e.kind == EntryKind.income,
      _Filter.setAside =>
        e.kind == EntryKind.setAside || e.kind == EntryKind.release,
    };
    if (!kindOk) return false;
    final q = _query.trim().toLowerCase();
    return q.isEmpty ||
        e.note.toLowerCase().contains(q) ||
        e.category.label(context.l10n).toLowerCase().contains(q);
  }

  static Money _spentOn(List<Entry> day) =>
      day.where((e) => e.kind == EntryKind.expense).map((e) => e.amount).sum;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formatProvider);
    final now = ref.watch(nowProvider);
    final all = ref.watch(entriesProvider).value ?? const [];
    final days = groupByDay(all.where(_matches)).entries.toList();

    String dayLabel(DateTime d) => switch (daysBetween(d, now)) {
      0 => l.today,
      1 => l.yesterday,
      _ => f.weekday(d),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(l.navEntries),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(64, 42)),
              onPressed: () => showEntrySheet(context),
              icon: const Icon(Icons.add, size: 20),
              label: Text(l.addEntry),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: l.search,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
              ),
              SizedBox(
                height: 60,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final (filter, label) in [
                      (_Filter.all, l.filterAll),
                      (_Filter.expense, l.spending),
                      (_Filter.income, l.income),
                      (_Filter.setAside, l.setAside),
                    ])
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: _filter == filter,
                          onSelected: (_) => setState(() => _filter = filter),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: days.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          all.isEmpty
                              ? EmptyState(
                                  title: l.noEntries,
                                  hint: l.noEntriesHint,
                                )
                              : EmptyState(title: l.noMatches),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                        itemCount: days.length,
                        itemBuilder: (_, i) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(4, 14, 4, 6),
                              child: Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                children: [
                                  Text(
                                    dayLabel(days[i].key),
                                    style: context.text.titleSmall,
                                  ),
                                  if (days[i].value.length > 1 &&
                                      _spentOn(days[i].value).isPositive)
                                    Text(
                                      f.money(-_spentOn(days[i].value)),
                                      textDirection: TextDirection.ltr,
                                      style: context.text.bodySmall,
                                    ),
                                ],
                              ),
                            ),
                            TileGroup(
                              children: [
                                for (final e in days[i].value) EntryTile(e),
                              ],
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
