import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/features/focus/domain/focus_record.dart';
import 'package:yawmy/features/focus/presentation/focus_history_controller.dart';

class MemoryFocusHistory implements FocusHistoryRepository {
  List<FocusRecord> records = [];
  bool fail = false;
  @override
  Future<List<FocusRecord>> load() async => records;
  @override
  Future<void> save(List<FocusRecord> records) async {
    if (fail) throw StateError('write failed');
    this.records = records;
  }
}

void main() {
  final now = DateTime(2026, 12, 8);
  final record = FocusRecord(id: '1', completedAt: now, minutes: 25);
  test(
    'record round trip',
    () =>
        expect(FocusRecord.fromJson(record.toJson()).toJson(), record.toJson()),
  );
  test('weekly focus ignores previous week', () {
    expect(
      weeklyFocusMinutes([
        record,
        FocusRecord(id: '2', completedAt: DateTime(2026, 12, 4), minutes: 25),
      ], now),
      25,
    );
  });
  test('duplicate completions are stored only once', () async {
    final repo = MemoryFocusHistory();
    final container = ProviderContainer(
      overrides: [focusHistoryRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    final controller = container.read(focusHistoryProvider.notifier);
    await controller.record(record);
    await controller.record(record);
    expect(repo.records, hasLength(1));
  });
  test('failed write can be retried', () async {
    final repo = MemoryFocusHistory()..fail = true;
    final container = ProviderContainer(
      overrides: [focusHistoryRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    final controller = container.read(focusHistoryProvider.notifier);
    await expectLater(controller.record(record), throwsStateError);
    repo.fail = false;
    await controller.record(record);
    expect(repo.records, hasLength(1));
  });
}
