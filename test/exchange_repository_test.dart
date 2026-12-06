import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/core/database/app_database.dart';
import 'package:mizan/core/error/failures.dart';
import 'package:mizan/features/exchange_rates/data/exchange_rate_local_data_source.dart';
import 'package:mizan/features/exchange_rates/data/exchange_rate_repository_impl.dart';
import 'package:mizan/features/exchange_rates/data/frankfurter_remote_data_source.dart';
import 'package:mizan/features/exchange_rates/domain/entities.dart';

// Needs sqlite3 available to the test host (Windows: sqlite3.dll on PATH).
class FakeRemote implements ExchangeRateRemoteDataSource {
  int calls = 0;
  Object? error;
  RateDto Function(String base, String quote, String? date)? onRate;

  @override
  Future<RateDto> fetchRate(String base, String quote, {String? date}) async {
    calls++;
    if (error != null) throw error!;
    return onRate!(base, quote, date);
  }

  @override
  Future<List<RateDto>> fetchRates(String base, List<String> quotes) async {
    calls++;
    if (error != null) throw error!;
    return [for (final q in quotes) RateDto(date: '2026-12-05', base: base, quote: q, rate: 0.015)];
  }

  @override
  Future<List<CurrencyDto>> fetchCurrencies() async => throw UnimplementedError();
}

void main() {
  late AppDatabase db;
  late FakeRemote remote;
  late DateTime now;
  late ExchangeRateRepositoryImpl repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    remote = FakeRemote()..onRate = (b, q, d) => RateDto(date: d ?? '2026-12-04', base: b, quote: q, rate: 67.5);
    now = DateTime.utc(2026, 12, 6, 12);
    repo = ExchangeRateRepositoryImpl(remote, ExchangeRateLocalDataSource(db), clock: () => now);
  });
  tearDown(() => db.close());

  test('latest: fresh, then recent cache without network, then stale fallback offline', () async {
    final a = await repo.getRate(base: 'usd', quote: 'afn');
    expect(a.freshness, DataFreshness.fresh);
    expect(remote.calls, 1);

    now = now.add(const Duration(minutes: 5));
    final b = await repo.getRate(base: 'USD', quote: 'AFN');
    expect(b.freshness, DataFreshness.fresh);
    expect(remote.calls, 1); // no extra API request

    now = now.add(const Duration(hours: 5));
    remote.error = const NetworkFailure();
    final c = await repo.getRate(base: 'USD', quote: 'AFN');
    expect(c.freshness, DataFreshness.cached);

    now = now.add(const Duration(hours: 40));
    final d = await repo.getRate(base: 'USD', quote: 'AFN');
    expect(d.freshness, DataFreshness.outdated);
  });

  test('offline with no cache throws NetworkFailure', () async {
    remote.error = const NetworkFailure();
    expect(() => repo.getRate(base: 'USD', quote: 'AFN'), throwsA(isA<NetworkFailure>()));
  });

  test('historical: future date rejected without any network call', () async {
    expect(() => repo.getRate(base: 'USD', quote: 'AFN', date: DateTime.utc(2026, 12, 20)),
        throwsA(isA<HistoricalRateUnavailableFailure>()));
    expect(remote.calls, 0);
  });

  test('historical: provider 404 becomes HistoricalRateUnavailable, never today\'s rate', () async {
    remote.error = const NotFoundFailure();
    expect(() => repo.getRate(base: 'USD', quote: 'AFN', date: DateTime.utc(2026, 12, 1)),
        throwsA(isA<HistoricalRateUnavailableFailure>()));
  });

  test('historical: provider returning a later date is rejected', () async {
    remote.onRate = (b, q, d) => RateDto(date: '2026-12-06', base: b, quote: q, rate: 70);
    expect(() => repo.getRate(base: 'USD', quote: 'AFN', date: DateTime.utc(2026, 12, 1)),
        throwsA(isA<HistoricalRateUnavailableFailure>()));
  });

  test('historical: weekend request accepts earlier Friday rate and exposes it', () async {
    remote.onRate = (b, q, d) => RateDto(date: '2026-12-04', base: b, quote: q, rate: 67.1);
    final r = await repo.getRate(base: 'USD', quote: 'AFN', date: DateTime.utc(2026, 12, 6));
    expect(r.rate.rateDate, DateTime.utc(2026, 12, 4));
    // second call served from cache (historical rates are stable)
    await repo.getRate(base: 'USD', quote: 'AFN', date: DateTime.utc(2026, 12, 6));
    expect(remote.calls, 1);
  });

  test('latest list for dashboard is cached and falls back offline', () async {
    final a = await repo.getLatestRates(base: 'AFN', quotes: ['USD', 'EUR']);
    expect(a.rates.length, 2);
    now = now.add(const Duration(hours: 3));
    remote.error = const NetworkFailure();
    final b = await repo.getLatestRates(base: 'AFN', quotes: ['USD', 'EUR']);
    expect(b.freshness, DataFreshness.cached);
  });

  test('invalid currency code rejected', () {
    expect(() => repo.getRate(base: 'US', quote: 'AFN'), throwsA(isA<InvalidInputFailure>()));
  });
}
