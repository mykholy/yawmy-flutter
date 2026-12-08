import 'dart:async';
import 'package:flutter/foundation.dart';
import '../data/database_connection.dart';
import '../data/task_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/local_task_repository.dart';
import '../domain/task.dart';
import '../domain/recurrence.dart';
import '../domain/recurring_completion.dart';
import '../domain/task_repository.dart';

final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) {
    final legacy = LocalTaskRepository(SharedPreferencesAsync());
    if (kIsWeb) return legacy;
    final database = TaskDatabase(openTaskDatabase());
    ref.onDispose(() => unawaited(database.close()));
    return SqliteTaskRepository(database, legacy);
  },
);
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
final tasksProvider = AsyncNotifierProvider<TaskController, List<Task>>(
  TaskController.new,
);

class TaskController extends AsyncNotifier<List<Task>> {
  bool _writing = false;

  @override
  Future<List<Task>> build() => ref.watch(taskRepositoryProvider).load();

  Future<void> add(String title, {TaskPriority priority = TaskPriority.normal,
      String category = 'personal', DateTime? dueDate, RepeatFrequency? repeat}) async {
    final now = ref.read(clockProvider)();
    await _change((tasks) {
      var id = now.microsecondsSinceEpoch.toString();
      while (tasks.any((task) => task.id == id)) {
        id = '${id}_';
      }
      return [...tasks, Task(id: id, title: title, createdAt: now,
          priority: priority, category: category, dueDate: dueDate ?? now, repeat: repeat)];
    });
  }

  Future<void> toggle(String id) => _change((tasks) =>
    toggleWithRecurrence(tasks, id, ref.read(clockProvider)()));

  Future<void> delete(String id) =>
      _change((tasks) => tasks.where((task) => task.id != id).toList());

  Future<void> restore(Task task) => _change((tasks) => [
    ...tasks.where((item) => item.id != task.id), task,
  ]);

  Future<void> edit(Task updated) => _change((tasks) => [
    for (final task in tasks) if (task.id == updated.id) updated else task,
  ]);

  Future<void> _change(List<Task> Function(List<Task>) transform) async {
    if (_writing || !state.hasValue) {
      throw StateError('Tasks are not ready or a write is in progress');
    }
    _writing = true;
    try {
      final next = List<Task>.unmodifiable(transform(state.requireValue));
      await ref.read(taskRepositoryProvider).save(next);
      state = AsyncData(next);
    } finally {
      _writing = false;
    }
  }
}
