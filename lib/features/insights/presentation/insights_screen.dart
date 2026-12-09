import 'package:flutter/material.dart';
import '../../../core/widgets/status_panel.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../l10n/yawmy_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/yawmy_theme.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/presentation/task_controller.dart';
import '../domain/task_insights.dart';
import '../../focus/domain/focus_record.dart';
import '../../focus/presentation/focus_history_controller.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});
  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  String _query = '';
  String? _category;
  TaskPriority? _priority;
  bool? _completed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(tasksProvider);
    final focus = ref.watch(focusHistoryProvider);
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: state.when(
            loading:
                () => const LoadingSkeleton(layout: SkeletonLayout.insights),
            error:
                (_, __) => StatusPanel(
                  icon: Icons.cloud_off_outlined,
                  title: context.yawmy.loadTasksError,
                  description: context.yawmy.loadDataHint,
                  actionLabel: context.yawmy.retry,
                  onAction: () => ref.invalidate(tasksProvider),
                  isError: true,
                ),
            data: (tasks) {
              final insights = WeeklyInsights(
                tasks,
                ref.watch(clockProvider)(),
              );
              final counts = insights.dailyCompletions;
              final max = counts.fold<int>(1, (a, b) => a > b ? a : b);
              final matches = searchTasks(
                tasks,
                query: _query,
                category: _category,
                priority: _priority,
                completed: _completed,
              );
              final duration =
                  MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 400);
              return ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    context.yawmy.insightsTitle,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.yawmy.insightsSubtitle,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: YawmyTheme.forest,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.yawmy.tasksCompleted,
                          style: TextStyle(color: YawmyTheme.lime),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${insights.completed}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 42,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          context.yawmy.scheduled(
                            (insights.scheduled.progress * 100).round(),
                          ),
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (var i = 0; i < 7; i++)
                              Expanded(
                                child: Semantics(
                                  label: context.yawmy.completedCount(
                                    counts[i],
                                  ),
                                  child: Column(
                                    children: [
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          '${counts[i]}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      AnimatedContainer(
                                        duration: duration,
                                        width: 14,
                                        height: 5 + 78 * counts[i] / max,
                                        decoration: BoxDecoration(
                                          color: YawmyTheme.lime,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          MaterialLocalizations.of(
                                            context,
                                          ).narrowWeekdays[insights
                                                  .dateAt(i)
                                                  .weekday %
                                              7],
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  focus.when(
                    loading: () => const LinearProgressIndicator(),
                    error:
                        (_, __) => TextButton(
                          onPressed: () => ref.invalidate(focusHistoryProvider),
                          child: Text(context.yawmy.retryFocusHistory),
                        ),
                    data:
                        (records) => Card(
                          child: ListTile(
                            leading: const Icon(Icons.timer_outlined),
                            title: Text(context.yawmy.weeklyFocus),
                            subtitle: Text(
                              context.yawmy.minutes(
                                weeklyFocusMinutes(
                                  records,
                                  ref.watch(clockProvider)(),
                                ),
                              ),
                            ),
                          ),
                        ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    context.yawmy.allTasks,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: context.yawmy.searchTasks,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilterChip(
                        label: Text(context.yawmy.highPriorityFilter),
                        selected: _priority != null,
                        onSelected:
                            (value) => setState(
                              () =>
                                  _priority = value ? TaskPriority.high : null,
                            ),
                      ),
                      FilterChip(
                        label: Text(context.yawmy.completedFilter),
                        selected: _completed == true,
                        onSelected:
                            (value) => setState(
                              () => _completed = value ? true : null,
                            ),
                      ),
                      FilterChip(
                        label: Text(context.yawmy.pendingFilter),
                        selected: _completed == false,
                        onSelected:
                            (value) => setState(
                              () => _completed = value ? false : null,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: _category ?? 'all',
                    decoration: InputDecoration(
                      labelText: context.yawmy.category,
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'all',
                        child: Text(context.yawmy.all),
                      ),
                      DropdownMenuItem(
                        value: 'work',
                        child: Text(context.yawmy.categoryWork),
                      ),
                      DropdownMenuItem(
                        value: 'study',
                        child: Text(context.yawmy.categoryStudy),
                      ),
                      DropdownMenuItem(
                        value: 'health',
                        child: Text(context.yawmy.categoryHealth),
                      ),
                      DropdownMenuItem(
                        value: 'personal',
                        child: Text(context.yawmy.categoryPersonal),
                      ),
                    ],
                    onChanged:
                        (value) => setState(
                          () => _category = value == 'all' ? null : value,
                        ),
                  ),
                  const SizedBox(height: 16),
                  if (matches.isEmpty)
                    StatusPanel(
                      icon: Icons.search_off_rounded,
                      title: context.yawmy.noResults,
                      description: context.yawmy.emptySearchHint,
                    ),
                  for (final task in matches)
                    Card(
                      child: ListTile(
                        leading: Icon(
                          task.isCompleted
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                        ),
                        title: Text(task.title),
                        subtitle: Text(
                          MaterialLocalizations.of(
                            context,
                          ).formatMediumDate(task.dueDate ?? task.createdAt),
                        ),
                        trailing:
                            task.priority == TaskPriority.high
                                ? const Icon(Icons.flag_outlined)
                                : null,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
