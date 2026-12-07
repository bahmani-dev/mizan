import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'language_menu.dart';
import 'settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final current = context.locale.languageCode;
    return Scaffold(
      appBar: AppBar(title: Text('settings'.tr())),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('language'.tr(), style: Theme.of(context).textTheme.titleMedium),
        for (final e in languageNames.entries)
          ListTile(
            title: Text(e.value),
            leading: Icon(current == e.key
                ? Icons.radio_button_checked
                : Icons.radio_button_off),
            onTap: () => changeLanguage(context, ref, languageLocales[e.key]!),
          ),
        const Divider(),
        Text('theme'.tr(), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<ThemeMode>(
          segments: [
            ButtonSegment(
                value: ThemeMode.light,
                label: Text('theme_light'.tr()),
                icon: const Icon(Icons.light_mode)),
            ButtonSegment(
                value: ThemeMode.dark,
                label: Text('theme_dark'.tr()),
                icon: const Icon(Icons.dark_mode)),
            ButtonSegment(
                value: ThemeMode.system,
                label: Text('theme_system'.tr()),
                icon: const Icon(Icons.phone_android)),
          ],
          selected: {mode},
          onSelectionChanged: (s) =>
              ref.read(themeModeProvider.notifier).set(s.first),
        ),
        const Divider(height: 32),
        ListTile(
          leading: const Icon(Icons.interests),
          title: Text('edit_topics'.tr()),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/topics?edit=true'),
        ),
        ListTile(
          leading: const Icon(Icons.notifications),
          title: Text('notifications'.tr()),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/notifications'),
        ),
      ]),
    );
  }
}
