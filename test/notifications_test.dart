import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/core/database/app_database.dart';
import 'package:mizan/features/exchange_rates/domain/entities.dart';
import 'package:mizan/features/gold_calculator/domain/entities.dart';
import 'package:mizan/features/notifications/data/notification_prefs_repository.dart';
import 'package:mizan/features/notifications/domain/notification_content.dart';
import 'package:mizan/features/notifications/domain/notification_planner.dart';
import 'package:mizan/features/notifications/domain/notification_prefs.dart';
import 'package:mizan/core/notifications/notification_service.dart';
import 'package:mizan/features/widgets/domain/widget_content.dart';

void main() {
  group('quiet hours', () {
    test('overnight window', () {
      expect(NotificationPlanner.isInQuietHours(23 * 60, 22 * 60, 7 * 60), true);
      expect(NotificationPlanner.isInQuietHours(0, 22 * 60, 7 * 60), true);
      expect(NotificationPlanner.isInQuietHours(6 * 60 + 59, 22 * 60, 7 * 60), true);
      expect(NotificationPlanner.isInQuietHours(7 * 60, 22 * 60, 7 * 60), false);
      expect(NotificationPlanner.isInQuietHours(12 * 60, 22 * 60, 7 * 60), false);
      expect(NotificationPlanner.isInQuietHours(21 * 60 + 59, 22 * 60, 7 * 60), false);
    });
    test('same-day window and empty window', () {
      expect(NotificationPlanner.isInQuietHours(14 * 60, 13 * 60, 15 * 60), true);
      expect(NotificationPlanner.isInQuietHours(15 * 60, 13 * 60, 15 * 60), false);
      expect(NotificationPlanner.isInQuietHours(100, 500, 500), false);
    });
    test('effective delivery time moves to the end of quiet hours', () {
      const inside = NotificationPrefs(quietEnabled: true, timeMinutes: 23 * 60);
      expect(NotificationPlanner.effectiveMinutes(inside), 7 * 60);
      expect(NotificationPlanner.effectiveMinutes(inside.copyWith(quietEnabled: false)), 23 * 60);
      expect(NotificationPlanner.effectiveMinutes(inside.copyWith(timeMinutes: 12 * 60)), 12 * 60);
    });
    test('shouldShowNow respects master switch and quiet hours', () {
      const on = NotificationPrefs(masterEnabled: true, quietEnabled: true);
      expect(NotificationPlanner.shouldShowNow(on, DateTime(2026, 12, 6, 23, 30)), false);
      expect(NotificationPlanner.shouldShowNow(on, DateTime(2026, 12, 6, 10)), true);
      expect(NotificationPlanner.shouldShowNow(on.copyWith(masterEnabled: false), DateTime(2026, 12, 6, 10)), false);
      expect(NotificationPlanner.shouldShowNow(on.copyWith(quietEnabled: false), DateTime(2026, 12, 6, 23, 30)), true);
    });
  });

  group('topics and kinds', () {
    const p = NotificationPrefs(masterEnabled: true, ratesEnabled: true, goldEnabled: true);
    test('aligned with topics of interest', () {
      expect(NotificationPlanner.activeKinds(p, ['currency', 'gold']), {NotificationKind.rates, NotificationKind.gold});
      expect(NotificationPlanner.activeKinds(p, ['gold']), {NotificationKind.gold});
      expect(NotificationPlanner.activeKinds(p, ['area']), isEmpty);
      expect(NotificationPlanner.activeKinds(p.copyWith(masterEnabled: false), ['currency', 'gold']), isEmpty);
    });
    test('FCM topic names are per language', () {
      expect(NotificationPlanner.fcmTopics(p, ['currency', 'gold'], 'fa'), {'rates_fa', 'gold_fa'});
      expect(NotificationPlanner.fcmTopics(p.copyWith(goldEnabled: false), ['currency', 'gold'], 'ps'), {'rates_ps'});
      expect(NotificationPlanner.fcmTopics(const NotificationPrefs(), ['currency'], 'en'), isEmpty);
    });
  });

  test('prefs JSON round trip and clamping', () {
    const p = NotificationPrefs(masterEnabled: true, ratesEnabled: true, timeMinutes: 8 * 60 + 30, quietEnabled: true);
    final back = NotificationPrefs.fromJson(p.toJson());
    expect(back.timeMinutes, 510);
    expect(back.masterEnabled, true);
    expect(back.goldEnabled, false);
    expect(NotificationPrefs.fromJson({'timeMinutes': 5000}).timeMinutes, 1439);
    expect(NotificationPrefs.fromJson({'timeMinutes': -5}).timeMinutes, 0);
    expect(NotificationPrefs.fromJson({}).timeMinutes, 540);
  });

  test('route allow-list rejects unknown payloads', () {
    expect(safeRoute('/gold'), '/gold');
    expect(safeRoute('/exchange'), '/exchange');
    expect(safeRoute('/settings'), isNull);
    expect(safeRoute('https://evil.example'), isNull);
    expect(safeRoute(null), isNull);
  });

  test('time formatting', () => expect(NotificationPlanner.formatMinutes(7 * 60 + 5), '07:05'));

  group('content', () {
    final rates = [
      ExchangeRate(base: 'AFN', quote: 'USD', rate: 0.015, rateDate: DateTime.utc(2026, 12, 5), fetchedAt: DateTime.utc(2026, 12, 6)),
      ExchangeRate(base: 'AFN', quote: 'PKR', rate: 4.0, rateDate: DateTime.utc(2026, 12, 5), fetchedAt: DateTime.utc(2026, 12, 6)),
    ];
    final gold = LocalGoldPrice(
      currency: 'AFN',
      pricePerGram24k: 7200,
      fxRate: 70,
      providerUpdatedAt: DateTime.utc(2026, 12, 6, 9),
      fetchedAt: DateTime.utc(2026, 12, 6, 9, 5),
      goldFreshness: DataFreshness.fresh,
      fxFreshness: DataFreshness.fresh,
    );
    test('notification lines', () {
      expect(NotificationContentBuilder.rateLines(rates), ['1 USD = 66.67 AFN', '1 PKR = 0.25 AFN']);
      expect(NotificationContentBuilder.goldLines(gold), ['22K: 6,600 AFN/g', '21K: 6,300 AFN/g']);
    });
    test('widget text is compact and prices only', () {
      expect(WidgetContentBuilder.rates(rates), 'USD 66.67\nPKR 0.25');
      expect(WidgetContentBuilder.gold(gold), '22K 6,600\n21K 6,300');
    });
  });

  group('prefs repository (needs sqlite3)', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('defaults, save/load, topics', () async {
      final repo = NotificationPrefsRepository(db);
      expect((await repo.load()).masterEnabled, false);
      await repo.save(const NotificationPrefs(masterEnabled: true, goldEnabled: true, timeMinutes: 600));
      final p = await repo.load();
      expect(p.masterEnabled, true);
      expect(p.timeMinutes, 600);
      await repo.saveTopics({'rates_en', 'gold_en'});
      expect(await repo.loadTopics(), {'rates_en', 'gold_en'});
    });
  });
}
