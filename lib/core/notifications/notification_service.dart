import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'fcm_background.dart';

/// Only these screens can be opened from a notification (payloads are untrusted input).
const allowedNotificationRoutes = {'/', '/exchange', '/gold'};
String? safeRoute(String? r) => allowedNotificationRoutes.contains(r) ? r : null;

const dailyChannelId = 'daily_prices';
const ratesNotificationId = 1001;
const goldNotificationId = 1002;

const _details = NotificationDetails(
  android: AndroidNotificationDetails(
    dailyChannelId,
    'Daily prices',
    channelDescription: 'Daily exchange-rate and gold-price updates',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
  ),
  iOS: DarwinNotificationDetails(),
);

/// Local scheduling (user time + quiet hours) + FCM topics (server campaigns).
/// Firebase failures never crash the app: `firebaseReady` just stays false.
class NotificationService {
  /// Set --dart-define=LOCAL_DAILY=false when a server sends the daily FCM campaign instead,
  /// otherwise users would receive two daily notifications.
  static const localDailyEnabled = bool.fromEnvironment('LOCAL_DAILY', defaultValue: true);

  final FlutterLocalNotificationsPlugin _local = FlutterLocalNotificationsPlugin();
  bool firebaseReady = false;
  void Function(String route)? onRoute;
  Future<bool> Function()? canShowNow;
  void Function()? onTokenRefreshed;
  String? _launchRoute;

  Future<void> init() async {
    tzdata.initializeTimeZones();
    _resolveLocalTimezone();
    await _local.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false, // asked later, in context (notification settings)
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (r) => _route(r.payload),
    );
    await _local
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(const AndroidNotificationChannel(
          dailyChannelId,
          'Daily prices',
          description: 'Daily exchange-rate and gold-price updates',
          importance: Importance.defaultImportance,
        ));
    final launch = await _local.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _launchRoute = safeRoute(launch!.notificationResponse?.payload);
    }
    await _initFirebase();
  }

  Future<void> _initFirebase() async {
    try {
      await Firebase.initializeApp(); // uses google-services.json / GoogleService-Info.plist
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      FirebaseMessaging.onMessage.listen(_onForeground);
      FirebaseMessaging.onMessageOpenedApp.listen((m) => _route(m.data['route'] as String?));
      final initial = await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null) _launchRoute ??= safeRoute(initial.data['route'] as String?);
      FirebaseMessaging.instance.onTokenRefresh.listen((_) => onTokenRefreshed?.call());
      firebaseReady = true;
    } catch (e) {
      firebaseReady = false; // missing config, no Play Services, etc.
      if (kDebugMode) debugPrint('Firebase unavailable: $e');
    }
  }

  String? consumeLaunchRoute() {
    final r = _launchRoute;
    _launchRoute = null;
    return r;
  }

  void _route(String? payload) {
    final r = safeRoute(payload);
    if (r != null) onRoute?.call(r);
  }

  Future<void> _onForeground(RemoteMessage m) async {
    if (!(await (canShowNow?.call() ?? Future.value(true)))) return; // quiet hours / disabled
    final n = m.notification;
    if (n == null) return;
    await _local.show(
      (m.messageId ?? '${n.title}${n.body}').hashCode & 0x7fffffff,
      n.title,
      n.body,
      _details,
      payload: safeRoute(m.data['route'] as String?),
    );
  }

  // ---- permission (requested only when the user turns notifications on) ----
  Future<bool> requestPermission() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final a = _local.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await a?.requestNotificationsPermission() ?? false;
    }
    final ios = _local.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, badge: false, sound: true) ?? false;
  }

  Future<bool> permissionGranted() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final a = _local.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await a?.areNotificationsEnabled() ?? false;
    }
    final ios = _local.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    final p = await ios?.checkPermissions();
    return p?.isEnabled ?? false;
  }

  // ---- FCM topics ----
  Future<Set<String>> syncTopics({required Set<String> desired, required Set<String> current}) async {
    if (!firebaseReady) return current;
    final applied = {...current};
    try {
      if (defaultTargetPlatform == TargetPlatform.iOS) await _waitForApns();
      await FirebaseMessaging.instance.getToken(); // registers / validates the token
    } catch (_) {
      return current; // token unavailable; retried on the next sync or token refresh
    }
    for (final t in desired.difference(current)) {
      try {
        await FirebaseMessaging.instance.subscribeToTopic(t);
        applied.add(t);
      } catch (_) {}
    }
    for (final t in current.difference(desired)) {
      try {
        await FirebaseMessaging.instance.unsubscribeFromTopic(t);
        applied.remove(t);
      } catch (_) {}
    }
    return applied;
  }

  Future<void> _waitForApns() async {
    for (var i = 0; i < 5; i++) {
      if (await FirebaseMessaging.instance.getAPNSToken() != null) return;
      await Future<void>.delayed(const Duration(seconds: 1));
    }
  }

  // ---- local daily scheduling ----
  Future<void> cancelDaily() async {
    await _local.cancel(ratesNotificationId);
    await _local.cancel(goldNotificationId);
  }

  /// Repeats every day at [minutes]. Delivery is inexact on purpose (no exact-alarm permission);
  /// Android/iOS may delay it, and the app never promises an exact time.
  Future<void> scheduleDaily({
    required int id,
    required int minutes,
    required String title,
    required String body,
    required String route,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var when = tz.TZDateTime(tz.local, now.year, now.month, now.day, minutes ~/ 60, minutes % 60);
    if (!when.isAfter(now)) when = when.add(const Duration(days: 1));
    await _local.zonedSchedule(
      id,
      title,
      body,
      when,
      _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: route,
    );
  }

  /// Picks the tz database location matching the device offset (and abbreviation when possible).
  /// Re-resolved on every launch, so it self-corrects after travel / DST changes.
  void _resolveLocalTimezone() {
    final now = DateTime.now();
    final offset = now.timeZoneOffset.inMilliseconds;
    tz.Location? offsetOnly;
    for (final loc in tz.timeZoneDatabase.locations.values) {
      final z = loc.currentTimeZone;
      if (z.offset != offset) continue;
      if (z.abbreviation == now.timeZoneName) {
        tz.setLocalLocation(loc);
        return;
      }
      offsetOnly ??= loc;
    }
    tz.setLocalLocation(offsetOnly ?? tz.UTC);
  }
}
