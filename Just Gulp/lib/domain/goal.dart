import 'dart:math';

import 'volume.dart';

/// How much of the goal was drunk, from 0 to 1.
double goalProgress(int totalMl, int goalMl) => min(totalMl / goalMl, 1);

String goalLabel(int totalMl, int goalMl) => totalMl >= goalMl
    ? 'Meta batida!'
    : 'faltam ${formatVolume(goalMl - totalMl)}';

/// Days in a row on the goal, up to today. While today is below the goal it is
/// left out, instead of ending the streak.
int goalStreak(Map<DateTime, int> totals, int goalMl, DateTime today) {
  bool reached(int daysAgo) =>
      (totals[DateTime(today.year, today.month, today.day - daysAgo)] ?? 0) >=
      goalMl;
  final start = reached(0) ? 0 : 1;
  var daysAgo = start;
  while (reached(daysAgo)) {
    daysAgo++;
  }
  return daysAgo - start;
}
