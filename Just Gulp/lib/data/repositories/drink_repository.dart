import '../../domain/models/drink_entry.dart';
import '../../domain/volume.dart';
import '../services/database_service.dart';

abstract class DrinkRepository {
  /// Throws [ArgumentError] when [amountMl] is outside the accepted range.
  Future<DrinkEntry> add(int amountMl, DateTime at);

  Future<void> delete(int id);

  /// Entries of the local calendar day of [day], newest first.
  Future<List<DrinkEntry>> entriesOn(DateTime day);

  Future<int> totalOn(DateTime day);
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
  Future<DrinkEntry> add(int amountMl, DateTime at) async {
    if (!isValidAmount(amountMl)) {
      throw ArgumentError.value(amountMl, 'amountMl');
    }
    final db = await _service.database;
    final millis = at.millisecondsSinceEpoch;
    final id = await db.insert('drinks', {
      'amount_ml': amountMl,
      'created_at': millis,
    });
    return DrinkEntry(
      id: id,
      amountMl: amountMl,
      createdAt: DateTime.fromMillisecondsSinceEpoch(millis),
    );
  }

  @override
  Future<void> delete(int id) async {
    final db = await _service.database;
    await db.delete('drinks', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<DrinkEntry>> entriesOn(DateTime day) async {
    final db = await _service.database;
    final rows = await db.query(
      'drinks',
      where: _onDay,
      whereArgs: _dayBounds(day),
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
        ),
    ];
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
