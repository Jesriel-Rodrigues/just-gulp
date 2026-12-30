class ScheduledNotice {
  const ScheduledNotice({
    required this.id,
    required this.title,
    required this.body,
    required this.at,
    this.repeatsDaily = false,
    this.drinkAmountMl,
    this.expiresAfter,
  });

  final int id;
  final String title;
  final String body;
  final DateTime at;
  final bool repeatsDaily;

  /// When set, the notice shows the "Bebi" and "Lembrar em 5 min" buttons.
  final int? drinkAmountMl;

  /// When set, the notice leaves the shade by itself after this time.
  final Duration? expiresAfter;
}

abstract class NotificationService {
  Future<void> init();

  /// Replaces any notice already scheduled with the same id.
  Future<void> schedule(ScheduledNotice notice);

  /// Also removes the notice from the notification shade if it is showing.
  Future<void> cancel(int id);

  /// Ids of the notices still to fire.
  Future<Set<int>> scheduledIds();

  Future<bool> notificationsAllowed();
  Future<bool> exactAlarmsAllowed();
  Future<void> requestNotifications();
  Future<void> requestExactAlarms();
  Future<void> openNotificationSettings();
}
