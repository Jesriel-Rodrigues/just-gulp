import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../ui/achievements/widgets/achievements_screen.dart';
import '../ui/core/preferences_view_model.dart';
import '../ui/help/phone_help_screen.dart';
import '../ui/history/widgets/history_screen.dart';
import '../ui/settings/widgets/settings_screen.dart';
import '../ui/today/widgets/today_screen.dart';
import '../ui/welcome/welcome_screen.dart';

GoRouter createRouter() => GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, _) => const _Home()),
    GoRoute(
      path: '/achievements',
      builder: (_, _) => const AchievementsScreen(),
    ),
    GoRoute(path: '/history', builder: (_, _) => const HistoryScreen()),
    GoRoute(path: '/help', builder: (_, _) => const PhoneHelpScreen()),
    GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
  ],
);

class _Home extends ConsumerWidget {
  const _Home();

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(preferencesProvider)) {
        AsyncValue(value: final preferences?) when !preferences.welcomeDone =>
          const WelcomeScreen(),
        // Preferences that cannot be read must not lock the app.
        AsyncValue(hasValue: true) || AsyncError() => const TodayScreen(),
        _ => const SizedBox.shrink(),
      };
}
