import 'package:freezed_annotation/freezed_annotation.dart';

import '../starter_amounts.dart';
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
    @Default(1260) int summaryMinutes,

    /// No more reminders on a day whose goal was met.
    @Default(true) bool stopAtGoal,

    /// No reminder right after a drink.
    @Default(true) bool skipAfterDrink,

    /// No reminders before this time, when set.
    DateTime? pausedUntil,

    /// Null until the person chooses one, for the one the app starts with.
    int? chosenAmountMl,
    int? chosenGoalMl,

    /// Only decides the amounts not chosen. It is not stored with the rest.
    @Default(Measure.metric) Measure measure,
  }) = _ReminderSettings;

  StarterAmounts get _starter => StarterAmounts.of(measure);

  int get defaultAmountMl => chosenAmountMl ?? _starter.drinkMl;
  int get dailyGoalMl => chosenGoalMl ?? _starter.goalMl;

  ReminderSettings withDefaultAmount(int ml) => ml == defaultAmountMl
      ? this
      : copyWith(chosenAmountMl: _unlessStarter(ml, _starter.drinkMl));

  ReminderSettings withDailyGoal(int ml) => ml == dailyGoalMl
      ? this
      : copyWith(chosenGoalMl: _unlessStarter(ml, _starter.goalMl));

  /// Going back to the starting amount undoes the choice.
  static int? _unlessStarter(int ml, int starterMl) =>
      ml == starterMl ? null : ml;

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
