import '../../tasks/domain/task.dart';
import '../../tasks/domain/task_summary.dart';

String normalizeSearch(String value) => value
    .toLowerCase()
    .trim()
    .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ى', 'ي');

List<Task> searchTasks(
  Iterable<Task> tasks, {
  String query = '',
  String? category,
  TaskPriority? priority,
  bool? completed,
}) {
  final needle = normalizeSearch(query);
  return List.unmodifiable(
    tasks.where(
      (task) =>
          normalizeSearch(task.title).contains(needle) &&
          (category == null || task.category == category) &&
          (priority == null || task.priority == priority) &&
          (completed == null || task.isCompleted == completed),
    ),
  );
}

class WeeklyInsights {
  WeeklyInsights(Iterable<Task> tasks, DateTime now)
    : start = DateTime(now.year, now.month, now.day - ((now.weekday + 1) % 7)),
      _tasks = List.unmodifiable(tasks);
  final DateTime start;
  final List<Task> _tasks;

  DateTime dateAt(int index) =>
      DateTime(start.year, start.month, start.day + index);
  List<int> get dailyCompletions => List.generate(
    7,
    (index) =>
        _tasks
            .where(
              (task) =>
                  task.completedAt != null &&
                  sameDay(task.completedAt!, dateAt(index)),
            )
            .length,
  );
  int get completed => dailyCompletions.fold(0, (a, b) => a + b);
  TaskSummary get scheduled => TaskSummary.fromTasks(
    _tasks.where(
      (task) => List.generate(
        7,
        dateAt,
      ).any((date) => sameDay(task.dueDate ?? task.createdAt, date)),
    ),
  );
}
