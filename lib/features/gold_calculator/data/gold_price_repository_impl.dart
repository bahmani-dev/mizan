import '../../../core/error/failures.dart';
import '../../exchange_rates/domain/entities.dart';
import '../../exchange_rates/domain/rate_rules.dart';
import '../domain/entities.dart';
import '../domain/gold_price_repository.dart';
import 'gold_local_data_source.dart';
import 'gold_remote_data_source.dart';

class GoldPriceRepositoryImpl implements GoldPriceRepository {
  /// Free plan = 100 requests/hour for the whole account, so cache generously.
  static const ttl = Duration(minutes: 30);
  static const outdatedAfter = Duration(hours: 24);

  final GoldRemoteDataSource remote;
  final GoldLocalDataSource local;
  final DateTime Function() _clock;

  GoldPriceRepositoryImpl(this.remote, this.local, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  DataFreshness _cachedFreshness(GoldPrice p, DateTime now) => FreshnessPolicy.evaluate(
        fetchedAt: p.fetchedAt,
        now: now,
        fromNetwork: false,
        freshWindowOverride: ttl,
        outdatedWindowOverride: outdatedAfter,
      );

  @override
  Future<GoldPriceResult> getGoldPrice({bool forceRefresh = false}) async {
    final now = _clock();
    final cached = await local.get();
    if (cached != null && !forceRefresh && now.difference(cached.fetchedAt) < ttl) {
      return GoldPriceResult(cached, _cachedFreshness(cached, now));
    }
    try {
      final dto = await remote.fetchKarats();
      final p = GoldPrice(pricePerGram24kUsd: dto.gram24, providerUpdatedAt: dto.updatedAt, fetchedAt: now);
      await local.put(p);
      return GoldPriceResult(p, DataFreshness.fresh);
    } on Failure {
      if (cached != null) return GoldPriceResult(cached, _cachedFreshness(cached, now));
      rethrow;
    }
  }
}
