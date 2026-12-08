class FocusRecord {
  FocusRecord({
    required this.id,
    required this.completedAt,
    required this.minutes,
  }) {
    if (id.isEmpty || minutes <= 0) throw ArgumentError('Invalid focus record');
  }
  final String id;
  final DateTime completedAt;
  final int minutes;

  Map<String, Object?> toJson() => {
    'id': id,
    'completedAt': completedAt.toIso8601String(),
    'minutes': minutes,
  };
  factory FocusRecord.fromJson(Map<String, Object?> json) => FocusRecord(
    id: json['id'] as String,
    completedAt: DateTime.parse(json['completedAt'] as String),
    minutes: json['minutes'] as int,
  );
}

int weeklyFocusMinutes(Iterable<FocusRecord> records, DateTime now) {
  final local = now.toLocal();
  final start = DateTime(
    local.year,
    local.month,
    local.day - ((local.weekday + 1) % 7),
  );
  final end = DateTime(start.year, start.month, start.day + 7);
  return records
      .where(
        (record) =>
            !record.completedAt.isBefore(start) &&
            record.completedAt.isBefore(end),
      )
      .fold(0, (sum, record) => sum + record.minutes);
}

abstract interface class FocusHistoryRepository {
  Future<List<FocusRecord>> load();
  Future<void> save(List<FocusRecord> records);
}
