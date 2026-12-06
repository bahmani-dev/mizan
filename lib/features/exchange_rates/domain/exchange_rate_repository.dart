import 'entities.dart';

abstract class ExchangeRateRepository {
  Future<List<Currency>> getCurrencies({bool forceRefresh = false});

  /// [date] == null means the latest rate. For a date, the result is that day's
  /// rate (or the closest earlier published one), never today's rate.
  Future<RateResult> getRate({
    required String base,
    required String quote,
    DateTime? date,
    bool forceRefresh = false,
  });

  Future<RatesResult> getLatestRates({
    required String base,
    required List<String> quotes,
    bool forceRefresh = false,
  });
}
