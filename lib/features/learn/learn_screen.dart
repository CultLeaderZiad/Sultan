import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/format.dart';
import '../../core/widgets.dart';
import '../../data/providers.dart';
import 'guide.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.learn),
          bottom: TabBar(
            labelStyle: context.text.labelLarge,
            unselectedLabelStyle: context.text.labelLarge,
            tabs: [
              Tab(text: l.learnMoney),
              Tab(text: l.learnEarn),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_Guide(moneyGuide), _Guide(earnGuide)],
        ),
      ),
    );
  }
}

class _Guide extends ConsumerWidget {
  const _Guide(this.items);
  final List<GuideItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final arabic = ref.watch(settingsProvider.select((s) => s.arabic));
    return PageBody(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 12),
          child: Text(l.learnDisclaimer, style: context.text.bodySmall),
        ),
        TileGroup(
          children: [
            for (final item in items)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      arabic ? item.titleAr : item.titleEn,
                      style: context.text.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    _VerdictLabel(item.verdict),
                    const SizedBox(height: 8),
                    Text(
                      arabic ? item.bodyAr : item.bodyEn,
                      style: context.text.bodyMedium,
                    ),
                    if (item.sourceAr != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        l.source(arabic ? item.sourceAr! : item.sourceEn!),
                        style: context.text.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _VerdictLabel extends StatelessWidget {
  const _VerdictLabel(this.verdict);
  final Verdict verdict;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final g = context.glaze;
    final (icon, text, color) = switch (verdict) {
      Verdict.ok => (Icons.check_circle_outline, l.verdictOk, g.turquoiseInk),
      Verdict.conditions => (Icons.rule, l.verdictConditions, g.cobalt),
      Verdict.disputed => (Icons.balance, l.verdictDisputed, g.muted),
      Verdict.avoid => (Icons.block, l.verdictAvoid, g.bole),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: context.text.labelMedium!.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
