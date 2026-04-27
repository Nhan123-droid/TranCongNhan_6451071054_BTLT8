import 'package:flutter/material.dart';
import '../controllers/category_controller.dart';
import '../controllers/note_controller.dart';
import '../models/note_model.dart';
import '../widgets/note_card.dart';
import '../widgets/category_filter_bar.dart';
import 'add_note_screen.dart';
import 'category_screen.dart';

class HomeScreen extends StatefulWidget {
  final NoteController noteController;
  final CategoryController categoryController;

  const HomeScreen({
    super.key,
    required this.noteController,
    required this.categoryController,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    await widget.categoryController.loadCategories();
    await widget.noteController.loadNotes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ghi chú có danh mục',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'MSSV: 6451071054',
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_special_outlined),
            tooltip: 'Quản lý danh mục',
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      CategoryScreen(controller: widget.categoryController),
                ),
              );
              // Refresh notes in case categories were deleted
              await widget.noteController.loadNotes();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        tooltip: 'Thêm ghi chú',
        onPressed: _openAddNote,
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge(
            [widget.noteController, widget.categoryController]),
        builder: (context, _) {
          final categories = widget.categoryController.categories;
          final notes = widget.noteController.notes;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Filter bar ──────────────────────────────────────────
              CategoryFilterBar(
                categories: categories,
                selectedCategoryId: widget.noteController.selectedCategoryId,
                onSelected: (id) {
                  widget.noteController.filterByCategory(id);
                },
              ),
              // ── Stats row ───────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '${notes.length} ghi chú',
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ),
              const SizedBox(height: 4),
              // ── Notes list ──────────────────────────────────────────
              Expanded(
                child: notes.isEmpty
                    ? const Center(
                        child: Text(
                          'Chưa có ghi chú nào.\nNhấn + để thêm.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: notes.length,
                        itemBuilder: (context, index) {
                          final note = notes[index];
                          return NoteCard(
                            note: note,
                            onEdit: () => _openEditNote(note),
                            onDelete: () => _confirmDeleteNote(note),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openAddNote() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddNoteScreen(
          noteController: widget.noteController,
          categoryController: widget.categoryController,
        ),
      ),
    );
  }

  Future<void> _openEditNote(NoteModel note) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddNoteScreen(
          noteController: widget.noteController,
          categoryController: widget.categoryController,
          existingNote: note,
        ),
      ),
    );
  }

  Future<void> _confirmDeleteNote(NoteModel note) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xóa ghi chú'),
        content: Text('Xóa "${note.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child:
                const Text('Xóa', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirm == true && note.id != null) {
      await widget.noteController.deleteNote(note.id!);
    }
  }
}
