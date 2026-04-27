import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/task_model.dart';

class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper instance = DatabaseHelper._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String dbFolder = await getDatabasesPath();
    final String dbPath = path.join(dbFolder, 'todo_tasks.db');

    return openDatabase(
      dbPath,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE tasks(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            isDone INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
  }

  Future<List<TaskModel>> getTasks() async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.query(
      'tasks',
      orderBy: 'id DESC',
    );

    return rows.map(TaskModel.fromDbMap).toList();
  }

  Future<int> insertTask(TaskModel task) async {
    final Database db = await database;
    final Map<String, dynamic> data = task.toDbMap()..remove('id');
    return db.insert('tasks', data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateTask(TaskModel task) async {
    if (task.id == null) {
      return 0;
    }

    final Database db = await database;
    final Map<String, dynamic> data = task.toDbMap()..remove('id');
    return db.update('tasks', data, where: 'id = ?', whereArgs: <Object?>[task.id]);
  }

  Future<int> deleteTask(int id) async {
    final Database db = await database;
    return db.delete('tasks', where: 'id = ?', whereArgs: <Object?>[id]);
  }

  Future<void> replaceAllTasks(List<TaskModel> tasks) async {
    final Database db = await database;

    await db.transaction((Transaction transaction) async {
      await transaction.delete('tasks');

      for (final TaskModel task in tasks) {
        final Map<String, dynamic> data = task.toDbMap();
        if (task.id == null) {
          data.remove('id');
        }

        await transaction.insert(
          'tasks',
          data,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }
}
