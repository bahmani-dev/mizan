import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/localization/locales.dart';
import '../../topics_of_interest/domain/topics.dart';
import '../data/settings_repository.dart';
import '../domain/app_settings.dart';

// Overridden in main() after the database has been opened and settings loaded.
final databaseProvider =
    Provider<AppDatabase>((ref) => throw UnimplementedError());
final initialSettingsProvider =
    Provider<AppSettings>((ref) => throw UnimplementedError());

final settingsRepositoryProvider =
    Provider((ref) => SettingsRepository(ref.watch(databaseProvider)));

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.read(initialSettingsProvider).themeMode;
  Future<void> set(ThemeMode m) async {
    state = m; // applies immediately, no restart
    await ref.read(settingsRepositoryProvider).setThemeMode(m);
  }
}

class OnboardingDoneNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(initialSettingsProvider).onboardingDone;
  Future<void> complete() async {
    state = true;
    await ref.read(settingsRepositoryProvider).setOnboardingDone();
  }
}

class FavoritesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => ref.read(initialSettingsProvider).favorites;

  Future<void> set(List<String> v) async {
    state = v;
    await ref.read(settingsRepositoryProvider).setFavorites(v);
  }

  Future<void> toggle(String key) => set(state.contains(key)
      ? state.where((k) => k != key).toList()
      : [...state, key]);

  Future<void> reorder(int oldIndex, int newIndex) {
    final list = [...state];
    if (newIndex > oldIndex) newIndex--;
    list.insert(newIndex, list.removeAt(oldIndex));
    return set(list);
  }
}

class TopicsNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => ref.read(initialSettingsProvider).topics;

  Future<void> set(Set<String> selected) async {
    final ordered = topicKeys.where(selected.contains).toList();
    state = ordered;
    await ref.read(settingsRepositoryProvider).setTopics(ordered);
    // First run only: seed favorites from the chosen topics.
    if (!ref.read(onboardingDoneProvider) &&
        ref.read(favoritesProvider).isEmpty) {
      await ref
          .read(favoritesProvider.notifier)
          .set(ordered.where(implementedToolKeys.contains).toList());
    }
  }
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);
final onboardingDoneProvider =
    NotifierProvider<OnboardingDoneNotifier, bool>(OnboardingDoneNotifier.new);
final favoritesProvider =
    NotifierProvider<FavoritesNotifier, List<String>>(FavoritesNotifier.new);
final topicsProvider =
    NotifierProvider<TopicsNotifier, List<String>>(TopicsNotifier.new);

Future<void> changeLanguage(
    BuildContext context, WidgetRef ref, Locale l) async {
  await context.setLocale(l);
  await ref.read(settingsRepositoryProvider).setLocaleCode(codeOf(l));
}
