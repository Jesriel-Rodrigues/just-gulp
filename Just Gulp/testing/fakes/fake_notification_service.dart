import 'dart:async';

import 'package:just_gulp/data/services/notification_service.dart';

/// Keeps scheduled notices in memory, replacing by id like the real plugin.
class FakeNotificationService implements NotificationService {
  final Map<int, ScheduledNotice> scheduled = {};
  final List<int> cancelled = [];

  /// Ids in the order they were scheduled, repeated ones included.
  final List<int> scheduleCalls = [];

  /// Holds scheduling back, as a phone with many alarms does.
  Completer<void>? slow;
  bool notifications = true;
  bool exactAlarms = true;

  /// Makes scheduling fail, as Android does past its alarm limit.
  bool failing = false;

  /// Scheduling fails after this many more, as when Android ends the app.
  int? failsAfter;

  /// Makes scheduling fail before [init], as without the time zone.
  bool needsInit = false;
  int notificationRequests = 0;
  int exactAlarmRequests = 0;
  int settingsOpened = 0;

  @override
  Future<void> init() async => needsInit = false;

  @override
  Future<void> schedule(ScheduledNotice notice) async {
    if (failing || scheduleCalls.length == failsAfter) {
      throw StateError('too many alarms');
    }
    if (needsInit) throw StateError('no time zone yet');
    await slow?.future;
    scheduleCalls.add(notice.id);
    scheduled[notice.id] = notice;
  }

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    scheduled.remove(id);
  }

  @override
  Future<Map<int, String>> scheduledPayloads() async => {
    for (final notice in scheduled.values) notice.id: notice.payload,
  };

  @override
  Future<bool> notificationsAllowed() async => notifications;

  @override
  Future<bool> exactAlarmsAllowed() async => exactAlarms;

  @override
  Future<void> requestNotifications() async => notificationRequests++;

  @override
  Future<void> requestExactAlarms() async => exactAlarmRequests++;

  @override
  Future<void> openNotificationSettings() async => settingsOpened++;
}
