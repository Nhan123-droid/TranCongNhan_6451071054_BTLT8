import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/category_model.dart';
import '../models/note_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'notes_categories.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onConfigure: _onConfigure,
    );
  }

  // Enable foreign key support
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        categoryId INTEGER NOT NULL,
        FOREIGN KEY (categoryId) REFERENCES categories(id) ON DELETE CASCADE
      )
    ''');

    // Seed default categories
    await db.insert('categories', {'name': 'Cá nhân'});
    await db.insert('categories', {'name': 'Công việc'});
    await db.insert('categories', {'name': 'Học tập'});
  }

  // ─── Category CRUD ───────────────────────────────────────────────────────

  Future<int> insertCategory(CategoryModel category) async {
    final db = await database;
    return await db.insert('categories', category.toMap());
  }

  Future<List<CategoryModel>> getAllCategories() async {
    final db = await database;
    final maps = await db.query('categories', orderBy: 'name ASC');
    return maps.map((m) => CategoryModel.fromMap(m)).toList();
  }

  Future<int> updateCategory(CategoryModel category) async {
    final db = await database;
    return await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> deleteCategory(int id) async {
    final db = await database;
    return await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // ─── Note CRUD ───────────────────────────────────────────────────────────

  Future<int> insertNote(NoteModel note) async {
    final db = await database;
    return await db.insert('notes', note.toMap());
  }

  /// Returns all notes joined with category name.
  Future<List<NoteModel>> getAllNotes() async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT notes.id, notes.title, notes.content, notes.categoryId,
             categories.name AS categoryName
      FROM notes
      INNER JOIN categories ON notes.categoryId = categories.id
      ORDER BY notes.id DESC
    ''');
    return maps.map((m) => NoteModel.fromMap(m)).toList();
  }

  /// Returns notes filtered by [categoryId] joined with category name.
  Future<List<NoteModel>> getNotesByCategory(int categoryId) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT notes.id, notes.title, notes.content, notes.categoryId,
             categories.name AS categoryName
      FROM notes
      INNER JOIN categories ON notes.categoryId = categories.id
      WHERE notes.categoryId = ?
      ORDER BY notes.id DESC
    ''', [categoryId]);
    return maps.map((m) => NoteModel.fromMap(m)).toList();
  }

  Future<int> updateNote(NoteModel note) async {
    final db = await database;
    return await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> deleteNote(int id) async {
    final db = await database;
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}
