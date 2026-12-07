import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../features/notifications/data/notification_prefs_repository.dart';
import '../../features/notifications/domain/notification_planner.dart';
import '../database/app_database.dart';

/// Runs in a separate isolate. Messages that carry a `notification` payload are shown by the
/// OS itself. Data-only messages (title/body/route in `data`) are shown here, unless the user
/// disabled notifications or is inside quiet hours.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
    if (message.notification != null) return;
    final title = message.data['title'] as String?;
    final body = message.data['body'] as String?;
    if (title == null || body == null) return;

    final db = AppDatabase();
    try {
      final prefs = await NotificationPrefsRepository(db).load();
      if (!NotificationPlanner.shouldShowNow(prefs, DateTime.now())) return;
    } finally {
      await db.close();
    }

    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    ));
    await plugin.show(
      (message.messageId ?? title).hashCode & 0x7fffffff,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails('daily_prices', 'Daily prices'),
        iOS: DarwinNotificationDetails(),
      ),
      payload: message.data['route'] as String?,
    );
  } catch (_) {
    // Never crash the background isolate.
  }
}
