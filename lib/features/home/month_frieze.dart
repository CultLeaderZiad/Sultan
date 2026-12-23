import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/dates.dart';
import '../../core/format.dart';
import '../../core/khatam.dart';
import '../../data/providers.dart';

/// The month as rows of tiles: one numbered star per day. Days inside an even
/// daily share of the month's money stay pale; days over it are solid.
class MonthFrieze extends ConsumerWidget {
  const MonthFrieze({super.key});

  static const _perRow = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final g = context.glaze;
    final f = ref.watch(formatProvider);
    final now = ref.watch(nowProvider);
    final spent = ref.watch(ledgerProvider).dailySpending(now);
    final limit = ref.watch(ledgerProvider).evenDailyShare(now);

    final within = (g.turquoise.withValues(alpha: .2), true, g.ink);
    final over = (g.bole, true, g.surface);
    final ahead = (g.muted.withValues(alpha: .45), false, g.muted);

    Widget day(int day, double size) {
      final amount = spent[day - 1];
      final isAhead = day > now.day;
      final (color, filled, ink) = isAhead
          ? ahead
          : amount > limit
          ? over
          : within;
      final tile = Stack(
        alignment: Alignment.center,
        children: [
          KhatamStar(
            size: size,
            color: color,
            filled: filled,
            ring: day == now.day ? g.cobalt : null,
          ),
          SizedBox(
            width: size * .5,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$day',
                style: context.text.labelSmall!.copyWith(color: ink),
              ),
            ),
          ),
        ],
      );
      if (isAhead) return ExcludeSemantics(child: tile);
      return Tooltip(
        message: l.friezeDay(f.money(amount), day),
        triggerMode: TooltipTriggerMode.tap,
        child: ExcludeSemantics(child: tile),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        final cell = box.maxWidth / _perRow;
        final size = cell.clamp(0.0, 48.0);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              children: [
                for (var d = 1; d <= daysInMonth(now); d++)
                  SizedBox(
                    width: cell,
                    child: Center(child: day(d, size)),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                for (final ((color, filled, _), text) in [
                  (within, l.friezeWithin),
                  (over, l.friezeOver),
                  (ahead, l.friezeAhead),
                ])
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      KhatamStar(size: 16, color: color, filled: filled),
                      const SizedBox(width: 6),
                      Text(text, style: context.text.bodySmall),
                    ],
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
