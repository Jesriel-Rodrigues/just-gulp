import '../../domain/history.dart';
import '../../domain/models/drink_entry.dart';
import '../../domain/volume.dart';
import '../services/database_service.dart';

abstract class DrinkRepository {
  /// Throws [ArgumentError] when [amountMl] is outside the accepted range.
  Future<DrinkEntry> add(
    int amountMl,
    DateTime at, {
    DrinkKind kind = DrinkKind.water,
  });

  Future<void> delete(DrinkEntry entry);

  /// Entries of the local calendar day of [day], newest first.
  Future<List<DrinkEntry>> entriesOn(DateTime day);

  /// Entries from the day of [first] to the day of [last], both included,
  /// newest first.
  Future<List<DrinkEntry>> entriesBetween(DateTime first, DateTime last);

  Future<int> totalOn(DateTime day);

  /// Totals from the day of [first] to the day of [last], both included. Days
  /// without entries are left out.
  Future<Map<DateTime, int>> dailyTotals(DateTime first, DateTime last);
}

class SqliteDrinkRepository implements DrinkRepository {
  SqliteDrinkRepository(this._service);

  final DatabaseService _service;

  static const _onDay = 'created_at >= ? AND created_at < ?';

  static List<int> _dayBounds(DateTime day) => [
    DateTime(day.year, day.month, day.day).millisecondsSinceEpoch,
    DateTime(day.year, day.month, day.day + 1).millisecondsSinceEpoch,
  ];

  @override
  Future<DrinkEntry> add(
    int amountMl,
    DateTime at, {
    DrinkKind kind = DrinkKind.water,
  }) async {
    if (!isValidAmount(amountMl)) {
      throw ArgumentError.value(amountMl, 'amountMl');
    }
    final db = await _service.database;
    final millis = at.millisecondsSinceEpoch;
    final id = await db.insert('drinks', {
      'amount_ml': amountMl,
      'created_at': millis,
      'kind': kind.name,
    });
    return DrinkEntry(
      id: id,
      amountMl: amountMl,
      createdAt: DateTime.fromMillisecondsSinceEpoch(millis),
      kind: kind,
    );
  }

  @override
  Future<void> delete(DrinkEntry entry) async {
    final db = await _service.database;
    await db.delete('drinks', where: 'id = ?', whereArgs: [entry.id]);
  }

  @override
  Future<List<DrinkEntry>> entriesOn(DateTime day) => entriesBetween(day, day);

  @override
  Future<List<DrinkEntry>> entriesBetween(DateTime first, DateTime last) async {
    final db = await _service.database;
    final rows = await db.query(
      'drinks',
      where: _onDay,
      whereArgs: [_dayBounds(first).first, _dayBounds(last).last],
      orderBy: 'created_at DESC, id DESC',
    );
    return [
      for (final row in rows)
        DrinkEntry(
          id: row['id']! as int,
          amountMl: row['amount_ml']! as int,
          createdAt: DateTime.fromMillisecondsSinceEpoch(
            row['created_at']! as int,
          ),
          kind: DrinkKind.values.asNameMap()[row['kind']] ?? DrinkKind.water,
        ),
    ];
  }

  @override
  Future<Map<DateTime, int>> dailyTotals(DateTime first, DateTime last) async {
    final db = await _service.database;
    final rows = await db.query(
      'drinks',
      columns: ['amount_ml', 'created_at'],
      where: _onDay,
      whereArgs: [_dayBounds(first).first, _dayBounds(last).last],
      orderBy: 'created_at',
    );
    final totals = <DateTime, int>{};
    for (final row in rows) {
      final day = dateOnly(
        DateTime.fromMillisecondsSinceEpoch(row['created_at']! as int),
      );
      totals[day] = (totals[day] ?? 0) + (row['amount_ml']! as int);
    }
    return totals;
  }

  @override
  Future<int> totalOn(DateTime day) async {
    final db = await _service.database;
    final rows = await db.rawQuery(
      'SELECT COALESCE(SUM(amount_ml), 0) AS total FROM drinks WHERE $_onDay',
      _dayBounds(day),
    );
    return rows.single['total']! as int;
  }
}
