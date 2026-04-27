import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/user.dart';

class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper instance = DatabaseHelper._internal();
  static const String _databaseName = 'bai10_login.db';
  static const int _databaseVersion = 1;
  static const String usersTable = 'users';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String dbPath = await getDatabasesPath();
    final String path = p.join(dbPath, _databaseName);

    return openDatabase(path, version: _databaseVersion, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $usersTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        full_name TEXT NOT NULL
      )
    ''');

    await db.insert(usersTable, <String, Object?>{
      'username': 'admin',
      'password': '123456',
      'full_name': 'Administrator',
    });

    await db.insert(usersTable, <String, Object?>{
      'username': 'sv6451071054',
      'password': '6451071054',
      'full_name': 'Sinh vien MSSV 6451071054',
    });
  }

  Future<User?> findUserByCredentials({
    required String username,
    required String password,
  }) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      usersTable,
      where: 'username = ? AND password = ?',
      whereArgs: <Object?>[username, password],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return User.fromMap(rows.first);
  }

  Future<User?> findUserById(int userId) async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      usersTable,
      where: 'id = ?',
      whereArgs: <Object?>[userId],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return User.fromMap(rows.first);
  }
}
