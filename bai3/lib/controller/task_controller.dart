import 'package:flutter/foundation.dart';

import '../models/task_model.dart';
import '../utils/database_helper.dart';
import '../utils/json_backup_helper.dart';

class TaskController extends ChangeNotifier {
  TaskController({
    DatabaseHelper? databaseHelper,
    JsonBackupHelper? jsonBackupHelper,
  })  : _databaseHelper = databaseHelper ?? DatabaseHelper.instance,
        _jsonBackupHelper = jsonBackupHelper ?? JsonBackupHelper();

  final DatabaseHelper _databaseHelper;
  final JsonBackupHelper _jsonBackupHelper;

  List<TaskModel> _tasks = <TaskModel>[];
  bool _isLoading = false;

  List<TaskModel> get tasks => List<TaskModel>.unmodifiable(_tasks);
  bool get isLoading => _isLoading;

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();

    try {
      _tasks = await _databaseHelper.getTasks();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTask(String title) async {
    final String cleanedTitle = title.trim();
    if (cleanedTitle.isEmpty) {
      return;
    }

    await _databaseHelper.insertTask(TaskModel(title: cleanedTitle));
    await loadTasks();
  }

  Future<void> toggleTask(TaskModel task, bool? value) async {
    await _databaseHelper.updateTask(task.copyWith(isDone: value ?? false));
    await loadTasks();
  }

  Future<void> deleteTask(TaskModel task) async {
    final int? taskId = task.id;
    if (taskId == null) {
      return;
    }

    await _databaseHelper.deleteTask(taskId);
    await loadTasks();
  }

  Future<String> exportTasksToJson() async {
    return _jsonBackupHelper.exportTasks(_tasks);
  }

  Future<String> importTasksFromJson() async {
    final List<TaskModel> importedTasks = await _jsonBackupHelper.importTasks();
    await _databaseHelper.replaceAllTasks(importedTasks);
    await loadTasks();
    return _jsonBackupHelper.getBackupPath();
  }
}
