import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/features/focus/domain/focus_session.dart';
import 'package:yawmy/features/focus/data/active_focus_store.dart';

class MemoryActiveFocusStore implements ActiveFocusStore {
  FocusSession? session;
  @override
  Future<FocusSession?> load() async => session;
  @override
  Future<void> save(FocusSession value) async {
    session = value;
  }
}

void main() {
  final now = DateTime.utc(2026, 12, 8);
  test('restored running timer uses original deadline', () {
    final original = FocusSession.idle(const Duration(minutes: 25)).start(now);
    final restored = FocusSession.fromJson(original.toJson());
    expect(
      restored.remaining(now.add(const Duration(minutes: 10))),
      const Duration(minutes: 15),
    );
  });
  test(
    'expired restored timer is complete and retains deadline for deduplication',
    () {
      final original = FocusSession.idle(
        const Duration(minutes: 25),
      ).start(now);
      final restored = FocusSession.fromJson(original.toJson());
      expect(restored.isComplete(now.add(const Duration(hours: 1))), isTrue);
      expect(restored.deadline, original.deadline);
    },
  );
  test('paused timer remains frozen after restart', () {
    final original = FocusSession.idle(
      const Duration(minutes: 25),
    ).start(now).pause(now.add(const Duration(minutes: 5)));
    expect(
      FocusSession.fromJson(
        original.toJson(),
      ).remaining(now.add(const Duration(hours: 1))),
      const Duration(minutes: 20),
    );
  });
  test('invalid snapshot is rejected', () {
    expect(
      () => FocusSession.fromJson({'durationMs': 1000, 'remainingMs': 2000}),
      throwsFormatException,
    );
  });
}
