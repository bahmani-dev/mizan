import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Preferences, Favorites, SelectedTopics, CachedRates, CachedCurrencies, CachedGoldPrices])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_open());
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // v1 cached_rates was unused; replace with the new shape and add currencies.
            await m.deleteTable('cached_rates');
            await m.createTable(cachedRates);
            await m.createTable(cachedCurrencies);
          }
          if (from < 3) {
            // cached_gold_prices was unused before v3; recreate with provider timestamp.
            await m.deleteTable('cached_gold_prices');
            await m.createTable(cachedGoldPrices);
          }
        },
      );
}

LazyDatabase _open() => LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      return NativeDatabase.createInBackground(File(p.join(dir.path, 'mizan.sqlite')));
    });
