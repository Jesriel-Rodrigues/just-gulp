import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/providers.dart';
import '../../../domain/goal.dart';
import '../../settings/view_models/settings_view_model.dart';
import 'today_view_model.dart';

final streakProvider = FutureProvider<int>((ref) async {
  // Counts again whenever today's drinks or the goal change.
  ref.watch(todayViewModelProvider);
  final (goalMl, measure) = await ref.watch(
    settingsViewModelProvider.selectAsync(
      (settings) => (settings.dailyGoalMl, settings.measure),
    ),
  );
  final now = ref.read(clockProvider)();
  final totals = await ref
      .read(drinkRepositoryProvider)
      .dailyTotals(DateTime(2020), now);
  return goalStreak(totals, goalMl, now, measure: measure);
});
