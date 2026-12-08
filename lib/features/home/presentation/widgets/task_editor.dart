import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../../../../l10n/yawmy_strings.dart';
import '../../../tasks/domain/task.dart';
import '../../../tasks/domain/recurrence.dart';

String categoryLabel(BuildContext context, String category) =>
    switch (category) {
      'work' => context.yawmy.categoryWork,
      'study' => context.yawmy.categoryStudy,
      'health' => context.yawmy.categoryHealth,
      _ => context.yawmy.categoryPersonal,
    };

class TaskDraft {
  const TaskDraft(
    this.title,
    this.priority,
    this.category,
    this.date,
    this.repeat,
    this.reminderAt,
  );
  final String title;
  final TaskPriority priority;
  final String category;
  final DateTime date;
  final RepeatFrequency? repeat;
  final DateTime? reminderAt;
}

class TaskEditor extends StatefulWidget {
  const TaskEditor({required this.date, this.task, super.key});
  final DateTime date;
  final Task? task;

  @override
  State<TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<TaskEditor> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title;
  late TaskPriority _priority;
  late String _category;
  late DateTime _date;
  RepeatFrequency? _repeat;
  TimeOfDay? _reminderTime;

  bool get _supportsReminder =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  DateTime? get _reminderAt {
    final time = _reminderTime;
    return time == null
        ? null
        : DateTime(_date.year, _date.month, _date.day, time.hour, time.minute);
  }

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.task?.title ?? '');
    _priority = widget.task?.priority ?? TaskPriority.normal;
    _category = widget.task?.category ?? 'personal';
    _date = widget.task?.dueDate ?? widget.date;
    _repeat = widget.task?.repeat;
    final reminder = widget.task?.reminderAt;
    _reminderTime =
        reminder == null ? null : TimeOfDay.fromDateTime(reminder.toLocal());
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.task == null
                  ? context.yawmy.newTask
                  : context.yawmy.editTask,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              autofocus: true,
              maxLength: 120,
              decoration: InputDecoration(labelText: context.yawmy.taskName),
              validator:
                  (value) =>
                      (value ?? '').trim().isEmpty
                          ? context.yawmy.taskNameRequired
                          : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              isExpanded: true,
              value: _category,
              decoration: InputDecoration(labelText: context.yawmy.category),
              items:
                  ['personal', 'work', 'study', 'health']
                      .map(
                        (category) => DropdownMenuItem(
                          value: category,
                          child: Text(categoryLabel(context, category)),
                        ),
                      )
                      .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<TaskPriority>(
              isExpanded: true,
              value: _priority,
              decoration: InputDecoration(labelText: context.yawmy.priority),
              items: [
                DropdownMenuItem(
                  value: TaskPriority.low,
                  child: Text(context.yawmy.priorityLow),
                ),
                DropdownMenuItem(
                  value: TaskPriority.normal,
                  child: Text(context.yawmy.priorityNormal),
                ),
                DropdownMenuItem(
                  value: TaskPriority.high,
                  child: Text(context.yawmy.priorityHigh),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _priority = value);
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (mounted && date != null) {
                  setState(() => _date = date);
                }
              },
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(
                MaterialLocalizations.of(context).formatMediumDate(_date),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              isExpanded: true,
              value: _repeat?.name ?? 'none',
              decoration: InputDecoration(labelText: context.yawmy.repeat),
              items: [
                DropdownMenuItem(
                  value: 'none',
                  child: Text(context.yawmy.repeatNone),
                ),
                DropdownMenuItem(
                  value: 'daily',
                  child: Text(context.yawmy.repeatDaily),
                ),
                DropdownMenuItem(
                  value: 'weekly',
                  child: Text(context.yawmy.repeatWeekly),
                ),
              ],
              onChanged:
                  (value) => setState(
                    () =>
                        _repeat =
                            value == null || value == 'none'
                                ? null
                                : RepeatFrequency.values.byName(value),
                  ),
            ),
            const SizedBox(height: 12),
            if (_supportsReminder) ...[
              OutlinedButton.icon(
                onPressed: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: _reminderTime ?? TimeOfDay.now(),
                  );
                  if (mounted && time != null) {
                    setState(() => _reminderTime = time);
                  }
                },
                icon: const Icon(Icons.notifications_outlined),
                label: Text(
                  _reminderTime?.format(context) ?? context.yawmy.setReminder,
                ),
              ),
              if (_reminderTime != null)
                TextButton(
                  onPressed: () => setState(() => _reminderTime = null),
                  child: Text(context.yawmy.removeReminder),
                ),
              Text(
                context.yawmy.reminderHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ] else
              Text(
                context.yawmy.reminderUnsupported,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                if (_form.currentState?.validate() ?? false) {
                  final at = _reminderAt;
                  if (_supportsReminder &&
                      at != null &&
                      !at.isAfter(DateTime.now())) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(context.yawmy.reminderFuture)),
                    );
                    return;
                  }
                  Navigator.pop(
                    context,
                    TaskDraft(
                      _title.text.trim(),
                      _priority,
                      _category,
                      _date,
                      _repeat,
                      _supportsReminder ? at : widget.task?.reminderAt,
                    ),
                  );
                }
              },
              child: Text(context.yawmy.saveTask),
            ),
          ],
        ),
      ),
    );
  }
}
