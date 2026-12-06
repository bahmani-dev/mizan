import '../../../core/error/failures.dart';

class GoldResult {
  final double pureWeight, grossValue, charges, deductions, finalAmount;
  const GoldResult(this.pureWeight, this.grossValue, this.charges, this.deductions, this.finalAmount);
}

/// NOTE: formulas are a documented default pending SRS section 22 decisions.
/// pure weight = weight * karat / 24; gross = pure weight * price of 24K per gram.
class GoldCalculator {
  static void _validate(double weight, int karat, double price) {
    if (weight <= 0 || price <= 0) throw const InvalidInputFailure('Weight and price must be positive');
    if (karat < 1 || karat > 24) throw const InvalidInputFailure('Karat must be 1-24');
  }

  static GoldResult buy({
    required double weightGrams,
    required int karat,
    required double price24kPerGram,
    double charges = 0,
    double fees = 0,
  }) {
    _validate(weightGrams, karat, price24kPerGram);
    final pure = weightGrams * karat / 24;
    final gross = pure * price24kPerGram;
    return GoldResult(pure, gross, charges + fees, 0, gross + charges + fees);
  }

  static GoldResult sell({
    required double weightGrams,
    required int karat,
    required double price24kPerGram,
    double deductions = 0,
    double charges = 0,
  }) {
    _validate(weightGrams, karat, price24kPerGram);
    final pure = weightGrams * karat / 24;
    final gross = pure * price24kPerGram;
    return GoldResult(pure, gross, charges, deductions, gross - deductions - charges);
  }
}
