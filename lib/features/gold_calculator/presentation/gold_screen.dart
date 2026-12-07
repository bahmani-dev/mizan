import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/error/failure_l10n.dart';
import '../../../core/utilities/formatters.dart';
import '../../../core/utilities/number_parser.dart';
import '../../exchange_rates/presentation/widgets/freshness_chip.dart';
import '../domain/entities.dart';
import '../domain/gold_calculator.dart';
import 'gold_providers.dart';
import 'widgets/gold_source_link.dart';

class GoldScreen extends ConsumerStatefulWidget {
  const GoldScreen({super.key});
  @override
  ConsumerState<GoldScreen> createState() => _GoldScreenState();
}

class _GoldScreenState extends ConsumerState<GoldScreen> {
  final _weight = TextEditingController();
  final _manual = TextEditingController();
  final _pctA =
      TextEditingController(); // buy: additional charges | sell: deductions
  final _pctB =
      TextEditingController(); // buy: other fees        | sell: other charges

  bool isBuy = true, manual = false, priceLoading = false;
  int karat = 21;
  String currency = 'AFN';
  LocalGoldPrice? live;
  String? priceError, error;
  GoldResult? result;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPrice(false));
  }

  @override
  void dispose() {
    for (final c in [_weight, _manual, _pctA, _pctB]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadPrice(bool force) async {
    setState(() {
      priceLoading = true;
      priceError = null;
    });
    try {
      final p = await ref.read(localGoldPriceProvider)(
          currency: currency, forceRefresh: force);
      if (mounted) setState(() => live = p);
    } catch (e) {
      if (mounted) {
        setState(() {
          live = null;
          priceError = failureMessage(e);
        });
      }
    } finally {
      if (mounted) setState(() => priceLoading = false);
    }
  }

  double? _pct(TextEditingController c) =>
      c.text.trim().isEmpty ? 0 : parseLocalizedNumber(c.text);

  void _calculate() {
    final weight = parseLocalizedNumber(_weight.text);
    final a = _pct(_pctA), b = _pct(_pctB);
    final price24 =
        manual ? parseLocalizedNumber(_manual.text) : live?.pricePerGram24k;
    if (!manual && live == null) {
      setState(() {
        result = null;
        error = 'price_unavailable_manual'.tr();
      });
      return;
    }
    if (weight == null || price24 == null || a == null || b == null) {
      setState(() {
        result = null;
        error = 'error_invalid'.tr();
      });
      return;
    }
    try {
      final r = isBuy
          ? GoldCalculator.buy(
              weightGrams: weight,
              karat: karat,
              price24kPerGram: price24,
              additionalChargesPct: a,
              otherFeesPct: b)
          : GoldCalculator.sell(
              weightGrams: weight,
              karat: karat,
              price24kPerGram: price24,
              deductionsPct: a,
              otherChargesPct: b);
      setState(() {
        result = r;
        error = null;
      });
    } catch (e) {
      setState(() {
        result = null;
        error = failureMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text('gold'.tr())),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(
                value: true,
                label: Text('buy'.tr()),
                icon: const Icon(Icons.shopping_cart)),
            ButtonSegment(
                value: false,
                label: Text('sell'.tr()),
                icon: const Icon(Icons.sell)),
          ],
          selected: {isBuy},
          onSelectionChanged: (s) => setState(() {
            isBuy = s.first;
            result = null;
            _pctA.clear();
            _pctB.clear();
          }),
        ),
        const SizedBox(height: 16),
        Text('karat'.tr(), style: text.titleSmall),
        Wrap(spacing: 8, children: [
          for (final k in GoldCalculator.supportedKarats)
            ChoiceChip(
              label: Text('${k}K'),
              selected: karat == k,
              onSelected: (_) => setState(() {
                karat = k;
                result = null;
              }),
            ),
        ]),
        const SizedBox(height: 16),
        Text('price_currency'.tr(), style: text.titleSmall),
        Wrap(spacing: 8, children: [
          for (final c in goldCurrencies)
            ChoiceChip(
              label: Text(c),
              selected: currency == c,
              onSelected: (_) {
                setState(() {
                  currency = c;
                  result = null;
                });
                _loadPrice(false);
              },
            ),
        ]),
        const SizedBox(height: 12),
        _PriceBox(
          manual: manual,
          loading: priceLoading,
          live: live,
          error: priceError,
          currency: currency,
          manualCtrl: _manual,
          onManual: (v) => setState(() {
            manual = v;
            result = null;
          }),
          onRefresh: () => _loadPrice(true),
        ),
        const SizedBox(height: 16),
        _field(_weight, 'weight_g'),
        const SizedBox(height: 12),
        _field(_pctA, isBuy ? 'charges_pct' : 'deductions_pct'),
        const SizedBox(height: 12),
        _field(_pctB, isBuy ? 'fees_pct' : 'other_charges_pct'),
        const SizedBox(height: 16),
        FilledButton(onPressed: _calculate, child: Text('calculate'.tr())),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        if (result case final r?)
          _ResultCard(r, karat, manual ? currency : live!.currency),
        const SizedBox(height: 16),
        Text('gold_disclaimer'.tr(), style: text.bodySmall),
        const GoldSourceLink(),
      ]),
    );
  }

  Widget _field(TextEditingController c, String labelKey) => TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: labelKey.tr()),
      );
}

