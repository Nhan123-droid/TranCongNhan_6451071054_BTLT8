import 'package:flutter/material.dart';
import '../controllers/category_controller.dart';
import '../models/category_model.dart';
import 'add_category_screen.dart';

class CategoryScreen extends StatefulWidget {
  final CategoryController controller;

  const CategoryScreen({super.key, required this.controller});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý danh mục'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        tooltip: 'Thêm danh mục',
        onPressed: _openAddCategory,
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final categories = widget.controller.categories;
          if (categories.isEmpty) {
            return const Center(
              child: Text(
                'Chưa có danh mục nào.\nNhấn + để thêm.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: categories.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final cat = categories[index];
              return ListTile(
                leading: const Icon(Icons.folder, color: Colors.indigo),
                title: Text(cat.name),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined,
                          color: Colors.blueGrey),
                      tooltip: 'Sửa',
                      onPressed: () => _openEditCategory(cat),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.redAccent),
                      tooltip: 'Xóa',
                      onPressed: () => _confirmDelete(cat),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openAddCategory() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            AddCategoryScreen(controller: widget.controller),
      ),
    );
  }

  Future<void> _openEditCategory(CategoryModel cat) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            AddCategoryScreen(controller: widget.controller, existing: cat),
      ),
    );
  }

  Future<void> _confirmDelete(CategoryModel cat) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xóa danh mục'),
        content: Text(
          'Xóa "${cat.name}"?\n'
          'Các ghi chú thuộc danh mục này cũng sẽ bị xóa.',
        ),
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
    if (confirm == true && cat.id != null) {
      await widget.controller.deleteCategory(cat.id!);
    }
  }
}
