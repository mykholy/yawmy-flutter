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
  const TaskEditor({required this.date, this.task, this.onSave, super.key});
  final DateTime date;
  final Task? task;
  final Future<void> Function(TaskDraft)? onSave;

  @override
  State<TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<TaskEditor> {
  final _form = GlobalKey<FormState>();
  final _titleField = GlobalKey<FormFieldState<String>>();
  final _titleFocus = FocusNode();
  late final TextEditingController _title;
  late TaskPriority _priority;
  late String _category;
  late DateTime _date;
  RepeatFrequency? _repeat;
  TimeOfDay? _reminderTime;
  bool _saving = false;
  bool _saveFailed = false;
  bool _invalidReminder = false;
  bool _submitted = false;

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
    if (const bool.fromEnvironment('YAWMY_VISUAL_PREVIEW') &&
        Uri.base.queryParameters['previewTab'] == 'validation') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _submit();
      });
    }
  }

  @override
  void dispose() {
    _titleFocus.dispose();
    _title.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    final at = _reminderAt;
    setState(() {
      _submitted = true;
      _saveFailed = false;
      _invalidReminder =
          _supportsReminder && at != null && !at.isAfter(DateTime.now());
    });
    final valid = _form.currentState?.validate() ?? false;
    if (!valid) {
      _titleFocus.requestFocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final fieldContext = _titleField.currentContext;
        if (!mounted || fieldContext == null) return;
        Scrollable.ensureVisible(fieldContext, alignment: 0.1);
      });
      return;
    }
    if (_invalidReminder) return;
    final draft = TaskDraft(
      _title.text.trim(),
      _priority,
      _category,
      _date,
      _repeat,
      _supportsReminder ? at : widget.task?.reminderAt,
    );
    final save = widget.onSave;
    if (save == null) {
      Navigator.pop(context, draft);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await save(draft);
      if (!mounted) return;
      setState(() => _saving = false);
      Navigator.pop(context, draft);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveFailed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: !_saving,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: _form,
          autovalidateMode:
              _submitted
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      widget.task == null
                          ? Icons.add_task_rounded
                          : Icons.edit_note_rounded,
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.task == null
                          ? context.yawmy.newTask
                          : context.yawmy.editTask,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed:
                        _saving ? null : () => Navigator.maybePop(context),
                    tooltip:
                        MaterialLocalizations.of(context).closeButtonTooltip,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: _titleField,
                focusNode: _titleFocus,
                controller: _title,
                autofocus: true,
                enabled: !_saving,
                textInputAction: TextInputAction.done,
                maxLength: 120,
                decoration: InputDecoration(
                  labelText: context.yawmy.taskName,
                  prefixIcon: const Icon(Icons.edit_note_rounded),
                ),
                validator: (value) {
                  final title = (value ?? '').trim();
                  if (title.isEmpty) return context.yawmy.taskNameRequired;
                  if (title.length > 120) return context.yawmy.taskNameTooLong;
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                isExpanded: true,
                value: _category,
                decoration: InputDecoration(
                  labelText: context.yawmy.category,
                  prefixIcon: const Icon(Icons.category_outlined),
                ),
                items:
                    ['personal', 'work', 'study', 'health']
                        .map(
                          (category) => DropdownMenuItem(
                            value: category,
                            child: Text(categoryLabel(context, category)),
                          ),
                        )
                        .toList(),
                onChanged:
                    _saving
                        ? null
                        : (value) {
                          if (value != null) setState(() => _category = value);
                        },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<TaskPriority>(
                isExpanded: true,
                value: _priority,
                decoration: InputDecoration(
                  labelText: context.yawmy.priority,
                  prefixIcon: const Icon(Icons.flag_outlined),
                ),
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
                onChanged:
                    _saving
                        ? null
                        : (value) {
                          if (value != null) setState(() => _priority = value);
                        },
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed:
                    _saving
                        ? null
                        : () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: _date,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (mounted && date != null) {
                            setState(() {
                              _date = date;
                              _invalidReminder = false;
                            });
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
                decoration: InputDecoration(
                  labelText: context.yawmy.repeat,
                  prefixIcon: const Icon(Icons.repeat_rounded),
                ),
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
                    _saving
                        ? null
                        : (value) => setState(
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
                  onPressed:
                      _saving
                          ? null
                          : () async {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: _reminderTime ?? TimeOfDay.now(),
                            );
                            if (mounted && time != null) {
                              setState(() {
                                _reminderTime = time;
                                _invalidReminder = false;
                              });
                            }
                          },
                  icon: const Icon(Icons.notifications_outlined),
                  label: Text(
                    _reminderTime?.format(context) ?? context.yawmy.setReminder,
                  ),
                ),
                if (_reminderTime != null)
                  TextButton(
                    onPressed:
                        _saving
                            ? null
                            : () => setState(() {
                              _reminderTime = null;
                              _invalidReminder = false;
                            }),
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
              if (_invalidReminder)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    context.yawmy.reminderFuture,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              if (_saveFailed)
                Semantics(
                  liveRegion: true,
                  child: Container(
                    margin: const EdgeInsets.only(top: 16),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          color: theme.colorScheme.onErrorContainer,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            context.yawmy.taskDraftSaveFailed,
                            style: TextStyle(
                              color: theme.colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _saving ? null : _submit,
                icon:
                    _saving
                        ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : const Icon(Icons.check_rounded),
                label: Text(
                  _saving ? context.yawmy.savingTask : context.yawmy.saveTask,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
