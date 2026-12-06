import '../../../core/error/failures.dart';

/// Evaluates + - * / expressions with decimals, unary minus and parentheses.
class ExpressionEvaluator {
  late String _s;
  int _i = 0;

  double evaluate(String input) {
    _s = input.replaceAll(' ', '').replaceAll('×', '*').replaceAll('÷', '/').replaceAll('−', '-');
    _i = 0;
    if (_s.isEmpty) throw const InvalidInputFailure('Empty expression');
    final v = _expr();
    if (_i != _s.length) throw const InvalidInputFailure('Invalid expression');
    return v;
  }

  double _expr() {
    var v = _term();
    while (_i < _s.length && (_s[_i] == '+' || _s[_i] == '-')) {
      final op = _s[_i++];
      final r = _term();
      v = op == '+' ? v + r : v - r;
    }
    return v;
  }

  double _term() {
    var v = _factor();
    while (_i < _s.length && (_s[_i] == '*' || _s[_i] == '/')) {
      final op = _s[_i++];
      final r = _factor();
      if (op == '/') {
        if (r == 0) throw const DivisionByZeroFailure();
        v /= r;
      } else {
        v *= r;
      }
    }
    return v;
  }

  double _factor() {
    if (_i >= _s.length) throw const InvalidInputFailure('Unexpected end');
    if (_s[_i] == '-') {
      _i++;
      return -_factor();
    }
    if (_s[_i] == '+') {
      _i++;
      return _factor();
    }
    if (_s[_i] == '(') {
      _i++;
      final v = _expr();
      if (_i >= _s.length || _s[_i] != ')') throw const InvalidInputFailure('Missing )');
      _i++;
      return v;
    }
    final start = _i;
    while (_i < _s.length && (RegExp(r'[0-9.]').hasMatch(_s[_i]))) {
      _i++;
    }
    final n = double.tryParse(_s.substring(start, _i));
    if (n == null) throw const InvalidInputFailure('Invalid number');
    return n;
  }
}
