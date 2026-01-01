import 'package:cloud_firestore/cloud_firestore.dart';
import 'task_priority.dart';

class TaskModel {
  final String id;
  final String title;
  final String? description;

  /// stored field in Firestore
  final bool done;

  final TaskPriority priority;
  final DateTime createdAt;
  final DateTime? dueDate;

  const TaskModel({
    required this.id,
    required this.title,
    this.description,
    required this.done,
    required this.priority,
    required this.createdAt,
    this.dueDate,
  });

  /// ✅ compatibility with code that uses `isDone`
  bool get isDone => done;

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'done': done,
        'priority': priority.value,
        'createdAt': Timestamp.fromDate(createdAt),
        'dueDate': dueDate == null ? null : Timestamp.fromDate(dueDate!),
      };

  static TaskModel fromMap(String id, Map<String, dynamic> m) {
    DateTime _toDate(dynamic v) {
      if (v == null) return DateTime.now();
      if (v is Timestamp) return v.toDate();
      if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
      if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
      return DateTime.now();
    }

    return TaskModel(
      id: id,
      title: (m['title'] ?? '') as String,
      description: m['description'] as String?,
      done: (m['done'] ?? false) as bool,
      priority: TaskPriorityX.from((m['priority'] ?? 'low') as String),
      createdAt: _toDate(m['createdAt']),
      dueDate: m['dueDate'] == null ? null : _toDate(m['dueDate']),
    );
  }

  TaskModel copyWith({
    String? title,
    String? description,
    bool? done,
    TaskPriority? priority,
    DateTime? dueDate,
  }) {
    return TaskModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      done: done ?? this.done,
      priority: priority ?? this.priority,
      createdAt: createdAt,
      dueDate: dueDate ?? this.dueDate,
    );
  }
}
