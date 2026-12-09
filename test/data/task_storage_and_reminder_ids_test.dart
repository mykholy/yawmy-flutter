import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/features/tasks/data/local_task_repository.dart';
import 'package:yawmy/features/tasks/data/native_reminder_scheduler.dart';
import 'package:yawmy/features/tasks/domain/recurrence.dart';
import 'package:yawmy/features/tasks/domain/task.dart';

import 'local_storage_adapters_test.dart' show FakeStringPreferences;

void main() {
  final now = DateTime.utc(2026, 12, 8);
  late FakeStringPreferences prefs;

  setUp(() => prefs = FakeStringPreferences());

  test(
    'local task storage restores complete task data and immutable order',
    () async {
      final repo = LocalTaskRepository(prefs);
      expect(await repo.load(), isEmpty);
      final tasks = [
        Task(
          id: 'first',
          title: 'قراءة',
          createdAt: now,
          dueDate: now,
          repeat: RepeatFrequency.daily,
          reminderAt: now.add(const Duration(hours: 1)),
          priority: TaskPriority.high,
        ),
        Task(id: 'second', title: 'Review', createdAt: now, completedAt: now),
      ];
      await repo.save(tasks);
      final loaded = await LocalTaskRepository(prefs).load();
      expect(
        loaded.map((task) => task.toJson()),
        tasks.map((task) => task.toJson()),
      );
      expect(() => loaded.clear(), throwsUnsupportedError);
      await repo.save([]);
      expect(await repo.load(), isEmpty);
    },
  );

  test('corrupt task storage is not silently overwritten', () async {
    prefs.values[LocalTaskRepository.key] = '{broken';
    await expectLater(LocalTaskRepository(prefs).load(), throwsFormatException);
    expect(prefs.values[LocalTaskRepository.key], '{broken');
  });

  test('task storage write failure retains last successful snapshot', () async {
    final repo = LocalTaskRepository(prefs);
    await repo.save([Task(id: 'a', title: 'Read', createdAt: now)]);
    prefs.writeFailures.add(LocalTaskRepository.key);
    await expectLater(repo.save([]), throwsStateError);
    expect((await repo.load()).single.id, 'a');
  });

  test(
    'reminder identifiers are unique and durable across instances',
    () async {
      final ids = ReminderIds(prefs);
      expect(await ids.find('unknown'), isNull);
      expect(await ids.knownTaskIds(), isEmpty);
      final first = await ids.allocate('a');
      final second = await ids.allocate('b');
      expect(second, isNot(first));
      final restored = ReminderIds(prefs);
      expect(await restored.allocate('a'), first);
      expect(await restored.find('b'), second);
      expect(await restored.knownTaskIds(), {'a', 'b'});
    },
  );

  test('failed reminder ID allocation does not change persisted IDs', () async {
    final ids = ReminderIds(prefs);
    final first = await ids.allocate('a');
    prefs.writeFailures.add(ReminderIds.key);
    await expectLater(ids.allocate('b'), throwsStateError);
    expect(await ids.find('a'), first);
    expect(await ids.find('b'), isNull);
  });
}
