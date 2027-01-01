import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/data/repositories/drink_repository.dart';
import 'package:just_gulp/data/services/database_service.dart';
import 'package:just_gulp/domain/models/drink_entry.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late DatabaseService database;
  late DrinkRepository repository;
  final day = DateTime(2026, 12, 29);

  setUpAll(sqfliteFfiInit);

  setUp(() {
    database = DatabaseService(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
    repository = SqliteDrinkRepository(database);
  });

  tearDown(() async => (await database.database).close());

  test('adds and lists newest first', () async {
    final early = await repository.add(500, DateTime(2026, 12, 29, 11, 5));
    final late = await repository.add(300, DateTime(2026, 12, 29, 14, 10));

    expect(await repository.entriesOn(day), [late, early]);
    expect(late.amountMl, 300);
    expect(late.createdAt, DateTime(2026, 12, 29, 14, 10));
  });

  test('remembers what was drunk, and every drink counts the same', () async {
    for (final kind in DrinkKind.values) {
      await repository.add(100, day, kind: kind);
    }

    final entries = await repository.entriesOn(day);
    expect(entries.reversed.map((entry) => entry.kind), DrinkKind.values);
    expect(await repository.totalOn(day), 100 * DrinkKind.values.length);
  });

  test('reads a drink it does not know as water', () async {
    final db = await database.database;
    await db.insert('drinks', {
      'amount_ml': 200,
      'created_at': day.millisecondsSinceEpoch,
      'kind': 'kombucha',
    });

    expect((await repository.entriesOn(day)).single.kind, DrinkKind.water);
  });

  test('keeps the drinks saved by the first version, as water', () async {
    final folder = await Directory.systemTemp.createTemp('just_gulp');
    addTearDown(() => folder.delete(recursive: true));
    final path = p.join(folder.path, 'old.db');
    final old = await databaseFactoryFfiNoIsolate.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => db.execute(
          'CREATE TABLE drinks(id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'amount_ml INTEGER NOT NULL, created_at INTEGER NOT NULL)',
        ),
      ),
    );
    await old.insert('drinks', {
      'amount_ml': 300,
      'created_at': day.millisecondsSinceEpoch,
    });
    await old.close();

    final upgraded = DatabaseService(
      factory: databaseFactoryFfiNoIsolate,
      path: path,
    );
    final drinks = SqliteDrinkRepository(upgraded);
    await drinks.add(200, day, kind: DrinkKind.tea);

    final entries = await drinks.entriesOn(day);
    expect(entries.map((entry) => (entry.amountMl, entry.kind)), [
      (200, DrinkKind.tea),
      (300, DrinkKind.water),
    ]);
    await (await upgraded.database).close();
  });

  test('daily totals group by local day and leave out empty ones', () async {
    await repository.add(200, DateTime(2026, 12, 27, 23, 59));
    await repository.add(300, DateTime(2026, 12, 28));
    await repository.add(400, DateTime(2026, 12, 28, 23, 59));
    await repository.add(500, DateTime(2026, 12, 30));
    await repository.add(900, DateTime(2026, 12, 31));

    expect(
      await repository.dailyTotals(
        DateTime(2026, 12, 28),
        DateTime(2026, 12, 30, 8),
      ),
      {DateTime(2026, 12, 28): 700, DateTime(2026, 12, 30): 500},
    );
  });

  test('total sums only that day', () async {
    await repository.add(200, DateTime(2026, 12, 29));
    await repository.add(300, DateTime(2026, 12, 29, 23, 59));
    await repository.add(1000, DateTime(2026, 12, 30));

    expect(await repository.totalOn(DateTime(2026, 12, 29, 15)), 500);
    expect(await repository.totalOn(DateTime(2026, 12, 30)), 1000);
  });

  test('delete removes from total', () async {
    final entry = await repository.add(200, DateTime(2026, 12, 29, 9));
    await repository.add(300, DateTime(2026, 12, 29, 10));

    await repository.delete(entry);

    expect(await repository.totalOn(day), 300);
  });

  test('total is 0 without entries', () async {
    expect(await repository.totalOn(day), 0);
    expect(await repository.entriesOn(day), isEmpty);
  });

  test('rejects 0 and 5001', () async {
    for (final amount in [0, 5001]) {
      await expectLater(repository.add(amount, day), throwsArgumentError);
    }
    expect(await repository.entriesOn(day), isEmpty);
  });
}
