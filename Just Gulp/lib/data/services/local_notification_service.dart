import 'package:clock/clock.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/volume.dart';
import '../../notifications/notification_action_handler.dart';
import 'notification_service.dart';

const _reminderCategory = 'reminder';
const _snoozeLabel = 'Lembrar em 5 min';

class LocalNotificationService implements NotificationService {
  LocalNotificationService({required this._onBackgroundResponse});

  final DidReceiveBackgroundNotificationResponseCallback _onBackgroundResponse;
  final _plugin = FlutterLocalNotificationsPlugin();

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation();

  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation();

  @override
  Future<void> init() async {
    await _updateTimeZone();
    await _plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
          notificationCategories: [
            DarwinNotificationCategory(
              _reminderCategory,
              actions: [
                // iOS fixes these labels here, so no amount is shown.
                DarwinNotificationAction.plain(drinkActionId, 'Bebi água'),
                DarwinNotificationAction.plain(snoozeActionId, _snoozeLabel),
              ],
            ),
          ],
        ),
      ),
      onDidReceiveBackgroundNotificationResponse: _onBackgroundResponse,
    );
  }

  static Future<void> _updateTimeZone() async {
    if (!tz.timeZoneDatabase.isInitialized) tz_data.initializeTimeZones();
    final timeZone = await FlutterTimezone.getLocalTimezone();
    try {
      tz.setLocalLocation(tz.getLocation(timeZone.identifier));
    } on tz.LocationNotFoundException {
      // Stays in UTC: notices still fire at the right moment, but would shift
      // when daylight saving time changes, until the app is opened again.
    }
  }

  @override
  Future<void> schedule(ScheduledNotice notice) async {
    final amount = notice.drinkAmountMl;
    final details = amount == null
        ? _summaryDetails
        : _reminderDetails(amount, notice.expiresAfter);
    final mode = await exactAlarmsAllowed()
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    if (_android case final android? when notice.repeatsDaily) {
      // zonedSchedule ignores the date and could fire today. After the phone was
      // off, it also fires every time that was missed, all at once. This one
      // counts whole days from the plugin's clock and does neither, but ignores
      // daylight saving time until the app is opened again.
      await withClock(
        Clock.fixed(notice.at),
        () => android.periodicallyShowWithDuration(
          id: notice.id,
          title: notice.title,
          body: notice.body,
          repeatDurationInterval: const Duration(days: 1),
          notificationDetails: details.android,
          payload: notice.payload,
          scheduleMode: mode,
        ),
      );
      return;
    }
    await _plugin.zonedSchedule(
      id: notice.id,
      title: notice.title,
      body: notice.body,
      scheduledDate: tz.TZDateTime.from(notice.at, tz.local),
      notificationDetails: details,
      payload: notice.payload,
      // On iPhone this ignores the date too, and nothing there avoids it.
      matchDateTimeComponents: notice.repeatsDaily
          ? DateTimeComponents.time
          : null,
      androidScheduleMode: mode,
    );
  }

  static const _summaryDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'summary',
      'Resumo do dia',
      channelDescription: 'Total de água no fim do dia',
    ),
    iOS: DarwinNotificationDetails(),
  );

  static NotificationDetails _reminderDetails(
    int amountMl,
    Duration? expiresAfter,
  ) => NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Lembretes',
      channelDescription: 'Avisos para beber água',
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
      timeoutAfter: expiresAfter?.inMilliseconds,
      actions: [
        AndroidNotificationAction(
          drinkActionId,
          'Bebi ${formatVolume(amountMl)}',
        ),
        const AndroidNotificationAction(snoozeActionId, _snoozeLabel),
      ],
    ),
    iOS: const DarwinNotificationDetails(categoryIdentifier: _reminderCategory),
  );

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<Map<int, String>> scheduledPayloads() async => {
    for (final request in await _plugin.pendingNotificationRequests())
      request.id: request.payload ?? '',
  };

  @override
  Future<bool> notificationsAllowed() async {
    if (_ios case final ios?) {
      return (await ios.checkPermissions())?.isEnabled ?? false;
    }
    return await _android?.areNotificationsEnabled() ?? false;
  }

  @override
  Future<bool> exactAlarmsAllowed() async =>
      await _android?.canScheduleExactNotifications() ?? true;

  @override
  Future<void> requestNotifications() async {
    await _android?.requestNotificationsPermission();
    await _ios?.requestPermissions(alert: true, sound: true);
  }

  @override
  Future<void> requestExactAlarms() async {
    await _android?.requestExactAlarmsPermission();
  }

  @override
  Future<void> openNotificationSettings() async {
    await _android?.openAppNotificationSettings();
    await _ios?.openAppNotificationSettings();
  }
}
