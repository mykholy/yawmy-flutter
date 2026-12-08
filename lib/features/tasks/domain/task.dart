import 'recurrence.dart';

enum TaskPriority { low, normal, high }

class Task {
  Task({
    required this.id,
    required String title,
    required this.createdAt,
    this.dueDate,
    this.completedAt,
    this.priority = TaskPriority.normal,
    this.category = 'personal',
    this.repeat,
    this.seriesId,
    this.reminderAt,
  }) : title = title.trim() {
    if (id.trim().isEmpty || this.title.isEmpty || this.title.length > 120) {
      throw ArgumentError('Invalid task identity or title');
    }
  }

  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime? dueDate;
  final DateTime? completedAt;
  final TaskPriority priority;
  final String category;
  final RepeatFrequency? repeat;
  final String? seriesId;
  final DateTime? reminderAt;

  bool get isCompleted => completedAt != null;

  Task toggle(DateTime now) => Task(
    id: id,
    title: title,
    createdAt: createdAt,
    dueDate: dueDate,
    completedAt: isCompleted ? null : now,
    priority: priority,
    category: category,
    repeat: repeat,
    seriesId: seriesId,
    reminderAt: reminderAt,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'createdAt': createdAt.toIso8601String(),
    'dueDate': dueDate?.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
    'priority': priority.name,
    'category': category,
    'repeat': repeat?.name,
    'seriesId': seriesId,
    'reminderAt': reminderAt?.toUtc().toIso8601String(),
  };

  factory Task.fromJson(Map<String, Object?> json) => Task(
    id: json['id'] as String,
    title: json['title'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    dueDate: _date(json['dueDate']),
    completedAt: _date(json['completedAt']),
    priority: TaskPriority.values.byName(json['priority'] as String),
    category: json['category'] as String,
    repeat:
        json['repeat'] == null
            ? null
            : RepeatFrequency.values.byName(json['repeat'] as String),
    seriesId: json['seriesId'] as String?,
    reminderAt: _date(json['reminderAt']),
  );

  static DateTime? _date(Object? value) =>
      value == null ? null : DateTime.parse(value as String);
}
