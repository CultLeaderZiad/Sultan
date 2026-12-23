import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/theme.dart';
import '../../core/dates.dart';
import '../../core/format.dart';
import '../../core/khatam.dart';
import '../../core/widgets.dart';
import '../../data/database.dart';
import '../../data/ledger.dart';
import '../../data/providers.dart';
import '../home/day_star.dart';

/// A month in days and percentages, safe to show to other people.
class Recap {
  Recap(Ledger ledger, this.month, DateTime now)
    : days = sameMonth(month, now) ? now.day : daysInMonth(month),
      hasIncome = ledger.totalFor(EntryKind.income, month).isPositive {
    final limit = ledger.evenDailyShare(month);
    daysWithin = ledger
        .dailySpending(month)
        .take(days)
        .where((spent) => spent <= limit)
        .length;
    savedPercent = _percent(
      ledger
          .totalFor(EntryKind.setAside, month)
          .ratioOf(ledger.totalFor(EntryKind.income, month)),
    );
    // Giving stays private, so it is never named on the card.
    final top = ledger
        .spendingByCategory(month)
        .entries
        .where((e) => e.key != Category.charity)
        .firstOrNull;
    topCategory = top?.key;
    // Rounded like the reports screen, so the two agree.
    final share =
        top?.value.ratioOf(ledger.totalFor(EntryKind.expense, month)) ?? 0;
    topPercent = (share * 100).round();
  }

  final DateTime month;

  /// Days of the month so far.
  final int days;
  final bool hasIncome;
  late final int daysWithin;
  late final int savedPercent;
  late final Category? topCategory;
  late final int topPercent;

  static int _percent(double ratio) => (ratio.clamp(0.0, 1.0) * 100).floor();
}

Future<void> showRecap(BuildContext context, DateTime month) => showFormSheet(
  context,
  title: context.l10n.recap,
  child: _RecapSheet(month),
);

class _RecapSheet extends ConsumerStatefulWidget {
  const _RecapSheet(this.month);
  final DateTime month;

  @override
  ConsumerState<_RecapSheet> createState() => _RecapSheetState();
}

class _RecapSheetState extends ConsumerState<_RecapSheet> {
  final _card = GlobalKey();
  final _button = GlobalKey();
  var _sharing = false;

  Future<void> _share() async {
    setState(() => _sharing = true);
    final card =
        _card.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    // iPads anchor the share sheet to the button that opened it.
    final button = _button.currentContext!.findRenderObject()! as RenderBox;
    final origin = button.localToGlobal(Offset.zero) & button.size;
    try {
      final image = await card.toImage(pixelRatio: 3);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(png!.buffer.asUint8List(), mimeType: 'image/png'),
          ],
          fileNameOverrides: const ['sultan-recap.png'],
          sharePositionOrigin: origin,
        ),
      );
    } catch (_) {
      if (mounted) notify(context, context.l10n.shareFailed);
    }
    if (mounted) setState(() => _sharing = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ledger = ref.watch(ledgerProvider);
    final recap = Recap(ledger, widget.month, ref.watch(nowProvider));
    if (!recap.hasIncome) return EmptyState(title: l.recapNeedsIncome);
    final goals = [
      for (final g in ref.watch(goalsProvider).value ?? const <Goal>[])
        ledger.savedInGoal(g.id).ratioOf(g.target).clamp(0.0, 1.0),
    ]..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: RepaintBoundary(
              key: _card,
              child: _RecapCard(
                recap,
                goalPercent: goals.isEmpty ? null : (goals.last * 100).floor(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(l.recapPrivate, style: context.text.bodySmall),
        const SizedBox(height: 16),
        FilledButton.icon(
          key: _button,
          onPressed: _sharing ? null : _share,
          icon: const Icon(Icons.ios_share),
          label: Text(l.recapShare),
        ),
      ],
    );
  }
}

/// Drawn at one size on every phone, because it becomes a picture.
class _RecapCard extends ConsumerWidget {
  const _RecapCard(this.recap, {this.goalPercent});
  final Recap recap;
  final int? goalPercent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formatProvider);
    final top = recap.topCategory;
    final muted = context.text.bodyMedium!.copyWith(color: Glaze.onPanelMuted);

    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        width: 340,
        child: ColoredBox(
          color: Glaze.light.panel,
          child: CustomPaint(
            painter: KhatamLattice(color: Colors.white.withValues(alpha: .08)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.appName,
                          style: context.text.titleLarge!.copyWith(
                            color: Glaze.onPanel,
                          ),
                        ),
                      ),
                      Text(f.month(recap.month), style: muted),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CustomPaint(
                    painter: StarBandPainter(
                      recap.daysWithin / recap.days,
                      Glaze.panelTurquoise,
                      Glaze.light.panel,
                    ),
                    child: SizedBox.square(
                      dimension: 210,
                      child: Center(
                        child: SizedBox(
                          width: 104,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${recap.daysWithin}',
                                style: context.text.displayLarge!.copyWith(
                                  color: Glaze.onPanel,
                                ),
                              ),
                              Text(
                                l.recapDays(recap.days),
                                textAlign: TextAlign.center,
                                style: muted.copyWith(height: 1.3),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final (label, percent) in [
                    (l.recapSaved, recap.savedPercent),
                    if (top != null)
                      (l.recapTop(top.label(l)), recap.topPercent),
                    if (goalPercent != null) (l.recapGoal, goalPercent!),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          Expanded(child: Text(label, style: muted)),
                          Text(
                            '$percent%',
                            style: context.text.titleMedium!.copyWith(
                              color: Glaze.onPanel,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),
                  Text(
                    l.welcomeTitle,
                    style: context.text.titleSmall!.copyWith(
                      color: Glaze.panelTurquoise,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
