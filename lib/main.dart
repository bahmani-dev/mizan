import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'core/database/app_database.dart';
import 'core/localization/locales.dart';
import 'features/notifications/data/notification_prefs_repository.dart';
import 'features/notifications/presentation/notification_controller.dart';
import 'features/settings/data/settings_repository.dart';
import 'features/settings/presentation/settings_providers.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(
      widgetsBinding: binding); // keep native splash until data is ready
  await EasyLocalization.ensureInitialized();

  final db = AppDatabase();
  final settings = await SettingsRepository(db).load();
  final notificationPrefs = await NotificationPrefsRepository(db).load();

  runApp(EasyLocalization(
    supportedLocales: supportedLocales,
    path: 'assets/translations',
    fallbackLocale: const Locale('en'),
    startLocale: localeFromCode(settings.localeCode),
    child: ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(settings),
        initialNotificationPrefsProvider.overrideWithValue(notificationPrefs),
      ],
      child: const MizanApp(),
    ),
  ));
  FlutterNativeSplash.remove();
}
