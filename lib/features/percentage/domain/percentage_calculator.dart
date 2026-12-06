import '../../../core/error/failures.dart';

class PercentageCalculator {
  /// What is [percent]% of [amount]?
  static double percentOf(double percent, double amount) => amount * percent / 100;

  /// What percentage is [part] of [whole]?
  static double whatPercent(double part, double whole) {
    if (whole == 0) throw const DivisionByZeroFailure();
    return part / whole * 100;
  }

  /// Percentage change from [from] to [to] (positive = increase).
  static double change(double from, double to) {
    if (from == 0) throw const DivisionByZeroFailure();
    return (to - from) / from.abs() * 100;
  }
}
