import '../../domain/goal.dart';
import '../../domain/models/reminder_settings.dart';
import '../../domain/reminder_schedule.dart';
import '../../l10n/app_texts.dart';
import '../services/notification_service.dart';

const _snoozeDelay = Duration(minutes: 5);

class ReminderRepository {
  ReminderRepository(this._service, this._texts);

  final NotificationService _service;
  final AppTexts _texts;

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
      if (onlyChanges && notice.isScheduledAs(scheduled[notice.id], now)) {
        return;
      }
      await _service.schedule(notice);
    }

    for (final (index, minutes) in times.indexed) {
      final today = atMinutes(now, minutes);
      final skipsToday =
          quietUntil != null &&
          today.isAfter(now) &&
          today.isBefore(quietUntil);
      final at = skipsToday
          ? atMinutes(now, minutes, addDays: 1)
          : nextOccurrence(minutes, now);
      // Always the same id, so that each time of day has exactly one notice,
      // even when Android ends the app halfway through.
      await schedule(
        _reminder(
          id: reminderBaseId + index,
          at: at,
          phrase: _texts.reminderPhrase(index, skipsToday ? at : now),
          settings: settings,
          repeatsDaily: true,
        ),
      );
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
  ///
  /// With [keepMissed], one whose time passed without it firing keeps its id,
  /// at the cost of the day that would reuse it until the app is opened.
  Future<void> syncSummaries(
    ReminderSettings settings,
    int todayTotalMl,
    DateTime now, {
    bool keepMissed = false,
  }) async {
    final scheduled = keepMissed
        ? await _service.scheduledPayloads()
        : const <int, String>{};
    await updateTodaySummary(settings, todayTotalMl, now);
    for (var day = 1; day < summaryDays; day++) {
      final at = atMinutes(now, settings.summaryMinutes, addDays: day);
      if (timeOf(scheduled[summaryId(at)])?.isBefore(now) ?? false) continue;
      await _service.schedule(_summary(at, 0, settings));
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

  /// Cancels today's summary if it would still fire although its time is already
  /// past, as after moving to a time zone ahead. It would fire hours late.
  Future<void> cancelMisplacedSummary(
    ReminderSettings settings,
    DateTime now,
  ) async {
    if (atMinutes(now, settings.summaryMinutes).isAfter(now)) return;
    // One already delivered is not cancelled: that would dismiss it. One missed
    // while the phone was off is about to be delivered.
    final at = timeOf((await _service.scheduledPayloads())[summaryId(now)]);
    if (at != null && at.isAfter(now)) await cancelTodaySummary(now);
  }

  Future<void> snooze(ReminderSettings settings, DateTime now) =>
      _scheduleSnooze(settings, now.add(_snoozeDelay));

  /// Writes a snooze still to come again, in the current language. After the
  /// clock went back it would fire hours late, so it never waits longer than a
  /// new one.
  Future<void> rewriteSnooze(ReminderSettings settings, DateTime now) async {
    final at = timeOf((await _service.scheduledPayloads())[snoozeId]);
    // Android refuses a time that passes before the notice is written.
    if (at == null || at.isBefore(now.add(const Duration(seconds: 10)))) return;
    final latest = now.add(_snoozeDelay);
    await _scheduleSnooze(settings, at.isAfter(latest) ? latest : at);
  }

  Future<void> _scheduleSnooze(ReminderSettings settings, DateTime at) =>
      _service.schedule(
        _reminder(
          id: snoozeId,
          at: at,
          phrase: _texts.l10n.snoozedReminder,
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
    title: _texts.l10n.reminderTitle,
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
    title: _texts.l10n.summaryOf(_texts.day(at)),
    body: switch (totalMl) {
      0 => _texts.l10n.summaryEmpty,
      _ when goalReached(totalMl, settings.dailyGoalMl, _texts.measure) =>
        _texts.l10n.summaryGoalMet(_texts.volume(totalMl)),
      _ => _texts.l10n.summaryBelowGoal(
        _texts.volume(totalMl),
        _texts.volume(settings.dailyGoalMl),
      ),
    },
    at: at,
  );
}
