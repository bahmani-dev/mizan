import '../../../core/database/app_database.dart';
import '../domain/entities.dart';

class GoldLocalDataSource {
  static const _key = 'USD';
  final AppDatabase db;
  GoldLocalDataSource(this.db);

  Future<GoldPrice?> get() async {
    final row = await (db.select(db.cachedGoldPrices)..where((t) => t.currency.equals(_key))).getSingleOrNull();
    if (row == null) return null;
    return GoldPrice(
      pricePerGram24kUsd: row.pricePerGram24k,
      providerUpdatedAt: row.providerUpdatedAt,
      fetchedAt: row.fetchedAt,
    );
  }

  Future<void> put(GoldPrice p) => db.into(db.cachedGoldPrices).insertOnConflictUpdate(
        CachedGoldPricesCompanion.insert(
          currency: _key,
          pricePerGram24k: p.pricePerGram24kUsd,
          providerUpdatedAt: p.providerUpdatedAt,
          fetchedAt: p.fetchedAt,
        ),
      );
}
