import 'dart:async';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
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
import '../domain/models/app_preferences.dart';
import '../l10n/app_texts.dart';
import '../l10n/language.dart';
import '../ui/core/report_failure.dart';
import 'notification_action_handler.dart';

final _database = DatabaseService();

/// Runs in its own isolate when a notification button is tapped, even with the
/// app closed.
@pragma('vm:entry-point')
void onBackgroundNotificationResponse(NotificationResponse response) =>
    unawaited(_handle(response.actionId, drinkAmountOf(response.payload)));

/// Runs in its own isolate when the button on the home widget is tapped.
@pragma('vm:entry-point')
Future<void> onHomeWidgetTap(Uri? uri) =>
    _handle(drinkActionId, AndroidHomeWidgetService.amountOf(uri));

Future<void> _handle(String? actionId, int? amountMl) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();

  final prefs = SharedPreferencesAsync();
  final preferences = PrefsPreferencesRepository(prefs);
  final texts = await _loadTexts(preferences);
  final notifications = LocalNotificationService(
    texts,
    onBackgroundResponse: onBackgroundNotificationResponse,
  );
  await notifications.init();

  final drinks = HealthDrinkRepository(
    SqliteDrinkRepository(_database),
    preferences,
    HealthConnectService(),
  );
  await NotificationActionHandler(
    drinks,
    PrefsSettingsRepository(prefs, texts.measure),
    ReminderRepository(notifications, texts),
    AndroidHomeWidgetService(texts, onTap: onHomeWidgetTap),
  ).handle(actionId, DateTime.now(), amountMl: amountMl);

  IsolateNameServer.lookupPortByName(drinksChangedPort)?.send(null);
  // Health Connect may never answer.
  await drinks.sent.timeout(const Duration(seconds: 10), onTimeout: () {});
}

/// Never fails, as saving the drink matters more than its language.
Future<AppTexts> _loadTexts(PreferencesRepository repository) async {
  final phoneLocales = PlatformDispatcher.instance.locales;
  var preferences = const AppPreferences();
  try {
    // This isolate may outlive a change of language, so the app knows better.
    if (await repository.loadShown() case final shown?) {
      return AppTexts(Locale(shown.language), shown.measure);
    }
    preferences = await repository.load();
  } catch (error, stack) {
    reportFailure(error, stack);
  }
  return AppTexts(
    localeFor(preferences.language, phoneLocales),
    measureFor(preferences, phoneLocales),
  );
}
