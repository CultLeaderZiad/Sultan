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
import '../../data/providers.dart';
import '../../data/store.dart';

class GoalsTab extends ConsumerWidget {
  const GoalsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final goals = ref.watch(goalsProvider).value;
    void add() =>
        showFormSheet(context, title: l.newGoal, child: const _GoalForm());
    return PageBody(
      children: [
        const SizedBox(height: 16),
        if (goals != null && goals.isEmpty)
          EmptyState(
            title: l.noGoals,
            hint: l.noGoalsHint,
            action: FilledButton(onPressed: add, child: Text(l.newGoal)),
          )
        else if (goals != null) ...[
          for (final goal in goals)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _GoalCard(goal),
            ),
          OutlinedButton.icon(
            onPressed: add,
            icon: const Icon(Icons.add),
            label: Text(l.newGoal),
          ),
        ],
      ],
    );
  }
}

/// What to put aside each month to reach [target] by [deadline].
Money monthlyShare(Money remaining, DateTime now, DateTime deadline) {
  final months = (deadline.year - now.year) * 12 + deadline.month - now.month;
  return remaining.dividedBy(months < 1 ? 1 : months);
}

/// The next time this Hijri day comes round, strictly after [today].
DateTime nextHijri(DateTime today, int month, int day) {
  final year = HijriDate.fromGregorian(today).year;
  final date = HijriDate(year, month, day).toGregorian();
  return date.isAfter(today)
      ? date
      : HijriDate(year + 1, month, day).toGregorian();
}

class _GoalCard extends ConsumerWidget {
  const _GoalCard(this.goal);
  final Goal goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formatProvider);
    final now = ref.watch(nowProvider);
    final saved = ref.watch(ledgerProvider).savedInGoal(goal.id);
    final reached = saved >= goal.target;
    final deadline = goal.deadline;

    void move(EntryKind kind) => showFormSheet(
      context,
      title: kind == EntryKind.setAside ? l.deposit : l.withdraw,
      child: _MoveForm(goal: goal, saved: saved, kind: kind),
    );

    return TileGroup(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 4, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(goal.name, style: context.text.titleMedium),
                  ),
                  DeleteMenu(
                    onDelete: () async {
                      final ok = await confirm(
                        context,
                        title: '${l.delete}: ${goal.name}',
                        body: l.deleteGoalBody,
                        action: l.delete,
                        destructive: true,
                      );
                      if (ok) await ref.read(storeProvider).deleteGoal(goal.id);
                    },
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        KhatamProgress(saved.ratioOf(goal.target), size: 104),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Headline(
                                saved,
                                format: f,
                                size: 26,
                                color: context.glaze.ink,
                                symbolColor: context.glaze.muted,
                              ),
                              Text(
                                l.goalOutOf(f.money(goal.target)),
                                style: context.text.bodyMedium,
                              ),
                              if (reached || deadline != null)
                                Text(
                                  reached
                                      ? l.goalReached
                                      : l.goalPerMonth(
                                          f.money(
                                            monthlyShare(
                                              goal.target - saved,
                                              now,
                                              deadline!,
                                            ),
                                          ),
                                        ),
                                  style: context.text.bodySmall!.copyWith(
                                    color: reached
                                        ? context.glaze.turquoiseInk
                                        : null,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.tonal(
                          style: quietButton(context),
                          onPressed: () => move(EntryKind.setAside),
                          child: Text(l.deposit),
                        ),
                        if (saved.isPositive)
                          OutlinedButton(
                            onPressed: () => move(EntryKind.release),
                            child: Text(l.withdraw),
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

class _MoveForm extends ConsumerStatefulWidget {
  const _MoveForm({
    required this.goal,
    required this.saved,
    required this.kind,
  });
  final Goal goal;
  final Money saved;
  final EntryKind kind;

  @override
  ConsumerState<_MoveForm> createState() => _MoveFormState();
}

class _MoveFormState extends ConsumerState<_MoveForm> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  var _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    _saving = true;
    final amount = Money.tryParse(_amount.text)!;
    await ref
        .read(storeProvider)
        .putEntry(
          newEntry(
            kind: widget.kind,
            amount: amount,
            category: Category.goal,
            date: DateTime.now(),
            note: widget.goal.name,
            goalId: widget.goal.id,
          ),
        );
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    final reached =
        widget.kind == EntryKind.setAside &&
        widget.saved < widget.goal.target &&
        widget.saved + amount >= widget.goal.target;
    if (reached) notify(context, context.l10n.goalReached);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formatProvider);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MoneyField(
            controller: _amount,
            label: l.amount,
            suffix: f.symbol,
            autofocus: true,
            large: true,
            validator: (m) =>
                widget.kind == EntryKind.release && m > widget.saved
                ? l.withdrawTooMuch(f.money(widget.saved))
                : null,
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _save, child: Text(l.save)),
        ],
      ),
    );
  }
}

class _GoalForm extends ConsumerStatefulWidget {
  const _GoalForm();

  @override
  ConsumerState<_GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends ConsumerState<_GoalForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _target = TextEditingController();
  DateTime? _deadline;
  var _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    _saving = true;
    final db = ref.read(storeProvider);
    await db.putGoal(
      Goal(
        id: newId(),
        name: _name.text.trim(),
        target: Money.tryParse(_target.text)!,
        deadline: _deadline,
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formatProvider);
    final today = dateOnly(DateTime.now());
    final seasons = [
      (l.seasonRamadan, nextHijri(today, 9, 1)),
      (l.seasonFitr, nextHijri(today, 10, 1)),
      (l.seasonAdha, nextHijri(today, 12, 10)),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.goalIdeas, style: context.text.titleSmall),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: [
              for (final (name, date) in seasons)
                ActionChip(
                  avatar: Icon(
                    Icons.nightlight_outlined,
                    color: context.glaze.turquoiseInk,
                  ),
                  label: Text(name),
                  onPressed: () => setState(() {
                    _name.text = name;
                    _deadline = date;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 12),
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
          MoneyField(
            controller: _target,
            label: l.goalTarget,
            suffix: f.symbol,
          ),
          const SizedBox(height: 12),
          DateField(
            label: l.goalDeadline,
            value: _deadline,
            text: _deadline == null ? '' : f.fullDate(_deadline!),
            first: today,
            onChanged: (d) => setState(() => _deadline = d),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _save, child: Text(l.save)),
        ],
      ),
    );
  }
}
