import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yawmy/features/tasks/domain/task.dart';
import 'package:yawmy/features/tasks/domain/task_repository.dart';
import 'package:yawmy/features/tasks/presentation/task_controller.dart';
import 'reminder_reconciliation_test.dart' show FakeScheduler;

class MemoryRepository implements TaskRepository {
  List<Task> tasks = [];
  bool fail = false;
  @override
  Future<List<Task>> load() async => List.of(tasks);
  @override
  Future<void> save(List<Task> next) async {
    if (fail) throw StateError('write failed');
    tasks = List.of(next);
  }
}

void main() {
  test('add, toggle, delete, restore and reload', () async {
    final repo = MemoryRepository();
    final container = ProviderContainer(
      overrides: [
        taskRepositoryProvider.overrideWithValue(repo),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 8)),
      ],
    );
    addTearDown(container.dispose);
    await container.read(tasksProvider.future);
    final controller = container.read(tasksProvider.notifier);
    await controller.add('مهمة');
    final task = repo.tasks.single;
    await controller.toggle(task.id);
    expect(repo.tasks.single.isCompleted, isTrue);
    await controller.delete(task.id);
    expect(repo.tasks, isEmpty);
    await controller.restore(task);
    container.invalidate(tasksProvider);
    expect((await container.read(tasksProvider.future)).single.title, 'مهمة');
  });
  test('reminder scheduling failure does not roll back saved tasks', () async {
    final repo = MemoryRepository();
    final scheduler = FakeScheduler()..allowed = false;
    final now = DateTime(2026, 12, 8);
    final container = ProviderContainer(
      overrides: [
        taskRepositoryProvider.overrideWithValue(repo),
        reminderSchedulerProvider.overrideWithValue(scheduler),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
    await container.read(tasksProvider.future);
    await container
        .read(tasksProvider.notifier)
        .add('Read', reminderAt: now.add(const Duration(hours: 1)));
    expect(repo.tasks.single.title, 'Read');
    expect(container.read(tasksProvider).requireValue, hasLength(1));
    expect(container.read(reminderWarningProvider), isTrue);
  });
  test('failed persistence preserves visible data', () async {
    final repo = MemoryRepository();
    final container = ProviderContainer(
      overrides: [taskRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    await container.read(tasksProvider.future);
    repo.fail = true;
    await expectLater(
      container.read(tasksProvider.notifier).add('task'),
      throwsStateError,
    );
    expect(container.read(tasksProvider).requireValue, isEmpty);
  });
}
