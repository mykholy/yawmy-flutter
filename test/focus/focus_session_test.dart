import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/features/focus/domain/focus_session.dart';

void main() {
  final now = DateTime.utc(2026, 12, 8);
  const duration = Duration(minutes: 25);

  test('rejects zero duration', () {
    expect(() => FocusSession.idle(Duration.zero), throwsArgumentError);
  });
  test('idle starts with full duration', () {
    expect(FocusSession.idle(duration).remaining(now), duration);
  });
  test('elapsed time accounts for background gaps', () {
    final session = FocusSession.idle(duration).start(now);
    expect(
      session.remaining(now.add(const Duration(minutes: 5))),
      const Duration(minutes: 20),
    );
  });
  test('pause freezes remaining time and resume preserves it', () {
    final paused = FocusSession.idle(
      duration,
    ).start(now).pause(now.add(const Duration(minutes: 5)));
    final later = now.add(const Duration(hours: 1));
    expect(paused.remaining(later), const Duration(minutes: 20));
    expect(
      paused.start(later).remaining(later.add(const Duration(minutes: 1))),
      const Duration(minutes: 19),
    );
  });
  test('completion never goes negative', () {
    final session = FocusSession.idle(duration).start(now);
    expect(session.remaining(now.add(const Duration(hours: 1))), Duration.zero);
    expect(session.isComplete(now.add(duration)), isTrue);
  });
  test('reset restores the original duration', () {
    expect(
      FocusSession.idle(duration).start(now).reset().remaining(now),
      duration,
    );
  });
}
