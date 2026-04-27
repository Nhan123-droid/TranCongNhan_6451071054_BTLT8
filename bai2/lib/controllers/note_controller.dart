import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../utils/database_helper.dart';

class NoteController extends ChangeNotifier {
  List<NoteModel> _allNotes = [];
  List<NoteModel> _filteredNotes = [];
  int? _selectedCategoryId; // null = show all

  List<NoteModel> get notes => List.unmodifiable(_filteredNotes);
  int? get selectedCategoryId => _selectedCategoryId;

  Future<void> loadNotes() async {
    _allNotes = await DatabaseHelper.instance.getAllNotes();
    _applyFilter();
  }

  void filterByCategory(int? categoryId) {
    _selectedCategoryId = categoryId;
    _applyFilter();
  }

  void _applyFilter() {
    if (_selectedCategoryId == null) {
      _filteredNotes = List.from(_allNotes);
    } else {
      _filteredNotes =
          _allNotes
              .where((n) => n.categoryId == _selectedCategoryId)
              .toList();
    }
    notifyListeners();
  }

  Future<void> addNote(NoteModel note) async {
    await DatabaseHelper.instance.insertNote(note);
    // Reload to get joined categoryName
    await loadNotes();
  }

  Future<void> updateNote(NoteModel note) async {
    await DatabaseHelper.instance.updateNote(note);
    await loadNotes();
  }

  Future<void> deleteNote(int id) async {
    await DatabaseHelper.instance.deleteNote(id);
    _allNotes.removeWhere((n) => n.id == id);
    _applyFilter();
  }
}
