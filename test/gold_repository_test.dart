import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/core/database/app_database.dart';
import 'package:mizan/core/error/failures.dart';
import 'package:mizan/features/exchange_rates/domain/entities.dart';
import 'package:mizan/features/gold_calculator/data/gold_local_data_source.dart';
import 'package:mizan/features/gold_calculator/data/gold_price_repository_impl.dart';
import 'package:mizan/features/gold_calculator/data/gold_remote_data_source.dart';

// Needs sqlite3 available to the test host (Windows: sqlite3.dll on PATH).
class _Remote implements GoldRemoteDataSource {
  int calls = 0;
  Object? error;
  @override
  Future<GoldKaratDto> fetchKarats() async {
    calls++;
    if (error != null) throw error!;
    return GoldKaratDto({24: 117.35}, DateTime.utc(2026, 12, 6, 11, 59));
  }
}

void main() {
  late AppDatabase db;
  late _Remote remote;
  late DateTime now;
  late GoldPriceRepositoryImpl repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    remote = _Remote();
    now = DateTime.utc(2026, 12, 6, 12);
    repo = GoldPriceRepositoryImpl(remote, GoldLocalDataSource(db), clock: () => now);
  });
  tearDown(() => db.close());

  test('fetch, serve from cache within 30 min, refetch after, force refresh', () async {
    expect((await repo.getGoldPrice()).freshness, DataFreshness.fresh);
    now = now.add(const Duration(minutes: 20));
    await repo.getGoldPrice();
    expect(remote.calls, 1);
    now = now.add(const Duration(minutes: 20));
    await repo.getGoldPrice();
    expect(remote.calls, 2);
    await repo.getGoldPrice(forceRefresh: true);
    expect(remote.calls, 3);
  });

  test('offline falls back to cache: cached, then outdated after 24h', () async {
    await repo.getGoldPrice();
    remote.error = const NetworkFailure();
    now = now.add(const Duration(hours: 3));
    final a = await repo.getGoldPrice();
    expect(a.freshness, DataFreshness.cached);
    expect(a.price.pricePerGram24kUsd, 117.35);
    now = now.add(const Duration(hours: 30));
    expect((await repo.getGoldPrice()).freshness, DataFreshness.outdated);
  });

  test('no cache + failure throws; auth failure with cache still serves cache', () async {
    remote.error = const NetworkFailure();
    expect(() => repo.getGoldPrice(), throwsA(isA<NetworkFailure>()));
    remote.error = null;
    await repo.getGoldPrice();
    remote.error = const AuthFailure();
    now = now.add(const Duration(hours: 1));
    expect((await repo.getGoldPrice()).freshness, DataFreshness.cached);
  });
}
