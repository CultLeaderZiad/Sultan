import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
}) => showFormSheet(
  context,
  title: entry == null ? context.l10n.addEntry : context.l10n.editEntry,
  child: _EntryForm(entry: entry, kind: entry?.kind ?? kind),
);

class _EntryForm extends ConsumerStatefulWidget {
  const _EntryForm({this.entry, required this.kind});
  final Entry? entry;
  final EntryKind kind;

  @override
  ConsumerState<_EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends ConsumerState<_EntryForm> {
  final _form = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: widget.entry == null
        ? ''
        : ref.read(formatProvider).editable(widget.entry!.amount.toDouble()),
  );
  late final _note = TextEditingController(text: widget.entry?.note);
  late var _kind = widget.kind;
  late var _category = widget.entry?.category ?? _defaultCategory(_kind);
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
    notify(context, context.l10n.entrySaved);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formatProvider);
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
            autofocus: widget.entry == null,
            large: true,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final c in categories)
                ChoiceChip(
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

/// Groups entries by calendar day, keeping their order.
Map<DateTime, List<Entry>> groupByDay(Iterable<Entry> entries) {
  final days = <DateTime, List<Entry>>{};
  for (final e in entries) {
    (days[dateOnly(e.date)] ??= []).add(e);
  }
  return days;
}
