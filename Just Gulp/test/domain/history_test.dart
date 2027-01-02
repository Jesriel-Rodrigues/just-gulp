import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/domain/goal.dart';
import 'package:just_gulp/domain/history.dart';
import 'package:just_gulp/domain/volume.dart';

void main() {
  final goals = [(from: beforeAnyDrink, goalMl: 2000)];
  // A Tuesday.
  final day = DateTime(2026, 12, 29, 15, 30);

  test('a week goes from Sunday to Saturday, across years', () {
    final days = periodDays(HistoryPeriod.week, day);

    expect(days.length, 7);
    expect(days.first, DateTime(2026, 12, 27));
    expect(days.last, DateTime(2027, 1, 2));
    expect(periodDays(HistoryPeriod.week, days.first), days);
    expect(periodDays(HistoryPeriod.week, days.last), days);
  });

  test('a month has all its days', () {
    expect(periodDays(HistoryPeriod.month, day).length, 31);
    expect(periodDays(HistoryPeriod.month, DateTime(2027, 2, 9)).length, 28);
    expect(periodDays(HistoryPeriod.month, DateTime(2028, 2, 9)).length, 29);
  });

  test('moving between periods never skips a short month', () {
    expect(
      movePeriod(HistoryPeriod.month, DateTime(2027, 1, 31), 1),
      DateTime(2027, 2),
    );
    expect(
      movePeriod(HistoryPeriod.month, DateTime(2027, 1, 31), -1),
      DateTime(2026, 12),
    );
    expect(movePeriod(HistoryPeriod.week, day, -1), DateTime(2026, 12, 22));
  });

  test('average ignores days without records', () {
    final history = History(
      days: periodDays(HistoryPeriod.week, day),
      goals: goals,
      totals: {DateTime(2026, 12, 28): 1000, DateTime(2026, 12, 29): 2100},
    );

    expect(history.averageMl(Measure.metric), 1550);
    expect(history.daysOnGoal(Measure.metric), 1);
    expect(history.totalOn(DateTime(2026, 12, 27)), 0);
  });

  test('each day is judged by the goal it had', () {
    final history = History(
      days: periodDays(HistoryPeriod.week, day),
      goals: [...goals, (from: DateTime(2026, 12, 29), goalMl: 1500)],
      totals: {DateTime(2026, 12, 28): 1600, DateTime(2026, 12, 29): 1600},
    );

    expect(history.daysOnGoal(Measure.metric), 1);
    expect(history.isOnGoal(DateTime(2026, 12, 29), Measure.metric), isTrue);
  });

  test('average is rounded to 10 ml', () {
    final history = History(
      days: periodDays(HistoryPeriod.week, day),
      goals: goals,
      totals: {
        DateTime(2026, 12, 27): 1000,
        DateTime(2026, 12, 28): 1000,
        DateTime(2026, 12, 29): 1100,
      },
    );

    expect(history.averageMl(Measure.metric), 1030);
  });

  test('an empty period has no average', () {
    final history = History(
      days: periodDays(HistoryPeriod.week, day),
      goals: goals,
      totals: const {},
    );

    expect(history.averageMl(Measure.metric), 0);
    expect(history.daysOnGoal(Measure.metric), 0);
  });
}
