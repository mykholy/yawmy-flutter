import 'recurrence.dart';
import 'task.dart';

/// Completion creates at most one next occurrence. Existing future tasks are
/// never overwritten, even if a previous task is reopened and completed again.
List<Task> toggleWithRecurrence(List<Task> tasks, String id, DateTime now) {
  final result = <Task>[];
  Task? next;
  for (final task in tasks) {
    if (task.id != id) {
      result.add(task);
      continue;
    }
    result.add(task.toggle(now));
    final repeat = task.repeat;
    if (task.isCompleted || repeat == null) continue;
    final rule = RecurrenceRule(frequency: repeat);
    final series = task.seriesId ?? task.id;
    final date = rule.nextAfter(task.dueDate ?? task.createdAt);
    final nextId = rule.occurrenceId(series, date);
    if (!tasks.any((item) => item.id == nextId)) {
      next = Task(
        id: nextId,
        title: task.title,
        createdAt: now,
        dueDate: date,
        priority: task.priority,
        category: task.category,
        repeat: repeat,
        seriesId: series,
        reminderAt:
            task.reminderAt == null
                ? null
                : rule.nextAfter(task.reminderAt!.toLocal()),
      );
    }
  }
  if (next != null) result.add(next);
  return result;
}
