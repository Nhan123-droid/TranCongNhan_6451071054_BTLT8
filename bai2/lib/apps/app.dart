import 'package:flutter/material.dart';
import '../controllers/category_controller.dart';
import '../controllers/note_controller.dart';
import '../views/home_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    // Controllers are created once at the app level
    final categoryController = CategoryController();
    final noteController = NoteController();

    return MaterialApp(
      title: 'Ghi chú có danh mục – MSSV: 6451071054',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: HomeScreen(
        noteController: noteController,
        categoryController: categoryController,
      ),
    );
  }
}
