enum RepeatFrequency { daily, weekly }

/// Local calendar recurrence preserves wall-clock hour across DST changes.
class RecurrenceRule {
  RecurrenceRule({required this.frequency, this.interval = 1}) {
    if (interval < 1 || interval > 365) throw ArgumentError.value(interval);
  }
  final RepeatFrequency frequency;
  final int interval;

  DateTime nextAfter(DateTime previous) {
    final days = interval * (frequency == RepeatFrequency.weekly ? 7 : 1);
    return previous.isUtc
        ? DateTime.utc(
          previous.year,
          previous.month,
          previous.day + days,
          previous.hour,
          previous.minute,
          previous.second,
          previous.millisecond,
          previous.microsecond,
        )
        : DateTime(
          previous.year,
          previous.month,
          previous.day + days,
          previous.hour,
          previous.minute,
          previous.second,
          previous.millisecond,
          previous.microsecond,
        );
  }

  String occurrenceId(String seriesId, DateTime date) =>
      '$seriesId:${date.toUtc().microsecondsSinceEpoch}';
}
