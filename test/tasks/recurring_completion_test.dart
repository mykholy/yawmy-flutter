import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/features/tasks/domain/task.dart';
import 'package:yawmy/features/tasks/domain/recurrence.dart';
import 'package:yawmy/features/tasks/domain/recurring_completion.dart';

void main() {
  final now = DateTime(2026, 12, 8, 9);
  Task task({RepeatFrequency? repeat}) => Task(
    id: '1',
    title: 'قراءة',
    createdAt: now,
    dueDate: now,
    repeat: repeat,
  );
  test('daily completion creates a single next occurrence', () {
    final result = toggleWithRecurrence(
      [task(repeat: RepeatFrequency.daily)],
      '1',
      now,
    );
    expect(result.first.isCompleted, isTrue);
    expect(result.last.dueDate, DateTime(2026, 12, 9, 9));
    expect(result.last.seriesId, '1');
    expect(result.last.isCompleted, isFalse);
  });
  test('reopening and completing again cannot duplicate next task', () {
    var result = toggleWithRecurrence(
      [task(repeat: RepeatFrequency.weekly)],
      '1',
      now,
    );
    result = toggleWithRecurrence(result, '1', now);
    result = toggleWithRecurrence(result, '1', now);
    expect(result, hasLength(2));
    expect(result.last.dueDate, DateTime(2026, 12, 15, 9));
  });
  test(
    'non-recurring task does not spawn another',
    () => expect(toggleWithRecurrence([task()], '1', now), hasLength(1)),
  );
  test('old serialized tasks load and new recurrence survives persistence', () {
    final legacy =
        task().toJson()
          ..remove('repeat')
          ..remove('seriesId');
    expect(Task.fromJson(legacy).repeat, isNull);
    final repeated = task(repeat: RepeatFrequency.daily);
    expect(Task.fromJson(repeated.toJson()).repeat, RepeatFrequency.daily);
  });
}
