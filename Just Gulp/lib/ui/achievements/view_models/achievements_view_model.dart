import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/providers.dart';
import '../../../data/repositories/achievement_repository.dart';
import '../../../domain/achievements.dart';
import '../../core/report_failure.dart';
import '../../settings/view_models/settings_view_model.dart';
import '../../today/view_models/today_view_model.dart';

class AchievementsState {
  const AchievementsState({required this.saved, required this.record});

  final AchievementRecord saved;
  final DrinkRecord record;

  /// Days in a row done in the active challenge.
  int get activeDays => switch (saved.active) {
    null => 0,
    final active =>
      record.challengeDays(active.challenge, active.startedAt).current,
  };
}

final achievementsProvider =
    AsyncNotifierProvider<AchievementsViewModel, AchievementsState>(
      AchievementsViewModel.new,
    );

class AchievementsViewModel extends AsyncNotifier<AchievementsState> {
  AchievementRepository get _repository =>
      ref.read(achievementRepositoryProvider);

  /// Kept here because a build that is run again before it ends leaves no state,
  /// although it saved what was earned.
  final _newAchievements = <Achievement>{};
  final _newChallenges = <Challenge>{};

  /// What was earned since the last call, to tell the person once.
  ({Set<Achievement> achievements, Set<Challenge> challenges}) takeNews() {
    final news = (
      achievements: {..._newAchievements},
      challenges: {..._newChallenges},
    );
    _newAchievements.clear();
    _newChallenges.clear();
    return news;
  }

  /// Runs again whenever today's drinks or the goal change, and saves what was
  /// earned. Drinks logged in the background are seen when the app opens.
  @override
  Future<AchievementsState> build() async {
    ref.watch(todayViewModelProvider);
    final (goalMl, measure) = await ref.watch(
      settingsViewModelProvider.selectAsync(
        (settings) => (settings.dailyGoalMl, settings.measure),
      ),
    );
    final now = ref.read(clockProvider)();
    final record = DrinkRecord(
      await ref
          .read(drinkRepositoryProvider)
          .entriesBetween(beforeAnyDrink, now),
      goals: await _repository.goalsWith(goalMl, now),
      measure: measure,
      now: now,
    );
    _newAchievements.addAll(
      await _repository.earn({
        for (final achievement in Achievement.values)
          if (record.earned(achievement)) achievement,
      }, now),
    );
    if ((await _repository.load()).active case final active?) {
      final days = record.challengeDays(active.challenge, active.startedAt);
      if (days.best >= active.challenge.days &&
          await _repository.complete(active)) {
        _newChallenges.add(active.challenge);
      }
    }
    return AchievementsState(saved: await _repository.load(), record: record);
  }

  /// Returns false when it could not be saved.
  Future<bool> start(Challenge challenge) =>
      _change(() => _repository.start(challenge, ref.read(clockProvider)()));

  Future<bool> giveUp() => _change(_repository.giveUp);

  Future<bool> _change(Future<void> Function() change) async {
    try {
      await change();
    } catch (error, stack) {
      reportFailure(error, stack);
      return false;
    }
    if (ref.mounted) ref.invalidateSelf();
    return true;
  }
}
