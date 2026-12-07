import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/error/failure_l10n.dart';
import '../../../core/utilities/formatters.dart';
import '../../../core/utilities/number_parser.dart';
import '../domain/shareholder_calculator.dart';

class _Row {
  final key = UniqueKey();
  final name = TextEditingController();
  final value = TextEditingController();
  void dispose() {
    name.dispose();
    value.dispose();
  }
}

/// Everything stays in memory on purpose: financial inputs are never persisted or sent anywhere.
class ShareholderScreen extends ConsumerStatefulWidget {
  const ShareholderScreen({super.key});
  @override
  ConsumerState<ShareholderScreen> createState() => _ShareholderScreenState();
}

class _ShareholderScreenState extends ConsumerState<ShareholderScreen> {
  static const _maxRows = 20;
  final _investment = TextEditingController();
  final _revenue = TextEditingController();
  final _expenses = TextEditingController();
  final rows = [_Row(), _Row()];
  AllocationMode mode = AllocationMode.byContribution;
  AllocationResult? result;
  String? error;

  @override
  void dispose() {
    for (final c in [_investment, _revenue, _expenses]) {
      c.dispose();
    }
    for (final r in rows) {
      r.dispose();
    }
    super.dispose();
  }

  void _changed() => setState(() => result = null);

  double _percentSum() =>
      rows.fold(0.0, (a, r) => a + (parseLocalizedNumber(r.value.text) ?? 0));

  void _splitEqually() {
    final n = rows.length;
    final base = (10000 / n).floor() / 100; // two decimals
    var left = 100.0;
    for (var i = 0; i < n; i++) {
      final v = i == n - 1 ? double.parse(left.toStringAsFixed(2)) : base;
      rows[i].value.text = formatRate(v);
      left -= v;
    }
    _changed();
  }

  void _calculate() {
    double? optional(TextEditingController c) =>
        c.text.trim().isEmpty ? 0 : parseLocalizedNumber(c.text);
    final revenue = optional(_revenue), expenses = optional(_expenses);
    final investment = mode == AllocationMode.byPercentage
        ? parseLocalizedNumber(_investment.text)
        : null;
    final inputs = <ShareholderInput>[];
    var valid = revenue != null && expenses != null;
    for (var i = 0; i < rows.length; i++) {
      final v = parseLocalizedNumber(rows[i].value.text);
      if (v == null) {
        valid = false;
        break;
      }
      final name = rows[i].name.text.trim();
      inputs.add(ShareholderInput(
          name.isEmpty ? 'shareholder_n'.tr(args: ['${i + 1}']) : name, v));
    }
    if (!valid) {
      setState(() {
        result = null;
        error = 'error_invalid'.tr();
      });
      return;
    }
    try {
      final r = ShareholderCalculator.allocate(
        mode: mode,
        shareholders: inputs,
        revenue: revenue!,
        expenses: expenses!,
        totalInvestment: investment,
      );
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

  Widget _num(TextEditingController c, String labelKey) => TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: labelKey.tr()),
        onChanged: (_) => _changed(),
      );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final byPct = mode == AllocationMode.byPercentage;
    final sum = _percentSum();
    final sumOk = (sum - 100).abs() <= ShareholderCalculator.percentTolerance;

