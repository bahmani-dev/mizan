import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/core/error/failures.dart';
import 'package:mizan/core/utilities/number_parser.dart';
import 'package:mizan/features/exchange_rates/domain/entities.dart';
import 'package:mizan/features/exchange_rates/domain/rate_rules.dart';

void main() {
  final today = DateTime.utc(2026, 12, 6);

  test('convert', () => expect(RateRules.convert(100, 70.5), closeTo(7050, 1e-9)));

  test('requested date validation', () {
    RateRules.validateRequestedDate(DateTime.utc(2026, 12, 1), today); // ok
    expect(() => RateRules.validateRequestedDate(DateTime.utc(2026, 12, 7), today),
        throwsA(isA<HistoricalRateUnavailableFailure>()));
    expect(() => RateRules.validateRequestedDate(DateTime.utc(2001, 1, 1), today, earliest: DateTime.utc(2003, 1, 1)),
        throwsA(isA<HistoricalRateUnavailableFailure>()));
  });

  test('returned date validation never accepts later or far-older dates', () {
    final req = DateTime.utc(2026, 12, 6); // Sunday
    RateRules.validateReturnedDate(req, DateTime.utc(2026, 12, 4)); // Friday carry-back ok
    expect(() => RateRules.validateReturnedDate(req, DateTime.utc(2026, 12, 8)), throwsA(isA<HistoricalRateUnavailableFailure>()));
    expect(() => RateRules.validateReturnedDate(req, DateTime.utc(2026, 11, 1)), throwsA(isA<HistoricalRateUnavailableFailure>()));
  });

  test('iso round trip', () => expect(RateRules.iso(RateRules.parseIso('2026-01-05')), '2026-01-05'));

  test('freshness policy', () {
    final now = DateTime.utc(2026, 12, 6, 12);
    DataFreshness f(Duration age, {bool net = false, bool hist = false}) => FreshnessPolicy.evaluate(
        fetchedAt: now.subtract(age), now: now, fromNetwork: net, historical: hist);
    expect(f(Duration.zero, net: true), DataFreshness.fresh);
    expect(f(const Duration(minutes: 5)), DataFreshness.fresh);
    expect(f(const Duration(hours: 5)), DataFreshness.cached);
    expect(f(const Duration(hours: 40)), DataFreshness.outdated);
    expect(f(const Duration(days: 400), hist: true), DataFreshness.cached);
  });

  test('number parser', () {
    expect(parseLocalizedNumber('1,5'), 1.5);
    expect(parseLocalizedNumber('1,234.5'), 1234.5);
    expect(parseLocalizedNumber('۱۲۳٫۵'), 123.5);
    expect(parseLocalizedNumber('٣٠٠'), 300);
    expect(parseLocalizedNumber(''), isNull);
    expect(parseLocalizedNumber('abc'), isNull);
  });
}
