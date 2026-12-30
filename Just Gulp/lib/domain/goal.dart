import 'dart:math';

import 'volume.dart';

/// Compares the amounts as they are shown, so that what the screen calls the
/// goal is enough to reach it.
bool goalReached(int totalMl, int goalMl, Measure measure) =>
    shownMl(totalMl, measure) >= shownMl(goalMl, measure);

/// How much of the goal was drunk, from 0 to 1.
double goalProgress(int totalMl, int goalMl) => min(totalMl / goalMl, 1);

/// Days in a row on the goal, up to today. While today is below the goal it is
/// left out, instead of ending the streak.
int goalStreak(
  Map<DateTime, int> totals,
  int goalMl,
  DateTime today, {
  Measure measure = Measure.metric,
}) {
  bool reached(int daysAgo) => goalReached(
    totals[DateTime(today.year, today.month, today.day - daysAgo)] ?? 0,
    goalMl,
    measure,
  );
  final start = reached(0) ? 0 : 1;
  var daysAgo = start;
  while (reached(daysAgo)) {
    daysAgo++;
  }
  return daysAgo - start;
}
