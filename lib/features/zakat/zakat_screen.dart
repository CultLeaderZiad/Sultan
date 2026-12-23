import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/format.dart';
import '../../core/khatam.dart';
import '../../core/money.dart';
import '../../core/widgets.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/store.dart';
import 'zakat.dart';

class ZakatScreen extends ConsumerStatefulWidget {
  const ZakatScreen({super.key});

  @override
  ConsumerState<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends ConsumerState<ZakatScreen> {
  var _loading = false;

  /// Bumped to rebuild the form's text fields after values change elsewhere.
  var _formVersion = 0;

  /// Kinds of wealth on show. The rest wait as chips under the form.
  final _shown = <String>{};

  @override
  void initState() {
    super.initState();
    if (ref.read(metalPricesProvider) == null) {
      Future.microtask(() => _refresh(silent: true));
    }
  }

  Future<void> _refresh({bool silent = false}) async {
    if (!mounted) return;
    setState(() => _loading = true);
    final ok = await ref.read(metalPricesProvider.notifier).refresh();
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (ok) _formVersion++;
    });
    if (!ok && !silent) notify(context, context.l10n.pricesFailed);
  }

  void _fillFromRecords() {
    final ledger = ref.read(ledgerProvider);
    final goals = ref.read(goalsProvider).value ?? const <Goal>[];
    // Money in goals is still yours, so it counts as cash.
    final cash =
        ledger.balance + goals.map((g) => ledger.savedInGoal(g.id)).sum;
    final circles = ref
        .read(gamiyaStatusesProvider)
        .map((s) => s.position)
        .toList();
    final grams = {24: 0.0, 21: 0.0, 18: 0.0};
    var silver = 0.0;
    for (final h in ref.read(holdingsProvider).value ?? const <Holding>[]) {
      if (h.kind == HoldingKind.gold) {
        grams[h.karat ?? 24] = grams[h.karat ?? 24]! + (h.grams ?? 0);
      } else if (h.kind == HoldingKind.silver) {
        silver += h.grams ?? 0;
      }
    }
    final notifier = ref.read(zakatAssetsProvider.notifier);
    notifier.change(
      ref
          .read(zakatAssetsProvider)
          .copyWith(
            cash: cash.isNegative ? Money.zero : cash,
            goldGrams: grams,
            silverGrams: silver,
            owedToMe: circles.where((m) => m.isPositive).sum,
            debtsDue: -circles.where((m) => m.isNegative).sum,
          ),
    );
    setState(() => _formVersion++);
    notify(context, context.l10n.filledFromRecords);
  }

  Future<void> _recordPaid(Money amount) async {
    final l = context.l10n;
    await ref
        .read(storeProvider)
        .putEntry(
          newEntry(
            kind: EntryKind.expense,
            amount: amount,
            category: Category.charity,
            date: DateTime.now(),
            note: l.zakatNote,
          ),
        );
    if (mounted) notify(context, l.zakatRecorded);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formatProvider);
    final assets = ref.watch(zakatAssetsProvider);
    final notifier = ref.read(zakatAssetsProvider.notifier);
    final prices = ref.watch(metalPricesProvider);
    final result = ref.watch(zakatResultProvider);
    final hawl = ref.watch(hawlProvider);

    Widget money(
      String label,
      Money value,
      ValueChanged<Money> set, {
      String? helper,
    }) => _NumberInput(
      key: ValueKey('$label$_formVersion'),
      label: label,
      suffix: f.symbol,
      helper: helper,
      initial: f.editable(value.toDouble()),
      onChanged: set,
    );
    Widget grams(String label, double value, ValueChanged<double> set) =>
        _NumberInput(
          key: ValueKey('$label$_formVersion'),
          label: label,
          suffix: l.grams,
          initial: f.editable(value),
          onChanged: (m) => set(m.toDouble()),
        );

    void setPrice({double? gold, double? silver}) => ref
        .read(metalPricesProvider.notifier)
        .change(
          MetalPrices(
            gold: gold ?? prices?.gold ?? 0,
            silver: silver ?? prices?.silver ?? 0,
          ),
        );

    final wealth = [
      (
        l.cash,
        true,
        money(
          l.cash,
          assets.cash,
          (v) => notifier.change(assets.copyWith(cash: v)),
        ),
      ),
      for (final karat in const [24, 21, 18])
        (
          l.goldKarat(karat),
          (assets.goldGrams[karat] ?? 0) > 0,
          grams(
            l.goldKarat(karat),
            assets.goldGrams[karat] ?? 0,
            (v) => notifier.change(
              assets.copyWith(goldGrams: {...assets.goldGrams, karat: v}),
            ),
          ),
        ),
      (
        l.silver,
        assets.silverGrams > 0,
        grams(
          l.silver,
          assets.silverGrams,
          (v) => notifier.change(assets.copyWith(silverGrams: v)),
        ),
      ),
      (
        l.tradeGoods,
        assets.tradeGoods.isPositive,
        money(
          l.tradeGoods,
          assets.tradeGoods,
          (v) => notifier.change(assets.copyWith(tradeGoods: v)),
        ),
      ),
      (
        l.owedToMe,
        assets.owedToMe.isPositive,
        money(
          l.owedToMe,
          assets.owedToMe,
          (v) => notifier.change(assets.copyWith(owedToMe: v)),
          helper: l.owedHint,
        ),
      ),
      (
        l.debtsDue,
        assets.debtsDue.isPositive,
        money(
          l.debtsDue,
          assets.debtsDue,
          (v) => notifier.change(assets.copyWith(debtsDue: v)),
        ),
      ),
    ];
    // Once shown a field stays, so clearing it does not pull it away.
    _shown.addAll([
      for (final (label, filled, _) in wealth)
        if (filled) label,
    ]);
    _shown.retainAll([for (final (label, _, _) in wealth) label]);

    return Scaffold(
      appBar: AppBar(title: Text(l.navZakat)),
      body: PageBody(
        children: [
          _ResultPanel(
            result: result,
            loading: _loading,
            onRecord: _recordPaid,
          ),
          SectionTitle(l.hawl),
          TileGroup(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (hawl != null) ...[
                      KhatamRing(
                        count: 12,
                        done: hawl.monthsDone,
                        marked: hawl.monthsDone + 1,
                        center: SizedBox(
                          width: 140,
                          child: Text(
                            l.hawlLeft(hawl.daysLeft),
                            textAlign: TextAlign.center,
                            style: context.text.titleMedium,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l.zakatDueOn(
                          '${f.hijri(hawl.dueDate)} (${f.fullDate(hawl.dueDate)})',
                        ),
                        textAlign: TextAlign.center,
                        style: context.text.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                    ],
                    DateField(
                      label: l.hawlStart,
                      value: assets.hawlStart,
                      text: assets.hawlStart == null
                          ? ''
                          : f.fullDate(assets.hawlStart!),
                      last: DateTime.now(),
                      onChanged: (d) =>
                          notifier.change(assets.copyWith(hawlStart: d)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SectionTitle(
            l.yourWealth,
            action: TextButton(
              onPressed: _fillFromRecords,
              child: Text(l.fillFromRecords),
            ),
          ),
          TileGroup(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (label, _, field) in wealth)
                      if (_shown.contains(label))
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: field,
                        ),
                    if (_shown.length < wealth.length) ...[
                      const SizedBox(height: 10),
                      Text(l.addToWealth, style: context.text.titleSmall),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final (label, _, _) in wealth)
                            if (!_shown.contains(label))
                              ActionChip(
                                avatar: Icon(
                                  Icons.add,
                                  color: context.glaze.turquoiseInk,
                                ),
                                label: Text(label),
                                onPressed: () =>
                                    setState(() => _shown.add(label)),
                              ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          SectionTitle(
            l.metalPrices,
            action: TextButton(
              onPressed: _loading ? null : _refresh,
              child: Text(l.updatePrices),
            ),
          ),
          TileGroup(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    money(
                      l.goldPrice24,
                      Money.fromDouble(prices?.gold ?? 0),
                      (v) => setPrice(gold: v.toDouble()),
                    ),
                    const SizedBox(height: 12),
                    money(
                      l.silverPrice,
                      Money.fromDouble(prices?.silver ?? 0),
                      (v) => setPrice(silver: v.toDouble()),
                    ),
                    if (prices != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        prices.fetchedAt == null
                            ? l.pricesManual
                            : '${l.pricesUpdated(f.fullDate(prices.fetchedAt!))}. ${l.pricesNote}',
                        style: context.text.bodySmall,
                      ),
                    ],
                    const SizedBox(height: 20),
                    Text(l.nisabBasis, style: context.text.titleSmall),
                    const SizedBox(height: 8),
                    SegmentedButton<NisabBasis>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: NisabBasis.gold,
                          label: Text(l.nisabGold),
                        ),
                        ButtonSegment(
                          value: NisabBasis.silver,
                          label: Text(l.nisabSilver),
                        ),
                      ],
                      selected: {assets.basis},
                      onSelectionChanged: (s) =>
                          notifier.change(assets.copyWith(basis: s.single)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 0),
            child: Text(l.zakatDisclaimer, style: context.text.bodySmall),
          ),
        ],
      ),
    );
  }
}

class _ResultPanel extends ConsumerWidget {
  const _ResultPanel({
    required this.result,
    required this.loading,
    required this.onRecord,
  });

  final ZakatResult? result;
  final bool loading;
  final ValueChanged<Money> onRecord;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formatProvider);
    final r = result;
    final muted = context.text.bodyMedium!.copyWith(color: Glaze.onPanelMuted);
    final white = context.text.bodyMedium!.copyWith(color: Glaze.onPanel);

    Widget line(String label, Money value) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: muted)),
          Text(f.money(value), style: white),
        ],
      ),
    );

    return TilePanel(
      // Zero prices would make the nisab zero and every total "due".
      child: r == null || !r.nisab.isPositive
          ? Row(
              children: [
                Expanded(
                  child: Text(
                    l.pricesNeeded,
                    style: context.text.titleMedium!.copyWith(
                      color: Glaze.onPanel,
                    ),
                  ),
                ),
                if (loading)
                  const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Glaze.onPanel,
                    ),
                  ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(r.reachesNisab ? l.zakatDue : l.belowNisab, style: white),
                if (r.reachesNisab)
                  Headline(r.due, format: f)
                else
                  Text(
                    l.belowNisabBy(f.money(r.nisab - r.zakatable)),
                    style: context.text.titleLarge!.copyWith(
                      color: Glaze.onPanel,
                    ),
                  ),
                const SizedBox(height: 8),
                line(l.zakatableWealth, r.zakatable),
                line(l.nisab, r.nisab),
                if (r.reachesNisab) ...[
                  const SizedBox(height: 16),
                  FilledButton(
                    // A pale button stands out on the light mode panel; on
                    // charcoal it would glare.
                    style: Theme.of(context).brightness == Brightness.light
                        ? FilledButton.styleFrom(
                            backgroundColor: Glaze.onPanel,
                            foregroundColor: Glaze.light.panel,
                          )
                        : null,
                    onPressed: () => onRecord(r.due),
                    child: Text(l.recordZakat),
                  ),
                ],
              ],
            ),
    );
  }
}

/// A number field that saves as you type and ignores text it cannot parse.
class _NumberInput extends StatefulWidget {
  const _NumberInput({
    super.key,
    required this.label,
    required this.suffix,
    required this.initial,
    required this.onChanged,
    this.helper,
  });

  final String label;
  final String suffix;
  final String initial;
  final String? helper;
  final ValueChanged<Money> onChanged;

  @override
  State<_NumberInput> createState() => _NumberInputState();
}

class _NumberInputState extends State<_NumberInput> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MoneyField(
    controller: _controller,
    label: widget.label,
    suffix: widget.suffix,
    helper: widget.helper,
    allowZero: true,
    onChanged: (text) {
      final value = text.trim().isEmpty ? Money.zero : Money.tryParse(text);
      if (value != null) widget.onChanged(value);
    },
  );
}
