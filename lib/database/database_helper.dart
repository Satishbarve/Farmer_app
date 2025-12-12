import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/farmer.dart';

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
    String path = join(await getDatabasesPath(), 'farmers.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE farmers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        mobile TEXT NOT NULL,
        pincode TEXT NOT NULL,
        state TEXT NOT NULL,
        district TEXT NOT NULL,
        taluka TEXT NOT NULL,
        village TEXT NOT NULL,
        crop_name TEXT NOT NULL,
        acreage REAL NOT NULL,
        harvesting_date TEXT NOT NULL,
        distance REAL
      )
    ''');
  }

  Future<int> insertFarmer(Farmer farmer) async {
    Database db = await database;
    return await db.insert('farmers', farmer.toMap());
  }

  Future<List<Farmer>> getFarmers() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('farmers');
    return List.generate(maps.length, (i) {
      return Farmer.fromMap(maps[i]);
    });
  }

  Future<int> updateFarmer(Farmer farmer) async {
    Database db = await database;
    return await db.update(
      'farmers',
      farmer.toMap(),
      where: 'id = ?',
      whereArgs: [farmer.id],
    );
  }

  Future<int> deleteFarmer(int id) async {
    Database db = await database;
    return await db.delete(
      'farmers',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}