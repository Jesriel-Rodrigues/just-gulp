import 'package:just_gulp/data/services/notification_service.dart';

/// Keeps scheduled notices in memory, replacing by id like the real plugin.
class FakeNotificationService implements NotificationService {
  final Map<int, ScheduledNotice> scheduled = {};
  final List<int> cancelled = [];
  bool notifications = true;
  bool exactAlarms = true;

  /// Makes scheduling fail, as Android does past its alarm limit.
  bool failing = false;
  int notificationRequests = 0;
  int exactAlarmRequests = 0;
  int settingsOpened = 0;

  @override
  Future<void> init() async {}

  @override
  Future<void> schedule(ScheduledNotice notice) async {
    if (failing) throw StateError('too many alarms');
    scheduled[notice.id] = notice;
  }

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    scheduled.remove(id);
  }

  @override
  Future<Set<int>> scheduledIds() async => {...scheduled.keys};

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
