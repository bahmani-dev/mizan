import '../../exchange_rates/domain/entities.dart';
import '../../exchange_rates/domain/exchange_rate_repository.dart';
import 'entities.dart';
import 'gold_price_repository.dart';

class GetLocalGoldPriceUseCase {
  final GoldPriceRepository gold;
  final ExchangeRateRepository fx;
  const GetLocalGoldPriceUseCase(this.gold, this.fx);

  Future<LocalGoldPrice> call({required String currency, bool forceRefresh = false}) async {
    final cur = currency.trim().toUpperCase();
    final g = await gold.getGoldPrice(forceRefresh: forceRefresh);
    if (cur == 'USD') {
      return LocalGoldPrice(
        currency: 'USD',
        pricePerGram24k: g.price.pricePerGram24kUsd,
        fxRate: 1,
        providerUpdatedAt: g.price.providerUpdatedAt,
        fetchedAt: g.price.fetchedAt,
        goldFreshness: g.freshness,
        fxFreshness: DataFreshness.fresh,
      );
    }
    final r = await fx.getRate(base: 'USD', quote: cur, forceRefresh: forceRefresh);
    final older = r.rate.fetchedAt.isBefore(g.price.fetchedAt) ? r.rate.fetchedAt : g.price.fetchedAt;
    return LocalGoldPrice(
      currency: cur,
      pricePerGram24k: g.price.pricePerGram24kUsd * r.rate.rate,
      fxRate: r.rate.rate,
      providerUpdatedAt: g.price.providerUpdatedAt,
      fetchedAt: older,
      goldFreshness: g.freshness,
      fxFreshness: r.freshness,
    );
  }
}
