import 'dart:ui';

import 'package:flutter_riverpod/misc.dart';
import 'package:just_gulp/config/providers.dart';
import 'package:just_gulp/config/texts_provider.dart';
import 'package:just_gulp/domain/models/reminder_settings.dart';

import 'fakes/fake_health_service.dart';
import 'fakes/fake_home_widget_service.dart';
import 'fakes/fake_notification_service.dart';
import 'fakes/fake_repositories.dart';
import 'fakes/fake_shortcut_service.dart';
import 'fakes/fake_storage.dart';

/// Fakes shared by the UI tests, with a clock the test can move.
class TestEnvironment {
  /// When [storage] is given, settings and preferences are really stored in it.
  TestEnvironment({
    ReminderSettings settings = const ReminderSettings(),
    this.storage,
  }) : settings = FakeSettingsRepository(settings);

  DateTime now = DateTime(2026, 12, 29, 15, 30);
  List<Locale> phoneLocales = const [Locale('pt', 'BR')];
  bool visible = true;
  final FakeStorage? storage;
  final drinks = FakeDrinkRepository();
  final achievements = FakeAchievementRepository();
  final FakeSettingsRepository settings;
  final preferences = FakePreferencesRepository();
  final notifications = FakeNotificationService();
  final shortcuts = FakeShortcutService();
  final health = FakeHealthService();
  final homeWidget = FakeHomeWidgetService();

  List<Override> get overrides => [
    clockProvider.overrideWithValue(() => now),
    appVisibleProvider.overrideWithValue(() => visible),
    phoneLocalesProvider.overrideWith((_) => phoneLocales),
    drinkRepositoryProvider.overrideWithValue(drinks),
    achievementRepositoryProvider.overrideWithValue(achievements),
    if (storage == null) ...[
      settingsRepositoryProvider.overrideWithValue(settings),
      preferencesRepositoryProvider.overrideWithValue(preferences),
    ],
    notificationServiceProvider.overrideWithValue(notifications),
    shortcutServiceProvider.overrideWithValue(shortcuts),
    healthServiceProvider.overrideWithValue(health),
    homeWidgetServiceProvider.overrideWithValue(homeWidget),
  ];
}
