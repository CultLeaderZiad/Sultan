import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/theme.dart';
import '../../cloud/session.dart';
import '../../core/format.dart';
import '../../core/money.dart';
import '../../core/widgets.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../prayer/prayer.dart';
import '../reports/recap.dart';
import '../zakat/zakat.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final g = context.glaze;
    final s = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final account = ref.watch(accountProvider).value;
    final chevron = Icon(Icons.chevron_right, color: g.muted, size: 20);

    Widget link(IconData icon, String title, String hint, VoidCallback onTap) =>
        ListTile(
          leading: StarIcon(icon, color: g.turquoiseInk),
          title: Text(title, style: context.text.bodyLarge),
          subtitle: Text(hint),
          trailing: chevron,
          onTap: onTap,
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.navMore)),
      body: PageBody(
        children: [
          TileGroup(
            children: [
              link(
                account == null
                    ? Icons.cloud_outlined
                    : Icons.cloud_done_outlined,
                l.account,
                account == null
                    ? l.accountHint
                    : l.syncedAs('\u2066${account.email}\u2069'),
                () => context.push('/account'),
              ),
            ],
          ),
          SectionTitle(l.tools),
          _ToolGrid([
            _Tool(
              Icons.diamond_outlined,
              l.investments,
              l.investmentsHint,
              () => context.push('/invest'),
            ),
            _Tool(
              Icons.auto_awesome_outlined,
              l.advisor,
              l.advisorHint,
              () => context.push('/advisor'),
            ),
            _Tool(
              Icons.forum_outlined,
              l.community,
              l.communityHint,
              () => context.push('/community'),
            ),
            _Tool(
              Icons.bar_chart,
              l.reports,
              l.reportsHint,
              () => context.push('/reports'),
            ),
            _Tool(
              Icons.menu_book_outlined,
              l.learn,
              l.learnHint,
              () => context.push('/learn'),
            ),
            _Tool(
              Icons.favorite_outline,
              l.sadaqah,
              l.sadaqahHint,
              () => context.push('/sadaqah'),
            ),
            _Tool(
              Icons.auto_graph,
              l.recap,
              l.recapHint,
              () => showRecap(context, ref.read(nowProvider)),
            ),
            Builder(
              builder: (context) => _Tool(
                Icons.ios_share,
                l.exportCsv,
                l.exportHint,
                () => _export(context, ref),
              ),
            ),
          ]),
          SectionTitle(l.settings),
          TileGroup(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l.language, style: context.text.titleSmall),
                    const SizedBox(height: 8),
                    SegmentedButton<bool>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: true, label: Text('العربية')),
                        ButtonSegment(value: false, label: Text('English')),
                      ],
                      selected: {s.arabic},
                      onSelectionChanged: (v) =>
                          notifier.change(s.copyWith(arabic: v.single)),
                    ),
                    const SizedBox(height: 20),
                    Text(l.theme, style: context.text.titleSmall),
                    const SizedBox(height: 8),
                    SegmentedButton<ThemeChoice>(
                      showSelectedIcon: false,
                      segments: [
                        for (final (value, label) in [
                          (ThemeChoice.system, l.themeSystem),
                          (ThemeChoice.light, l.themeLight),
                          (ThemeChoice.dark, l.themeDark),
                        ])
                          ButtonSegment(value: value, label: Text(label)),
                      ],
                      selected: {s.theme},
                      onSelectionChanged: (v) =>
                          notifier.change(s.copyWith(theme: v.single)),
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<Currency>(
                      isExpanded: true,
                      initialValue: s.currency,
                      decoration: InputDecoration(
                        labelText: l.currency,
                        helperText: l.currencyNote,
                      ),
                      items: [
                        for (final c in Currency.values)
                          DropdownMenuItem(
                            value: c,
                            child: Text('${c.code}  ${c.arabicSymbol}'),
                          ),
                      ],
                      onChanged: (c) =>
                          notifier.change(s.copyWith(currency: c)),
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<City>(
                      isExpanded: true,
                      initialValue: s.city,
                      decoration: InputDecoration(labelText: l.city),
                      items: [
                        for (final c in City.values)
                          DropdownMenuItem(
                            value: c,
                            child: Text(s.arabic ? c.ar : c.en),
                          ),
                      ],
                      onChanged: (c) => notifier.change(s.copyWith(city: c)),
                    ),
                  ],
                ),
              ),
              if (account == null)
                ListTile(
                  leading: Icon(Icons.delete_outline, color: g.bole),
                  title: Text(
                    l.eraseAll,
                    style: context.text.bodyLarge!.copyWith(color: g.bole),
                  ),
                  onTap: () => _erase(context, ref),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 0),
            child: Text(l.privacyNote, style: context.text.bodySmall),
          ),
        ],
      ),
    );
  }

  Future<void> _erase(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final ok = await confirm(
      context,
      title: l.eraseAll,
      body: l.eraseBody,
      action: l.erase,
      destructive: true,
    );
    if (!ok) return;
    await ref.read(storeProvider).wipe();
    ref.read(zakatAssetsProvider.notifier).change(const ZakatAssets());
    ref
        .read(settingsProvider.notifier)
        .change(
          ref
              .read(settingsProvider)
              .copyWith(name: '', onboarded: false, demo: false),
        );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    // iPads anchor the share sheet to the row that opened it.
    final box = context.findRenderObject() as RenderBox?;
    final csv = entriesToCsv(
      ref.read(ledgerProvider).entries,
      categoryName: (c) => c.label(l),
    );
    final name =
        'sultan-${DateFormat('yyyy-MM-dd', 'en').format(DateTime.now())}.csv';
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(utf8.encode(csv), mimeType: 'text/csv')],
          fileNameOverrides: [name],
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (_) {
      if (context.mounted) notify(context, l.exportFailed);
    }
  }
}

/// The tools two by two, each pair as tall as its longer text.
class _ToolGrid extends StatelessWidget {
  const _ToolGrid(this.tools);
  final List<Widget> tools;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 10,
    children: [
      for (var i = 0; i < tools.length; i += 2)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              for (final tool in tools.skip(i).take(2)) Expanded(child: tool),
            ],
          ),
        ),
    ],
  );
}

class _Tool extends StatelessWidget {
  const _Tool(this.icon, this.title, this.hint, this.onTap);
  final IconData icon;
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.glaze.surface,
    borderRadius: BorderRadius.circular(14),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StarIcon(icon, color: context.glaze.turquoiseInk),
            const SizedBox(height: 10),
            Text(title, style: context.text.titleSmall),
            const SizedBox(height: 2),
            Text(hint, style: context.text.bodySmall),
          ],
        ),
      ),
    ),
  );
}

/// Starts with a byte order mark so that Excel reads the Arabic correctly.
String entriesToCsv(
  List<Entry> entries, {
  required String Function(Category) categoryName,
}) {
  String cell(String text) {
    // A leading =, +, - or @ would run as a formula in a spreadsheet.
    final safe = RegExp(r'^[=+\-@\t\r]').hasMatch(text) ? "'$text" : text;
    return '"${safe.replaceAll('"', '""')}"';
  }

  final date = DateFormat('yyyy-MM-dd', 'en');
  return [
    '\uFEFFdate,kind,category,amount,note',
    for (final e in entries)
      [
        date.format(e.date),
        e.kind.name,
        cell(categoryName(e.category)),
        (e.amount.milli * e.kind.sign / 1000).toStringAsFixed(3),
        cell(e.note),
      ].join(','),
  ].join('\r\n');
}
