import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/format.dart';
import '../../core/money.dart';
import '../../core/widgets.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/store.dart';
import '../../l10n/app_localizations.dart';
import 'portfolio.dart';

extension on HoldingKind {
  String label(AppLocalizations l) => switch (this) {
    HoldingKind.gold => l.kindGold,
    HoldingKind.silver => l.kindSilver,
    HoldingKind.shares => l.kindShares,
    HoldingKind.sukuk => l.kindSukuk,
    HoldingKind.realEstate => l.kindRealEstate,
    HoldingKind.other => l.kindOther,
  };
}

class InvestScreen extends ConsumerStatefulWidget {
  const InvestScreen({super.key});

  @override
  ConsumerState<InvestScreen> createState() => _InvestScreenState();
}

class _InvestScreenState extends ConsumerState<InvestScreen> {
  @override
  void initState() {
    super.initState();
    if (ref.read(metalPricesProvider) == null) {
      Future.microtask(() {
        if (mounted) ref.read(metalPricesProvider.notifier).refresh();
      });
    }
  }

  Future<void> _refresh() async {
    final ok = await ref.read(metalPricesProvider.notifier).refresh();
    if (!ok && mounted) notify(context, context.l10n.pricesFailed);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formatProvider);
    final prices = ref.watch(metalPricesProvider);
    final holdings = ref.watch(holdingsProvider).value;
    final portfolio = Portfolio(holdings ?? const [], prices);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.investments),
        actions: [
          IconButton(
            tooltip: l.updatePrices,
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: PageBody(
        children: [
          const SizedBox(height: 8),
          if (holdings != null && holdings.isEmpty)
            EmptyState(
              title: l.noHoldings,
              hint: l.noHoldingsHint,
              action: FilledButton(
                onPressed: () => _edit(context),
                child: Text(l.newHolding),
              ),
            )
          else if (holdings != null) ...[
            TilePanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.totalWorth,
                    style: context.text.bodyMedium!.copyWith(
                      color: Glaze.onPanelMuted,
                    ),
                  ),
                  Headline(portfolio.worth.wholeUnits, format: f),
                  const SizedBox(height: 4),
                  _Gain(portfolio.gain, portfolio.cost, onPanel: true),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TileGroup(
              children: [
                for (final MapEntry(key: h, value: value)
                    in portfolio.values.entries)
                  InkWell(
                    onTap: () => _edit(context, holding: h),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(h.name, style: context.text.bodyLarge),
                                Text(
                                  [
                                    h.kind == HoldingKind.gold
                                        ? l.goldKarat(h.karat ?? 24)
                                        : h.kind.label(l),
                                    if (h.isMetal)
                                      '${f.editable(h.grams ?? 0)} ${l.grams}',
                                  ].join(f.arabic ? '، ' : ', '),
                                  style: context.text.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: value == null
                                ? Text(
                                    l.priceMissing,
                                    textAlign: TextAlign.end,
                                    style: context.text.bodySmall,
                                  )
                                : Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        f.money(value.wholeUnits),
                                        style: context.text.titleSmall,
                                      ),
                                      _Gain(value - h.cost, h.cost),
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _edit(context),
              icon: const Icon(Icons.add),
              label: Text(l.newHolding),
            ),
            if (prices?.fetchedAt != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 16, 4, 0),
                child: Text(
                  '${l.pricesUpdated(f.fullDate(prices!.fetchedAt!))}. ${l.pricesNote}',
                  style: context.text.bodySmall,
                ),
              ),
          ],
        ],
      ),
    );
  }

  Future<void> _edit(BuildContext context, {Holding? holding}) => showFormSheet(
    context,
    title: holding == null ? context.l10n.newHolding : context.l10n.editHolding,
    child: _HoldingForm(holding),
  );
}

class _Gain extends ConsumerWidget {
  const _Gain(this.gain, this.cost, {this.onPanel = false});
  final Money gain;
  final Money cost;
  final bool onPanel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final g = context.glaze;
    final f = ref.watch(formatProvider);
    final up = !gain.isNegative;
    final amount = f.money((up ? gain : -gain).wholeUnits);
    final percent = (gain.ratioOf(cost).abs() * 100).toStringAsFixed(1);
    return Text(
      up ? l.gain(amount, percent) : l.loss(amount, percent),
      textAlign: TextAlign.end,
      style: context.text.labelMedium!.copyWith(
        color: onPanel
            ? (up ? Glaze.panelTurquoise : Glaze.panelBole)
            : (up ? g.turquoiseInk : g.bole),
      ),
    );
  }
}

class _HoldingForm extends ConsumerStatefulWidget {
  const _HoldingForm(this.holding);
  final Holding? holding;

  @override
  ConsumerState<_HoldingForm> createState() => _HoldingFormState();
}

class _HoldingFormState extends ConsumerState<_HoldingForm> {
  final _form = GlobalKey<FormState>();
  late final _h = widget.holding;
  late final _f = ref.read(formatProvider);
  late final _name = TextEditingController(text: _h?.name);
  late final _grams = TextEditingController(text: _f.editable(_h?.grams ?? 0));
  late final _cost = TextEditingController(
    text: _f.editable(_h?.cost.toDouble() ?? 0),
  );
  late final _worth = TextEditingController(
    text: _f.editable(_h?.worth.toDouble() ?? 0),
  );
  late var _kind = _h?.kind ?? HoldingKind.gold;
  late var _karat = _h?.karat ?? 21;

  bool get _metal => _kind == HoldingKind.gold || _kind == HoldingKind.silver;

  @override
  void dispose() {
    for (final c in [_name, _grams, _cost, _worth]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final name = _name.text.trim();
    await ref
        .read(storeProvider)
        .putHolding(
          Holding(
            id: _h?.id ?? newId(),
            kind: _kind,
            name: name.isEmpty ? _kind.label(context.l10n) : name,
            grams: _metal ? Money.tryParse(_grams.text)!.toDouble() : null,
            karat: _kind == HoldingKind.gold ? _karat : null,
            cost: Money.tryParse(_cost.text) ?? Money.zero,
            worth: _metal ? Money.zero : Money.tryParse(_worth.text)!,
          ),
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final k in HoldingKind.values)
                ChoiceChip(
                  label: Text(k.label(l)),
                  selected: k == _kind,
                  onSelected: (_) => setState(() => _kind = k),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _name,
            maxLength: 40,
            decoration: InputDecoration(
              labelText: l.nameField,
              hintText: _kind.label(l),
              counterText: '',
            ),
          ),
          if (_kind == HoldingKind.gold) ...[
            const SizedBox(height: 12),
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [
                for (final k in const [24, 21, 18])
                  ButtonSegment(value: k, label: Text(l.karatLabel(k))),
              ],
              selected: {_karat},
              onSelectionChanged: (s) => setState(() => _karat = s.single),
            ),
          ],
          const SizedBox(height: 12),
          if (_metal)
            MoneyField(controller: _grams, label: l.weight, suffix: l.grams)
          else
            MoneyField(
              controller: _worth,
              label: l.worthNow,
              suffix: _f.symbol,
            ),
          const SizedBox(height: 12),
          MoneyField(
            controller: _cost,
            label: l.costPaid,
            suffix: _f.symbol,
            allowZero: true,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              if (_h != null) ...[
                OutlinedButton(
                  onPressed: () async {
                    await ref.read(storeProvider).deleteHolding(_h.id);
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: Text(l.delete),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton(onPressed: _save, child: Text(l.save)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
