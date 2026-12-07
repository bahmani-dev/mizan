import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/core/error/failures.dart';
import 'package:mizan/features/shareholder/domain/shareholder_calculator.dart';

AllocationResult _byAmount(List<double> v, double rev, double exp) => ShareholderCalculator.allocate(
      mode: AllocationMode.byContribution,
      shareholders: [for (var i = 0; i < v.length; i++) ShareholderInput('S$i', v[i])],
      revenue: rev,
      expenses: exp,
    );

void main() {
  test('profit shared by contribution', () {
    final r = _byAmount([600, 400], 1500, 500);
    expect(r.net, 1000);
    expect(r.isProfit, true);
    expect(r.totalInvestment, 1000);
    expect(r.shares[0].ownershipPercent, closeTo(60, 1e-9));
    expect(r.shares[0].amount, 600);
    expect(r.shares[1].amount, 400);
    expect(r.shares[0].returnPercent, closeTo(100, 1e-9));
    expect(r.shares[0].finalValue, 1200);
  });

  test('loss is shared the same way', () {
    final r = _byAmount([600, 400], 300, 1000);
    expect(r.net, -700);
    expect(r.isLoss, true);
    expect(r.shares[0].amount, -420);
    expect(r.shares[1].amount, -280);
    expect(r.shares[1].finalValue, 120);
  });

  test('break-even gives zero shares', () {
    final r = _byAmount([1, 2, 3], 500, 500);
    expect(r.net, 0);
    expect(r.shares.every((s) => s.amount == 0), true);
  });

  test('percentage mode derives contributions from total investment', () {
    final r = ShareholderCalculator.allocate(
      mode: AllocationMode.byPercentage,
      shareholders: const [ShareholderInput('A', 50), ShareholderInput('B', 30), ShareholderInput('C', 20)],
      revenue: 600,
      expenses: 500,
      totalInvestment: 1000,
    );
    expect(r.shares.map((s) => s.amount), [50, 30, 20]);
    expect(r.shares.map((s) => s.contribution), [500, 300, 200]);
    expect(r.totalInvestment, 1000);
  });

  test('rounding: three equal shares of 100.00 add up exactly', () {
    final r = _byAmount([1, 1, 1], 100, 0);
    expect(r.shares.map((s) => s.amount), [33.34, 33.33, 33.33]);
    expect((r.allocatedTotal * 100).round(), 10000);
  });

  test('property: shares always add up to the net to the cent', () {
    final rnd = Random(42);
    for (var n = 0; n < 300; n++) {
      final k = 2 + rnd.nextInt(9);
      final values = [for (var i = 0; i < k; i++) 1 + rnd.nextInt(100000) / 100];
      final rev = rnd.nextInt(10000000) / 100, exp = rnd.nextInt(10000000) / 100;
      final r = _byAmount(values, rev, exp);
      expect((r.allocatedTotal * 100).round(), (r.net * 100).round(), reason: '$values $rev $exp');
    }
  });

  test('splitCents handles negatives and ties deterministically', () {
    expect(ShareholderCalculator.splitCents(-100, [1, 1, 1]), [-34, -33, -33]);
    expect(ShareholderCalculator.splitCents(0, [1, 2]), [0, 0]);
    expect(ShareholderCalculator.splitCents(1, [1, 1]), [1, 0]);
  });

  test('validation', () {
    expect(() => _byAmount([], 1, 1), throwsA(isA<InvalidInputFailure>()));
    expect(() => _byAmount([100, 0], 1, 1), throwsA(isA<InvalidInputFailure>()));
    expect(() => _byAmount([100, -5], 1, 1), throwsA(isA<InvalidInputFailure>()));
    expect(() => _byAmount([100, 100], -1, 0), throwsA(isA<InvalidInputFailure>()));
    expect(() => _byAmount([100, 100], 1, double.nan), throwsA(isA<InvalidInputFailure>()));
    ShareholderCalculator.allocate(mode: AllocationMode.byPercentage, revenue: 1, expenses: 0, totalInvestment: 10,
        shareholders: const [ShareholderInput('A', 99.995), ShareholderInput('B', 0.0049)]); // within tolerance
  });

  test('percentage mode validation', () {
    List<ShareholderInput> two(double a, double b) => [ShareholderInput('A', a), ShareholderInput('B', b)];
    expect(
        () => ShareholderCalculator.allocate(
            mode: AllocationMode.byPercentage, shareholders: two(60, 30), revenue: 1, expenses: 0, totalInvestment: 100),
        throwsA(isA<AllocationMismatchFailure>()));
    expect(
        () => ShareholderCalculator.allocate(
            mode: AllocationMode.byPercentage, shareholders: two(60, 40), revenue: 1, expenses: 0),
        throwsA(isA<InvalidInputFailure>()));
    expect(
        () => ShareholderCalculator.allocate(
            mode: AllocationMode.byPercentage, shareholders: two(150, -50), revenue: 1, expenses: 0, totalInvestment: 100),
        throwsA(isA<InvalidInputFailure>()));
    expect(
        () => ShareholderCalculator.allocate(
            mode: AllocationMode.byPercentage, shareholders: two(101, 0.5), revenue: 1, expenses: 0, totalInvestment: 100),
        throwsA(isA<PercentRangeFailure>()));
  });
}
