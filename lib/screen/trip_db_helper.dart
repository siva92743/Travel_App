import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:travel/screen/trip_models.dart';

class TripPlanDBHelper {
  static final TripPlanDBHelper _instance = TripPlanDBHelper._internal();
  factory TripPlanDBHelper() => _instance;
  TripPlanDBHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    return _database ??= await _initDB('trip_plans.db');
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE trip_plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        location TEXT,
        description TEXT,
        image TEXT
      )
    ''');
  }

  // Insert a trip plan into the database
  Future<int> insertTripPlan(TripPlan tripPlan) async {
    final db = await database;
    return await db.insert('trip_plans', tripPlan.toMap());
  }

  // Get all trip plans from the database
  Future<List<TripPlan>> getAllTripPlans() async {
    final db = await database;
    final result = await db.query('trip_plans');
    return result.map((map) => TripPlan.fromMap(map)).toList();
  }

  // Update an existing trip plan
  Future<int> updateTripPlan(TripPlan tripPlan) async {
    final db = await database;
    return await db.update(
      'trip_plans',
      tripPlan.toMap(),
      where: 'id = ?',
      whereArgs: [tripPlan.id],
    );
  }

  // Delete a trip plan
  Future<int> deleteTripPlan(int id) async {
    final db = await database;
    return await db.delete('trip_plans', where: 'id = ?', whereArgs: [id]);
  }
}
