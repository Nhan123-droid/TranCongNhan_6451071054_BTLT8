import 'package:flutter/material.dart';

import '../controller/task_controller.dart';
import '../models/task_model.dart';
import '../widget/task_item_tile.dart';

class TodoView extends StatefulWidget {
  const TodoView({super.key});

  @override
  State<TodoView> createState() => _TodoViewState();
}

class _TodoViewState extends State<TodoView> {
  final TextEditingController _titleController = TextEditingController();
  final TaskController _taskController = TaskController();

  @override
  void initState() {
    super.initState();
    _taskController.loadTasks();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _taskController.dispose();
    super.dispose();
  }

  Future<void> _addTask() async {
    await _taskController.addTask(_titleController.text);
    _titleController.clear();
  }

  Future<void> _exportTasks() async {
    try {
      final String path = await _taskController.exportTasksToJson();
      _showMessage('Da export JSON: $path');
    } catch (error) {
      _showMessage('Export that bai: $error');
    }
  }

  Future<void> _importTasks() async {
    try {
      final String path = await _taskController.importTasksFromJson();
      _showMessage('Da import JSON tu: $path');
    } catch (error) {
      _showMessage('Import that bai: $error');
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bai 3 - To-do List'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'MSSV:6451071054',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Nhap task',
                      ),
                      onSubmitted: (_) => _addTask(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _addTask,
                      icon: const Icon(Icons.add),
                      label: const Text('Them'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _exportTasks,
                      icon: const Icon(Icons.upload_file),
                      label: const Text('Export'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _importTasks,
                      icon: const Icon(Icons.download),
                      label: const Text('Import'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: AnimatedBuilder(
                  animation: _taskController,
                  builder: (BuildContext context, Widget? child) {
                    if (_taskController.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final List<TaskModel> tasks = _taskController.tasks;
                    if (tasks.isEmpty) {
                      return const Center(
                        child: Text('Chua co task nao.'),
                      );
                    }

                    return ListView.separated(
                      itemCount: tasks.length,
                      separatorBuilder: (_, index) => const Divider(height: 0),
                      itemBuilder: (BuildContext context, int index) {
                        final TaskModel task = tasks[index];
                        return TaskItemTile(
                          task: task,
                          onChanged: (bool? value) {
                            _taskController.toggleTask(task, value);
                          },
                          onDelete: () {
                            _taskController.deleteTask(task);
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
