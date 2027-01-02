import 'dart:math';

import 'goal.dart';
import 'history.dart';
import 'models/drink_entry.dart';
import 'volume.dart';

/// What an achievement counts.
enum AchievementCount { drinks, daysOnGoal, liters }

/// Kept forever once earned. Stored by name, so none can be renamed.
enum Achievement {
  firstDrink(AchievementCount.drinks, 1),
  firstGoal(AchievementCount.daysOnGoal, 1),
  streak3(AchievementCount.daysOnGoal, 3),
  streak7(AchievementCount.daysOnGoal, 7),
  streak30(AchievementCount.daysOnGoal, 30),
  streak100(AchievementCount.daysOnGoal, 100),
  liters10(AchievementCount.liters, 10),
  liters50(AchievementCount.liters, 50),
  liters100(AchievementCount.liters, 100);

  const Achievement(this.count, this.target);

  final AchievementCount count;
  final int target;
}

/// Each asks for the same thing some days in a row. Stored by name, so none can
/// be renamed.
enum Challenge {
  weekOnGoal(7),
  weekWithoutSoda(7),
  earlyMornings(5);

  const Challenge(this.days);

  final int days;
}

/// Before this hour a drink counts for [Challenge.earlyMornings].
const earlyHour = 10;

/// The goals there were, oldest first, each from a day on.
typedef GoalHistory = List<({DateTime from, int goalMl})>;

/// Before the app existed, for what has no beginning.
final beforeAnyDrink = DateTime(2020);

/// Everything drunk so far, as the achievements and challenges look at it.
class DrinkRecord {
  DrinkRecord(
    Iterable<DrinkEntry> entries, {
    required this.goals,
    required this.measure,
    required DateTime now,
  }) : today = dateOnly(now) {
    for (final entry in entries) {
      (_days[dateOnly(entry.createdAt)] ??= []).add(entry);
      totalMl += entry.amountMl;
    }
  }

  /// Never empty. Changing the goal must not rewrite the days before.
  final GoalHistory goals;
  final Measure measure;
  final DateTime today;
  final _days = <DateTime, List<DrinkEntry>>{};
  int totalMl = 0;

  int _goalOn(DateTime day) => goals
      .lastWhere((goal) => !goal.from.isAfter(day), orElse: () => goals.first)
      .goalMl;

  bool _onGoal(DateTime day) =>
      goalReached(totalOf(_days[day] ?? const []), _goalOn(day), measure);

  /// Days in a row on the goal, now and at best.
  late final ({int current, int best}) streak = _days.isEmpty
      ? (current: 0, best: 0)
      : _run(_days.keys.reduce((a, b) => a.isBefore(b) ? a : b), _onGoal);

  bool earned(Achievement achievement) => switch (achievement.count) {
    AchievementCount.drinks => _days.isNotEmpty,
    AchievementCount.daysOnGoal => streak.best >= achievement.target,
    AchievementCount.liters => totalMl >= achievement.target * 1000,
  };

  /// Days done in a row in a challenge started on [startedAt], now and at best.
  ({int current, int best}) challengeDays(
    Challenge challenge,
    DateTime startedAt,
  ) {
    final first = dateOnly(startedAt);
    return switch (challenge) {
      Challenge.weekOnGoal => _run(first, _onGoal),
      Challenge.earlyMornings => _run(
        first,
        (day) => (_days[day] ?? const []).any(
          (entry) => entry.createdAt.hour < earlyHour,
        ),
      ),
      // There is still time for a soda today, so only past days count.
      Challenge.weekWithoutSoda => _run(
        first,
        (day) => day != today && _days.containsKey(day) && !_hadSoda(day),
        todayFails: _hadSoda(today),
      ),
    };
  }

  bool _hadSoda(DateTime day) =>
      (_days[day] ?? const []).any((entry) => entry.kind == DrinkKind.soda);

  /// Goes from [first] to today. While today is not [done] it ends no run,
  /// unless it already [todayFails].
  ({int current, int best}) _run(
    DateTime first,
    bool Function(DateTime day) done, {
    bool todayFails = false,
  }) {
    var current = 0;
    var best = 0;
    for (
      var day = first;
      !day.isAfter(today);
      day = DateTime(day.year, day.month, day.day + 1)
    ) {
      if (done(day)) {
        best = max(best, ++current);
      } else if (day != today || todayFails) {
        current = 0;
      }
    }
    return (current: current, best: best);
  }
}
