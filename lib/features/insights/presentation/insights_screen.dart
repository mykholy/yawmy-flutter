import 'package:flutter/material.dart';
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
    return SafeArea(child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: TextButton(
          onPressed: () => ref.invalidate(tasksProvider), child: Text(context.yawmy.message5))),
        data: (tasks) {
          final insights = WeeklyInsights(tasks, ref.watch(clockProvider)());
          final counts = insights.dailyCompletions;
          final max = counts.fold<int>(1, (a, b) => a > b ? a : b);
          final matches = searchTasks(tasks, query: _query, category: _category,
              priority: _priority, completed: _completed);
          final duration = MediaQuery.disableAnimationsOf(context)
              ? Duration.zero : const Duration(milliseconds: 400);
          return ListView(padding: const EdgeInsets.all(24), children: [
            Text(context.yawmy.message69, style: theme.textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(context.yawmy.message70, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 24),
            Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(
              color: YawmyTheme.forest, borderRadius: BorderRadius.circular(28)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.yawmy.message71, style: TextStyle(color: YawmyTheme.lime)),
                const SizedBox(height: 8),
                Text('${insights.completed}', style: const TextStyle(color: Colors.white,
                    fontSize: 42, fontWeight: FontWeight.w800)),
                Text(context.yawmy.scheduled((insights.scheduled.progress * 100).round()),
                    style: const TextStyle(color: Colors.white)),
                const SizedBox(height: 24),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(child: Semantics(label: context.yawmy.completedCount(counts[i]), child: Column(
                      children: [
                        FittedBox(fit: BoxFit.scaleDown, child: Text('${counts[i]}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
                        const SizedBox(height: 6),
                        AnimatedContainer(duration: duration,
                          width: 14, height: 5 + 78 * counts[i] / max,
                          decoration: BoxDecoration(color: YawmyTheme.lime,
                              borderRadius: BorderRadius.circular(8))),
                        const SizedBox(height: 8),
                        FittedBox(fit: BoxFit.scaleDown, child: Text(MaterialLocalizations.of(context).narrowWeekdays[insights.dateAt(i).weekday % 7],
                            style: const TextStyle(color: Colors.white))),
                      ],
                    ))),
                ]),
              ]),
            ),
            const SizedBox(height: 16),
            focus.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => TextButton(onPressed: () => ref.invalidate(focusHistoryProvider),
                child: Text(context.yawmy.message72)),
              data: (records) => Card(child: ListTile(
                leading: const Icon(Icons.timer_outlined),
                title: Text(context.yawmy.message73),
                subtitle: Text(context.yawmy.minutes(weeklyFocusMinutes(records, ref.watch(clockProvider)()))),
              )),
            ),
            const SizedBox(height: 28),
            Text(context.yawmy.message74, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: context.yawmy.message75)),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 4, children: [
              FilterChip(label: Text(context.yawmy.message76), selected: _priority != null,
                onSelected: (value) => setState(() => _priority = value ? TaskPriority.high : null)),
              FilterChip(label: Text(context.yawmy.message77), selected: _completed == true,
                onSelected: (value) => setState(() => _completed = value ? true : null)),
              FilterChip(label: Text(context.yawmy.message78), selected: _completed == false,
                onSelected: (value) => setState(() => _completed = value ? false : null)),
            ]),
            DropdownButtonFormField<String>(
              value: _category ?? 'all', decoration: InputDecoration(labelText: context.yawmy.message32),
              items: [
                DropdownMenuItem(value: 'all', child: Text(context.yawmy.message79)),
                DropdownMenuItem(value: 'work', child: Text(context.yawmy.message24)),
                DropdownMenuItem(value: 'study', child: Text(context.yawmy.message25)),
                DropdownMenuItem(value: 'health', child: Text(context.yawmy.message26)),
                DropdownMenuItem(value: 'personal', child: Text(context.yawmy.message27)),
              ],
              onChanged: (value) => setState(() => _category = value == 'all' ? null : value)),
            const SizedBox(height: 16),
            if (matches.isEmpty) const Center(child: Padding(padding: EdgeInsets.all(24),
                child: Text(context.yawmy.message80))),
            for (final task in matches) Card(child: ListTile(
              leading: Icon(task.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked),
              title: Text(task.title),
              subtitle: Text(MaterialLocalizations.of(context).formatMediumDate(task.dueDate ?? task.createdAt)),
              trailing: task.priority == TaskPriority.high ? const Icon(Icons.flag_outlined) : null,
            )),
          ]);
        },
      ),
    )));
  }
}
