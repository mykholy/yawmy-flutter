/// Immutable focus timer. The deadline is the source of truth, not UI ticks.
class FocusSession {
  const FocusSession._(this.duration, this.remainingWhenPaused, this.deadline);

  factory FocusSession.idle(Duration duration) {
    if (duration <= Duration.zero) throw ArgumentError.value(duration);
    return FocusSession._(duration, duration, null);
  }

  factory FocusSession.fromJson(Map<String, Object?> json) {
    final duration = Duration(milliseconds: json['durationMs'] as int);
    final remaining = Duration(milliseconds: json['remainingMs'] as int);
    if (duration <= Duration.zero ||
        remaining < Duration.zero ||
        remaining > duration) {
      throw const FormatException('Invalid focus timer snapshot');
    }
    final deadline = json['deadline'] as String?;
    return FocusSession._(
      duration,
      remaining,
      deadline == null ? null : DateTime.parse(deadline),
    );
  }

  Map<String, Object?> toJson() => {
    'durationMs': duration.inMilliseconds,
    'remainingMs': remainingWhenPaused.inMilliseconds,
    'deadline': deadline?.toUtc().toIso8601String(),
  };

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

  bool isRunning(DateTime now) =>
      deadline != null && remaining(now) > Duration.zero;
  bool isComplete(DateTime now) => remaining(now) == Duration.zero;

  FocusSession start(DateTime now) {
    if (isRunning(now) || isComplete(now)) return this;
    return FocusSession._(
      duration,
      remainingWhenPaused,
      now.add(remainingWhenPaused),
    );
  }

  FocusSession pause(DateTime now) =>
      FocusSession._(duration, remaining(now), null);

  FocusSession reset() => FocusSession.idle(duration);
}
