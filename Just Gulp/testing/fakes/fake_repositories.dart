import 'package:just_gulp/data/repositories/achievement_repository.dart';
import 'package:just_gulp/data/repositories/drink_repository.dart';
import 'package:just_gulp/data/repositories/preferences_repository.dart';
import 'package:just_gulp/data/repositories/settings_repository.dart';
import 'package:just_gulp/domain/achievements.dart';
import 'package:just_gulp/domain/goal.dart';
import 'package:just_gulp/domain/history.dart';
import 'package:just_gulp/domain/models/app_preferences.dart';
import 'package:just_gulp/domain/models/drink_entry.dart';
import 'package:just_gulp/domain/models/reminder_settings.dart';

class FakeDrinkRepository implements DrinkRepository {
  final List<DrinkEntry> entries = [];

  /// Makes every change fail, like a full disk would.
  bool failing = false;

  /// How many of the next reads of a day fail.
  int failingReads = 0;
  int _nextId = 1;

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Future<DrinkEntry> add(
    int amountMl,
    DateTime at, {
    DrinkKind kind = DrinkKind.water,
  }) async {
    if (failing) throw StateError('disk full');
    final entry = DrinkEntry(
      id: _nextId++,
      amountMl: amountMl,
      createdAt: at,
      kind: kind,
    );
    entries.add(entry);
    return entry;
  }

  @override
  Future<void> delete(DrinkEntry entry) async {
    if (failing) throw StateError('disk full');
    entries.removeWhere((other) => other.id == entry.id);
  }

  @override
  Future<List<DrinkEntry>> entriesOn(DateTime day) async {
    if (failingReads > 0) {
      failingReads--;
      throw StateError('database is locked');
    }
    return [
      for (final entry in entries.reversed)
        if (_sameDay(entry.createdAt, day)) entry,
    ];
  }

  @override
  Future<List<DrinkEntry>> entriesBetween(
    DateTime first,
    DateTime last,
  ) async => [
    for (final entry in entries.reversed)
      if (!dateOnly(entry.createdAt).isBefore(dateOnly(first)) &&
          !dateOnly(entry.createdAt).isAfter(dateOnly(last)))
        entry,
  ];

  @override
  Future<Map<DateTime, int>> dailyTotals(DateTime first, DateTime last) async {
    final totals = <DateTime, int>{};
    for (final entry in entries) {
      final day = dateOnly(entry.createdAt);
      if (!day.isBefore(dateOnly(first)) && !day.isAfter(dateOnly(last))) {
        totals[day] = (totals[day] ?? 0) + entry.amountMl;
      }
    }
    return totals;
  }

  @override
  Future<int> totalOn(DateTime day) async =>
      (await entriesOn(day))
          .fold<int>(0, (total, entry) => total + entry.amountMl);
}

class FakeAchievementRepository implements AchievementRepository {
  final Map<Achievement, DateTime> earnedAt = {};
  final Map<Challenge, int> timesDone = {};
  ActiveChallenge? active;
  final Map<DateTime, int> goals = {};
  bool failingGoals = false;
  bool failing = false;

  @override
  Future<GoalHistory> goalsWith(
    int goalMl,
    DateTime now, {
    bool startsOver = false,
  }) async {
    if (failingGoals) throw StateError('disk full');
    if (startsOver) goals.clear();
    if (goals.values.lastOrNull != goalMl) {
      goals[goals.isEmpty ? beforeAnyDrink : dateOnly(now)] = goalMl;
    }
    return [
      for (final MapEntry(:key, :value) in goals.entries)
        (from: key, goalMl: value),
    ];
  }

  @override
  Future<AchievementRecord> load() async => AchievementRecord(
    earnedAt: {...earnedAt},
    timesDone: {...timesDone},
    active: active,
  );

  @override
  Future<Set<Achievement>> earn(
    Set<Achievement> achievements,
    DateTime at,
  ) async {
    final added = achievements.difference(earnedAt.keys.toSet());
    for (final achievement in added) {
      earnedAt[achievement] = at;
    }
    return added;
  }

  @override
  Future<void> start(Challenge challenge, DateTime at) async {
    if (failing) throw StateError('disk full');
    active = (challenge: challenge, startedAt: at);
  }

  @override
  Future<void> giveUp() async {
    if (failing) throw StateError('disk full');
    active = null;
  }

  @override
  Future<bool> complete(ActiveChallenge active) async {
    if (this.active != active) return false;
    this.active = null;
    timesDone.update(active.challenge, (times) => times + 1, ifAbsent: () => 1);
    return true;
  }
}

class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([this.settings = const ReminderSettings()]);

  ReminderSettings settings;
  bool failing = false;

  @override
  Future<ReminderSettings> load() async => settings;

  @override
  Future<void> save(ReminderSettings settings) async {
    if (failing) throw StateError('disk full');
    this.settings = settings;
  }
}

class FakePreferencesRepository implements PreferencesRepository {
  AppPreferences preferences = const AppPreferences(welcomeDone: true);
  bool failing = false;

  @override
  Future<AppPreferences> load() async => preferences;

  @override
  Future<void> save(AppPreferences preferences) async {
    if (failing) throw StateError('disk full');
    this.preferences = preferences;
  }

  ShownTexts? shown;

  @override
  Future<ShownTexts?> loadShown() async => shown;

  @override
  Future<void> saveShown(ShownTexts shown) async => this.shown = shown;
}
