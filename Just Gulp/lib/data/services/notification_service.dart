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

  /// When set, the notice shows the buttons to log a drink and to be
  /// reminded in 5 minutes.
  final int? drinkAmountMl;

  /// When set, the notice leaves the shade by itself after this time.
  final Duration? expiresAfter;

  /// Travels with the notice, for [isScheduledAs] and [drinkAmountOf].
  String get payload => [
    drinkAmountMl ?? '',
    repeatsDaily ? 'daily' : 'once',
    at.millisecondsSinceEpoch,
    expiresAfter?.inMinutes ?? '',
    title,
    body,
  ].join(';');

  /// Whether the notice already scheduled with [scheduledPayload] fires at the
  /// same times from [now] on, with the same content.
  bool isScheduledAs(String? scheduledPayload, DateTime now) {
    final parts = scheduledPayload?.split(';') ?? const [];
    if (repeatsDaily && parts.length > 2) {
      // It keeps the date it started on, while [at] is the next time it fires.
      if (int.tryParse(parts[2]) case var start?) {
        while (start <= now.millisecondsSinceEpoch) {
          start += Duration.millisecondsPerDay;
        }
        parts[2] = '$start';
      }
    }
    return parts.join(';') == payload;
  }
}

/// When the notice scheduled with [payload] fires, for the first time if daily.
DateTime? timeOf(String? payload) {
  final parts = payload?.split(';') ?? const [];
  final millis = parts.length > 2 ? int.tryParse(parts[2]) : null;
  return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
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
