import 'package:easy_localization/easy_localization.dart'
    hide TextDirection
    hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/error/failure_l10n.dart';
import '../../../core/utilities/formatters.dart';
import '../../../core/utilities/number_parser.dart';
import '../domain/entities.dart';
import '../domain/rate_rules.dart';
import 'exchange_providers.dart';
import 'widgets/freshness_chip.dart';

class ExchangeScreen extends ConsumerStatefulWidget {
  const ExchangeScreen({super.key});
  @override
  ConsumerState<ExchangeScreen> createState() => _ExchangeScreenState();
}

class _ExchangeScreenState extends ConsumerState<ExchangeScreen> {
  final _amount = TextEditingController(text: '1');
  String base = 'USD', quote = 'AFN';
  bool useDate = false;
  DateTime? date;
  bool loading = false;
  ConversionResult? result;
  String? error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  DateTime _firstDate(List<Currency> list) {
    var first = DateTime(1999, 1, 4);
    for (final c in list) {
      if ((c.code == base || c.code == quote) &&
          c.startDate != null &&
          c.startDate!.isAfter(first)) {
        first = c.startDate!;
      }
    }
    return first;
  }

  Future<void> _pickDate(List<Currency> list) async {
    final now = DateTime.now();
    final first = _firstDate(list);
    final picked = await showDatePicker(
      context: context,
      initialDate: date ?? now,
      firstDate: first,
      lastDate: now,
    );
    if (picked != null) setState(() => date = picked);
  }

  Future<void> _convert() async {
    final amount = parseLocalizedNumber(_amount.text);
    if (amount == null || amount < 0) {
      setState(() {
        result = null;
        error = 'error_invalid'.tr();
      });
      return;
    }
    if (useDate && date == null) {
      setState(() {
        result = null;
        error = 'select_date'.tr();
      });
      return;
    }
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final r = await ref.read(convertCurrencyProvider)(
        amount: amount,
        base: base,
        quote: quote,
        date: useDate ? date : null,
      );
      if (mounted) setState(() => result = r);
    } catch (e) {
      if (mounted) {
        setState(() {
          result = null;
          error = failureMessage(e);
        });
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _swap() => setState(() {
        final t = base;
        base = quote;
        quote = t;
        result = null;
      });

  Widget _picker(List<Currency> list, String label, String value,
      ValueChanged<String> onChanged) {
    final selected = list.any((c) => c.code == value) ? value : list.first.code;
    return DropdownMenu<String>(
      key: ValueKey('$label-$selected'),
      expandedInsets: EdgeInsets.zero,
      label: Text(label),
      initialSelection: selected,
      enableFilter: true,
      requestFocusOnTap: true,
      dropdownMenuEntries: [
        for (final c in list)
          DropdownMenuEntry(value: c.code, label: '${c.code} – ${c.name}'),
      ],
      onSelected: (v) {
        if (v != null)
          setState(() {
            onChanged(v);
            result = null;
          });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencies = ref.watch(currenciesProvider);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text('currency'.tr())),
      body: currencies.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(failureMessage(e), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                  onPressed: () => ref.invalidate(currenciesProvider),
                  child: Text('retry'.tr())),
            ]),
          ),
        ),
        data: (list) => ListView(padding: const EdgeInsets.all(16), children: [
          _picker(list, 'from_currency'.tr(), base, (v) => base = v),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: IconButton(
                tooltip: 'swap'.tr(),
                icon: const Icon(Icons.swap_vert),
                onPressed: _swap),
          ),
          _picker(list, 'to_currency'.tr(), quote, (v) => quote = v),
          const SizedBox(height: 16),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: 'amount'.tr()),
            onSubmitted: (_) => _convert(),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('use_past_date'.tr()),
            value: useDate,
            onChanged: (v) => setState(() {
              useDate = v;
              result = null;
            }),
          ),
          if (useDate)
            OutlinedButton.icon(
              icon: const Icon(Icons.calendar_today),
              label: Text(
                  date == null ? 'select_date'.tr() : RateRules.iso(date!)),
              onPressed: () => _pickDate(list),
            ),
          const SizedBox(height: 16),
          FilledButton(
              onPressed: loading ? null : _convert,
              child: Text('convert'.tr())),
          if (loading)
            const Padding(
                padding: EdgeInsets.only(top: 16),
                child: LinearProgressIndicator()),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          if (result case final r?) _ResultCard(r),
          const SizedBox(height: 16),
          Text('reference_note'.tr(), style: text.bodySmall),
          const SizedBox(height: 4),
          Text('source'.tr(), style: text.bodySmall),
        ]),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final ConversionResult r;
  const _ResultCard(this.r);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final rate = r.rate;
    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text('${formatAmount(r.converted)} ${rate.quote}',
                style: text.headlineMedium),
          ),
          const SizedBox(height: 4),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              '${formatAmount(r.amount)} ${rate.base} × ${formatRate(rate.rate)} = ${formatAmount(r.converted)} ${rate.quote}',
              style: text.bodyMedium,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            r.usedDifferentDate
                ? 'rate_date_note'.tr(args: [
                    RateRules.iso(r.requestedDate!),
                    RateRules.iso(rate.rateDate)
                  ])
                : 'rate_date'.tr(args: [RateRules.iso(rate.rateDate)]),
            style: text.bodySmall,
          ),
          const SizedBox(height: 4),
          Text('updated'.tr(args: [formatDateTime(rate.fetchedAt)]),
              style: text.bodySmall),
          const SizedBox(height: 8),
          FreshnessChip(r.freshness),
          if (freshnessNoteKey(r.freshness) case final k?)
            Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(k.tr(), style: text.bodySmall)),
        ]),
      ),
    );
  }
}
