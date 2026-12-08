import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/features/tasks/domain/reminder_scheduler.dart';
import 'package:yawmy/features/tasks/domain/reminder_recovery.dart';
import 'package:yawmy/features/tasks/domain/task.dart';

class RecoverableFake implements RecoverableReminderScheduler {
  @override
  bool supported = true;
  bool allowed = true;
  final Set<String> known = {};
  final List<String> calls = [];
  @override
  Future<bool> permissionGranted() async => allowed;
  @override
  Future<bool> requestPermission() async =>
      throw StateError('Startup must never prompt');
  @override
  Future<Set<String>> knownTaskIds() async => known;
  @override
  Future<void> cancel(String taskId) async {
    calls.add('cancel:$taskId');
  }

  @override
  Future<void> schedule({
    required String taskId,
    required String title,
    required DateTime at,
  }) async {
    calls.add('schedule:$taskId');
  }
}

void main() {
  final now = DateTime(2026, 12, 8, 9);
  final task = Task(
    id: 'active',
    title: 'Read',
    createdAt: now,
    reminderAt: now.add(const Duration(hours: 1)),
  );
  test('restore future reminder and remove orphan without prompting', () async {
    final scheduler = RecoverableFake()..known.add('deleted');
    expect(
      await ReminderRecovery(scheduler, () => now).restore([task]),
      isTrue,
    );
    expect(scheduler.calls, ['cancel:deleted', 'schedule:active']);
  });
  test('completed and expired reminders are cancelled', () async {
    final scheduler = RecoverableFake()..known.add('active');
    expect(
      await ReminderRecovery(scheduler, () => now).restore([task.toggle(now)]),
      isTrue,
    );
    expect(scheduler.calls, ['cancel:active']);
  });
  test('denied permission is explicit and never requests permission', () async {
    final scheduler = RecoverableFake()..allowed = false;
    expect(
      await ReminderRecovery(scheduler, () => now).restore([task]),
      isFalse,
    );
    expect(scheduler.calls, isEmpty);
  });
  test('unsupported platform avoids all platform operations', () async {
    final scheduler = RecoverableFake()..supported = false;
    expect(
      await ReminderRecovery(scheduler, () => now).restore([task]),
      isTrue,
    );
    expect(scheduler.calls, isEmpty);
  });
}
