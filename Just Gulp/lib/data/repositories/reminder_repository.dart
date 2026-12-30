import '../../domain/models/reminder_settings.dart';
import '../../domain/reminder_phrases.dart';
import '../../domain/reminder_schedule.dart';
import '../../domain/volume.dart';
import '../services/notification_service.dart';

const _snoozeDelay = Duration(minutes: 5);

class ReminderRepository {
  ReminderRepository(this._service);

  final NotificationService _service;

  Future<void> syncReminders(ReminderSettings settings, DateTime now) async {
    final times = settings.enabled ? reminderTimes(settings) : const <int>[];
    for (final (index, minutes) in times.indexed) {
      await _service.schedule(
        _reminder(
          id: reminderBaseId + index,
          at: nextOccurrence(minutes, now),
          phrase: reminderPhrase(index, now),
          settings: settings,
          repeatsDaily: true,
        ),
      );
    }
    // Ids still in use are not cancelled: that would dismiss a visible notice.
    for (var index = times.length; index < maxReminders; index++) {
      await _service.cancel(reminderBaseId + index);
    }
    if (!settings.enabled) await cancelSnooze();
  }

  /// Schedules today's summary and, in case the app is not opened again, empty
  /// ones for the following days.
  Future<void> syncSummaries(
    ReminderSettings settings,
    int todayTotalMl,
    DateTime now,
  ) async {
    await updateTodaySummary(settings, todayTotalMl, now);
    for (var day = 1; day < summaryDays; day++) {
      await _service.schedule(
        _summary(atMinutes(now, settings.summaryMinutes, addDays: day), 0),
      );
    }
  }

  Future<void> updateTodaySummary(
    ReminderSettings settings,
    int todayTotalMl,
    DateTime now,
  ) async {
    final at = atMinutes(now, settings.summaryMinutes);
    if (at.isAfter(now)) await _service.schedule(_summary(at, todayTotalMl));
  }

  Future<void> cancelTodaySummary(DateTime now) =>
      _service.cancel(summaryId(now));

  Future<void> snooze(ReminderSettings settings, DateTime now) =>
      _service.schedule(
        _reminder(
          id: snoozeId,
          at: now.add(_snoozeDelay),
          phrase: 'Já se passaram 5 minutos.',
          settings: settings,
        ),
      );

  Future<void> cancelSnooze() => _service.cancel(snoozeId);

  ScheduledNotice _reminder({
    required int id,
    required DateTime at,
    required String phrase,
    required ReminderSettings settings,
    bool repeatsDaily = false,
  }) => ScheduledNotice(
    id: id,
    title: 'Hora de beber água',
    body: phrase,
    at: at,
    repeatsDaily: repeatsDaily,
    drinkAmountMl: settings.defaultAmountMl,
    // Unanswered reminders would pile up, each with its own buttons.
    expiresAfter: Duration(minutes: settings.intervalMinutes),
  );

  ScheduledNotice _summary(DateTime at, int totalMl) => ScheduledNotice(
    id: summaryId(at),
    title: 'Resumo do dia',
    body: totalMl == 0
        ? 'Nenhum registro de água hoje.'
        : 'Você bebeu ${formatVolume(totalMl)} hoje.',
    at: at,
  );
}
