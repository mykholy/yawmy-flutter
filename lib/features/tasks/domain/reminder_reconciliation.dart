import 'reminder_scheduler.dart';
import 'task.dart';

/// Reconcile only changed reminders after durable task persistence.
class ReminderReconciliation {
  ReminderReconciliation(this.scheduler, this.clock);
  final ReminderScheduler scheduler;
  final DateTime Function() clock;

  Future<bool> apply(List<Task> previous, List<Task> next) async {
    final before = {for (final task in previous) task.id: task};
    final after = {for (final task in next) task.id: task};
    var success = true;
    for (final old in previous) {
      if (old.reminderAt != null && !after.containsKey(old.id)) {
        try {
          await scheduler.cancel(old.id);
        } catch (_) {
          success = false;
        }
      }
    }
    for (final task in next) {
      final old = before[task.id];
      if (old?.reminderAt == null && task.reminderAt == null) continue;
      if (old != null &&
          old.reminderAt == task.reminderAt &&
          old.isCompleted == task.isCompleted &&
          old.title == task.title) {
        continue;
      }
      try {
        final scheduled = await ReminderCoordinator(scheduler, clock).reconcile(
          taskId: task.id,
          title: task.title,
          at: task.reminderAt,
          completed: task.isCompleted,
        );
        if (!scheduled &&
            !task.isCompleted &&
            (task.reminderAt?.isAfter(clock()) ?? false)) {
          success = false;
        }
      } catch (_) {
        success = false;
      }
    }
    return success;
  }
}
