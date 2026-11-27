import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class PlaceDatabase {
  static Future<Database>? _opening;

  static Future<Database> get database => _opening ??= _open();

  static Future<Database> _open() async {
    try {
      final directory = await getDatabasesPath();
      return await openDatabase(
        path.join(directory, 'favorite_places.db'),
        version: 1,
        onCreate: (db, _) => db.execute('''
          CREATE TABLE user_places (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            image TEXT NOT NULL,
            lat REAL NOT NULL,
            lng REAL NOT NULL,
            address TEXT NOT NULL
          )
        '''),
      );
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }
}
