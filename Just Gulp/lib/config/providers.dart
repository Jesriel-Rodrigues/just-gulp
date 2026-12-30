import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
import '../l10n/app_texts.dart';
import '../notifications/background_entry.dart';

final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);

final textsProvider = Provider<AppTexts>((_) => AppTexts(const Locale('pt')));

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
  (ref) => AndroidHomeWidgetService(
    ref.watch(textsProvider),
    onTap: onHomeWidgetTap,
  ),
);

final healthServiceProvider = Provider<HealthService>(
  (_) => HealthConnectService(),
);

final drinkRepositoryProvider = Provider<DrinkRepository>(
  (ref) => HealthDrinkRepository(
    SqliteDrinkRepository(DatabaseService()),
    ref.watch(preferencesRepositoryProvider),
    ref.watch(healthServiceProvider),
  ),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (_) => PrefsSettingsRepository(SharedPreferencesAsync()),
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
