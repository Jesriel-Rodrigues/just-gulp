import 'dart:async';
import 'dart:ui';

import 'package:flutter/services.dart';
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
    unawaited(
      _run(
        (handler) => handler.handle(
          response.actionId,
          DateTime.now(),
          amountMl: drinkAmountOf(response.payload),
        ),
      ),
    );

/// Started by `BackgroundWork.kt`, in an engine of its own that ends with it.
///
/// [args] are either `drink` and the amount, from the home widget, or the
/// languages of the phone after `refresh`, when it changed, or `start`, when it
/// was turned on.
@pragma('vm:entry-point')
Future<void> backgroundWork(List<String> args) async {
  const channel = MethodChannel('just_gulp/background');
  Future<void> letNextStart() => channel.invokeMethod('next');
  try {
    await switch (args) {
      ['drink', final amount] => _run(
        (handler) => handler.handle(
          drinkActionId,
          DateTime.now(),
          amountMl: int.tryParse(amount),
        ),
        onSaved: letNextStart,
      ),
      [final change && ('refresh' || 'start'), final locales] => _run(
        (handler) =>
            handler.refresh(DateTime.now(), phoneStarted: change == 'start'),
        phoneLocales: localesFromTags(locales),
      ),
      _ => throw ArgumentError.value(args, 'args'),
    };
  } catch (error, stack) {
    reportFailure(error, stack);
  } finally {
    await channel.invokeMethod('done');
  }
}

/// [onSaved] runs once only Health Connect may still be missing.
Future<void> _run(
  Future<void> Function(NotificationActionHandler handler) task, {
  Future<void> Function()? onSaved,
  List<Locale>? phoneLocales,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();

  final prefs = SharedPreferencesAsync();
  final preferences = PrefsPreferencesRepository(prefs);
  final texts = await _loadTexts(preferences, phoneLocales);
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
  await task(
    NotificationActionHandler(
      drinks,
      PrefsSettingsRepository(prefs, texts.measure),
      ReminderRepository(notifications, texts),
      AndroidHomeWidgetService(texts),
    ),
  );

  IsolateNameServer.lookupPortByName(drinksChangedPort)?.send(null);
  // Health Connect may never answer. It usually does at once, and until then
  // Android surely keeps this process alive, so it gets a moment first.
  final sent = drinks.sent;
  await sent.timeout(const Duration(seconds: 2), onTimeout: () {});
  await onSaved?.call();
  await sent.timeout(const Duration(seconds: 8), onTimeout: () {});
}

/// Never fails, as saving the drink matters more than its language.
///
/// This isolate may outlive a change of language, so without [newLocales] what
/// was last shown is a better guess than the languages it knows.
Future<AppTexts> _loadTexts(
  PreferencesRepository repository,
  List<Locale>? newLocales,
) async {
  final phoneLocales = newLocales ?? PlatformDispatcher.instance.locales;
  AppTexts textsFor(AppPreferences preferences) => AppTexts(
    localeFor(preferences.language, phoneLocales),
    measureFor(preferences, phoneLocales),
  );
  final AppTexts texts;
  try {
    if (newLocales == null) {
      if (await repository.loadShown() case final shown?) {
        return AppTexts(Locale(shown.language), shown.measure);
      }
    }
    texts = textsFor(await repository.load());
  } catch (error, stack) {
    reportFailure(error, stack);
    return textsFor(const AppPreferences());
  }
  if (newLocales != null) {
    try {
      await repository.saveShown((
        language: texts.l10n.localeName,
        measure: texts.measure,
      ));
    } catch (error, stack) {
      reportFailure(error, stack);
    }
  }
  return texts;
}
