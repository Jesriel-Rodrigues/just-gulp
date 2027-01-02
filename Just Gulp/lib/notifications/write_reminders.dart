import '../data/repositories/drink_repository.dart';
import '../data/repositories/reminder_repository.dart';
import '../domain/models/drink_entry.dart';
import '../domain/models/reminder_settings.dart';
import '../domain/reminder_schedule.dart';

/// Schedules the reminders that today's drinks still leave to fire.
///
/// That can take seconds, and another isolate may save a drink meanwhile. Its
/// own changes would be overwritten, so the drinks are read again at the end.
Future<void> writeReminders(
  ReminderRepository reminders,
  DrinkRepository drinks,
  ReminderSettings settings,
  DateTime now, {
  bool onlyChanges = false,
}) async {
  Future<DateTime?> readQuietUntil() async {
    final today = await drinks.entriesOn(now);
    return quietUntil(
      settings,
      now,
      totalMl: totalOf(today),
      lastDrinkAt: today.firstOrNull?.createdAt,
    );
  }

  var until = await readQuietUntil();
  await reminders.syncReminders(
    settings,
    now,
    onlyChanges: onlyChanges,
    quietUntil: until,
  );
  for (
    var next = await readQuietUntil();
    next != until;
    next = await readQuietUntil()
  ) {
    until = next;
    await reminders.syncReminders(
      settings,
      now,
      onlyChanges: true,
      quietUntil: until,
    );
  }
}
