import '../../../core/error/failures.dart';
import '../domain/entities.dart';
import '../domain/exchange_rate_repository.dart';
import '../domain/rate_rules.dart';
import 'exchange_rate_local_data_source.dart';
import 'frankfurter_remote_data_source.dart';

class ExchangeRateRepositoryImpl implements ExchangeRateRepository {
  static const latestTtl = Duration(minutes: 15); // avoid needless API calls
  static const currenciesTtl = Duration(days: 7);

  final ExchangeRateRemoteDataSource remote;
  final ExchangeRateLocalDataSource local;
  final DateTime Function() _clock;

  ExchangeRateRepositoryImpl(this.remote, this.local, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  String _code(String c) {
    final u = c.trim().toUpperCase();
    if (!RegExp(r'^[A-Z]{3}$').hasMatch(u)) throw const InvalidInputFailure('Invalid currency code');
    return u;
  }

  @override
  Future<List<Currency>> getCurrencies({bool forceRefresh = false}) async {
    final cached = await local.getCurrencies();
    final now = _clock();
    if (!forceRefresh &&
        cached.items.isNotEmpty &&
        cached.fetchedAt != null &&
        now.difference(cached.fetchedAt!) < currenciesTtl) {
      return cached.items;
    }
    try {
      final dtos = await remote.fetchCurrencies();
      final list = [
        for (final d in dtos)
          if (d.type == 'currency')
            Currency(
              code: d.code.toUpperCase(),
              name: d.name,
              symbol: d.symbol,
              startDate: d.startDate == null ? null : RateRules.parseIso(d.startDate!),
            )
      ]..sort((a, b) => a.code.compareTo(b.code));
      if (list.isEmpty) throw const ParseFailure();
      await local.putCurrencies(list, now);
      return list;
    } on Failure {
      if (cached.items.isNotEmpty) return cached.items;
      rethrow;
    }
  }

  @override
  Future<RateResult> getRate({
    required String base,
    required String quote,
    DateTime? date,
    bool forceRefresh = false,
  }) async {
    final now = _clock();
    final today = RateRules.dateOnly(now);
    final b = _code(base), q = _code(quote);
    final requested = date == null ? null : RateRules.dateOnly(date);

    if (requested != null) {
      DateTime? earliest;
      final known = await local.getCurrencies();
      for (final c in known.items) {
        if ((c.code == b || c.code == q) && c.startDate != null) {
          if (earliest == null || c.startDate!.isAfter(earliest)) earliest = c.startDate;
        }
      }
      RateRules.validateRequestedDate(requested, today, earliest: earliest);
    }

    if (b == q) {
      return RateResult(
        ExchangeRate(base: b, quote: q, rate: 1, rateDate: requested ?? today, fetchedAt: now),
        DataFreshness.fresh,
      );
    }

    final key = requested == null ? 'latest' : RateRules.iso(requested);
    final historical = requested != null;
    final cached = await local.getRate(b, q, key);

    if (cached != null && !forceRefresh) {
      // Historical rates are stable: serve from cache. Latest: only while recent.
      if (historical || now.difference(cached.fetchedAt) < latestTtl) {
        return RateResult(
          cached,
          FreshnessPolicy.evaluate(fetchedAt: cached.fetchedAt, now: now, fromNetwork: false, historical: historical),
        );
      }
    }

    try {
      final dto = await remote.fetchRate(b, q, date: historical ? key : null);
      final rateDate = RateRules.parseIso(dto.date);
      if (requested != null) RateRules.validateReturnedDate(requested, rateDate);
      final rate = ExchangeRate(base: b, quote: q, rate: dto.rate, rateDate: rateDate, fetchedAt: now);
      await local.putRate(rate, key);
      return RateResult(rate, DataFreshness.fresh);
    } on HistoricalRateUnavailableFailure {
      rethrow;
    } on NotFoundFailure {
      if (historical) throw const HistoricalRateUnavailableFailure();
      if (cached != null) return _fromCache(cached, now, historical);
      rethrow;
    } on InvalidInputFailure {
      if (historical) throw const HistoricalRateUnavailableFailure();
      rethrow;
    } on Failure {
      if (cached != null) return _fromCache(cached, now, historical);
      rethrow;
    }
  }

  RateResult _fromCache(ExchangeRate c, DateTime now, bool historical) => RateResult(
        c,
        FreshnessPolicy.evaluate(fetchedAt: c.fetchedAt, now: now, fromNetwork: false, historical: historical),
      );

  @override
  Future<RatesResult> getLatestRates({
    required String base,
    required List<String> quotes,
    bool forceRefresh = false,
  }) async {
    final now = _clock();
    final b = _code(base);
    final qs = quotes.map(_code).where((q) => q != b).toSet().toList();
    if (qs.isEmpty) throw const InvalidInputFailure('No quote currencies');

    final cached = <ExchangeRate>[];
    for (final q in qs) {
      final r = await local.getRate(b, q, 'latest');
      if (r != null) cached.add(r);
    }
    DateTime? oldest() => cached.isEmpty
        ? null
        : cached.map((r) => r.fetchedAt).reduce((a, c) => a.isBefore(c) ? a : c);

    RatesResult fromCache() {
      final o = oldest()!;
      return RatesResult(cached, FreshnessPolicy.evaluate(fetchedAt: o, now: now, fromNetwork: false), o);
    }

    if (!forceRefresh && cached.length == qs.length && now.difference(oldest()!) < latestTtl) {
      return fromCache();
    }

    try {
      final dtos = await remote.fetchRates(b, qs);
      final rates = [
        for (final d in dtos)
          if (qs.contains(d.quote.toUpperCase()))
            ExchangeRate(
              base: b,
              quote: d.quote.toUpperCase(),
              rate: d.rate,
              rateDate: RateRules.parseIso(d.date),
              fetchedAt: now,
            )
      ]..sort((x, y) => qs.indexOf(x.quote).compareTo(qs.indexOf(y.quote)));
      if (rates.isEmpty) throw const NotFoundFailure();
      for (final r in rates) {
        await local.putRate(r, 'latest');
      }
      return RatesResult(rates, DataFreshness.fresh, now);
    } on Failure {
      if (cached.isNotEmpty) return fromCache();
      rethrow;
    }
  }
}
