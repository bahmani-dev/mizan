import 'package:flutter/material.dart';

class MizanColors {
  static const primary = Color(0xFF134E4A);
  static const secondary = Color(0xFF0F766E);
  static const accent = Color(0xFF14B8A6);
  static const lightBg = Color(0xFFF0FDFA);
  static const darkBg = Color(0xFF0F172A);
}

class MizanTheme {
  static ThemeData light() => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: MizanColors.secondary,
          primary: MizanColors.primary,
          secondary: MizanColors.accent,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: MizanColors.lightBg,
        inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
      );

  // Designed separately: dark surfaces + lighter accent for contrast.
  static ThemeData dark() => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: MizanColors.accent,
          brightness: Brightness.dark,
        ).copyWith(primary: MizanColors.accent, surface: const Color(0xFF1E293B)),
        scaffoldBackgroundColor: MizanColors.darkBg,
        inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
      );
}
