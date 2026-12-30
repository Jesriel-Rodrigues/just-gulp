import 'dart:async';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/repositories/drink_repository.dart';
import '../data/repositories/reminder_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/services/database_service.dart';
import '../data/services/local_notification_service.dart';
import 'notification_action_handler.dart';

final _database = DatabaseService();

/// Runs in its own isolate when a notification button is tapped, even with the
/// app closed.
@pragma('vm:entry-point')
void onBackgroundNotificationResponse(NotificationResponse response) =>
    unawaited(_handle(response));

Future<void> _handle(NotificationResponse response) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();

  final notifications = LocalNotificationService(
    onBackgroundResponse: onBackgroundNotificationResponse,
  );
  await notifications.init();

  await NotificationActionHandler(
    SqliteDrinkRepository(_database),
    PrefsSettingsRepository(SharedPreferencesAsync()),
    ReminderRepository(notifications),
  ).handle(
    response.actionId,
    DateTime.now(),
    amountMl: int.tryParse(response.payload ?? ''),
  );

  IsolateNameServer.lookupPortByName(drinksChangedPort)?.send(null);
}
