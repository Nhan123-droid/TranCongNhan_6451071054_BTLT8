import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/category.dart';
import '../models/category_total.dart';
import '../models/expense.dart';

class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  Future<void> ensureInitialized() async {
    await database;
  }

  Future<Database> _initDatabase() async {
    final dbFolder = await getDatabasesPath();
    final dbPath = p.join(dbFolder, 'expense_manager.db');

    return openDatabase(
      dbPath,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE categories(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE
          )
        ''');
        await db.execute('''
          CREATE TABLE expenses(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            amount REAL NOT NULL,
            note TEXT NOT NULL DEFAULT '',
            categoryId INTEGER NOT NULL,
            FOREIGN KEY (categoryId) REFERENCES categories(id) ON DELETE RESTRICT
          )
        ''');
        await _seedDefaultCategories(db);
      },
    );
  }

  Future<void> _seedDefaultCategories(DatabaseExecutor db) async {
    const categories = <String>[
      'Food',
      'Transport',
      'Study',
      'Entertainment',
      'Other',
    ];

    for (final category in categories) {
      await db.insert('categories', <String, Object?>{'name': category});
    }
  }

  Future<List<Category>> getCategories() async {
    final db = await database;
    final rows = await db.query('categories', orderBy: 'name ASC');
    return rows.map(Category.fromMap).toList();
  }

  Future<List<Expense>> getExpenses() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT
        e.id,
        e.amount,
        e.note,
        e.categoryId,
        c.name AS categoryName
      FROM expenses e
      INNER JOIN categories c ON c.id = e.categoryId
      ORDER BY e.id DESC
    ''');
    return rows.map(Expense.fromMap).toList();
  }

  Future<List<CategoryTotal>> getTotalsByCategory() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT
        c.id AS categoryId,
        c.name AS categoryName,
        COALESCE(SUM(e.amount), 0) AS totalAmount
      FROM categories c
      LEFT JOIN expenses e ON e.categoryId = c.id
      GROUP BY c.id, c.name
      ORDER BY c.name ASC
    ''');
    return rows.map(CategoryTotal.fromMap).toList();
  }

  Future<int> insertExpense(Expense expense) async {
    final db = await database;
    final payload = expense.toMap()..remove('id');
    return db.insert('expenses', payload);
  }

  Future<int> updateExpense(Expense expense) async {
    final db = await database;
    final payload = expense.toMap()..remove('id');
    return db.update(
      'expenses',
      payload,
      where: 'id = ?',
      whereArgs: <Object?>[expense.id],
    );
  }

  Future<int> deleteExpense(int expenseId) async {
    final db = await database;
    return db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: <Object?>[expenseId],
    );
  }
}
