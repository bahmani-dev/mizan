import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/core/error/failures.dart';
import 'package:mizan/features/area/domain/area_calculator.dart';
import 'package:mizan/features/calculator/domain/expression_evaluator.dart';
import 'package:mizan/features/camera_distance/core/distance_calculator.dart';
import 'package:mizan/features/camera_distance/core/measurement_filter.dart';
import 'package:mizan/features/gold_calculator/domain/gold_calculator.dart';
import 'package:mizan/features/percentage/domain/percentage_calculator.dart';
import 'package:mizan/features/shareholder/domain/shareholder_calculator.dart';
import 'package:mizan/features/volume/domain/volume_calculator.dart';

void main() {
  test('calculator', () {
    final e = ExpressionEvaluator();
    expect(e.evaluate('2+3*4'), 14);
    expect(e.evaluate('-5+2.5'), -2.5);
    expect(e.evaluate('(1+2)*3'), 9);
    expect(() => e.evaluate('1/0'), throwsA(isA<DivisionByZeroFailure>()));
    expect(() => e.evaluate('2+'), throwsA(isA<InvalidInputFailure>()));
  });
  test('percentage', () {
    expect(PercentageCalculator.percentOf(15, 2000), 300);
    expect(PercentageCalculator.whatPercent(300, 1500), 20);
    expect(PercentageCalculator.change(500, 650), closeTo(30, 1e-9));
    expect(PercentageCalculator.change(1000, 800), closeTo(-20, 1e-9));
  });
  test('area/volume', () {
    expect(AreaCalculator.rectangle(10, 5), 50);
    expect(VolumeCalculator.box(10, 5, 3), 150);
    expect(() => AreaCalculator.rectangle(0, 5), throwsA(isA<InvalidInputFailure>()));
  });
  test('gold', () {
    final b = GoldCalculator.buy(weightGrams: 10, karat: 21, price24kPerGram: 100, charges: 50);
    expect(b.pureWeight, closeTo(8.75, 1e-9));
    expect(b.finalAmount, closeTo(925, 1e-9));
    final s = GoldCalculator.sell(weightGrams: 10, karat: 24, price24kPerGram: 100, deductions: 20);
    expect(s.finalAmount, 980);
  });
  test('shareholders', () {
    final r = ShareholderCalculator.allocate(
      shareholders: const [Shareholder('A', 600), Shareholder('B', 400)],
      revenue: 1500, expenses: 500);
    expect(r[0].amount, 600);
    expect(r[1].percentage, 40);
  });
  test('distance', () {
    final p = DistanceCalculator.reconstruct(u: 100, v: 50, depthZ: 2, fx: 100, fy: 100, cx: 50, cy: 50);
    expect(p.x, 1); expect(p.y, 0);
    expect(DistanceCalculator.euclidean(p), closeTo(2.236, 1e-3));
    expect(DistanceCalculator.pinhole(focalLengthPixels: 1000, actualDimension: 0.2, pixelDimension: 100), 2);
  });
  test('filter', () {
    expect(MeasurementFilter.robustDepth(const [
      DepthSample(2, .9), DepthSample(2.1, .9), DepthSample(0, .9), DepthSample(9, .1), DepthSample(1.9, .8),
    ]), closeTo(2.0, 1e-9));
    expect(MeasurementFilter.rejectOutliers([2, 2.1, 1.9, 2, 20]).contains(20), false);
  });
}
