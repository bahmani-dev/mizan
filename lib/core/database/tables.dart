// Drift schema. Run: dart run build_runner build --delete-conflicting-outputs
import 'package:drift/drift.dart';

class Preferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

class Favorites extends Table {
  TextColumn get toolKey => text()();
  IntColumn get position => integer()();
  @override
  Set<Column> get primaryKey => {toolKey};
}

class SelectedTopics extends Table {
  TextColumn get topic => text()();
  @override
  Set<Column> get primaryKey => {topic};
}

/// One row per (base, quote, requested date). requestedDate is 'latest' or yyyy-MM-dd.
/// rateDate is the date the provider actually published the rate for.
class CachedRates extends Table {
  TextColumn get base => text()();
  TextColumn get quote => text()();
  TextColumn get requestedDate => text()();
  TextColumn get rateDate => text()();
  RealColumn get rate => real()();
  DateTimeColumn get fetchedAt => dateTime()();
  @override
  Set<Column> get primaryKey => {base, quote, requestedDate};
}

class CachedCurrencies extends Table {
  TextColumn get code => text()();
  TextColumn get name => text()();
  TextColumn get symbol => text().nullable()();
  TextColumn get startDate => text().nullable()();
  DateTimeColumn get fetchedAt => dateTime()();
  @override
  Set<Column> get primaryKey => {code};
}

/// Gold spot price per gram (24K) in USD; other currencies are derived with FX rates.
class CachedGoldPrices extends Table {
  TextColumn get currency => text()();
  RealColumn get pricePerGram24k => real()();
  DateTimeColumn get providerUpdatedAt => dateTime()(); // time computed by the provider
  DateTimeColumn get fetchedAt => dateTime()(); // when this device retrieved it
  @override
  Set<Column> get primaryKey => {currency};
}
