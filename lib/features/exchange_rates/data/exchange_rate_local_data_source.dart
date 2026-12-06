import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../domain/entities.dart';
import '../domain/rate_rules.dart';

class ExchangeRateLocalDataSource {
  final AppDatabase db;
  ExchangeRateLocalDataSource(this.db);

  Future<ExchangeRate?> getRate(String base, String quote, String key) async {
    final row = await (db.select(db.cachedRates)
          ..where((t) => t.base.equals(base) & t.quote.equals(quote) & t.requestedDate.equals(key)))
        .getSingleOrNull();
    if (row == null) return null;
    return ExchangeRate(
      base: row.base,
      quote: row.quote,
      rate: row.rate,
      rateDate: RateRules.parseIso(row.rateDate),
      fetchedAt: row.fetchedAt,
    );
  }

  Future<void> putRate(ExchangeRate r, String key) => db.into(db.cachedRates).insertOnConflictUpdate(
        CachedRatesCompanion.insert(
          base: r.base,
          quote: r.quote,
          requestedDate: key,
          rateDate: RateRules.iso(r.rateDate),
          rate: r.rate,
          fetchedAt: r.fetchedAt,
        ),
      );

  Future<({List<Currency> items, DateTime? fetchedAt})> getCurrencies() async {
    final rows = await db.select(db.cachedCurrencies).get();
    final items = [
      for (final r in rows)
        Currency(
          code: r.code,
          name: r.name,
          symbol: r.symbol,
          startDate: r.startDate == null ? null : RateRules.parseIso(r.startDate!),
        )
    ]..sort((a, b) => a.code.compareTo(b.code));
    return (items: items, fetchedAt: rows.isEmpty ? null : rows.first.fetchedAt);
  }

  Future<void> putCurrencies(List<Currency> list, DateTime at) => db.transaction(() async {
        await db.delete(db.cachedCurrencies).go();
        await db.batch((b) => b.insertAll(db.cachedCurrencies, [
              for (final c in list)
                CachedCurrenciesCompanion.insert(
                  code: c.code,
                  name: c.name,
                  symbol: Value(c.symbol),
                  startDate: Value(c.startDate == null ? null : RateRules.iso(c.startDate!)),
                  fetchedAt: at,
                )
            ]));
      });
}
