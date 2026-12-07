import 'package:easy_localization/easy_localization.dart'
    hide TextDirection
    hide TextDirection;
import 'package:flutter/material.dart';
import '../../../core/error/failures.dart';
import '../../area/domain/area_calculator.dart';
import '../../percentage/domain/percentage_calculator.dart';
import '../../volume/domain/volume_calculator.dart';

/// Generic form: N numeric fields -> result string via [compute].
class _FormTool extends StatefulWidget {
  final String titleKey;
  final List<String> labelKeys;
  final String Function(List<double>) compute;
  const _FormTool(this.titleKey, this.labelKeys, this.compute);
  @override
  State<_FormTool> createState() => _FormToolState();
}

class _FormToolState extends State<_FormTool> {
  late final ctrls = [
    for (final _ in widget.labelKeys) TextEditingController()
  ];
  String out = '';

  void _run() {
    final vals = ctrls
        .map((c) => double.tryParse(c.text.trim().replaceAll(',', '.')))
        .toList();
    setState(() {
      if (vals.contains(null)) {
        out = 'error_invalid'.tr();
        return;
      }
      try {
        out = widget.compute(vals.cast<double>());
      } on DivisionByZeroFailure {
        out = 'error_div_zero'.tr();
      } on Failure catch (f) {
        out = f.message;
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.titleKey.tr())),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          for (var i = 0; i < ctrls.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextField(
                controller: ctrls[i],
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration:
                    InputDecoration(labelText: widget.labelKeys[i].tr()),
              ),
            ),
          FilledButton(onPressed: _run, child: Text('calculate'.tr())),
          const SizedBox(height: 16),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(out, style: Theme.of(context).textTheme.titleLarge),
          ),
        ]),
      );
}

String _n(double v) => v.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');

class PercentageScreen extends StatelessWidget {
  const PercentageScreen({super.key});
  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: Text('percentage'.tr()),
            bottom: TabBar(tabs: [
              Tab(text: 'pct_of'.tr()),
              Tab(text: 'pct_what'.tr()),
              Tab(text: 'pct_change'.tr())
            ]),
          ),
          body: TabBarView(children: [
            _Embedded(_FormTool(
                'pct_of',
                const ['percent', 'amount'],
                (v) =>
                    '${_n(v[0])}% × ${_n(v[1])} / 100 = ${_n(PercentageCalculator.percentOf(v[0], v[1]))}')),
            _Embedded(_FormTool(
                'pct_what',
                const ['part', 'whole'],
                (v) =>
                    '${_n(v[0])} / ${_n(v[1])} × 100 = ${_n(PercentageCalculator.whatPercent(v[0], v[1]))}%')),
            _Embedded(_FormTool(
                'pct_change',
                const ['from', 'to'],
                (v) =>
                    '(${_n(v[1])} − ${_n(v[0])}) / ${_n(v[0])} × 100 = ${_n(PercentageCalculator.change(v[0], v[1]))}%')),
          ]),
        ),
      );
}

/// Strips the inner Scaffold's app bar by hosting only its body.
class _Embedded extends StatelessWidget {
  final _FormTool tool;
  const _Embedded(this.tool);
  @override
  Widget build(BuildContext context) =>
      MediaQuery.removePadding(context: context, removeTop: true, child: tool);
}

class AreaScreen extends StatelessWidget {
  const AreaScreen({super.key});
  @override
  Widget build(BuildContext context) => _FormTool(
      'area',
      const ['length_m', 'width_m'],
      (v) =>
          '${_n(v[0])} × ${_n(v[1])} = ${_n(AreaCalculator.rectangle(v[0], v[1]))} m²');
}

class VolumeScreen extends StatelessWidget {
  const VolumeScreen({super.key});
  @override
  Widget build(BuildContext context) => _FormTool(
      'volume',
      const ['length_m', 'width_m', 'height_m'],
      (v) =>
          '${_n(v[0])} × ${_n(v[1])} × ${_n(v[2])} = ${_n(VolumeCalculator.box(v[0], v[1], v[2]))} m³');
}
