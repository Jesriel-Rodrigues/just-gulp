import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/repositories/achievement_repository.dart';
import '../data/repositories/drink_repository.dart';
import '../data/repositories/health_drink_repository.dart';
import '../data/repositories/preferences_repository.dart';
import '../data/repositories/reminder_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/services/database_service.dart';
import '../data/services/health_service.dart';
import '../data/services/home_widget_service.dart';
import '../data/services/local_notification_service.dart';
import '../data/services/notification_service.dart';
import '../data/services/shortcut_service.dart';
import '../notifications/background_entry.dart';
import 'texts_provider.dart';

final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// Whether the app is on screen now.
final appVisibleProvider = Provider<bool Function()>(
  (_) =>
      () => switch (WidgetsBinding.instance.lifecycleState) {
        AppLifecycleState.hidden ||
        AppLifecycleState.paused ||
        AppLifecycleState.detached => false,
        _ => true,
      },
);

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => LocalNotificationService(
    ref.watch(textsProvider),
    onBackgroundResponse: onBackgroundNotificationResponse,
  ),
);

final shortcutServiceProvider = Provider<ShortcutService>(
  (_) => AppIconShortcutService(),
);

final homeWidgetServiceProvider = Provider<HomeWidgetService>(
  (ref) => AndroidHomeWidgetService(ref.watch(textsProvider)),
);

final healthServiceProvider = Provider<HealthService>(
  (_) => HealthConnectService(),
);

final databaseServiceProvider = Provider<DatabaseService>(
  (_) => DatabaseService(),
);

final achievementRepositoryProvider = Provider<AchievementRepository>(
  (ref) => SqliteAchievementRepository(ref.watch(databaseServiceProvider)),
);

final drinkRepositoryProvider = Provider<DrinkRepository>(
  (ref) => HealthDrinkRepository(
    SqliteDrinkRepository(ref.watch(databaseServiceProvider)),
    ref.watch(preferencesRepositoryProvider),
    ref.watch(healthServiceProvider),
  ),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => PrefsSettingsRepository(
    SharedPreferencesAsync(),
    ref.watch(measureProvider),
  ),
);

final preferencesRepositoryProvider = Provider<PreferencesRepository>(
  (_) => PrefsPreferencesRepository(SharedPreferencesAsync()),
);

final reminderRepositoryProvider = Provider<ReminderRepository>(
  (ref) => ReminderRepository(
    ref.watch(notificationServiceProvider),
    ref.watch(textsProvider),
  ),
);
