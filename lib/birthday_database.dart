import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class BirthdayDatabase {
  static final BirthdayDatabase instance = BirthdayDatabase._init();
  static Database? _database;

  BirthdayDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('birthdays.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE birthdays (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        date TEXT NOT NULL
      )
    ''');
  }

  Future<void> insertBirthday(String name, DateTime date) async {
    final db = await instance.database;
    await db.rawInsert(
      'INSERT OR REPLACE INTO birthdays (name, date) VALUES (?, ?)',
      [name, date.toIso8601String()],
    );
  }

  Future<List<Map<DateTime, String>>> getBirthdays() async {
    final db = await instance.database;
    final result = await db.rawQuery('SELECT * FROM birthdays');

    return result.map((row) {
      return {DateTime.parse(row['date'] as String): row['name'] as String};
    }).toList();
  }

  /// ✅ Delete a birthday by its date (MySQL-style query)
  Future<void> deleteBirthday(DateTime date) async {
    final db = await instance.database;

    // Using a MySQL-like DELETE query syntax for clarity
    await db.rawDelete('DELETE FROM birthdays WHERE date = ?', [
      date.toIso8601String(),
    ]);
  }

  /// Optional: Clear all birthdays
  Future<void> deleteAllBirthdays() async {
    final db = await instance.database;
    await db.delete('birthdays');
  }

  Future close() async {
    final db = await _database;
    db?.close();
  }
}
