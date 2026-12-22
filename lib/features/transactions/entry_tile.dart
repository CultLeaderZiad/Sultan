import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/format.dart';
import '../../core/widgets.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import 'entry_sheet.dart';

class EntryTile extends ConsumerWidget {
  const EntryTile(this.entry, {super.key, this.showDate = false});

  final Entry entry;
  final bool showDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = context.glaze;
    final f = ref.watch(formatProvider);
    final l = context.l10n;
    final category = entry.category.label(l);
    final incoming = entry.kind.sign > 0;
    final details = [
      if (entry.note.isNotEmpty) category,
      if (showDate) f.day(entry.date),
      if (entry.purity == Purity.toPurify) l.doubtfulIncome,
    ].join('، ');
    final amount = f.money(incoming ? entry.amount : -entry.amount);

    // Goal and gam'iya movements are managed on the Plan screen.
    final editable =
        entry.kind == EntryKind.income || entry.kind == EntryKind.expense;

    return Dismissible(
      key: ValueKey(entry.id),
      direction: DismissDirection.endToStart,
      background: ColoredBox(
        color: g.bole,
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Icon(Icons.delete_outline, color: g.surface),
          ),
        ),
      ),
      onDismissed: (_) => deleteEntryWithUndo(context, ref, entry),
      child: ListTile(
        onTap: editable ? () => showEntrySheet(context, entry: entry) : null,
        leading: StarIcon(
          entry.category.icon,
          color: incoming ? g.turquoiseInk : null,
        ),
        title: Text(
          entry.note.isEmpty ? category : entry.note,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodyLarge,
        ),
        subtitle: details.isEmpty
            ? null
            : Text(f.arabic ? details : details.replaceAll('،', ',')),
        trailing: Text(
          incoming ? '+$amount' : amount,
          textDirection: TextDirection.ltr,
          style: context.text.titleSmall!.copyWith(
            color: incoming ? g.turquoiseInk : g.ink,
          ),
        ),
      ),
    );
  }
}

Future<void> deleteEntryWithUndo(
  BuildContext context,
  WidgetRef ref,
  Entry entry,
) async {
  final db = ref.read(storeProvider);
  final l = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  await db.deleteEntry(entry.id);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l.entryDeleted),
        persist: false,
        action: SnackBarAction(
          label: l.undo,
          onPressed: () => db.putEntry(entry),
        ),
      ),
    );
}
