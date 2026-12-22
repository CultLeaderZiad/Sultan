import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/dates.dart';
import '../../core/format.dart';
import '../../core/khatam.dart';
import '../../data/providers.dart';

/// The month as a band of tiles: one star per day, coloured by whether that
/// day's spending stayed inside an even daily share of the month's money.
class MonthFrieze extends ConsumerWidget {
  const MonthFrieze({super.key});

  static const _perRow = 16;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formatProvider);
    final now = ref.watch(nowProvider);
    final spent = ref.watch(ledgerProvider).dailySpending(now);
    final limit = ref.watch(ledgerProvider).evenDailyShare(now);
    final faint = Colors.white.withValues(alpha: .38);

    Widget star(int day, double size) {
      final amount = spent[day - 1];
      final ahead = day > now.day;
      final over = amount > limit;
      final color = ahead
          ? faint
          : over
          ? Glaze.panelBole
          : Glaze.panelTurquoise;
      final label = l.friezeDay(f.money(amount), day);
      final image = KhatamStar(
        size: size,
        color: color,
        filled: !ahead,
        ring: day == now.day ? Glaze.onPanel : null,
      );
      if (ahead) return ExcludeSemantics(child: image);
      return Tooltip(
        message: label,
        triggerMode: TooltipTriggerMode.tap,
        child: image,
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        final size = (box.maxWidth / _perRow).clamp(14.0, 34.0);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              runSpacing: 4,
              children: [
                for (var d = 1; d <= daysInMonth(now); d++) star(d, size),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                for (final (color, filled, text) in [
                  (Glaze.panelTurquoise, true, l.friezeWithin),
                  (Glaze.panelBole, true, l.friezeOver),
                  (faint, false, l.friezeAhead),
                ])
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      KhatamStar(size: 14, color: color, filled: filled),
                      const SizedBox(width: 6),
                      Text(
                        text,
                        style: context.text.labelSmall!.copyWith(
                          color: Glaze.onPanelMuted,
                        ),
                      ),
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
