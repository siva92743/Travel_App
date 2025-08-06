import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'expense_model.dart';

class ExpenseDatabase {
  static final ExpenseDatabase instance = ExpenseDatabase._init();
  static Database? _database;

  // Current database version
  static const int _databaseVersion = 2;

  ExpenseDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('expenses.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE expenses (
        id TEXT PRIMARY KEY,
        location TEXT NOT NULL,
        amount INTEGER NOT NULL,
        date TEXT NOT NULL,
        description TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE expense_categories (
        id TEXT,
        name TEXT NOT NULL,
        amount INTEGER NOT NULL,
        FOREIGN KEY(id) REFERENCES expenses(id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE expense_categories (
          id TEXT,
          name TEXT NOT NULL,
          amount INTEGER NOT NULL,
          FOREIGN KEY(id) REFERENCES expenses(id) ON DELETE CASCADE
        )
      ''');
    }
  }

  Future<ExpenseItem> create(ExpenseItem expense) async {
    final db = await instance.database;
    
    try {
      await db.transaction((txn) async {
        // Insert main expense
        await txn.insert('expenses', {
          'id': expense.id,
          'location': expense.location,
          'amount': expense.amount,
          'date': expense.date.toIso8601String(),
          'description': expense.description,
        });

        // Insert categories
        for (final category in expense.categories) {
          await txn.insert('expense_categories', {
            'id': expense.id,
            'name': category.name,
            'amount': category.amount,
          });
        }
      });
      return expense;
    } catch (e) {
      throw Exception('Failed to create expense: $e');
    }
  }

  Future<List<ExpenseItem>> readAllExpenses() async {
    final db = await instance.database;
    
    try {
      // Get all expenses
      final expenseMaps = await db.query(
        'expenses',
        orderBy: 'date DESC',
      );

      // Process each expense
      final expenses = <ExpenseItem>[];
      for (final expenseMap in expenseMaps) {
        // Get categories for this expense
        final categoryMaps = await db.query(
          'expense_categories',
          where: 'id = ?',
          whereArgs: [expenseMap['id']],
        );

        // Convert to ExpenseCategory objects
        final categories = categoryMaps.map((map) {
          return ExpenseCategory(
            name: map['name'] as String,
            amount: map['amount'] as int,
          );
        }).toList();

        // Create ExpenseItem
        expenses.add(ExpenseItem(
          id: expenseMap['id'] as String?,
          location: expenseMap['location'] as String,
          amount: expenseMap['amount'] as int,
          date: DateTime.parse(expenseMap['date'] as String),
          description: expenseMap['description'] as String?,
          categories: categories,
        ));
      }
      return expenses;
    } catch (e) {
      throw Exception('Failed to load expenses: $e');
    }
  }

  Future<ExpenseItem?> readExpense(String id) async {
    final db = await instance.database;
    
    try {
      // Get the expense
      final expenseMaps = await db.query(
        'expenses',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (expenseMaps.isEmpty) return null;

      // Get categories
      final categoryMaps = await db.query(
        'expense_categories',
        where: 'id = ?',
        whereArgs: [id],
      );

      // Convert categories
      final categories = categoryMaps.map((map) {
        return ExpenseCategory(
          name: map['name'] as String,
          amount: map['amount'] as int,
        );
      }).toList();

      // Return complete expense
      return ExpenseItem(
        id: expenseMaps.first['id'] as String?,
        location: expenseMaps.first['location'] as String,
        amount: expenseMaps.first['amount'] as int,
        date: DateTime.parse(expenseMaps.first['date'] as String),
        description: expenseMaps.first['description'] as String?,
        categories: categories,
      );
    } catch (e) {
      throw Exception('Failed to load expense: $e');
    }
  }

  Future<int> update(ExpenseItem expense) async {
    final db = await instance.database;
    
    try {
      return await db.transaction((txn) async {
        // Update main expense
        await txn.update(
          'expenses',
          {
            'location': expense.location,
            'amount': expense.amount,
            'date': expense.date.toIso8601String(),
            'description': expense.description,
          },
          where: 'id = ?',
          whereArgs: [expense.id],
        );

        // Delete old categories
        await txn.delete(
          'expense_categories',
          where: 'id = ?',
          whereArgs: [expense.id],
        );

        // Insert new categories
        for (final category in expense.categories) {
          await txn.insert('expense_categories', {
            'id': expense.id,
            'name': category.name,
            'amount': category.amount,
          });
        }

        return 1;
      });
    } catch (e) {
      throw Exception('Failed to update expense: $e');
    }
  }

  Future<int> delete(String id) async {
    final db = await instance.database;
    try {
      // Cascade delete will handle the categories
      return await db.delete(
        'expenses',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Failed to delete expense: $e');
    }
  }

  Future<void> close() async {
    final db = await instance.database;
    await db.close();
  }

  // For development/testing
  Future<void> resetDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'expenses.db');
    await deleteDatabase(path);
    _database = null;
  }
}