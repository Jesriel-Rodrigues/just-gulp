import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as sqflite;

/// Opens the local database.
///
/// Never close it from the background isolate: sqflite shares one native
/// connection per path, so that would also close it for the screen.
class DatabaseService {
  DatabaseService({this._factory, this._path});

  final sqflite.DatabaseFactory? _factory;
  final String? _path;

  late final Future<sqflite.Database> database = _open();

  Future<sqflite.Database> _open() async {
    final factory = _factory ?? sqflite.databaseFactory;
    final path =
        _path ?? p.join(await factory.getDatabasesPath(), 'just_gulp.db');
    return factory.openDatabase(
      path,
      options: sqflite.OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE drinks('
            'id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'amount_ml INTEGER NOT NULL, '
            'created_at INTEGER NOT NULL)',
          );
          await db.execute(
            'CREATE INDEX drinks_created_at ON drinks(created_at)',
          );
        },
      ),
    );
  }
}
