import 'package:drift/native.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/core/database/app_database.dart';
import 'package:mizan/features/settings/data/settings_repository.dart';

// Needs sqlite3 available to the test host (on Windows: sqlite3.dll next to the Dart SDK or on PATH).
void main() {
  late AppDatabase db;
  late SettingsRepository repo;
  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = SettingsRepository(db);
  });
  tearDown(() => db.close());

  test('defaults', () async {
    final s = await repo.load();
    expect(s.themeMode, ThemeMode.system);
    expect(s.topics, isEmpty);
    expect(s.onboardingDone, false);
  });

  test('persists theme, locale, topics, favorites, onboarding', () async {
    await repo.setThemeMode(ThemeMode.dark);
    await repo.setLocaleCode('ps');
    await repo.setTopics(['gold', 'calculator']);
    await repo.setFavorites(['volume', 'area', 'calculator']);
    await repo.setOnboardingDone();
    final s = await repo.load();
    expect(s.themeMode, ThemeMode.dark);
    expect(s.localeCode, 'ps');
    expect(s.topics, ['calculator', 'gold']); // canonical order
    expect(s.favorites, ['volume', 'area', 'calculator']); // user order kept
    expect(s.onboardingDone, true);
  });
}
