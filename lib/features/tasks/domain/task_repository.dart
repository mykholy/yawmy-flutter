import 'task.dart';

abstract interface class TaskRepository {
  Future<List<Task>> load();
  Future<void> save(List<Task> tasks);
}
