import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/notifications/presentation/notification_controller.dart';
import '../features/settings/presentation/settings_providers.dart';
import 'router.dart';
import 'theme.dart';

class MizanApp extends ConsumerStatefulWidget {
  const MizanApp({super.key});
  @override
  ConsumerState<MizanApp> createState() => _MizanAppState();
}

class _MizanAppState extends ConsumerState<MizanApp> {
  String? _language;

  @override
  void initState() {
    super.initState();
    // Firebase / notification setup runs after the first frame so startup stays fast and a
    // Firebase failure can never block the UI.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(notificationControllerProvider.notifier).init(onRoute: (route) {
        final router = ref.read(routerProvider);
        route == '/' ? router.go('/') : router.push(route);
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = context.locale.languageCode;
    if (_language != null && _language != lang) {
      ref.read(notificationControllerProvider.notifier).onLanguageChanged(lang);
    }
    _language = lang;
  }

  @override
  Widget build(BuildContext context) {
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
