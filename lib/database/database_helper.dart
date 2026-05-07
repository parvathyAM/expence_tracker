import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/expense.dart';
import '../models/reminder.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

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
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE reminders (
          id TEXT NOT NULL PRIMARY KEY,
          title TEXT NOT NULL,
          amount REAL NOT NULL,
          date INTEGER NOT NULL,
          isCompleted INTEGER NOT NULL
        )
      ''');
    }
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'TEXT NOT NULL';
    const textType = 'TEXT NOT NULL';
    const realType = 'REAL NOT NULL';
    const integerType = 'INTEGER NOT NULL';

    await db.execute('''
      CREATE TABLE expenses (
        id $idType PRIMARY KEY,
        title $textType,
        amount $realType,
        date $integerType,
        category $textType,
        isIncome $integerType
      )
    ''');
    
    await db.execute('''
      CREATE TABLE reminders (
        id TEXT NOT NULL PRIMARY KEY,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        date INTEGER NOT NULL,
        isCompleted INTEGER NOT NULL
      )
    ''');
  }

  Future<int> insertExpense(Expense expense) async {
    final db = await database;
    return await db.insert(
      'expenses',
      expense.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Expense>> getAllExpenses() async {
    final db = await database;
    const orderBy = 'date DESC';
    final result = await db.query('expenses', orderBy: orderBy);

    return result.map((map) => Expense.fromMap(map)).toList();
  }

  Future<int> deleteExpense(String id) async {
    final db = await database;
    return await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateExpense(Expense expense) async {
    final db = await database;
    return await db.update(
      'expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  Future<List<Reminder>> getAllReminders() async {
    final db = await database;
    const orderBy = 'date ASC';
    final result = await db.query('reminders', orderBy: orderBy);
    return result.map((map) => Reminder.fromMap(map)).toList();
  }

  Future<int> insertReminder(Reminder reminder) async {
    final db = await database;
    return await db.insert(
      'reminders',
      reminder.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> deleteReminder(String id) async {
    final db = await database;
    return await db.delete('reminders', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateReminder(Reminder reminder) async {
    final db = await database;
    return await db.update(
      'reminders',
      reminder.toMap(),
      where: 'id = ?',
      whereArgs: [reminder.id],
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
