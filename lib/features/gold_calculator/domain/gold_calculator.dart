import '../../../core/error/failures.dart';

class AdjustmentLine {
  final String key; // translation key
  final double percent, amount;
  const AdjustmentLine(this.key, this.percent, this.amount);
}

class GoldResult {
  final bool isBuy;
  final double weightGrams, purity, pureWeight, pricePerGram24k, pricePerGramAtKarat, gross, finalAmount;
  final List<AdjustmentLine> lines;
  const GoldResult({
    required this.isBuy,
    required this.weightGrams,
    required this.purity,
    required this.pureWeight,
    required this.pricePerGram24k,
    required this.pricePerGramAtKarat,
    required this.gross,
    required this.lines,
    required this.finalAmount,
  });
  double get adjustmentsTotal => lines.fold(0.0, (a, l) => a + l.amount);
}

/// Percentage model (confirmed): every percentage applies to the gross gold value
/// and they are added together (not compounded).
///   gross  = weight × (karat / 24) × price of 24K per gram
///   buy    = gross × (1 + (additionalCharges% + otherFees%) / 100)
///   sell   = gross × (1 − (deductions% + otherCharges%) / 100)
class GoldCalculator {
  static const supportedKarats = [24, 22, 21, 18, 14];

  static double purity(int karat) => karat / 24;

  static void _check(double weight, int karat, double price24, List<double> pcts) {
    if (!weight.isFinite || weight <= 0) throw const InvalidInputFailure('Weight must be greater than zero');
    if (!price24.isFinite || price24 <= 0) throw const InvalidInputFailure('Price must be greater than zero');
    if (!supportedKarats.contains(karat)) throw const InvalidInputFailure('Unsupported karat');
    for (final p in pcts) {
      if (!p.isFinite || p < 0 || p > 100) throw const PercentRangeFailure();
    }
  }

  static GoldResult buy({
    required double weightGrams,
    required int karat,
    required double price24kPerGram,
    double additionalChargesPct = 0,
    double otherFeesPct = 0,
  }) {
    _check(weightGrams, karat, price24kPerGram, [additionalChargesPct, otherFeesPct]);
    final pure = weightGrams * purity(karat);
    final gross = pure * price24kPerGram;
    final lines = [
      AdjustmentLine('charges_pct', additionalChargesPct, gross * additionalChargesPct / 100),
      AdjustmentLine('fees_pct', otherFeesPct, gross * otherFeesPct / 100),
    ];
    return GoldResult(
      isBuy: true,
      weightGrams: weightGrams,
      purity: purity(karat),
      pureWeight: pure,
      pricePerGram24k: price24kPerGram,
      pricePerGramAtKarat: price24kPerGram * purity(karat),
      gross: gross,
      lines: lines,
      finalAmount: gross + lines.fold(0.0, (a, l) => a + l.amount),
    );
  }

  static GoldResult sell({
    required double weightGrams,
    required int karat,
    required double price24kPerGram,
    double deductionsPct = 0,
    double otherChargesPct = 0,
  }) {
    _check(weightGrams, karat, price24kPerGram, [deductionsPct, otherChargesPct]);
    if (deductionsPct + otherChargesPct > 100) throw const PercentRangeFailure();
    final pure = weightGrams * purity(karat);
    final gross = pure * price24kPerGram;
    final lines = [
      AdjustmentLine('deductions_pct', deductionsPct, gross * deductionsPct / 100),
      AdjustmentLine('other_charges_pct', otherChargesPct, gross * otherChargesPct / 100),
    ];
    return GoldResult(
      isBuy: false,
      weightGrams: weightGrams,
      purity: purity(karat),
      pureWeight: pure,
      pricePerGram24k: price24kPerGram,
      pricePerGramAtKarat: price24kPerGram * purity(karat),
      gross: gross,
      lines: lines,
      finalAmount: gross - lines.fold(0.0, (a, l) => a + l.amount),
    );
  }
}
