import 'task.dart';

class TaskSummary {
  const TaskSummary({required this.total, required this.completed});
  final int total;
  final int completed;
  double get progress => total == 0 ? 0 : completed / total;

  factory TaskSummary.fromTasks(Iterable<Task> tasks) => TaskSummary(
    total: tasks.length,
    completed: tasks.where((task) => task.isCompleted).length,
  );
}

bool sameDay(DateTime a, DateTime b) {
  final localA = a.toLocal();
  final localB = b.toLocal();
  return localA.year == localB.year &&
      localA.month == localB.month &&
      localA.day == localB.day;
}
