import 'package:flutter/material.dart';
import '../models/note.dart';
import '../utils/database_helper.dart';

class NoteController extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<Note> _notes = [];

  List<Note> get notes => List.unmodifiable(_notes);

  Future<void> loadNotes() async {
    _notes = await _db.getAllNotes();
    notifyListeners();
  }

  Future<void> addNote(String title, String content) async {
    final note = Note(title: title.trim(), content: content.trim());
    await _db.insertNote(note);
    await loadNotes();
  }

  Future<void> updateNote(Note note, String title, String content) async {
    final updated = note.copyWith(title: title.trim(), content: content.trim());
    await _db.updateNote(updated);
    await loadNotes();
  }

  Future<void> deleteNote(int id) async {
    await _db.deleteNote(id);
    await loadNotes();
  }
}
