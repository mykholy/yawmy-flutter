import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/features/tasks/domain/task.dart';
import 'package:yawmy/features/tasks/domain/task_summary.dart';

void main() {
  final now = DateTime(2026, 12, 8);
  Task make([String title = 'مراجعة المشروع']) =>
      Task(id: '1', title: title, createdAt: now);

  test('trims task title', () => expect(make('  task  ').title, 'task'));
  test(
    'rejects blank titles',
    () => expect(() => make(' '), throwsArgumentError),
  );
  test(
    'rejects long titles',
    () => expect(() => make(List.filled(121, 'a').join()), throwsArgumentError),
  );
  test('toggle preserves identity and is reversible', () {
    final completed = make().toggle(now);
    expect(completed.completedAt, now);
    expect(completed.id, '1');
    expect(completed.toggle(now).isCompleted, isFalse);
  });
  test('serializes Arabic and completion', () {
    final completed = make().toggle(now);
    expect(Task.fromJson(completed.toJson()).toJson(), completed.toJson());
  });
  test('empty progress is zero', () {
    expect(TaskSummary.fromTasks([]).progress, 0);
  });
  test('progress is based on completion', () {
    expect(TaskSummary.fromTasks([make(), make().toggle(now)]).progress, .5);
  });
  test('sameDay ignores time', () {
    expect(sameDay(now, now.add(const Duration(hours: 3))), isTrue);
    expect(sameDay(now, now.add(const Duration(days: 1))), isFalse);
  });
}
