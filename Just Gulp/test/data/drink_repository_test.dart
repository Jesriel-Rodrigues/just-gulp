import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/data/repositories/drink_repository.dart';
import 'package:just_gulp/data/services/database_service.dart';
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

    await repository.delete(entry.id);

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
