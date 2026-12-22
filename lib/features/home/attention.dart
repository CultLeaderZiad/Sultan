import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/format.dart';
import '../../core/money.dart';
import '../../core/widgets.dart';
import '../../data/database.dart';
import '../../data/ledger.dart';
import '../../data/providers.dart';
import '../../data/store.dart';

/// Something the user should act on, most urgent kinds first.
sealed class Attention {
  const Attention();
}

class PurifyDue extends Attention {
  const PurifyDue(this.amount);
  final Money amount;
}

class GamiyaPayment extends Attention {
  const GamiyaPayment(this.status);
  final GamiyaStatus status;
}

class GamiyaPayout extends Attention {
  const GamiyaPayout(this.status);
  final GamiyaStatus status;
}

class BudgetWarning extends Attention {
  const BudgetWarning(this.category, this.left);
  final Category category;
  final Money left;
}

class ZakatSoon extends Attention {
  const ZakatSoon(this.days);
  final int days;
}

final attentionProvider = Provider<List<Attention>>((ref) {
  final ledger = ref.watch(ledgerProvider);
  final now = ref.watch(nowProvider);
  final gamiyat = ref.watch(gamiyaStatusesProvider);
  final budgets = ref.watch(budgetsProvider).value ?? const <Budget>[];
  final hawl = ref.watch(hawlProvider);
  final belowNisab = ref.watch(zakatResultProvider)?.reachesNisab == false;
  return [
    if (ledger.toPurify.isPositive) PurifyDue(ledger.toPurify),
    for (final s in gamiyat)
      if (s.canCollect) GamiyaPayout(s),
    for (final s in gamiyat)
      if (s.dueThisMonth.isPositive) GamiyaPayment(s),
    if (hawl != null && hawl.daysLeft <= 30 && !belowNisab)
      ZakatSoon(hawl.daysLeft),
    for (final b in budgets)
      if (ledger.spentOn(b.category, now).ratioOf(b.limit) >= .85)
        BudgetWarning(b.category, b.limit - ledger.spentOn(b.category, now)),
  ];
});

class AttentionTile extends ConsumerWidget {
  const AttentionTile(this.item, {super.key});
  final Attention item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final g = context.glaze;
    final f = ref.watch(formatProvider);

    final (icon, text, urgent, onTap) = switch (item) {
      PurifyDue(:final amount) => (
        Icons.water_drop_outlined,
        l.purifyTitle(f.money(amount)),
        false,
        () => _purify(context, ref, amount),
      ),
      GamiyaPayment(:final status) => (
        Icons.groups_outlined,
        l.gamiyaDue(f.money(status.dueThisMonth), status.gamiya.name),
        status.isOverdue,
        () => context.go('/plan'),
      ),
      GamiyaPayout(:final status) => (
        Icons.groups_outlined,
        l.gamiyaCollect(f.money(status.pot), status.gamiya.name),
        false,
        () => context.go('/plan'),
      ),
      ZakatSoon(:final days) => (
        Icons.volunteer_activism_outlined,
        l.zakatSoon(days),
        days == 0,
        () => context.go('/zakat'),
      ),
      BudgetWarning(:final category, :final left) => (
        category.icon,
        left.isNegative
            ? l.budgetOver(f.money(-left), category.label(l))
            : l.budgetNear(f.money(left), category.label(l)),
        left.isNegative,
        () => context.go('/plan'),
      ),
    };
    return ListTile(
      onTap: onTap,
      leading: StarIcon(icon, color: urgent ? g.bole : g.turquoiseInk),
      title: Text(text, style: context.text.bodyMedium),
      trailing: Icon(Icons.chevron_right, color: g.muted, size: 20),
    );
  }

  Future<void> _purify(BuildContext context, WidgetRef ref, Money total) async {
    final l = context.l10n;
    final amount = ref.read(formatProvider).money(total);
    final ok = await confirm(
      context,
      title: l.purifyTitle(amount),
      body: l.purifyBody(amount),
      action: l.purifyAction,
    );
    if (!ok) return;
    await ref
        .read(storeProvider)
        .purify(
          ref.read(ledgerProvider).doubtful,
          newEntry(
            kind: EntryKind.expense,
            amount: total,
            category: Category.charity,
            date: DateTime.now(),
            note: l.purifyNote,
          ),
        );
    if (context.mounted) notify(context, l.purifyDone);
  }
}
