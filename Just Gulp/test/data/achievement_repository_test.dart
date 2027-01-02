import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/data/repositories/achievement_repository.dart';
import 'package:just_gulp/data/repositories/drink_repository.dart';
import 'package:just_gulp/data/services/database_service.dart';
import 'package:just_gulp/domain/achievements.dart';
import 'package:just_gulp/domain/goal.dart';
import 'package:just_gulp/domain/models/drink_entry.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late DatabaseService database;
  late AchievementRepository repository;
  final now = DateTime(2026, 12, 29, 15, 30);

  setUpAll(sqfliteFfiInit);

  setUp(() {
    database = DatabaseService(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
    repository = SqliteAchievementRepository(database);
  });

  tearDown(() async => (await database.database).close());

  test('starts empty', () async {
    final saved = await repository.load();

    expect(saved.earnedAt, isEmpty);
    expect(saved.timesDone, isEmpty);
    expect(saved.active, isNull);
  });

  test('an achievement keeps the day it was first earned', () async {
    expect(await repository.earn({Achievement.firstDrink}, now), {
      Achievement.firstDrink,
    });
    expect(
      await repository.earn({
        Achievement.firstDrink,
        Achievement.firstGoal,
      }, now.add(const Duration(days: 1))),
      {Achievement.firstGoal},
    );

    final saved = await repository.load();
    expect(saved.earnedAt[Achievement.firstDrink], now);
    expect(saved.earnedAt, hasLength(2));
  });

  test('remembers each goal from its day on', () async {
    final tomorrow = now.add(const Duration(days: 1));
    await repository.goalsWith(2000, now);
    // Changed twice on the same day: only the last one counts.
    await repository.goalsWith(500, tomorrow);
    final expected = [
      (from: beforeAnyDrink, goalMl: 2000),
      (from: DateTime(2026, 12, 30), goalMl: 2500),
    ];

    expect(await repository.goalsWith(2500, tomorrow), expected);
    expect(
      await repository.goalsWith(2500, now.add(const Duration(days: 9))),
      expected,
    );
  });

  test('until something is drunk the goal is always the first', () async {
    await repository.goalsWith(2000, now, startsOver: true);

    expect(await repository.goalsWith(3000, now, startsOver: true), [
      (from: beforeAnyDrink, goalMl: 3000),
    ]);
  });

  test('forgets the goals of days that are ahead again', () async {
    await repository.goalsWith(2000, now);
    await repository.goalsWith(3000, now.add(const Duration(days: 30)));

    expect(await repository.goalsWith(3000, now), [
      (from: beforeAnyDrink, goalMl: 2000),
      (from: DateTime(2026, 12, 29), goalMl: 3000),
    ]);
  });

  test('starting a challenge takes the place of the other', () async {
    await repository.start(Challenge.weekOnGoal, now);
    await repository.start(Challenge.earlyMornings, now);

    expect((await repository.load()).active, (
      challenge: Challenge.earlyMornings,
      startedAt: now,
    ));
  });

  test('a challenge is completed once each time it is started', () async {
    for (var times = 1; times < 3; times++) {
      await repository.start(Challenge.weekOnGoal, now);
      final active = (await repository.load()).active!;

      expect(await repository.complete(active), isTrue);
      expect(await repository.complete(active), isFalse);

      final saved = await repository.load();
      expect(saved.active, isNull);
      expect(saved.timesDone[Challenge.weekOnGoal], times);
    }
  });

  test('giving up keeps the times it was completed', () async {
    await repository.start(Challenge.weekOnGoal, now);
    await repository.complete((await repository.load()).active!);
    await repository.start(Challenge.weekOnGoal, now);

    await repository.giveUp();

    final saved = await repository.load();
    expect(saved.active, isNull);
    expect(saved.timesDone[Challenge.weekOnGoal], 1);
  });

  test('comes to who already had the app, with the drinks kept', () async {
    final folder = await Directory.systemTemp.createTemp('just_gulp');
    addTearDown(() => folder.delete(recursive: true));
    final path = p.join(folder.path, 'old.db');
    final old = await databaseFactoryFfiNoIsolate.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, _) => db.execute(
          'CREATE TABLE drinks(id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'amount_ml INTEGER NOT NULL, created_at INTEGER NOT NULL, '
          "kind TEXT NOT NULL DEFAULT 'water')",
        ),
      ),
    );
    await old.insert('drinks', {
      'amount_ml': 180,
      'created_at': now.millisecondsSinceEpoch,
      'kind': 'coffee',
    });
    await old.close();
    final updated = DatabaseService(
      factory: databaseFactoryFfiNoIsolate,
      path: path,
    );
    addTearDown(() async => (await updated.database).close());

    await SqliteAchievementRepository(updated).start(Challenge.weekOnGoal, now);

    final drinks = await SqliteDrinkRepository(updated).entriesOn(now);
    expect(drinks.single.kind, DrinkKind.coffee);
  });
}
