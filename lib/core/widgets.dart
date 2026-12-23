import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../data/database.dart';
import '../l10n/app_localizations.dart';
import 'format.dart';
import 'khatam.dart';
import 'money.dart';

/// Keeps content readable on tablets and in the browser.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children, this.bottom = 32});

  final List<Widget> children;
  final double bottom;

  @override
  Widget build(BuildContext context) => ListView(
    padding: EdgeInsets.only(bottom: bottom),
    children: [
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    ],
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 28, bottom: 10),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: context.text.titleMedium),
        ),
        ?action,
      ],
    ),
  );
}

/// An icon on a pale star, so lists share the tile motif.
class StarIcon extends StatelessWidget {
  const StarIcon(this.icon, {super.key, this.color});

  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? context.glaze.cobalt;
    return SizedBox.square(
      dimension: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          KhatamStar(
            size: 50,
            color: tint.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark
                  ? .26
                  : .13,
            ),
          ),
          Icon(icon, size: 20, color: color ?? context.glaze.ink),
        ],
      ),
    );
  }
}

/// A screen's main figure: a big number with a smaller currency, on one line
/// at any length.
class Headline extends StatelessWidget {
  const Headline(
    this.amount, {
    super.key,
    required this.format,
    this.size = 40,
    this.color = Glaze.onPanel,
    this.symbolColor = Glaze.onPanelMuted,
  });

  final Money amount;
  final Format format;
  final double size;
  final Color color;
  final Color symbolColor;

  @override
  Widget build(BuildContext context) => Semantics(
    label: format.money(amount),
    excludeSemantics: true,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            format.number(amount),
            softWrap: false,
            style: context.text.displayLarge!.copyWith(
              fontSize: size,
              color: color,
            ),
          ),
          SizedBox(width: size * .16),
          Text(
            format.symbol,
            softWrap: false,
            style: context.text.titleLarge!.copyWith(
              fontSize: size * .34 < 16 ? 16 : size * .34,
              color: symbolColor,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Keeps deleting one step away, so it never competes with the main action.
class DeleteMenu extends StatelessWidget {
  const DeleteMenu({super.key, required this.onDelete});
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => PopupMenuButton<void>(
    tooltip: context.l10n.options,
    icon: Icon(Icons.more_vert, color: context.glaze.muted),
    itemBuilder: (context) => [
      PopupMenuItem(
        onTap: onDelete,
        child: Text(
          context.l10n.delete,
          style: context.text.bodyLarge!.copyWith(color: context.glaze.bole),
        ),
      ),
    ],
  );
}

/// Rows on one white tile, separated by hairlines.
class TileGroup extends StatelessWidget {
  const TileGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: context.glaze.surface,
    borderRadius: BorderRadius.circular(14),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const Divider(indent: 16, endIndent: 16),
          child,
        ],
      ],
    ),
  );
}

