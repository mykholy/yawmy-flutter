import 'reminder_scheduler.dart';
import 'task.dart';

/// Rebuild scheduled notifications from persisted tasks, without prompting.
/// Recover after interruption between saving a task and scheduling its alert.
class ReminderRecovery {
  ReminderRecovery(this.scheduler, this.clock);
  final RecoverableReminderScheduler scheduler;
  final DateTime Function() clock;

  Future<bool> restore(List<Task> tasks) async {
    if (!scheduler.supported) return true;
    try {
      final known = await scheduler.knownTaskIds();
      final now = clock();
      final desired = {
        for (final task in tasks)
          if (!task.isCompleted && (task.reminderAt?.isAfter(now) ?? false))
            task.id: task,
      };
      var success = true;
      for (final id in known.difference(desired.keys.toSet())) {
        try {
          await scheduler.cancel(id);
        } catch (_) {
          success = false;
        }
      }
      if (desired.isEmpty) return success;
      if (!await scheduler.permissionGranted()) return false;
      for (final task in desired.values) {
        try {
          await scheduler.schedule(
            taskId: task.id,
            title: task.title,
            at: task.reminderAt!,
          );
        } catch (_) {
          success = false;
        }
      }
      return success;
    } catch (_) {
      return false;
    }
  }
}
