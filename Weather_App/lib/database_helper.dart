
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('weather.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE saved_weather (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        city TEXT NOT NULL,
        temperature REAL NOT NULL,
        condition TEXT NOT NULL,
        humidity INTEGER NOT NULL,
        wind REAL NOT NULL
      )
    ''');
  }

  Future<int> saveWeather(Map<String, dynamic> weather) async {
    final db = await instance.database;

    return await db.insert(
      'saved_weather',
      weather,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getSavedWeather() async {
    final db = await instance.database;

    return await db.query(
      'saved_weather',
      orderBy: 'id DESC',
    );
  }

  Future<int> deleteWeather(int id) async {
    final db = await instance.database;

    return await db.delete(
      'saved_weather',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
