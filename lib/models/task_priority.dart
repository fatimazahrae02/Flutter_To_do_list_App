enum TaskPriority { low, medium, high }

extension TaskPriorityX on TaskPriority {
  String get value => name;

  static TaskPriority from(String v) {
    return TaskPriority.values.firstWhere(
      (e) => e.name == v,
      orElse: () => TaskPriority.low,
    );
  }
}
