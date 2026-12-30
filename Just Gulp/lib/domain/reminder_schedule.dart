import 'models/reminder_settings.dart';

const maxReminders = 48;
const summaryDays = 7;

// Notification ids. Reminders use reminderBaseId + index.
const reminderBaseId = 1000;
const _summaryBaseId = 2000;
const snoozeId = 3000;
const _laterBaseId = 4000;

/// Days covered by the notices that stand in for a skipped daily reminder.
const laterDays = 7;

/// The id of reminder [index] on a single day, [daysAhead] from today.
int laterReminderId(int index, int daysAhead) =>
    _laterBaseId + 100 * daysAhead + index;

bool isReminderId(int id) =>
    id >= reminderBaseId && id < reminderBaseId + maxReminders ||
    id > _laterBaseId;

/// Until when today's reminders are skipped, or null when they are not.
DateTime? quietUntil(
  ReminderSettings settings,
  DateTime now, {
  required int totalMl,
  DateTime? lastDrinkAt,
}) {
  final limits = [
    if (settings.isPausedAt(now)) settings.pausedUntil!,
    if (settings.stopAtGoal && totalMl >= settings.dailyGoalMl)
      atMinutes(now, 0, addDays: 1),
    if (settings.skipAfterDrink && lastDrinkAt != null)
      lastDrinkAt.add(Duration(minutes: settings.intervalMinutes ~/ 2)),
  ];
  return limits.isEmpty ? null : limits.reduce((a, b) => a.isAfter(b) ? a : b);
}

/// Reminder times as minutes since midnight, from start to end inclusive.
List<int> reminderTimes(ReminderSettings settings) => [
  for (
    var time = settings.startMinutes;
    time <= settings.endMinutes;
    time += settings.intervalMinutes
  )
    time,
];

/// The local time [minutes] after midnight on the day of [day].
DateTime atMinutes(DateTime day, int minutes, {int addDays = 0}) => DateTime(
  day.year,
  day.month,
  day.day + addDays,
  minutes ~/ 60,
  minutes % 60,
);

/// The first moment after [now] at [minutes] past midnight.
DateTime nextOccurrence(int minutes, DateTime now) {
  final today = atMinutes(now, minutes);
  return today.isAfter(now) ? today : atMinutes(now, minutes, addDays: 1);
}

/// One id per calendar day, reused every [summaryDays] days.
int summaryId(DateTime day) {
  final days =
      DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
  return _summaryBaseId + days % summaryDays;
}
