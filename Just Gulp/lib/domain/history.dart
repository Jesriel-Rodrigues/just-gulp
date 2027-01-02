import 'goal.dart';
import 'volume.dart';

enum HistoryPeriod { week, month }

DateTime dateOnly(DateTime time) => DateTime(time.year, time.month, time.day);

/// Every day of the week (from Sunday) or month that contains [day].
List<DateTime> periodDays(HistoryPeriod period, DateTime day) {
  final (first, count) = switch (period) {
    HistoryPeriod.week => (
      DateTime(day.year, day.month, day.day - day.weekday % 7),
      7,
    ),
    HistoryPeriod.month => (
      DateTime(day.year, day.month),
      DateTime(day.year, day.month + 1, 0).day,
    ),
  };
  return [
    for (var i = 0; i < count; i++)
      DateTime(first.year, first.month, first.day + i),
  ];
}

/// A day in the period [steps] after, or before, the one with [day].
DateTime movePeriod(HistoryPeriod period, DateTime day, int steps) =>
    switch (period) {
      HistoryPeriod.week => DateTime(day.year, day.month, day.day + 7 * steps),
      HistoryPeriod.month => DateTime(day.year, day.month + steps),
    };

class History {
  const History({
    required this.days,
    required this.totals,
    required this.goals,
  });

  final List<DateTime> days;

  /// Only the days with records.
  final Map<DateTime, int> totals;
  final GoalHistory goals;

  int totalOn(DateTime day) => totals[day] ?? 0;

  /// Over the days with records, rounded to 10 ml or as fluid ounces are shown.
  int averageMl(Measure measure) {
    if (totals.isEmpty) return 0;
    final average = totals.values.reduce((a, b) => a + b) / totals.length;
    return switch (measure) {
      Measure.metric => (average / 10).round() * 10,
      Measure.fluidOunces => shownMl(average.round(), measure),
    };
  }

  /// Whether [day] reached the goal there was then.
  bool isOnGoal(DateTime day, Measure measure) =>
      goalReached(totalOn(day), goals.goalOn(day), measure);

  int daysOnGoal(Measure measure) =>
      totals.keys.where((day) => isOnGoal(day, measure)).length;
}
