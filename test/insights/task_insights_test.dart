import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/features/insights/domain/task_insights.dart';
import 'package:yawmy/features/tasks/domain/task.dart';

void main() {
  final now = DateTime(2026, 12, 8);
  final tasks = [
    Task(
      id: '1',
      title: 'إِدارة المشروع',
      createdAt: now,
      completedAt: now,
      category: 'work',
      priority: TaskPriority.high,
    ),
    Task(id: '2', title: 'Read Book', createdAt: now),
    Task(
      id: '3',
      title: 'قديم',
      createdAt: DateTime(2026, 11, 1),
      completedAt: DateTime(2026, 11, 2),
    ),
  ];
  test(
    'Arabic diacritics and alef normalization',
    () => expect(searchTasks(tasks, query: 'ادارة').single.id, '1'),
  );
  test(
    'English case-insensitive search',
    () => expect(searchTasks(tasks, query: 'READ').single.id, '2'),
  );
  test(
    'combined filters',
    () => expect(
      searchTasks(
        tasks,
        category: 'work',
        priority: TaskPriority.high,
        completed: true,
      ).single.id,
      '1',
    ),
  );
  test(
    'no matches returns empty list',
    () => expect(searchTasks(tasks, query: 'missing'), isEmpty),
  );
  test('Egyptian week starts Saturday and excludes old completions', () {
    final result = WeeklyInsights(tasks, now);
    expect(result.start, DateTime(2026, 12, 5));
    expect(result.completed, 1);
    expect(result.dailyCompletions, [0, 0, 0, 1, 0, 0, 0]);
    expect(result.scheduled.progress, .5);
  });
  test(
    'empty week is zero',
    () => expect(WeeklyInsights([], now).completed, 0),
  );
}
