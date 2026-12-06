import 'package:flutter/material.dart' show ThemeMode;

class AppSettings {
  final ThemeMode themeMode;
  final String? localeCode;
  final List<String> topics;
  final List<String> favorites;
  final bool onboardingDone;
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.localeCode,
    this.topics = const [],
    this.favorites = const [],
    this.onboardingDone = false,
  });
}
