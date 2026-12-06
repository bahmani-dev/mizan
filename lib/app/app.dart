import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router.dart';
import 'theme.dart';

final themeModeProvider = StateProvider<ThemeMode>((_) => ThemeMode.system);

class MizanApp extends ConsumerWidget {
  const MizanApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Mizan',
      routerConfig: ref.watch(routerProvider),
      theme: MizanTheme.light(),
      darkTheme: MizanTheme.dark(),
      themeMode: ref.watch(themeModeProvider),
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
    );
  }
}