/// The cobalt panel with a khatam lattice, for a screen's main figure.
class TilePanel extends StatelessWidget {
  const TilePanel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: context.glaze.panel,
    borderRadius: BorderRadius.circular(14),
    clipBehavior: Clip.antiAlias,
    child: CustomPaint(
      painter: KhatamLattice(color: Colors.white.withValues(alpha: .08)),
      child: Padding(padding: const EdgeInsets.all(20), child: child),
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, this.hint, this.action});

  final String title;
  final String? hint;
  final Widget? action;

  @override
  Widget build(BuildContext context) => TileGroup(
    children: [
      Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final filled in [true, false, false])
                  Padding(
                    padding: const EdgeInsets.all(4),
                    child: KhatamStar(
                      size: 22,
                      color: context.glaze.turquoise,
                      filled: filled,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: context.text.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (hint != null) ...[
              const SizedBox(height: 4),
              Text(
                hint!,
                style: context.text.bodyMedium!.copyWith(
                  color: context.glaze.muted,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    ],
  );
}

/// A progress bar that turns red, with its label, past 100%.
class ProgressBar extends StatelessWidget {
  const ProgressBar(this.value, {super.key, this.warn = false});

  final double value;

  /// Whether passing 100% is bad. Reaching a goal isn't; a budget is.
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final g = context.glaze;
    return LinearProgressIndicator(
      value: value.clamp(0, 1),
      minHeight: 8,
      borderRadius: BorderRadius.circular(4),
      backgroundColor: g.line,
      color: warn && value > 1 ? g.bole : g.turquoise,
    );
  }
}

/// A money input that accepts Arabic and Latin digits.
class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.controller,
    required this.label,
    required this.suffix,
    this.allowZero = false,
    this.autofocus = false,
    this.helper,
    this.validator,
    this.onChanged,
    this.large = false,
  });

  final TextEditingController controller;
  final String label;
  final String suffix;
  final bool allowZero;
  final bool autofocus;
  final String? helper;
  final String? Function(Money)? validator;
  final ValueChanged<String>? onChanged;
  final bool large;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    autofocus: autofocus,
    onChanged: onChanged,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [
      FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩۰-۹.,٫٬]')),
    ],
    style: large ? context.text.headlineMedium : context.text.bodyLarge,
    decoration: InputDecoration(
      labelText: label,
      suffixText: suffix,
      helperText: helper,
    ),
    validator: (text) {
      final money = (text ?? '').trim().isEmpty && allowZero
          ? Money.zero
          : Money.tryParse(text ?? '');
      if (money == null || (!allowZero && money.isZero)) {
        return allowZero
            ? context.l10n.invalidNumber
            : context.l10n.invalidAmount;
      }
      return validator?.call(money);
    },
  );
}

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.text,
    required this.onChanged,
    this.first,
    this.last,
  });

  final String label;
  final DateTime? value;
  final String text;
  final ValueChanged<DateTime> onChanged;
  final DateTime? first;
  final DateTime? last;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: () async {
      final now = DateTime.now();
      final from = first ?? DateTime(2000);
      final to = last ?? DateTime(now.year + 30);
      var initial = value ?? now;
      if (initial.isBefore(from)) initial = from;
      if (initial.isAfter(to)) initial = to;
      final picked = await showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: from,
        lastDate: to,
      );
      if (picked != null) onChanged(picked);
    },
    child: InputDecorator(
      isEmpty: text.isEmpty,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.calendar_today_outlined, size: 20),
      ),
      child: text.isEmpty ? null : Text(text, style: context.text.bodyLarge),
    ),
  );
}

/// A bottom sheet with a title that stays above the keyboard.
Future<T?> showFormSheet<T>(
  BuildContext context, {
  required String title,
  required Widget child,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  useRootNavigator: true,
  builder: (context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: context.text.titleLarge),
          const SizedBox(height: 16),
          child,
        ],
      ),
    ),
  ),
);

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  bool destructive = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: context.glaze.bole,
                    foregroundColor: context.glaze.surface,
                  )
                : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

void notify(BuildContext context, String message, {SnackBarAction? action}) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: action,
          persist: false,
          duration: const Duration(seconds: 4),
        ),
      );

extension CategoryX on Category {
  IconData get icon => switch (this) {
    Category.food => Icons.restaurant_outlined,
    Category.home => Icons.home_outlined,
    Category.transport => Icons.directions_bus_outlined,
    Category.bills => Icons.receipt_long_outlined,
    Category.health => Icons.favorite_outline,
    Category.education => Icons.school_outlined,
    Category.family => Icons.people_outline,
    Category.shopping => Icons.shopping_bag_outlined,
    Category.outings => Icons.local_cafe_outlined,
    Category.charity => Icons.volunteer_activism_outlined,
    Category.salary => Icons.account_balance_wallet_outlined,
    Category.freelance => Icons.laptop_mac_outlined,
    Category.business => Icons.storefront_outlined,
    Category.gift => Icons.card_giftcard_outlined,
    Category.goal => Icons.flag_outlined,
    Category.gamiya => Icons.groups_outlined,
    Category.otherExpense || Category.otherIncome => Icons.more_horiz,
  };

  String label(AppLocalizations l) => switch (this) {
    Category.food => l.catFood,
    Category.home => l.catHome,
    Category.transport => l.catTransport,
    Category.bills => l.catBills,
    Category.health => l.catHealth,
    Category.education => l.catEducation,
    Category.family => l.catFamily,
    Category.shopping => l.catShopping,
    Category.outings => l.catOutings,
    Category.charity => l.catCharity,
    Category.salary => l.catSalary,
    Category.freelance => l.catFreelance,
    Category.business => l.catBusiness,
    Category.gift => l.catGift,
    Category.goal => l.catGoal,
    Category.gamiya => l.catGamiya,
    Category.otherExpense || Category.otherIncome => l.catOther,
  };
}
