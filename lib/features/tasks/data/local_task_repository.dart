import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/task.dart';
import '../domain/task_repository.dart';

class LocalTaskRepository implements TaskRepository {
  LocalTaskRepository(this._preferences);
  final SharedPreferencesAsync _preferences;
  static const key = 'yawmy.tasks.v1';

  @override
  Future<List<Task>> load() async {
    final raw = await _preferences.getString(key);
    if (raw == null) return const [];
    final decoded = jsonDecode(raw) as List<Object?>;
    return List.unmodifiable(
      decoded.map((item) => Task.fromJson((item as Map<String, Object?>))),
    );
  }

  @override
  Future<void> save(List<Task> tasks) => _preferences.setString(
    key,
    jsonEncode(tasks.map((t) => t.toJson()).toList()),
  );
}
