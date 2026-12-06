enum DataFreshness { fresh, cached, outdated }

class Currency {
  final String code, name;
  final String? symbol;
  final DateTime? startDate;
  const Currency({required this.code, required this.name, this.symbol, this.startDate});
}

class ExchangeRate {
  final String base, quote;
  final double rate;
  final DateTime rateDate; // date the provider published this rate for (UTC, date only)
  final DateTime fetchedAt;
  const ExchangeRate({
    required this.base,
    required this.quote,
    required this.rate,
    required this.rateDate,
    required this.fetchedAt,
  });
}

class RateResult {
  final ExchangeRate rate;
  final DataFreshness freshness;
  const RateResult(this.rate, this.freshness);
}

class RatesResult {
  final List<ExchangeRate> rates;
  final DataFreshness freshness;
  final DateTime fetchedAt;
  const RatesResult(this.rates, this.freshness, this.fetchedAt);
}

class ConversionResult {
  final double amount, converted;
  final ExchangeRate rate;
  final DataFreshness freshness;
  final DateTime? requestedDate;
  const ConversionResult({
    required this.amount,
    required this.converted,
    required this.rate,
    required this.freshness,
    this.requestedDate,
  });

  /// True when the provider had to use an earlier date (weekend / holiday).
  bool get usedDifferentDate => requestedDate != null && requestedDate != rate.rateDate;
}