    return Scaffold(
      appBar: AppBar(title: Text('shareholder'.tr())),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        SegmentedButton<AllocationMode>(
          segments: [
            ButtonSegment(
                value: AllocationMode.byContribution,
                label: Text('by_contribution'.tr())),
            ButtonSegment(
                value: AllocationMode.byPercentage,
                label: Text('by_percentage'.tr())),
          ],
          selected: {mode},
          onSelectionChanged: (s) => setState(() {
            mode = s.first;
            result = null;
            error = null;
          }),
        ),
        const SizedBox(height: 16),
        if (byPct) ...[
          _num(_investment, 'total_investment'),
          const SizedBox(height: 12)
        ],
        _num(_revenue, 'total_revenue'),
        const SizedBox(height: 12),
        _num(_expenses, 'total_expenses'),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: Text('shareholders'.tr(), style: text.titleMedium)),
          if (byPct)
            TextButton(
                onPressed: _splitEqually, child: Text('split_equally'.tr())),
        ]),
        for (var i = 0; i < rows.length; i++)
          KeyedSubtree(
            key: rows[i].key,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: rows[i].name,
                      decoration: InputDecoration(
                        labelText: 'shareholder_name'.tr(),
                        hintText: 'shareholder_n'.tr(args: ['${i + 1}']),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: rows[i].value,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                          labelText:
                              (byPct ? 'ownership_pct' : 'contribution_amount')
                                  .tr()),
                      onChanged: (_) => _changed(),
                    ),
                  ),
                  IconButton(
                    tooltip: 'remove'.tr(),
                    icon: const Icon(Icons.delete_outline),
                    onPressed: rows.length > 2
                        ? () {
                            final removed = rows[i];
                            setState(() {
                              rows.removeAt(i);
                              result = null;
                            });
                            // Dispose after the frame so the removed TextFields can detach first.
                            WidgetsBinding.instance
                                .addPostFrameCallback((_) => removed.dispose());
                          }
                        : null,
                  ),
                ]),
              ),
            ),
          ),
        if (byPct)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              Icon(sumOk ? Icons.check_circle : Icons.error_outline,
                  size: 18,
                  color: sumOk
                      ? _good(context)
                      : Theme.of(context).colorScheme.error),
              const SizedBox(width: 6),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text('percent_total'.tr(args: [formatRate(sum)]),
                    style: text.bodyMedium?.copyWith(
                        color:
                            sumOk ? null : Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            icon: const Icon(Icons.person_add),
            label: Text('add_shareholder'.tr()),
            onPressed: rows.length >= _maxRows
                ? null
                : () => setState(() {
                      rows.add(_Row());
                      result = null;
                    }),
          ),
        ),
        const SizedBox(height: 8),
        FilledButton(onPressed: _calculate, child: Text('calculate'.tr())),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        if (result case final r?) _ResultCard(r),
        const SizedBox(height: 16),
        Text('shareholder_note'.tr(), style: text.bodySmall),
        const SizedBox(height: 4),
        Text('privacy_local'.tr(), style: text.bodySmall),
      ]),
    );
  }
}

Color _good(BuildContext c) => Theme.of(c).brightness == Brightness.dark
    ? Colors.greenAccent.shade200
    : Colors.green.shade800;
Color _bad(BuildContext c) => Theme.of(c).brightness == Brightness.dark
    ? Colors.redAccent.shade100
    : Colors.red.shade800;

String _signed(double v) => v > 0
    ? '+${formatAmount(v)}'
    : (v < 0 ? '−${formatAmount(v.abs())}' : formatAmount(0));

class _ResultCard extends StatelessWidget {
  final AllocationResult r;
  const _ResultCard(this.r);

  Widget _row(BuildContext context, String label, String value,
      {bool bold = false, Color? color}) {
    final style = (bold
            ? Theme.of(context).textTheme.titleMedium
            : Theme.of(context).textTheme.bodyMedium)
        ?.copyWith(color: color);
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
    final text = Theme.of(context).textTheme;
    final color =
        r.isProfit ? _good(context) : (r.isLoss ? _bad(context) : null);
    final icon = r.isProfit
        ? Icons.trending_up
        : (r.isLoss ? Icons.trending_down : Icons.trending_flat);
    final label =
        r.isLoss ? 'net_loss' : (r.isProfit ? 'net_profit' : 'net_result');

    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _row(context, 'total_investment'.tr(),
              formatAmount(r.totalInvestment)),
          _row(context, 'total_revenue'.tr(), formatAmount(r.revenue)),
          _row(context, 'total_expenses'.tr(), formatAmount(r.expenses)),
          const Divider(),
          Row(children: [
            Icon(icon, color: color),
            const SizedBox(width: 8),
            Expanded(
                child: Text(label.tr(),
                    style: text.titleMedium?.copyWith(color: color))),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(_signed(r.net),
                  style: text.titleLarge?.copyWith(color: color)),
            ),
          ]),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
                '${formatAmount(r.revenue)} − ${formatAmount(r.expenses)} = ${_signed(r.net)}',
                style: text.bodySmall),
          ),
          const Divider(height: 24),
          for (final s in r.shares)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(child: Text(s.name, style: text.titleSmall)),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(_signed(s.amount),
                            style: text.titleMedium?.copyWith(
                                color: s.amount > 0
                                    ? _good(context)
                                    : (s.amount < 0 ? _bad(context) : null))),
                      ),
                    ]),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        '${'ownership'.tr()} ${formatAmount(s.ownershipPercent)}%  ·  '
                        '${'contribution_amount'.tr()} ${formatAmount(s.contribution)}  ·  '
                        '${'roi'.tr()} ${_signed(s.returnPercent)}%',
                        style: text.bodySmall,
                      ),
                    ),
                  ]),
            ),
          const Divider(),
          _row(context, 'check_sum'.tr(), _signed(r.allocatedTotal),
              bold: true),
        ]),
      ),
    );
  }
}
