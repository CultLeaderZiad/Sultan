import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/format.dart';
import '../../core/money.dart';
import '../../core/widgets.dart';
import '../../data/database.dart';
import '../../data/providers.dart';

class BudgetsTab extends ConsumerWidget {
  const BudgetsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formatProvider);
    final now = ref.watch(nowProvider);
    final limits = {
      for (final b in ref.watch(budgetsProvider).value ?? const <Budget>[])
        b.category: b.limit,
    };
    final set = Category.expenses.where(limits.containsKey).toList();
    final unset = Category.expenses.where((c) => !limits.containsKey(c));

    return PageBody(
      children: [
        SectionTitle(f.month(now)),
        TileGroup(
          children: [
            for (final c in set) _BudgetRow(c, limits[c]!),
            for (final c in unset)
              ListTile(
                onTap: () => _edit(context, ref, c, null),
                leading: Icon(c.icon, color: context.glaze.muted),
                title: Text(c.label(l), style: context.text.bodyLarge),
                trailing: Text(l.noLimit, style: context.text.bodySmall),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Text(l.budgetsHint, style: context.text.bodySmall),
        ),
      ],
    );
  }
}

Future<void> _edit(
  BuildContext context,
  WidgetRef ref,
  Category category,
  Money? limit,
) => showFormSheet(
  context,
  title: context.l10n.budgetFor(category.label(context.l10n)),
  child: _BudgetForm(category: category, limit: limit),
);

class _BudgetRow extends ConsumerWidget {
  const _BudgetRow(this.category, this.limit);
  final Category category;
  final Money limit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final g = context.glaze;
    final f = ref.watch(formatProvider);
    final spent = ref
        .watch(ledgerProvider)
        .spentOn(category, ref.watch(nowProvider));
    final left = limit - spent;
    return InkWell(
      onTap: () => _edit(context, ref, category, limit),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                StarIcon(category.icon, color: left.isNegative ? g.bole : null),
                const SizedBox(width: 12),
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Text(category.label(l), style: context.text.bodyLarge),
                      Text(
                        left.isNegative
                            ? l.overAmount(f.money(-left))
                            : l.leftAmount(f.money(left)),
                        style: context.text.titleSmall!.copyWith(
                          color: left.isNegative ? g.bole : g.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ProgressBar(spent.ratioOf(limit), warn: true),
            const SizedBox(height: 6),
            Text(
              l.ofAmount(f.number(spent), f.money(limit)),
              style: context.text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _BudgetForm extends ConsumerStatefulWidget {
  const _BudgetForm({required this.category, this.limit});
  final Category category;
  final Money? limit;

  @override
  ConsumerState<_BudgetForm> createState() => _BudgetFormState();
}

class _BudgetFormState extends ConsumerState<_BudgetForm> {
  final _form = GlobalKey<FormState>();
  late final _limit = TextEditingController(
    text: ref
        .read(formatProvider)
        .editable((widget.limit ?? Money.zero).toDouble()),
  );

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MoneyField(
            controller: _limit,
            label: l.amount,
            suffix: ref.watch(formatProvider).symbol,
            allowZero: true,
            autofocus: true,
            large: true,
            helper: widget.limit == null ? null : l.budgetZeroHint,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () async {
              if (!_form.currentState!.validate()) return;
              await ref
                  .read(storeProvider)
                  .setBudget(
                    widget.category,
                    Money.tryParse(_limit.text) ?? Money.zero,
                  );
              if (context.mounted) Navigator.pop(context);
            },
            child: Text(l.save),
          ),
        ],
      ),
    );
  }
}
