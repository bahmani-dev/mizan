import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/utilities/formatters.dart';
import '../../exchange_rates/presentation/exchange_providers.dart';
import '../../gold_calculator/presentation/gold_providers.dart';
import '../../settings/presentation/settings_providers.dart';
import '../data/notification_prefs_repository.dart';
import '../domain/notification_content.dart';
import '../domain/notification_planner.dart';
import '../domain/notification_prefs.dart';

class NotificationState {
  final NotificationPrefs prefs;
  final bool permissionGranted, permissionDenied, firebaseReady;
  const NotificationState({
    required this.prefs,
    this.permissionGranted = false,
    this.permissionDenied = false,
    this.firebaseReady = false,
  });
  NotificationState copyWith(
          {NotificationPrefs? prefs,
          bool? permissionGranted,
          bool? permissionDenied,
          bool? firebaseReady}) =>
      NotificationState(
        prefs: prefs ?? this.prefs,
        permissionGranted: permissionGranted ?? this.permissionGranted,
        permissionDenied: permissionDenied ?? this.permissionDenied,
        firebaseReady: firebaseReady ?? this.firebaseReady,
      );
}

// Overridden in main() after the database is open.
final initialNotificationPrefsProvider =
    Provider<NotificationPrefs>((ref) => throw UnimplementedError());
final notificationServiceProvider = Provider((ref) => NotificationService());
final notificationPrefsRepositoryProvider =
    Provider((ref) => NotificationPrefsRepository(ref.watch(databaseProvider)));

final notificationControllerProvider =
    NotifierProvider<NotificationController, NotificationState>(
        NotificationController.new);

class NotificationController extends Notifier<NotificationState> {
  String _language = 'en';
  bool _ready = false;

  NotificationService get _service => ref.read(notificationServiceProvider);
  NotificationPrefsRepository get _repo =>
      ref.read(notificationPrefsRepositoryProvider);

  @override
  NotificationState build() {
    _language = ref.read(initialSettingsProvider).localeCode ?? 'en';
    ref.listen(topicsProvider, (_, __) {
      if (_ready) sync();
    });
    return NotificationState(prefs: ref.read(initialNotificationPrefsProvider));
  }

  Future<void> init({required void Function(String route) onRoute}) async {
    final s = _service;
    s.onRoute = onRoute;
    s.canShowNow = () async =>
        NotificationPlanner.shouldShowNow(state.prefs, DateTime.now());
    s.onTokenRefreshed = () => sync();
    await s.init();
    final granted = await s.permissionGranted();
    state = state.copyWith(
        permissionGranted: granted, firebaseReady: s.firebaseReady);
    _ready = true;
    final launch = s.consumeLaunchRoute();
    if (launch != null) onRoute(launch);
    await sync();
  }

  Future<void> update(NotificationPrefs next) async {
    final old = state.prefs;
    final turningOn = (next.masterEnabled && !old.masterEnabled) ||
        (next.ratesEnabled && !old.ratesEnabled) ||
        (next.goldEnabled && !old.goldEnabled);
    if (turningOn && !state.permissionGranted) {
      final ok = await _service.requestPermission(); // asked now, in context
      state = state.copyWith(permissionGranted: ok, permissionDenied: !ok);
      if (!ok)
        return; // keep previous prefs; the screen explains how to allow it
    } else {
      state = state.copyWith(permissionDenied: false);
    }
    state = state.copyWith(prefs: next);
    await _repo.save(next);
    await sync();
  }

  Future<void> onLanguageChanged(String code) async {
    _language = code;
    if (_ready) await sync();
  }

  /// Aligns FCM topics and the local daily schedule with prefs, topics of interest and language.
  Future<void> sync() async {
    final p = state.prefs;
    final topics = ref.read(topicsProvider);
    final desired = (p.masterEnabled && state.permissionGranted)
        ? NotificationPlanner.fcmTopics(p, topics, _language)
        : <String>{};
    try {
      final applied = await _service.syncTopics(
          desired: desired, current: await _repo.loadTopics());
      await _repo.saveTopics(applied);
    } catch (_) {}
    await reschedule();
  }

  /// Rebuilt on every app start / change so the notification text carries the latest cached
  /// numbers and their timestamp (it is a snapshot; the app never claims live data at delivery time).
  Future<void> reschedule() async {
    try {
      await _service.cancelDaily();
      final p = state.prefs;
      if (!NotificationService.localDailyEnabled ||
          !p.masterEnabled ||
          !state.permissionGranted) return;
      final kinds =
          NotificationPlanner.activeKinds(p, ref.read(topicsProvider));
      final minutes = NotificationPlanner.effectiveMinutes(p);
      if (kinds.contains(NotificationKind.rates)) await _scheduleRates(minutes);
      if (kinds.contains(NotificationKind.gold)) await _scheduleGold(minutes);
    } catch (_) {}
  }

  Future<void> _scheduleRates(int minutes) async {
    String body;
    try {
      final r = await ref
          .read(exchangeRepositoryProvider)
          .getLatestRates(base: dashboardTarget, quotes: dashboardCodes);
      body = [
        ...NotificationContentBuilder.rateLines(r.rates),
        'notif_as_of'.tr(args: [formatDateTime(r.fetchedAt)]),
        'notif_footer'.tr(),
      ].join('\n');
    } catch (_) {
      body = 'notif_generic_body'.tr();
    }
    await _service.scheduleDaily(
        id: ratesNotificationId,
        minutes: minutes,
        title: 'notif_rates_title'.tr(),
        body: body,
        route: '/exchange');
  }

  Future<void> _scheduleGold(int minutes) async {
    String body;
    try {
      final g =
          await ref.read(localGoldPriceProvider)(currency: dashboardTarget);
      body = [
        ...NotificationContentBuilder.goldLines(g),
        'notif_as_of'.tr(args: [formatDateTime(g.fetchedAt)]),
        'notif_footer'.tr(),
      ].join('\n');
    } catch (_) {
      body = 'notif_generic_body'.tr();
    }
    await _service.scheduleDaily(
        id: goldNotificationId,
        minutes: minutes,
        title: 'notif_gold_title'.tr(),
        body: body,
        route: '/gold');
  }
}
