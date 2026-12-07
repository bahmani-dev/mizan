import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/calculator/presentation/calculator_screen.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/exchange_rates/presentation/exchange_screen.dart';
import '../features/gold_calculator/presentation/gold_screen.dart';
import '../features/camera_distance/presentation/camera_distance_screen.dart';
import '../features/notifications/presentation/notification_settings_screen.dart';
import '../features/shareholder/presentation/shareholder_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/settings/presentation/settings_providers.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/tools/presentation/tool_screens.dart';
import '../features/topics_of_interest/presentation/topics_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final s = ref.read(initialSettingsProvider);
  // First launch: topics -> onboarding -> dashboard. Resumes where the user left off.
  final initial = s.topics.isEmpty ? '/topics' : (!s.onboardingDone ? '/onboarding' : '/');
  return GoRouter(initialLocation: initial, routes: [
    GoRoute(path: '/', builder: (_, __) => const DashboardScreen()),
    GoRoute(
      path: '/topics',
      builder: (_, st) => TopicsScreen(editing: st.uri.queryParameters['edit'] == 'true'),
    ),
    GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
    GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
    GoRoute(path: '/calculator', builder: (_, __) => const CalculatorScreen()),
    GoRoute(path: '/percentage', builder: (_, __) => const PercentageScreen()),
    GoRoute(path: '/area', builder: (_, __) => const AreaScreen()),
    GoRoute(path: '/volume', builder: (_, __) => const VolumeScreen()),
    GoRoute(path: '/exchange', builder: (_, __) => const ExchangeScreen()),
    GoRoute(path: '/gold', builder: (_, __) => const GoldScreen()),
    GoRoute(path: '/shareholder', builder: (_, __) => const ShareholderScreen()),
    GoRoute(path: '/distance', builder: (_, __) => const CameraDistanceScreen()),
    GoRoute(path: '/notifications', builder: (_, __) => const NotificationSettingsScreen()),
  ]);
});
