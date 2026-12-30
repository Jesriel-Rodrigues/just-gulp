import 'package:go_router/go_router.dart';

import '../ui/history/widgets/history_screen.dart';
import '../ui/settings/widgets/settings_screen.dart';
import '../ui/today/widgets/today_screen.dart';

GoRouter createRouter() => GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, _) => const TodayScreen()),
    GoRoute(path: '/history', builder: (_, _) => const HistoryScreen()),
    GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
  ],
);
