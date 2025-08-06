import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:travel/screen/memory.dart';

class MemoryDBHelper {
  static final MemoryDBHelper _instance = MemoryDBHelper._internal();
  static Database? _database;

  factory MemoryDBHelper() => _instance;

  MemoryDBHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'memories_database.db');
    return await openDatabase(path, version: 1, onCreate: _createDb);
  }

  Future<void> _createDb(Database db, int version) async {
    await db.execute('''
      CREATE TABLE memories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        location TEXT NOT NULL,
        description TEXT,
        image TEXT,
        is_favorite INTEGER DEFAULT 0,
        additional_images TEXT
      )
    ''');
  }

  Future<int> insertMemory(Memory memory) async {
    final db = await database;
    return await db.insert(
      'memories',
      memory.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateMemory(Memory memory) async {
    final db = await database;
    return await db.update(
      'memories',
      memory.toMap(),
      where: 'id = ?',
      whereArgs: [memory.id],
    );
  }

  Future<int> deleteMemory(int id) async {
    final db = await database;
    return await db.delete('memories', where: 'id = ?', whereArgs: [id]);
  }

  Future<Memory?> getMemory(int id) async {
    final db = await database;
    final maps = await db.query('memories', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      return Memory.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Memory>> getAllMemories() async {
    final db = await database;
    final maps = await db.query('memories');
    return maps.map((map) => Memory.fromMap(map)).toList();
  }

  Future<List<Memory>> getFavoriteMemories() async {
    final db = await database;
    final maps = await db.query(
      'memories',
      where: 'is_favorite = ?',
      whereArgs: [1],
    );
    return maps.map((map) => Memory.fromMap(map)).toList();
  }

  Future<List<Memory>> searchMemories(String query) async {
    final db = await database;
    final maps = await db.query(
      'memories',
      where: 'title LIKE ? OR location LIKE ? OR description LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
    );
    return maps.map((map) => Memory.fromMap(map)).toList();
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
