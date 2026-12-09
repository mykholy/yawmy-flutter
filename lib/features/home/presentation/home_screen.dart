import 'package:flutter/material.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../core/widgets/status_panel.dart';
import '../../../l10n/yawmy_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/yawmy_theme.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/domain/task_summary.dart';
import '../../tasks/presentation/task_controller.dart';
import 'widgets/task_editor.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  DateTime? _selected;
  bool _showCompleted = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (const bool.fromEnvironment('YAWMY_VISUAL_PREVIEW') &&
        const [
          'editor',
          'validation',
        ].contains(Uri.base.queryParameters['previewTab'])) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          await ref.read(tasksProvider.future);
          if (mounted) await _editor(ref.read(clockProvider)());
        } catch (_) {
          // The normal error state remains visible if task loading fails.
        }
      });
    }
  }

  Future<void> _perform(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      if (mounted && ref.read(reminderWarningProvider)) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.yawmy.reminderFailed)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.yawmy.saveError)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editor(DateTime date, [Task? task]) async {
    if (_busy) return;
    final controller = ref.read(tasksProvider.notifier);
    final saved = await showModalBottomSheet<TaskDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      isDismissible: false,
      enableDrag: false,
      builder:
          (_) => TaskEditor(
            date: date,
            task: task,
            onSave:
                (draft) =>
                    task == null
                        ? controller.add(
                          draft.title,
                          priority: draft.priority,
                          category: draft.category,
                          dueDate: draft.date,
                          repeat: draft.repeat,
                          reminderAt: draft.reminderAt,
                        )
                        : controller.edit(
                          Task(
                            id: task.id,
                            title: draft.title,
                            createdAt: task.createdAt,
                            completedAt: task.completedAt,
                            priority: draft.priority,
                            category: draft.category,
                            dueDate: draft.date,
                            repeat: draft.repeat,
                            seriesId: task.seriesId,
                            reminderAt: draft.reminderAt,
                          ),
                        ),
          ),
    );
    if (saved != null && mounted && ref.read(reminderWarningProvider)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.yawmy.reminderFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tasksProvider);
    final now = ref.watch(clockProvider)();
    final selected = _selected ?? now;
    final theme = Theme.of(context);
    return Scaffold(
      bottomNavigationBar: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: FilledButton.icon(
                key: const ValueKey('quick-add-task'),
                onPressed:
                    state.hasValue && !_busy ? () => _editor(selected) : null,
                style: FilledButton.styleFrom(
                  backgroundColor: YawmyTheme.forest,
                  foregroundColor: YawmyTheme.lime,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                icon: const Icon(Icons.add_rounded),
                label: Text(context.yawmy.newTask),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: state.when(
              loading:
                  () => const LoadingSkeleton(layout: SkeletonLayout.dashboard),
              error:
                  (_, __) => Center(
                    child: SingleChildScrollView(
                      child: StatusPanel(
                        icon: Icons.cloud_off_outlined,
                        title: context.yawmy.loadTasksError,
                        description: context.yawmy.loadDataHint,
                        actionLabel: context.yawmy.retry,
                        onAction: () => ref.invalidate(tasksProvider),
                        isError: true,
                      ),
                    ),
                  ),
              data: (tasks) {
                final daily =
                    tasks
                        .where(
                          (task) =>
                              sameDay(task.dueDate ?? task.createdAt, selected),
                        )
                        .toList();
                final summary = TaskSummary.fromTasks(daily);
                final visible =
                    daily
                        .where((task) => _showCompleted || !task.isCompleted)
                        .toList();
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  children: [
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            'assets/branding/yawmy-mark.png',
                            width: 46,
                            height: 46,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            context.yawmy.appName,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: context.yawmy.chooseDay,
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: selected,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (mounted && picked != null) {
                              setState(() => _selected = picked);
                            }
                          },
                          icon: const Icon(Icons.calendar_month_outlined),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text(
                      context.yawmy.homeHeadline,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.yawmy.homeSubtitle,
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 18),
                    _ProgressCard(summary: summary),
                    const SizedBox(height: 24),
                    Text(
                      context.yawmy.yourWeek,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 76,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: 7,
                        separatorBuilder: (_, __) => const SizedBox(width: 2),
                        itemBuilder: (context, index) {
                          final start = DateTime(
                            selected.year,
                            selected.month,
                            selected.day - ((selected.weekday + 1) % 7),
                          );
                          final date = DateTime(
                            start.year,
                            start.month,
                            start.day + index,
                          );
                          final active = sameDay(date, selected);
                          return Semantics(
                            selected: active,
                            button: true,
                            label: MaterialLocalizations.of(
                              context,
                            ).formatFullDate(date),
                            child: Material(
                              color:
                                  active
                                      ? YawmyTheme.forest
                                      : theme.colorScheme.surfaceContainerLow,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(
                                  color:
                                      active
                                          ? YawmyTheme.forest
                                          : theme.colorScheme.outlineVariant,
                                ),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () => setState(() => _selected = date),
                                child: SizedBox(
                                  width: 48,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        MaterialLocalizations.of(
                                          context,
                                        ).narrowWeekdays[date.weekday % 7],
                                        style: TextStyle(
                                          color:
                                              active
                                                  ? YawmyTheme.lime
                                                  : theme
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        MaterialLocalizations.of(
                                          context,
                                        ).formatDecimal(date.day),
                                        style: TextStyle(
                                          color:
                                              active
                                                  ? Colors.white
                                                  : theme.colorScheme.onSurface,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.yawmy.yourTasks,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        FilterChip(
                          label: Text(context.yawmy.showCompleted),
                          selected: _showCompleted,
                          onSelected: (v) => setState(() => _showCompleted = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (visible.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 34),
                        child: Column(
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 48,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(height: 12),
                            Text(context.yawmy.emptyTasks),
                          ],
                        ),
                      ),
                    for (final task in visible)
                      Padding(
                        key: ValueKey(task.id),
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _TaskTile(
                          task: task,
                          enabled: !_busy,
                          onToggle:
                              () => _perform(
                                () => ref
                                    .read(tasksProvider.notifier)
                                    .toggle(task.id),
                              ),
                          onEdit: () => _editor(selected, task),
                          onDelete:
                              () => _perform(() async {
                                await ref
                                    .read(tasksProvider.notifier)
                                    .delete(task.id);
                                if (!mounted) return;
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      this.context.yawmy.taskDeleted,
                                    ),
                                    action: SnackBarAction(
                                      label: this.context.yawmy.undo,
                                      onPressed: () {
                                        _perform(
                                          () => ref
                                              .read(tasksProvider.notifier)
                                              .restore(task),
                                        );
                                      },
                                    ),
                                  ),
                                );
                              }),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.summary});
  final TaskSummary summary;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF24594B), YawmyTheme.forest],
        ),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.yawmy.todayProgress,
                  style: TextStyle(color: YawmyTheme.lime),
                ),
                const SizedBox(height: 10),
                Text(
                  context.yawmy.progress(summary.completed, summary.total),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.yawmy.progressSubtitle,
                  style: TextStyle(color: Color(0xFFC5D9CD)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          TweenAnimationBuilder<double>(
            tween: Tween(end: summary.progress),
            duration:
                reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 550),
            curve: Curves.easeOutCubic,
            builder:
                (context, value, _) => SizedBox.square(
                  dimension: 82,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: value,
                          strokeWidth: 7,
                          strokeCap: StrokeCap.round,
                          color: YawmyTheme.lime,
                          backgroundColor: const Color(0xFF426A5E),
                        ),
                      ),
                      Text(
                        '${(value * 100).round()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.task,
    required this.enabled,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });
  final Task task;
  final bool enabled;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedContainer(
      duration:
          reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        color:
            task.isCompleted
                ? theme.colorScheme.secondaryContainer
                : theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: ListTile(
        contentPadding: const EdgeInsetsDirectional.fromSTEB(12, 4, 8, 4),
        leading: Checkbox(
          value: task.isCompleted,
          semanticLabel:
              task.isCompleted
                  ? context.yawmy.reopenTask(task.title)
                  : context.yawmy.completeTask(task.title),
          onChanged: enabled ? (_) => onToggle() : null,
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _TaskTag(
              icon: switch (task.category) {
                'work' => Icons.work_outline_rounded,
                'study' => Icons.menu_book_rounded,
                'health' => Icons.favorite_border_rounded,
                _ => Icons.person_outline_rounded,
              },
              label: categoryLabel(context, task.category),
            ),
            if (task.reminderAt != null)
              Icon(
                Icons.notifications_outlined,
                size: 16,
                semanticLabel: context.yawmy.setReminder,
              ),
            if (task.repeat != null)
              Icon(
                Icons.repeat_rounded,
                size: 16,
                semanticLabel: context.yawmy.recurringTask,
              ),
            if (task.priority == TaskPriority.high)
              _TaskTag(
                icon: Icons.flag_rounded,
                label: context.yawmy.highPriority,
                urgent: true,
              ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_horiz_rounded),
          tooltip: context.yawmy.taskActions(task.title),
          enabled: enabled,
          onSelected: (value) => value == 'edit' ? onEdit() : onDelete(),
          itemBuilder:
              (_) => [
                PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.edit_outlined),
                    title: Text(context.yawmy.edit),
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.delete_outline_rounded,
                      color: theme.colorScheme.error,
                    ),
                    title: Text(
                      context.yawmy.delete,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                ),
              ],
        ),
      ),
    );
  }
}

class _TaskTag extends StatelessWidget {
  const _TaskTag({
    required this.icon,
    required this.label,
    this.urgent = false,
  });

  final IconData icon;
  final String label;
  final bool urgent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground =
        urgent ? scheme.onErrorContainer : scheme.onSecondaryContainer;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: urgent ? scheme.errorContainer : scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Wrap(
          spacing: 5,
          runSpacing: 3,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Icon(icon, color: foreground, size: 14),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
