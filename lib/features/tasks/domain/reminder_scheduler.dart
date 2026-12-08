/// Platform-independent contract; implementations must replace existing IDs.
abstract interface class ReminderScheduler {
  Future<bool> requestPermission();
  Future<void> schedule({
    required String taskId,
    required String title,
    required DateTime at,
  });
  Future<void> cancel(String taskId);
}

class ReminderCoordinator {
  ReminderCoordinator(this.scheduler, this.clock);
  final ReminderScheduler scheduler;
  final DateTime Function() clock;

  Future<bool> reconcile({
    required String taskId,
    required String title,
    required DateTime? at,
    required bool completed,
  }) async {
    if (completed || at == null || !at.isAfter(clock())) {
      await scheduler.cancel(taskId);
      return false;
    }
    if (!await scheduler.requestPermission()) {
      await scheduler.cancel(taskId);
      return false;
    }
    await scheduler.schedule(taskId: taskId, title: title, at: at);
    return true;
  }
}

abstract interface class RecoverableReminderScheduler
    implements ReminderScheduler {
  bool get supported;
  Future<bool> permissionGranted();
  Future<Set<String>> knownTaskIds();
}
