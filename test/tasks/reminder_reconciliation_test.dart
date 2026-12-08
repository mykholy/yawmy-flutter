import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/features/tasks/domain/task.dart';
import 'package:yawmy/features/tasks/domain/reminder_scheduler.dart';
import 'package:yawmy/features/tasks/domain/reminder_reconciliation.dart';

class FakeScheduler implements ReminderScheduler {
  final List<String> calls = [];
  bool allowed = true;
  @override
  Future<bool> requestPermission() async => allowed;
  @override
  Future<void> schedule({
    required String taskId,
    required String title,
    required DateTime at,
  }) async {
    calls.add('schedule:$taskId');
  }

  @override
  Future<void> cancel(String taskId) async {
    calls.add('cancel:$taskId');
  }
}

void main() {
  final now = DateTime(2026, 12, 8, 9);
  final task = Task(
    id: 'a',
    title: 'Read',
    createdAt: now,
    reminderAt: now.add(const Duration(hours: 1)),
  );
  late FakeScheduler scheduler;
  late ReminderReconciliation sync;
  setUp(() {
    scheduler = FakeScheduler();
    sync = ReminderReconciliation(scheduler, () => now);
  });
  test('new reminder is scheduled and unchanged task is ignored', () async {
    expect(await sync.apply([], [task]), isTrue);
    expect(await sync.apply([task], [task]), isTrue);
    expect(scheduler.calls, ['schedule:a']);
  });
  test('completion and deletion cancel reminders', () async {
    await sync.apply([task], [task.toggle(now)]);
    await sync.apply([task], []);
    expect(scheduler.calls, ['cancel:a', 'cancel:a']);
  });
  test('permission denial returns warning without discarding task', () async {
    scheduler.allowed = false;
    expect(await sync.apply([], [task]), isFalse);
    expect(scheduler.calls, ['cancel:a']);
  });
  test('reminder survives JSON and completion', () {
    expect(
      Task.fromJson(
        task.toJson(),
      ).reminderAt!.isAtSameMomentAs(task.reminderAt!),
      isTrue,
    );
    expect(task.toggle(now).reminderAt, task.reminderAt);
  });
}
