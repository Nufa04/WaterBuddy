
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/water_record.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._();

  DatabaseService._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  // Initialize SQLite database
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'waterbuddy.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  // Create water records table
  Future<void> _createDatabase(
      Database db,
      int version,
      ) async {
    await db.execute('''
      CREATE TABLE water_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount INTEGER NOT NULL CHECK(amount > 0),
        dateTime TEXT NOT NULL
      )
    ''');
  }

  // CREATE: Add new water record
  Future<int> insertRecord(WaterRecord record) async {
    final db = await database;

    final data = record.toMap();
    data.remove('id');

    return await db.insert('water_records', data);
  }

  // READ: Retrieve all water records
  Future<List<WaterRecord>> getAllRecords() async {
    final db = await database;

    final result = await db.query(
      'water_records',
      orderBy: 'dateTime DESC',
    );

    return result
        .map((map) => WaterRecord.fromMap(map))
        .toList();
  }

  // UPDATE: Edit existing water record
  Future<int> updateRecord(WaterRecord record) async {
    final db = await database;

    if (record.id == null) {
      throw ArgumentError('Record ID is required');
    }

    final data = record.toMap();
    data.remove('id');

    return await db.update(
      'water_records',
      data,
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  // DELETE: Remove water record
  Future<int> deleteRecord(int id) async {
    final db = await database;

    return await db.delete(
      'water_records',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
