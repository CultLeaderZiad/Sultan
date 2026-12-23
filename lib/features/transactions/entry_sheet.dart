import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/dates.dart';
import '../../core/format.dart';
import '../../core/money.dart';
import '../../core/widgets.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/store.dart';
import 'entry_tile.dart';

Future<void> showEntrySheet(
  BuildContext context, {
  Entry? entry,
  EntryKind kind = EntryKind.expense,
  Money? amount,
  Category? category,
}) => showFormSheet(
  context,
  title: entry == null ? context.l10n.addEntry : context.l10n.editEntry,
  child: _EntryForm(
    entry: entry,
    kind: entry?.kind ?? kind,
    amount: entry?.amount ?? amount,
    category: entry?.category ?? category,
  ),
);

class _EntryForm extends ConsumerStatefulWidget {
  const _EntryForm({
    this.entry,
    required this.kind,
    this.amount,
    this.category,
  });
  final Entry? entry;
  final Money? amount;
  final Category? category;
  final EntryKind kind;

  @override
  ConsumerState<_EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends ConsumerState<_EntryForm> {
  final _form = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: ref
        .read(formatProvider)
        .editable((widget.amount ?? Money.zero).toDouble()),
  );
  late final _note = TextEditingController(text: widget.entry?.note);
  late var _kind = widget.kind;
  late var _category = widget.category ?? _defaultCategory(_kind);
  late var _date = widget.entry?.date ?? DateTime.now();
  late var _purity = widget.entry?.purity ?? Purity.clean;
  var _saving = false;

  static Category _defaultCategory(EntryKind kind) =>
      kind == EntryKind.income ? Category.salary : Category.food;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final db = ref.read(storeProvider);
    final amount = Money.tryParse(_amount.text)!;
    final purity = _kind == EntryKind.income ? _purity : Purity.clean;
    final entry = widget.entry;
    if (entry == null) {
      await db.putEntry(
        newEntry(
          kind: _kind,
          amount: amount,
          category: _category,
          date: _date,
          note: _note.text.trim(),
          purity: purity,
        ),
      );
    } else {
      await db.putEntry(
        entry.copyWith(
          kind: _kind,
          amount: amount,
          category: _category,
          date: _date,
          note: _note.text.trim(),
          purity: purity,
        ),
      );
    }
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    notify(context, context.l10n.entrySaved);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final g = context.glaze;
    final f = ref.watch(formatProvider);
    final repeats = widget.amount == null && widget.category == null
        ? recentRepeats(ref.watch(ledgerProvider).entries, _kind)
        : const <Entry>[];
    final categories = _kind == EntryKind.income
        ? Category.incomes
        : Category.expenses;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<EntryKind>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: EntryKind.expense, label: Text(l.expense)),
              ButtonSegment(value: EntryKind.income, label: Text(l.income)),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() {
              _kind = s.single;
              _category = _defaultCategory(_kind);
            }),
          ),
          const SizedBox(height: 16),
          MoneyField(
            controller: _amount,
            label: l.amount,
            suffix: f.symbol,
            autofocus: widget.amount == null,
            large: true,
          ),
          if (repeats.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(l.repeatEntry, style: context.text.bodySmall),
            Wrap(
              spacing: 8,
              children: [
                for (final e in repeats)
                  ActionChip(
                    avatar: Icon(Icons.replay, color: g.turquoiseInk),
                    label: Text(
                      '${e.note.isEmpty ? e.category.label(l) : e.note} ${f.number(e.amount)}',
                    ),
                    onPressed: () => setState(() {
                      _amount.text = f.editable(e.amount.toDouble());
                      _category = e.category;
                      _note.text = e.note;
                    }),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final c in categories)
                ChoiceChip(
                  showCheckmark: false,
                  avatar: Icon(
                    c.icon,
                    color: c == _category ? g.onButton : g.turquoiseInk,
                  ),
                  label: Text(c.label(l)),
                  selected: c == _category,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _note,
            maxLength: 80,
            decoration: InputDecoration(labelText: l.note, counterText: ''),
          ),
          const SizedBox(height: 12),
          DateField(
            label: l.date,
            value: _date,
            text: f.fullDate(_date),
            last: DateTime.now(),
            // Noon keeps the entry on this day if the time zone changes.
            onChanged: (d) =>
                setState(() => _date = DateTime(d.year, d.month, d.day, 12)),
          ),
          if (_kind == EntryKind.income && _purity != Purity.purified)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.doubtfulIncome),
              subtitle: Text(l.doubtfulHint),
              value: _purity == Purity.toPurify,
              onChanged: (v) =>
                  setState(() => _purity = v ? Purity.toPurify : Purity.clean),
            ),
          const SizedBox(height: 20),
          Row(
            children: [
              if (widget.entry != null) ...[
                OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    deleteEntryWithUndo(context, ref, widget.entry!);
                  },
                  child: Text(l.delete),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton(onPressed: _save, child: Text(l.save)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The latest different entries of [kind], to record again in one tap.
/// [entries] come newest first.
List<Entry> recentRepeats(Iterable<Entry> entries, EntryKind kind) {
  final seen = <(Category, String)>{};
  return entries
      .where((e) => e.kind == kind && seen.add((e.category, e.note)))
      .take(3)
      .toList();
}

/// Groups entries by calendar day, keeping their order.
Map<DateTime, List<Entry>> groupByDay(Iterable<Entry> entries) {
  final days = <DateTime, List<Entry>>{};
  for (final e in entries) {
    (days[dateOnly(e.date)] ??= []).add(e);
  }
  return days;
}
