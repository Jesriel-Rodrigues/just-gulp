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

  /// When it fires, for the first time if it [repeatsDaily].
  final DateTime at;
  final bool repeatsDaily;

  /// When set, the notice shows the "Bebi" and "Lembrar em 5 min" buttons.
  final int? drinkAmountMl;

  /// When set, the notice leaves the shade by itself after this time.
  final Duration? expiresAfter;

  /// Travels with the notice. Two notices with the same id and payload are the
  /// same, and [drinkAmountOf] reads the amount back.
  String get payload => [
    drinkAmountMl ?? '',
    repeatsDaily ? 'daily' : 'once',
    at.millisecondsSinceEpoch,
    expiresAfter?.inMinutes ?? '',
    title,
    body,
  ].join(';');
}

int? drinkAmountOf(String? payload) =>
    int.tryParse(payload?.split(';').first ?? '');

abstract class NotificationService {
  Future<void> init();

  /// Replaces any notice already scheduled with the same id.
  Future<void> schedule(ScheduledNotice notice);

  /// Also removes the notice from the notification shade if it is showing.
  Future<void> cancel(int id);

  /// Payloads of the notices still to fire, by id.
  Future<Map<int, String>> scheduledPayloads();

  Future<bool> notificationsAllowed();
  Future<bool> exactAlarmsAllowed();
  Future<void> requestNotifications();
  Future<void> requestExactAlarms();
  Future<void> openNotificationSettings();
}
