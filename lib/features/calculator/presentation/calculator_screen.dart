import 'package:easy_localization/easy_localization.dart'
    hide TextDirection
    hide TextDirection;
import 'package:flutter/material.dart';
import '../../../core/error/failures.dart';
import '../domain/expression_evaluator.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});
  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String expr = '';
  String result = '';

  void _press(String k) {
    setState(() {
      if (k == 'C') {
        expr = '';
        result = '';
      } else if (k == '⌫') {
        if (expr.isNotEmpty) expr = expr.substring(0, expr.length - 1);
      } else if (k == '=') {
        try {
          final v = ExpressionEvaluator().evaluate(expr);
          result = v == v.roundToDouble()
              ? v.toInt().toString()
              : v.toStringAsFixed(6).replaceFirst(RegExp(r'0+$'), '');
        } on DivisionByZeroFailure {
          result = 'error_div_zero'.tr();
        } on Failure {
          result = 'error_invalid'.tr();
        }
      } else {
        expr += k;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const keys = [
      'C',
      '(',
      ')',
      '÷',
      '7',
      '8',
      '9',
      '×',
      '4',
      '5',
      '6',
      '-',
      '1',
      '2',
      '3',
      '+',
      '0',
      '.',
      '⌫',
      '='
    ];
    return Scaffold(
      appBar: AppBar(title: Text('calculator'.tr())),
      body: Column(children: [
        Expanded(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Container(
              alignment: Alignment.bottomRight,
              padding: const EdgeInsets.all(24),
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(expr,
                        style: Theme.of(context).textTheme.headlineMedium),
                    Text(result,
                        style: Theme.of(context).textTheme.displaySmall),
                  ]),
            ),
          ),
        ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            padding: const EdgeInsets.all(12),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              for (final k in keys)
                FilledButton.tonal(
                    onPressed: () => _press(k),
                    child: Text(k, style: const TextStyle(fontSize: 22)))
            ],
          ),
        ),
      ]),
    );
  }
}
