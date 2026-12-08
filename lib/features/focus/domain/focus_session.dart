/// Immutable focus timer. The deadline is the source of truth, not UI ticks.
class FocusSession {
  const FocusSession._(this.duration, this.remainingWhenPaused, this.deadline);

  factory FocusSession.idle(Duration duration) {
    if (duration <= Duration.zero) throw ArgumentError.value(duration);
    return FocusSession._(duration, duration, null);
  }

  final Duration duration;
  final Duration remainingWhenPaused;
  final DateTime? deadline;

  Duration remaining(DateTime now) {
    final end = deadline;
    if (end == null) return remainingWhenPaused;
    final left = end.difference(now);
    if (left <= Duration.zero) return Duration.zero;
    return left > duration ? duration : left;
  }

  bool isRunning(DateTime now) => deadline != null && remaining(now) > Duration.zero;
  bool isComplete(DateTime now) => remaining(now) == Duration.zero;

  FocusSession start(DateTime now) {
    if (isRunning(now) || isComplete(now)) return this;
    return FocusSession._(duration, remainingWhenPaused,
        now.add(remainingWhenPaused));
  }

  FocusSession pause(DateTime now) =>
      FocusSession._(duration, remaining(now), null);

  FocusSession reset() => FocusSession.idle(duration);
}
