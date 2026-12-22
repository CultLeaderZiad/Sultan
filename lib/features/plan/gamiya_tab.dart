import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/dates.dart';
import '../../core/format.dart';
import '../../core/khatam.dart';
import '../../core/money.dart';
import '../../core/widgets.dart';
import '../../data/database.dart';
import '../../data/ledger.dart';
import '../../data/providers.dart';
import '../../data/store.dart';

class GamiyaTab extends ConsumerWidget {
  const GamiyaTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final loaded = ref.watch(gamiyatProvider).hasValue;
    final statuses = ref.watch(gamiyaStatusesProvider);
    void add() =>
        showFormSheet(context, title: l.newGamiya, child: const _GamiyaForm());
    return PageBody(
      children: [
        const SizedBox(height: 16),
        if (loaded && statuses.isEmpty)
          EmptyState(
            title: l.noGamiyat,
            hint: l.noGamiyatHint,
            action: FilledButton(onPressed: add, child: Text(l.newGamiya)),
          )
        else if (loaded) ...[
          for (final s in statuses)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _GamiyaCard(s),
            ),
          OutlinedButton.icon(
            onPressed: add,
            icon: const Icon(Icons.add),
            label: Text(l.newGamiya),
          ),
        ],
      ],
    );
  }
}

class _GamiyaCard extends ConsumerWidget {
  const _GamiyaCard(this.status);
  final GamiyaStatus status;

  Future<void> _record(WidgetRef ref, EntryKind kind) => ref
      .read(storeProvider)
      .putEntry(
        newEntry(
          kind: kind,
          amount: kind == EntryKind.setAside ? status.gamiya.share : status.pot,
          category: Category.gamiya,
          date: DateTime.now(),
          note: status.gamiya.name,
          gamiyaId: status.gamiya.id,
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final g = context.glaze;
    final f = ref.watch(formatProvider);
    final gamiya = status.gamiya;
    final next = status.nextPayment;

    return TileGroup(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 4, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(gamiya.name, style: context.text.titleMedium),
                  ),
                  IconButton(
                    tooltip: l.delete,
                    color: g.muted,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      final ok = await confirm(
                        context,
                        title: '${l.delete}: ${gamiya.name}',
                        body: l.deleteGamiyaBody,
                        action: l.delete,
                        destructive: true,
                      );
                      if (ok) {
                        await ref.read(storeProvider).deleteGamiya(gamiya.id);
                      }
                    },
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      status.received ? l.collected : l.pot,
                      style: context.text.bodySmall,
                    ),
                    Headline(
                      status.pot,
                      format: f,
                      size: 28,
                      color: g.ink,
                      symbolColor: g.muted,
                    ),
                    Text(
                      f.fullDate(status.payoutDate),
                      style: context.text.bodyMedium,
                    ),
                    const SizedBox(height: 14),
                    _Rounds(status),
                    const SizedBox(height: 10),
                    Text(
                      l.paidRounds(status.paidRounds, gamiya.members),
                      style: context.text.bodyMedium,
                    ),
                    Text(
                      next == null
                          ? (status.finished ? l.finished : '')
                          : status.isOverdue
                          ? l.overduePayment(f.day(next))
                          : l.nextPayment(f.day(next)),
                      style: context.text.bodySmall!.copyWith(
                        color: status.isOverdue ? g.bole : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (next != null)
                          FilledButton.tonal(
                            onPressed: () => _record(ref, EntryKind.setAside),
                            child: Text(l.payShare),
                          ),
                        if (status.canCollect)
                          FilledButton(
                            onPressed: () => _record(ref, EntryKind.release),
                            child: Text(l.collectPot),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One star per round: filled when paid, ringed on your own turn.
class _Rounds extends StatelessWidget {
  const _Rounds(this.status);
  final GamiyaStatus status;

  @override
  Widget build(BuildContext context) {
    final g = context.glaze;
    return ExcludeSemantics(
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: [
          for (var r = 1; r <= status.gamiya.members; r++)
            KhatamStar(
              size: r == status.gamiya.myTurn ? 26 : 22,
              color: r <= status.paidRounds ? g.turquoise : g.muted,
              filled: r <= status.paidRounds,
              ring: r == status.gamiya.myTurn ? g.cobalt : null,
            ),
        ],
      ),
    );
  }
}

class _GamiyaForm extends ConsumerStatefulWidget {
  const _GamiyaForm();

  @override
  ConsumerState<_GamiyaForm> createState() => _GamiyaFormState();
}

class _GamiyaFormState extends ConsumerState<_GamiyaForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _share = TextEditingController();
  final _members = TextEditingController(text: '10');
  final _turn = TextEditingController(text: '1');
  var _start = dateOnly(DateTime.now());
  var _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _share, _members, _turn]) {
      c.dispose();
    }
    super.dispose();
  }

  static int? _int(String text) => int.tryParse(normalizeDigits(text));

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    _saving = true;
    final db = ref.read(storeProvider);
    await db.putGamiya(
      Gamiya(
        id: newId(),
        name: _name.text.trim(),
        share: Money.tryParse(_share.text)!,
        members: _int(_members.text)!,
        myTurn: _int(_turn.text)!,
        startDate: _start,
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  Widget _count(
    TextEditingController controller,
    String label,
    String? Function(int?) validate,
  ) => Expanded(
    child: TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩۰-۹]')),
      ],
      decoration: InputDecoration(labelText: label),
      validator: (v) => validate(_int(v!)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formatProvider);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _name,
            autofocus: true,
            maxLength: 40,
            decoration: InputDecoration(
              labelText: l.nameField,
              counterText: '',
            ),
            validator: (v) => v!.trim().isEmpty ? l.nameRequired : null,
          ),
          const SizedBox(height: 12),
          MoneyField(controller: _share, label: l.share, suffix: f.symbol),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _count(
                _members,
                l.members,
                (n) => n == null || n < 2 || n > 60 ? l.membersRange : null,
              ),
              const SizedBox(width: 12),
              _count(
                _turn,
                l.myTurn,
                (n) => n == null || n < 1 || n > (_int(_members.text) ?? 0)
                    ? l.turnRange
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 12),
          DateField(
            label: l.startDate,
            value: _start,
            text: f.fullDate(_start),
            onChanged: (d) => setState(() => _start = d),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _save, child: Text(l.save)),
        ],
      ),
    );
  }
}
