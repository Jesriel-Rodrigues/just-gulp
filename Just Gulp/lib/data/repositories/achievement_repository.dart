import 'package:sqflite/sqflite.dart';

import '../../domain/achievements.dart';
import '../../domain/goal.dart';
import '../services/database_service.dart';

typedef ActiveChallenge = ({Challenge challenge, DateTime startedAt});

class AchievementRecord {
  const AchievementRecord({
    this.earnedAt = const {},
    this.timesDone = const {},
    this.active,
  });

  final Map<Achievement, DateTime> earnedAt;
  final Map<Challenge, int> timesDone;
  final ActiveChallenge? active;
}

abstract class AchievementRepository {
  Future<AchievementRecord> load();

  /// Remembers [goalMl] as the goal from the day of [now] on, and returns all.
  /// The first one also counts for every day before, and [startsOver] makes
  /// this one the first.
  Future<GoalHistory> goalsWith(
    int goalMl,
    DateTime now, {
    bool startsOver = false,
  });

  /// Returns the ones that had not been earned before.
  Future<Set<Achievement>> earn(Set<Achievement> achievements, DateTime at);

  /// Takes the place of the active challenge, if there is one.
  Future<void> start(Challenge challenge, DateTime at);

  Future<void> giveUp();

  /// Returns false when [active] had already ended.
  Future<bool> complete(ActiveChallenge active);
}

class SqliteAchievementRepository implements AchievementRepository {
  SqliteAchievementRepository(this._service);

  final DatabaseService _service;

  @override
  Future<AchievementRecord> load() async {
    final db = await _service.database;
    final earnedAt = <Achievement, DateTime>{};
    for (final row in await db.query('achievements')) {
      if (Achievement.values.asNameMap()[row['name']] case final achievement?) {
        earnedAt[achievement] = _time(row['earned_at']!);
      }
    }
    final timesDone = <Challenge, int>{};
    ActiveChallenge? active;
    for (final row in await db.query('challenges')) {
      if (Challenge.values.asNameMap()[row['name']] case final challenge?) {
        timesDone[challenge] = row['times_done']! as int;
        if (row['started_at'] case final startedAt?) {
          active = (challenge: challenge, startedAt: _time(startedAt));
        }
      }
    }
    return AchievementRecord(
      earnedAt: earnedAt,
      timesDone: timesDone,
      active: active,
    );
  }

  /// As 20270102, which stays the same day in any time zone.
  static int _dayNumber(DateTime day) =>
      day.year * 10000 + day.month * 100 + day.day;

  static DateTime _dayOf(int number) =>
      DateTime(number ~/ 10000, number ~/ 100 % 100, number % 100);

  @override
  Future<GoalHistory> goalsWith(
    int goalMl,
    DateTime now, {
    bool startsOver = false,
  }) async {
    final db = await _service.database;
    return db.transaction((txn) async {
      GoalHistory read(List<Map<String, Object?>> rows) => [
        for (final row in rows)
          (
            from: _dayOf(row['from_day']! as int),
            goalMl: row['goal_ml']! as int,
          ),
      ];
      if (startsOver) {
        await txn.delete('goals');
      } else {
        // From before the clock went back, they would hide the goal of today.
        await txn.delete(
          'goals',
          where: 'from_day > ?',
          whereArgs: [_dayNumber(now)],
        );
      }
      final goals = read(await txn.query('goals', orderBy: 'from_day'));
      if (goals.lastOrNull?.goalMl == goalMl) return goals;
      await txn.insert('goals', {
        'from_day': _dayNumber(goals.isEmpty ? beforeAnyDrink : now),
        'goal_ml': goalMl,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      return read(await txn.query('goals', orderBy: 'from_day'));
    });
  }

  static DateTime _time(Object millis) =>
      DateTime.fromMillisecondsSinceEpoch(millis as int);

  @override
  Future<Set<Achievement>> earn(
    Set<Achievement> achievements,
    DateTime at,
  ) async {
    final db = await _service.database;
    return db.transaction((txn) async {
      final known = {
        for (final row in await txn.query('achievements')) row['name'],
      };
      final added = {
        for (final achievement in achievements)
          if (!known.contains(achievement.name)) achievement,
      };
      for (final achievement in added) {
        await txn.insert('achievements', {
          'name': achievement.name,
          'earned_at': at.millisecondsSinceEpoch,
        });
      }
      return added;
    });
  }

  @override
  Future<void> start(Challenge challenge, DateTime at) async {
    final db = await _service.database;
    await db.transaction((txn) async {
      await txn.update('challenges', {'started_at': null});
      await txn.insert('challenges', {
        'name': challenge.name,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      await txn.update(
        'challenges',
        {'started_at': at.millisecondsSinceEpoch},
        where: 'name = ?',
        whereArgs: [challenge.name],
      );
    });
  }

  @override
  Future<void> giveUp() async {
    final db = await _service.database;
    await db.update('challenges', {'started_at': null});
  }

  @override
  Future<bool> complete(ActiveChallenge active) async {
    final db = await _service.database;
    final changed = await db.rawUpdate(
      'UPDATE challenges SET started_at = NULL, times_done = times_done + 1 '
      'WHERE name = ? AND started_at = ?',
      [active.challenge.name, active.startedAt.millisecondsSinceEpoch],
    );
    return changed > 0;
  }
}
