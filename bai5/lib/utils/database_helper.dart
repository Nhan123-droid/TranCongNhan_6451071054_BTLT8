import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/dictionary_entry.dart';
import '../models/saved_image.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _database;

  Future<Database> get database async {
    _database ??= await _openDatabase();
    return _database!;
  }

  Future<Database> _openDatabase() async {
    final appDirectory = await getApplicationDocumentsDirectory();
    final databasePath = path.join(appDirectory.path, 'offline_storage.db');

    return openDatabase(
      databasePath,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE dictionary(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            word TEXT UNIQUE NOT NULL,
            meaning TEXT NOT NULL
          )
          ''');
        await db.execute('''
          CREATE TABLE images(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            path TEXT NOT NULL
          )
          ''');
      },
    );
  }

  Future<void> seedDictionaryIfNeeded(List<DictionaryEntry> entries) async {
    final db = await database;
    final countResult = await db.rawQuery('SELECT COUNT(*) FROM dictionary');
    final count = Sqflite.firstIntValue(countResult) ?? 0;
    if (count > 0 || entries.isEmpty) {
      return;
    }

    final batch = db.batch();
    for (final entry in entries) {
      batch.insert(
        'dictionary',
        entry.toInsertMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<DictionaryEntry>> searchDictionary(String keyword) async {
    final db = await database;
    final query = keyword.trim();

    final rows = query.isEmpty
        ? await db.query('dictionary', orderBy: 'word ASC', limit: 20)
        : await db.query(
            'dictionary',
            where: 'word LIKE ?',
            whereArgs: <Object>['%$query%'],
            orderBy: 'word ASC',
          );

    return rows.map(DictionaryEntry.fromMap).toList();
  }

  Future<void> insertImagePath(String imagePath) async {
    final db = await database;
    await db.insert('images', <String, Object?>{
      'path': imagePath,
    }, conflictAlgorithm: ConflictAlgorithm.abort);
  }

  Future<List<SavedImage>> getSavedImages() async {
    final db = await database;
    final rows = await db.query('images', orderBy: 'id DESC');
    return rows.map(SavedImage.fromMap).toList();
  }
}
