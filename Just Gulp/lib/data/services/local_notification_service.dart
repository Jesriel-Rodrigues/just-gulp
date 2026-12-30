import 'package:clock/clock.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../l10n/app_texts.dart';
import '../../notifications/notification_action_handler.dart';
import 'notification_service.dart';

const _reminderCategory = 'reminder';

class LocalNotificationService implements NotificationService {
  LocalNotificationService(this._texts, {required this._onBackgroundResponse});

  final AppTexts _texts;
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
                DarwinNotificationAction.plain(
                  drinkActionId,
                  _texts.l10n.drankWater,
                ),
                DarwinNotificationAction.plain(
                  snoozeActionId,
                  _texts.l10n.snooze,
                ),
              ],
            ),
          ],
        ),
      ),
      onDidReceiveBackgroundNotificationResponse: _onBackgroundResponse,
    );
    // Showing a notice only creates its channel, and never renames it.
    for (final channel in [_reminderChannel, _summaryChannel]) {
      await _android?.createNotificationChannel(channel);
    }
  }

  AndroidNotificationChannel get _reminderChannel => AndroidNotificationChannel(
    'reminders',
    _texts.l10n.reminders,
    description: _texts.l10n.remindersChannel,
    importance: Importance.high,
  );

  AndroidNotificationChannel get _summaryChannel => AndroidNotificationChannel(
    'summary',
    _texts.l10n.dailySummary,
    description: _texts.l10n.summaryChannel,
  );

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

  NotificationDetails get _summaryDetails => NotificationDetails(
    android: AndroidNotificationDetails(
      _summaryChannel.id,
      _summaryChannel.name,
      channelDescription: _summaryChannel.description,
    ),
    iOS: const DarwinNotificationDetails(),
  );

  NotificationDetails _reminderDetails(int amountMl, Duration? expiresAfter) =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          _reminderChannel.id,
          _reminderChannel.name,
          channelDescription: _reminderChannel.description,
          importance: _reminderChannel.importance,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
          timeoutAfter: expiresAfter?.inMilliseconds,
          actions: [
            AndroidNotificationAction(
              drinkActionId,
              _texts.l10n.drank(_texts.volume(amountMl)),
            ),
            AndroidNotificationAction(snoozeActionId, _texts.l10n.snooze),
          ],
        ),
        iOS: const DarwinNotificationDetails(
          categoryIdentifier: _reminderCategory,
        ),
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
