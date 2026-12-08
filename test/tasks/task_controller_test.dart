import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yawmy/features/tasks/domain/task.dart';
import 'package:yawmy/features/tasks/domain/task_repository.dart';
import 'package:yawmy/features/tasks/presentation/task_controller.dart';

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
    final container = ProviderContainer(overrides: [
      taskRepositoryProvider.overrideWithValue(repo),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 8)),
    ]);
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
  test('failed persistence preserves visible data', () async {
    final repo = MemoryRepository();
    final container = ProviderContainer(overrides: [
      taskRepositoryProvider.overrideWithValue(repo),
    ]);
    addTearDown(container.dispose);
    await container.read(tasksProvider.future);
    repo.fail = true;
    await expectLater(container.read(tasksProvider.notifier).add('task'), throwsStateError);
    expect(container.read(tasksProvider).requireValue, isEmpty);
  });
}
