import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'expense_tracker.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Expenses table
    await db.execute('''
      CREATE TABLE expenses (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        description TEXT,
        userId TEXT NOT NULL,
        currency TEXT DEFAULT 'USD'
      )
    ''');

    // Budgets table
    await db.execute('''
      CREATE TABLE budgets (
        id TEXT PRIMARY KEY,
        category TEXT NOT NULL,
        amount REAL NOT NULL,
        spent REAL DEFAULT 0,
        startDate TEXT NOT NULL,
        endDate TEXT NOT NULL,
        userId TEXT NOT NULL
      )
    ''');

    // User preferences table
    await db.execute('''
      CREATE TABLE preferences (
        userId TEXT PRIMARY KEY,
        currency TEXT DEFAULT 'USD',
        notificationsEnabled INTEGER DEFAULT 1,
        dailyReminderTime TEXT,
        weeklyReportEnabled INTEGER DEFAULT 1
      )
    ''');
  }

  // EXPENSE OPERATIONS

  Future<int> insertExpense(Map<String, dynamic> expense) async {
    Database db = await database;
    return await db.insert('expenses', expense);
  }

  Future<List<Map<String, dynamic>>> getExpenses(String userId) async {
    Database db = await database;
    return await db.query(
      'expenses',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getExpensesByDateRange(
      String userId,
      DateTime start,
      DateTime end,
      ) async {
    Database db = await database;
    return await db.query(
      'expenses',
      where: 'userId = ? AND date >= ? AND date <= ?',
      whereArgs: [
        userId,
        start.toIso8601String(),
        end.toIso8601String(),
      ],
      orderBy: 'date DESC',
    );
  }



  Future<int> updateExpense(String id, Map<String, dynamic> expense) async {
    Database db = await database;
    return await db.update(
      'expenses',
      expense,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteExpense(String id) async {
    Database db = await database;
    return await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // BUDGET OPERATIONS

  Future<int> insertBudget(Map<String, dynamic> budget) async {
    Database db = await database;
    return await db.insert('budgets', budget);
  }

  Future<List<Map<String, dynamic>>> getBudgets(String userId) async {
    Database db = await database;
    return await db.query(
      'budgets',
      where: 'userId = ?',
      whereArgs: [userId],
    );
  }

  Future<Map<String, dynamic>?> getBudgetByCategory(
      String userId,
      String category,
      ) async {
    Database db = await database;
    List<Map<String, dynamic>> results = await db.query(
      'budgets',
      where: 'userId = ? AND category = ?',
      whereArgs: [userId, category],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<int> updateBudget(String id, Map<String, dynamic> budget) async {
    Database db = await database;
    return await db.update(
      'budgets',
      budget,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteBudget(String id) async {
    Database db = await database;
    return await db.delete(
      'budgets',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateBudgetSpent(String userId, String category, double amount) async {
    Database db = await database;
    await db.rawUpdate('''
      UPDATE budgets 
      SET spent = spent + ? 
      WHERE userId = ? AND category = ?
    ''', [amount, userId, category]);
  }

  // PREFERENCES OPERATIONS

  Future<int> savePreferences(Map<String, dynamic> prefs) async {
    Database db = await database;
    return await db.insert(
      'preferences',
      prefs,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getPreferences(String userId) async {
    Database db = await database;
    List<Map<String, dynamic>> results = await db.query(
      'preferences',
      where: 'userId = ?',
      whereArgs: [userId],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  // ANALYTICS


  Future<Map<String, double>> getExpensesByCategory(String userId, DateTime start, DateTime end) async {
    Database db = await database;
    var results = await db.rawQuery('''
      SELECT category, SUM(amount) as total 
      FROM expenses 
      WHERE userId = ? AND date >= ? AND date <= ?
      GROUP BY category
    ''', [userId, start.toIso8601String(), end.toIso8601String()]);

    Map<String, double> categoryTotals = {};
    for (var row in results) {
      categoryTotals[row['category'] as String] = (row['total'] as num).toDouble();
    }
    return categoryTotals;
  }

  // UTILITY

  Future<void> close() async {
    Database db = await database;
    db.close();
  }

  Future<void> deleteAllData() async {
    Database db = await database;
    await db.delete('expenses');
    await db.delete('budgets');
    await db.delete('preferences');
  }
}