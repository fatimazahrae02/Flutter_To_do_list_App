import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../models/task_priority.dart';
import '../repositories/task_repository.dart';

class TaskController extends ChangeNotifier {
  final TaskRepository repo;
  TaskController(this.repo);

  Stream<List<TaskModel>> watchTasks() => repo.watchTasks();

  Future<void> addTask({
    required String title,
    String? description,
    TaskPriority priority = TaskPriority.low,
    DateTime? dueDate,
  }) async {
    final task = TaskModel(
      id: '', // Firestore generates ID
      title: title,
      description: description,
      done: false,
      priority: priority,
      createdAt: DateTime.now(),
      dueDate: dueDate,
    );
    await repo.addTask(task);
  }

  Future<void> toggleDone(TaskModel task) => repo.toggleDone(task);
  Future<void> delete(String taskId) => repo.deleteTask(taskId);
  Future<void> update(TaskModel task) => repo.updateTask(task);
}
