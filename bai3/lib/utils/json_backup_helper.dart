import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../models/task_model.dart';

class JsonBackupHelper {
  Future<File> _backupFile() async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final String filePath = path.join(directory.path, 'tasks_backup.json');
    return File(filePath);
  }

  Future<String> exportTasks(List<TaskModel> tasks) async {
    final File file = await _backupFile();
    final String content = jsonEncode(
      tasks.map((TaskModel task) => task.toJsonMap()).toList(),
    );
    await file.writeAsString(content, flush: true);
    return file.path;
  }

  Future<List<TaskModel>> importTasks() async {
    final File file = await _backupFile();
    if (!await file.exists()) {
      throw Exception('Chua tim thay file backup JSON de import.');
    }

    final String content = await file.readAsString();
    if (content.trim().isEmpty) {
      return <TaskModel>[];
    }

    final dynamic decoded = jsonDecode(content);
    if (decoded is! List) {
      throw Exception('Noi dung JSON khong hop le.');
    }

    return decoded.map((dynamic item) {
      if (item is Map<String, dynamic>) {
        return TaskModel.fromJsonMap(item);
      }
      if (item is Map) {
        return TaskModel.fromJsonMap(Map<String, dynamic>.from(item));
      }
      throw Exception('Du lieu task khong hop le.');
    }).toList();
  }

  Future<String> getBackupPath() async {
    final File file = await _backupFile();
    return file.path;
  }
}
