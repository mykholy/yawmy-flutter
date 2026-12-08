import 'dart:convert';
import 'package:drift/drift.dart';
import '../domain/task.dart';
import '../domain/task_repository.dart';

/// Small versioned SQLite store. SQL is deliberately isolated from the domain.
class TaskDatabase extends GeneratedDatabase {
  TaskDatabase(super.executor);

  @override
  int get schemaVersion => 1;
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async {
      await customStatement(
        'CREATE TABLE tasks (id TEXT PRIMARY KEY NOT NULL, payload TEXT NOT NULL, position INTEGER NOT NULL)',
      );
      await customStatement(
        'CREATE TABLE metadata (key TEXT PRIMARY KEY NOT NULL, value TEXT NOT NULL)',
      );
    },
  );
}

class SqliteTaskRepository implements TaskRepository {
  SqliteTaskRepository(this.database, this.legacy);
  final TaskDatabase database;
  final TaskRepository legacy;
  Future<void>? _initialization;

  Future<void> _initialize() async {
    final pending =
        _initialization ??= database.transaction(() async {
          final marker =
              await database
                  .customSelect(
                    "SELECT value FROM metadata WHERE key = 'legacy_imported'",
                  )
                  .get();
          if (marker.isNotEmpty) return;
          final existing =
              await database.customSelect('SELECT id FROM tasks LIMIT 1').get();
          if (existing.isEmpty) await _replace(await legacy.load());
          await database.customStatement(
            "INSERT INTO metadata (key, value) VALUES ('legacy_imported', '1')",
          );
        });
    try {
      await pending;
    } catch (_) {
      if (identical(_initialization, pending)) _initialization = null;
      rethrow;
    }
  }

  Future<void> _replace(List<Task> tasks) async {
    await database.customStatement('DELETE FROM tasks');
    for (var i = 0; i < tasks.length; i++) {
      final task = tasks[i];
      await database.customStatement(
        'INSERT INTO tasks (id, payload, position) VALUES (?, ?, ?)',
        [task.id, jsonEncode(task.toJson()), i],
      );
    }
  }

  @override
  Future<List<Task>> load() async {
    await _initialize();
    final rows =
        await database
            .customSelect('SELECT payload FROM tasks ORDER BY position')
            .get();
    return List.unmodifiable(
      rows.map(
        (row) => Task.fromJson(
          jsonDecode(row.read<String>('payload')) as Map<String, Object?>,
        ),
      ),
    );
  }

  @override
  Future<void> save(List<Task> tasks) async {
    await _initialize();
    await database.transaction(() => _replace(tasks));
  }
}
