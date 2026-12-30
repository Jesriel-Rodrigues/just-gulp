import 'package:freezed_annotation/freezed_annotation.dart';

import '../volume.dart';

part 'reminder_settings.freezed.dart';

const allowedIntervals = [30, 60, 90, 120, 180];
const _minutesPerDay = 24 * 60;

/// Times are minutes since midnight.
@freezed
abstract class ReminderSettings with _$ReminderSettings {
  const ReminderSettings._();

  const factory ReminderSettings({
    @Default(true) bool enabled,
    @Default(480) int startMinutes,
    @Default(1320) int endMinutes,
    @Default(60) int intervalMinutes,
    @Default(200) int defaultAmountMl,
    @Default(1260) int summaryMinutes,
    @Default(2000) int dailyGoalMl,

    /// No more reminders on a day whose goal was met.
    @Default(true) bool stopAtGoal,

    /// No reminder right after a drink.
    @Default(true) bool skipAfterDrink,

    /// No reminders before this time, when set.
    DateTime? pausedUntil,
  }) = _ReminderSettings;

  bool isPausedAt(DateTime now) => pausedUntil?.isAfter(now) ?? false;

  bool get isValid =>
      startMinutes >= 0 &&
      startMinutes < endMinutes &&
      endMinutes < _minutesPerDay &&
      allowedIntervals.contains(intervalMinutes) &&
      isValidAmount(defaultAmountMl) &&
      isValidAmount(dailyGoalMl) &&
      // A summary right after midnight would describe a day just begun.
      summaryMinutes > startMinutes &&
      summaryMinutes < _minutesPerDay;
}
