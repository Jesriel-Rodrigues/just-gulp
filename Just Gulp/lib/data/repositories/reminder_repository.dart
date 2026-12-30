import '../../domain/date_format.dart';
import '../../domain/models/reminder_settings.dart';
import '../../domain/reminder_phrases.dart';
import '../../domain/reminder_schedule.dart';
import '../../domain/volume.dart';
import '../services/notification_service.dart';

const _snoozeDelay = Duration(minutes: 5);

class ReminderRepository {
  ReminderRepository(this._service);

  final NotificationService _service;

  /// Schedules the daily reminders. The ones still to come today and before
  /// [quietUntil] are skipped.
  ///
  /// [onlyChanges] trusts the notices that look right already, which is much
  /// faster. Some phones drop alarms without telling, so opening the app has to
  /// schedule everything again.
  Future<void> syncReminders(
    ReminderSettings settings,
    DateTime now, {
    DateTime? quietUntil,
    bool onlyChanges = false,
  }) async {
    final times = settings.enabled ? reminderTimes(settings) : const <int>[];
    final scheduled = await _service.scheduledPayloads();
    final used = <int>{};
    Future<void> schedule(ScheduledNotice notice) async {
      used.add(notice.id);
      if (onlyChanges && scheduled[notice.id] == notice.payload) return;
      await _service.schedule(notice);
    }

    for (final (index, minutes) in times.indexed) {
      final today = atMinutes(now, minutes);
      final skipped =
          quietUntil != null &&
          today.isAfter(now) &&
          today.isBefore(quietUntil);
      if (!skipped) {
        await schedule(
          _reminder(
            id: reminderBaseId + index,
            at: nextOccurrence(minutes, now),
            phrase: reminderPhrase(index, now),
            settings: settings,
            repeatsDaily: true,
          ),
        );
        continue;
      }
      // A daily notice cannot start tomorrow: Android fires it on the next time
      // of day, which is today. Single ones cover the next days instead, until
      // a later sync brings the daily one back.
      for (var day = 1; day <= laterDays; day++) {
        final at = atMinutes(now, minutes, addDays: day);
        await schedule(
          _reminder(
            id: laterReminderId(index, day),
            at: at,
            phrase: reminderPhrase(index, at),
            settings: settings,
          ),
        );
      }
    }
    // Ids still in use are not cancelled: that would dismiss a visible notice.
    for (final id in scheduled.keys) {
      if (isReminderId(id) && !used.contains(id)) {
        await _service.cancel(id);
      }
    }
    if (!settings.enabled || settings.isPausedAt(now)) await cancelSnooze();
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
        _summary(
          atMinutes(now, settings.summaryMinutes, addDays: day),
          0,
          settings,
        ),
      );
    }
  }

  Future<void> updateTodaySummary(
    ReminderSettings settings,
    int todayTotalMl,
    DateTime now,
  ) async {
    final at = atMinutes(now, settings.summaryMinutes);
    if (at.isAfter(now)) {
      await _service.schedule(_summary(at, todayTotalMl, settings));
    }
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

  /// Names the day, as Android delivers it late when the phone was off.
  ScheduledNotice _summary(
    DateTime at,
    int totalMl,
    ReminderSettings settings,
  ) => ScheduledNotice(
    id: summaryId(at),
    title: 'Resumo de ${formatDay(at)}',
    body: switch (totalMl) {
      0 => 'Nenhum registro de água.',
      _ when totalMl >= settings.dailyGoalMl =>
        'Meta batida! Você bebeu ${formatVolume(totalMl)}.',
      _ =>
        'Você bebeu ${formatVolume(totalMl)} '
            'de ${formatVolume(settings.dailyGoalMl)}.',
    },
    at: at,
  );
}
