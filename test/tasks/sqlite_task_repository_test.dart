import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/features/tasks/data/task_database.dart';
import 'package:yawmy/features/tasks/domain/task.dart';
import 'package:yawmy/features/tasks/domain/task_repository.dart';

class LegacyRepository implements TaskRepository {
  LegacyRepository(this.tasks);
  List<Task> tasks;
  bool fail = false;
  @override
  Future<List<Task>> load() async {
    if (fail) throw const FormatException('Corrupt legacy data');
    return tasks;
  }

  @override
  Future<void> save(List<Task> tasks) async {
    this.tasks = tasks;
  }
}

void main() {
  final now = DateTime(2026, 12, 8);
  Task task(String id) => Task(id: id, title: 'مهمة $id', createdAt: now);
  late TaskDatabase db;
  setUp(() {
    db = TaskDatabase(NativeDatabase.memory());
  });
  tearDown(() async {
    await db.close();
  });

  test(
    'imports existing tasks once, including empty result after deletion',
    () async {
      final legacy = LegacyRepository([task('1')]);
      final repo = SqliteTaskRepository(db, legacy);
      expect((await repo.load()).single.id, '1');
      await repo.save([]);
      expect(await SqliteTaskRepository(db, legacy).load(), isEmpty);
    },
  );
  test('round trip preserves order and Arabic text', () async {
    final repo = SqliteTaskRepository(db, LegacyRepository([]));
    await repo.save([task('2'), task('1')]);
    expect((await repo.load()).map((t) => t.title), ['مهمة 2', 'مهمة 1']);
  });
  test('duplicate ID rolls back full replacement', () async {
    final repo = SqliteTaskRepository(db, LegacyRepository([task('original')]));
    await repo.load();
    await expectLater(
      repo.save([task('duplicate'), task('duplicate')]),
      throwsA(isA<Exception>()),
    );
    expect((await repo.load()).single.id, 'original');
  });
  test(
    'corrupt legacy import is retriable and does not erase records',
    () async {
      final legacy = LegacyRepository([task('1')])..fail = true;
      final repo = SqliteTaskRepository(db, legacy);
      await expectLater(repo.load(), throwsFormatException);
      legacy.fail = false;
      expect((await repo.load()).single.id, '1');
    },
  );
}
