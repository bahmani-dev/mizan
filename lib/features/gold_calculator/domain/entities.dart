import '../../exchange_rates/domain/entities.dart';
import 'gold_calculator.dart';

/// 24K gold price per gram in USD, as published by the provider.
class GoldPrice {
  final double pricePerGram24kUsd;
  final DateTime providerUpdatedAt, fetchedAt;
  const GoldPrice({required this.pricePerGram24kUsd, required this.providerUpdatedAt, required this.fetchedAt});
}

class GoldPriceResult {
  final GoldPrice price;
  final DataFreshness freshness;
  const GoldPriceResult(this.price, this.freshness);
}

/// Gold price expressed in a display currency (USD price × Frankfurter FX rate).
class LocalGoldPrice {
  final String currency;
  final double pricePerGram24k, fxRate;
  final DateTime providerUpdatedAt, fetchedAt;
  final DataFreshness goldFreshness, fxFreshness;
  const LocalGoldPrice({
    required this.currency,
    required this.pricePerGram24k,
    required this.fxRate,
    required this.providerUpdatedAt,
    required this.fetchedAt,
    required this.goldFreshness,
    required this.fxFreshness,
  });

  /// The weaker of the two sources decides what the UI tells the user.
  DataFreshness get freshness =>
      DataFreshness.values[goldFreshness.index > fxFreshness.index ? goldFreshness.index : fxFreshness.index];

  double pricePerGramAt(int karat) => pricePerGram24k * GoldCalculator.purity(karat);
}
