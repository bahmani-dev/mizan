import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/core/error/failures.dart';
import 'package:mizan/features/exchange_rates/domain/entities.dart';
import 'package:mizan/features/exchange_rates/domain/exchange_rate_repository.dart';
import 'package:mizan/features/gold_calculator/domain/entities.dart';
import 'package:mizan/features/gold_calculator/domain/get_local_gold_price.dart';
import 'package:mizan/features/gold_calculator/domain/gold_calculator.dart';
import 'package:mizan/features/gold_calculator/domain/gold_price_repository.dart';

class _Gold implements GoldPriceRepository {
  final DataFreshness f;
  _Gold(this.f);
  @override
  Future<GoldPriceResult> getGoldPrice({bool forceRefresh = false}) async => GoldPriceResult(
      GoldPrice(
          pricePerGram24kUsd: 100,
          providerUpdatedAt: DateTime.utc(2026, 12, 6, 10),
          fetchedAt: DateTime.utc(2026, 12, 6, 10, 5)),
      f);
}

class _Fx implements ExchangeRateRepository {
  final DataFreshness f;
  _Fx(this.f);
  @override
  Future<RateResult> getRate({required String base, required String quote, DateTime? date, bool forceRefresh = false}) async =>
      RateResult(
          ExchangeRate(
              base: base, quote: quote, rate: 70, rateDate: DateTime.utc(2026, 12, 5), fetchedAt: DateTime.utc(2026, 12, 6, 9)),
          f);
  @override
  Future<List<Currency>> getCurrencies({bool forceRefresh = false}) async => [];
  @override
  Future<RatesResult> getLatestRates({required String base, required List<String> quotes, bool forceRefresh = false}) =>
      throw UnimplementedError();
}

void main() {
  test('purity of supported karats', () {
    expect(GoldCalculator.supportedKarats, [24, 22, 21, 18, 14]);
    expect(GoldCalculator.purity(24), 1);
    expect(GoldCalculator.purity(18), 0.75);
    expect(GoldCalculator.purity(21), 0.875);
  });

  test('buy: percentages apply to gross and add up', () {
    final r = GoldCalculator.buy(
        weightGrams: 10, karat: 21, price24kPerGram: 100, additionalChargesPct: 5, otherFeesPct: 2);
    expect(r.pureWeight, closeTo(8.75, 1e-9));
    expect(r.gross, closeTo(875, 1e-9));
    expect(r.lines[0].amount, closeTo(43.75, 1e-9));
    expect(r.lines[1].amount, closeTo(17.5, 1e-9));
    expect(r.finalAmount, closeTo(936.25, 1e-9));
    expect(r.pricePerGramAtKarat, closeTo(87.5, 1e-9));
  });

  test('sell: deductions reduce gross', () {
    final r = GoldCalculator.sell(
        weightGrams: 10, karat: 21, price24kPerGram: 100, deductionsPct: 3, otherChargesPct: 1);
    expect(r.finalAmount, closeTo(840, 1e-9));
    expect(r.adjustmentsTotal, closeTo(35, 1e-9));
  });

  test('every supported karat gives karat/24 of the 24K value', () {
    for (final k in GoldCalculator.supportedKarats) {
      final r = GoldCalculator.buy(weightGrams: 1, karat: k, price24kPerGram: 240);
      expect(r.gross, closeTo(10.0 * k, 1e-9));
    }
  });

  test('validation', () {
    expect(() => GoldCalculator.buy(weightGrams: 0, karat: 21, price24kPerGram: 100), throwsA(isA<InvalidInputFailure>()));
    expect(() => GoldCalculator.buy(weightGrams: 1, karat: 20, price24kPerGram: 100), throwsA(isA<InvalidInputFailure>()));
    expect(() => GoldCalculator.buy(weightGrams: 1, karat: 21, price24kPerGram: -1), throwsA(isA<InvalidInputFailure>()));
    expect(() => GoldCalculator.buy(weightGrams: 1, karat: 21, price24kPerGram: 1, otherFeesPct: 101),
        throwsA(isA<PercentRangeFailure>()));
    expect(() => GoldCalculator.sell(weightGrams: 1, karat: 21, price24kPerGram: 1, deductionsPct: 60, otherChargesPct: 50),
        throwsA(isA<PercentRangeFailure>()));
    expect(() => GoldCalculator.sell(weightGrams: 1, karat: 21, price24kPerGram: 1, deductionsPct: -1),
        throwsA(isA<PercentRangeFailure>()));
  });

  test('local price: USD passthrough, AFN conversion, worst freshness wins', () async {
    final usd = await GetLocalGoldPriceUseCase(_Gold(DataFreshness.fresh), _Fx(DataFreshness.fresh))(currency: 'usd');
    expect(usd.pricePerGram24k, 100);
    final afn = await GetLocalGoldPriceUseCase(_Gold(DataFreshness.fresh), _Fx(DataFreshness.outdated))(currency: 'AFN');
    expect(afn.pricePerGram24k, 7000);
    expect(afn.pricePerGramAt(22), closeTo(7000 * 22 / 24, 1e-9));
    expect(afn.freshness, DataFreshness.outdated);
    expect(afn.fetchedAt, DateTime.utc(2026, 12, 6, 9)); // older of the two
  });
}
