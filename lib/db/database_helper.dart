import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/bill_record.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'electricity_bill.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE bill_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        month TEXT NOT NULL,
        unitUsed REAL NOT NULL,
        totalCharges REAL NOT NULL,
        rebatePercentage REAL NOT NULL,
        finalCost REAL NOT NULL
      )
    ''');
  }

  Future<int> insertRecord(BillRecord record) async {
    final db = await database;
    return await db.insert(
      'bill_records',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<BillRecord>> getAllRecords() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'bill_records',
      orderBy: 'id DESC',
    );
    return List.generate(maps.length, (i) => BillRecord.fromMap(maps[i]));
  }

  Future<BillRecord?> getRecordById(int id) async {
    final db = await database;
    final maps = await db.query(
      'bill_records',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) return BillRecord.fromMap(maps.first);
    return null;
  }

  Future<int> updateRecord(BillRecord record) async {
    final db = await database;
    return await db.update(
      'bill_records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<int> deleteRecord(int id) async {
    final db = await database;
    return await db.delete('bill_records', where: 'id = ?', whereArgs: [id]);
  }
}