class _PriceBox extends StatelessWidget {
  final bool manual, loading;
  final LocalGoldPrice? live;
  final String? error;
  final String currency;
  final TextEditingController manualCtrl;
  final ValueChanged<bool> onManual;
  final VoidCallback onRefresh;
  const _PriceBox({
    required this.manual,
    required this.loading,
    required this.live,
    required this.error,
    required this.currency,
    required this.manualCtrl,
    required this.onManual,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('use_manual_price'.tr()),
            value: manual,
            onChanged: onManual,
          ),
          if (manual)
            TextField(
              controller: manualCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                  labelText: 'manual_price_label'.tr(args: [currency])),
            )
          else ...[
            Row(children: [
              Expanded(child: Text('live_price'.tr(), style: text.titleSmall)),
              IconButton(
                  tooltip: 'refresh'.tr(),
                  icon: const Icon(Icons.refresh),
                  onPressed: loading ? null : onRefresh),
            ]),
            if (loading) const LinearProgressIndicator(),
            if (live case final p?) ...[
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                    '24K: ${formatAmount(p.pricePerGram24k)} ${p.currency} / g',
                    style: text.titleMedium),
              ),
              const SizedBox(height: 4),
              Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    FreshnessChip(p.freshness),
                    Text(
                        'gold_price_time'
                            .tr(args: [formatDateTime(p.providerUpdatedAt)]),
                        style: text.bodySmall),
                  ]),
              if (freshnessNoteKey(p.freshness) case final k?)
                Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(k.tr(), style: text.bodySmall)),
            ] else if (error != null) ...[
              Text(error!),
              Text('price_unavailable_manual'.tr(), style: text.bodySmall),
            ],
          ],
        ]),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final GoldResult r;
  final int karat;
  final String currency;
  const _ResultCard(this.r, this.karat, this.currency);

  Widget _row(BuildContext context, String label, String value,
      {bool bold = false}) {
    final style = bold
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Expanded(child: Text(label, style: style)),
        Directionality(
            textDirection: TextDirection.ltr, child: Text(value, style: style)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sign = r.isBuy ? '+' : '−';
    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _row(context, 'price_at_karat'.tr(args: [karat.toString()]),
              '${formatAmount(r.pricePerGramAtKarat)} $currency'),
          _row(context, 'pure_gold'.tr(), formatRate(r.pureWeight)),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '${formatRate(r.weightGrams)} g × $karat/24 × ${formatAmount(r.pricePerGram24k)} = ${formatAmount(r.gross)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
          const Divider(),
          _row(
              context, 'gross_value'.tr(), '${formatAmount(r.gross)} $currency',
              bold: true),
          for (final l in r.lines)
            _row(context, '${l.key.tr()}: ${formatRate(l.percent)}%',
                '$sign${formatAmount(l.amount)} $currency'),
          _row(
              context,
              r.isBuy ? 'total_charges'.tr() : 'total_deductions'.tr(),
              '$sign${formatAmount(r.adjustmentsTotal)} $currency'),
          const Divider(),
          _row(context, (r.isBuy ? 'final_buy' : 'final_sell').tr(),
              '${formatAmount(r.finalAmount)} $currency',
              bold: true),
        ]),
      ),
    );
  }
}
