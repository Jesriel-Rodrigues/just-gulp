import 'package:go_router/go_router.dart';

import '../ui/settings/widgets/settings_screen.dart';
import '../ui/today/widgets/today_screen.dart';

GoRouter createRouter() => GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, _) => const TodayScreen()),
    GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
  ],
);
