import 'dart:convert';
import '../../../core/database/app_database.dart';
import '../domain/notification_prefs.dart';

class NotificationPrefsRepository {
  static const _prefsKey = 'notification_prefs';
  static const _topicsKey = 'fcm_topics';
  final AppDatabase db;
  NotificationPrefsRepository(this.db);

  Future<String?> _get(String k) async =>
      (await (db.select(db.preferences)..where((t) => t.key.equals(k))).getSingleOrNull())?.value;

  Future<void> _set(String k, String v) =>
      db.into(db.preferences).insertOnConflictUpdate(PreferencesCompanion.insert(key: k, value: v));

  Future<NotificationPrefs> load() async {
    final raw = await _get(_prefsKey);
    if (raw == null) return const NotificationPrefs();
    try {
      return NotificationPrefs.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
    } catch (_) {
      return const NotificationPrefs();
    }
  }

  Future<void> save(NotificationPrefs p) => _set(_prefsKey, jsonEncode(p.toJson()));

  /// FCM topics this device is currently subscribed to (so stale ones can be removed).
  Future<Set<String>> loadTopics() async {
    final raw = await _get(_topicsKey);
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as List).cast<String>().toSet();
    } catch (_) {
      return {};
    }
  }

  Future<void> saveTopics(Set<String> t) => _set(_topicsKey, jsonEncode(t.toList()..sort()));
}
