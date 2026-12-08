import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/features/tasks/domain/recurrence.dart';
import 'package:yawmy/features/tasks/domain/reminder_scheduler.dart';

class FakeScheduler implements ReminderScheduler {
  bool granted = true;
  final scheduled = <String, DateTime>{};
  @override
  Future<bool> requestPermission() async => granted;
  @override
  Future<void> schedule({
    required String taskId,
    required String title,
    required DateTime at,
  }) async {
    scheduled[taskId] = at;
  }

  @override
  Future<void> cancel(String taskId) async {
    scheduled.remove(taskId);
  }
}

void main() {
  test('daily recurrence crosses month', () {
    final rule = RecurrenceRule(frequency: RepeatFrequency.daily);
    expect(rule.nextAfter(DateTime(2026, 12, 31, 9)), DateTime(2027, 1, 1, 9));
  });
  test('weekly interval preserves UTC and hour', () {
    final rule = RecurrenceRule(frequency: RepeatFrequency.weekly, interval: 2);
    expect(
      rule.nextAfter(DateTime.utc(2026, 12, 8, 9)),
      DateTime.utc(2026, 12, 22, 9),
    );
  });
  test(
    'rejects invalid interval',
    () => expect(
      () => RecurrenceRule(frequency: RepeatFrequency.daily, interval: 0),
      throwsArgumentError,
    ),
  );
  test('occurrence IDs are deterministic', () {
    final rule = RecurrenceRule(frequency: RepeatFrequency.daily);
    final date = DateTime.utc(2026, 12, 8);
    expect(rule.occurrenceId('a', date), rule.occurrenceId('a', date));
    expect(rule.occurrenceId('a', date), isNot(rule.occurrenceId('b', date)));
  });
  test('reminders replace, cancel and handle denied permission', () async {
    final scheduler = FakeScheduler();
    final now = DateTime(2026, 12, 8);
    final coordinator = ReminderCoordinator(scheduler, () => now);
    Future<bool> reconcile(DateTime? at, {bool completed = false}) =>
        coordinator.reconcile(
          taskId: '1',
          title: 'task',
          at: at,
          completed: completed,
        );
    expect(await reconcile(now.add(const Duration(hours: 1))), isTrue);
    final later = now.add(const Duration(hours: 2));
    expect(await reconcile(later), isTrue);
    expect(scheduler.scheduled, {'1': later});
    expect(await reconcile(later, completed: true), isFalse);
    expect(scheduler.scheduled, isEmpty);
    scheduler.granted = false;
    expect(await reconcile(later), isFalse);
    expect(scheduler.scheduled, isEmpty);
  });
}
