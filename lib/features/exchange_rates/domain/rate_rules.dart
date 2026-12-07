import '../../../core/error/failures.dart';
import 'entities.dart';

class RateRules {
  /// Largest gap accepted between a requested date and the rate's own date
  /// (weekends and public holidays). Anything older is treated as unavailable.
  static const maxCarryBackDays = 7;

  static DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  static String iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static DateTime parseIso(String s) {
    final p = DateTime.parse(s);
    return DateTime.utc(p.year, p.month, p.day);
  }

  static double convert(double amount, double rate) => amount * rate;

  static void validateRequestedDate(DateTime requested, DateTime today, {DateTime? earliest}) {
    if (requested.isAfter(today)) throw const HistoricalRateUnavailableFailure('Date is in the future');
    if (earliest != null && requested.isBefore(earliest)) {
      throw const HistoricalRateUnavailableFailure('Before the currency has rates');
    }
  }

  /// The provider must not return a rate dated after the requested day, nor one
  /// so old that it is clearly not that day's rate.
  static void validateReturnedDate(DateTime requested, DateTime returned) {
    if (returned.isAfter(requested)) {
      throw const HistoricalRateUnavailableFailure('Provider returned a later date');
    }
    if (requested.difference(returned).inDays > maxCarryBackDays) {
      throw const HistoricalRateUnavailableFailure('No rate near the requested date');
    }
  }
}

class FreshnessPolicy {
  static const freshWindow = Duration(minutes: 15);
  static const outdatedAfter = Duration(hours: 36);

  /// Defaults suit daily FX rates; gold passes tighter windows.
  static DataFreshness evaluate({
    required DateTime fetchedAt,
    required DateTime now,
    required bool fromNetwork,
    bool historical = false,
    Duration freshWindowOverride = freshWindow,
    Duration outdatedWindowOverride = outdatedAfter,
  }) {
    if (historical) return fromNetwork ? DataFreshness.fresh : DataFreshness.cached;
    final age = now.difference(fetchedAt);
    if (fromNetwork || age < freshWindowOverride) return DataFreshness.fresh;
    return age > outdatedWindowOverride ? DataFreshness.outdated : DataFreshness.cached;
  }
}
