import 'package:drift/drift.dart';
import 'package:flutter/material.dart' show ThemeMode;
import '../../../core/database/app_database.dart';
import '../../topics_of_interest/domain/topics.dart';
import '../domain/app_settings.dart';

class SettingsRepository {
  final AppDatabase db;
  SettingsRepository(this.db);

  Future<String?> _get(String k) async =>
      (await (db.select(db.preferences)..where((t) => t.key.equals(k))).getSingleOrNull())?.value;

  Future<void> _set(String k, String v) =>
      db.into(db.preferences).insertOnConflictUpdate(PreferencesCompanion.insert(key: k, value: v));

  Future<AppSettings> load() async {
    final theme = await _get('theme');
    final topicRows = await db.select(db.selectedTopics).get();
    final favRows = await (db.select(db.favorites)..orderBy([(t) => OrderingTerm.asc(t.position)])).get();
    final topicSet = topicRows.map((e) => e.topic).toSet();
    return AppSettings(
      themeMode: ThemeMode.values.firstWhere((m) => m.name == theme, orElse: () => ThemeMode.system),
      localeCode: await _get('locale'),
      topics: topicKeys.where(topicSet.contains).toList(),
      favorites: favRows.map((e) => e.toolKey).toList(),
      onboardingDone: await _get('onboarding_done') == '1',
    );
  }

  Future<void> setThemeMode(ThemeMode m) => _set('theme', m.name);
  Future<void> setLocaleCode(String c) => _set('locale', c);
  Future<void> setOnboardingDone() => _set('onboarding_done', '1');

  Future<void> setTopics(List<String> topics) => db.transaction(() async {
        await db.delete(db.selectedTopics).go();
        await db.batch((b) => b.insertAll(
            db.selectedTopics, [for (final t in topics) SelectedTopicsCompanion.insert(topic: t)]));
      });

  Future<void> setFavorites(List<String> keys) => db.transaction(() async {
        await db.delete(db.favorites).go();
        await db.batch((b) => b.insertAll(db.favorites, [
              for (var i = 0; i < keys.length; i++) FavoritesCompanion.insert(toolKey: keys[i], position: i)
            ]));
      });
}
