import '../../../core/error/failures.dart';
import 'entities.dart';
import 'exchange_rate_repository.dart';
import 'rate_rules.dart';

class ConvertCurrencyUseCase {
  final ExchangeRateRepository repo;
  const ConvertCurrencyUseCase(this.repo);

  Future<ConversionResult> call({
    required double amount,
    required String base,
    required String quote,
    DateTime? date,
    bool forceRefresh = false,
  }) async {
    if (!amount.isFinite || amount < 0) throw const InvalidInputFailure('Invalid amount');
    final r = await repo.getRate(base: base, quote: quote, date: date, forceRefresh: forceRefresh);
    return ConversionResult(
      amount: amount,
      converted: RateRules.convert(amount, r.rate.rate),
      rate: r.rate,
      freshness: r.freshness,
      requestedDate: date == null ? null : RateRules.dateOnly(date),
    );
  }
}
