import 'dart:ui';

const supportedLocales = [Locale('en'), Locale('fa', 'AF'), Locale('ps')];

Locale? localeFromCode(String? code) => switch (code) {
      'en' => const Locale('en'),
      'fa' => const Locale('fa', 'AF'),
      'ps' => const Locale('ps'),
      _ => null,
    };

String codeOf(Locale l) => l.languageCode;
