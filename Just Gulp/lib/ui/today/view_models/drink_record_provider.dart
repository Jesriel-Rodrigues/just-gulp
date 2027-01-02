import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/providers.dart';
import '../../../domain/achievements.dart';
import '../../../domain/goal.dart';
import '../../core/report_failure.dart';
import '../../settings/view_models/settings_view_model.dart';
import 'today_view_model.dart';

/// Everything drunk so far. Loads again whenever today's drinks or the goal
/// change.
final drinkRecordProvider = FutureProvider<DrinkRecord>((ref) async {
  ref.watch(todayViewModelProvider);
  final (goalMl, measure) = await ref.watch(
    settingsViewModelProvider.selectAsync(
      (settings) => (settings.dailyGoalMl, settings.measure),
    ),
  );
  final now = ref.read(clockProvider)();
  final entries = await ref
      .read(drinkRepositoryProvider)
      .entriesBetween(beforeAnyDrink, now);
  GoalHistory goals;
  try {
    goals = await ref
        .read(achievementRepositoryProvider)
        // Until something is drunk, as in the first steps, there is no past
        // to keep with the goal it had.
        .goalsWith(goalMl, now, startsOver: entries.isEmpty);
  } catch (error, stack) {
    // The streak and the history still work, only with the goal of today.
    reportFailure(error, stack);
    goals = [(from: beforeAnyDrink, goalMl: goalMl)];
  }
  return DrinkRecord(entries, goals: goals, measure: measure, now: now);
});
