import 'dart:math';

import 'volume.dart';

/// Compares the amounts as they are shown, so that what the screen calls the
/// goal is enough to reach it.
bool goalReached(int totalMl, int goalMl, Measure measure) =>
    shownMl(totalMl, measure) >= shownMl(goalMl, measure);

/// How much of the goal was drunk, from 0 to 1.
double goalProgress(int totalMl, int goalMl) => min(totalMl / goalMl, 1);

/// The goals there were, oldest first, each from a day on. Never empty.
typedef GoalHistory = List<({DateTime from, int goalMl})>;

/// Before the app existed, for what has no beginning.
final beforeAnyDrink = DateTime(2020);

extension GoalOnDay on GoalHistory {
  int goalOn(DateTime day) =>
      lastWhere((goal) => !goal.from.isAfter(day), orElse: () => first).goalMl;
}
