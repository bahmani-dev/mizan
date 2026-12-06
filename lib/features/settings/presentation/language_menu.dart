import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'settings_providers.dart';

const languageNames = {'en': 'English', 'fa': 'دری', 'ps': 'پښتو'};
const languageLocales = {
  'en': Locale('en'),
  'fa': Locale('fa', 'AF'),
  'ps': Locale('ps'),
};

class LanguageMenu extends ConsumerWidget {
  const LanguageMenu({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => PopupMenuButton<String>(
        icon: const Icon(Icons.language),
        onSelected: (c) => changeLanguage(context, ref, languageLocales[c]!),
        itemBuilder: (_) => [
          for (final e in languageNames.entries) PopupMenuItem(value: e.key, child: Text(e.value)),
        ],
      );
}
