import 'package:flutter/material.dart';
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
          onPressed: () => ref.invalidate(tasksProvider), child: const Text('حاول تاني'))),
        data: (tasks) {
          final insights = WeeklyInsights(tasks, ref.watch(clockProvider)());
          final counts = insights.dailyCompletions;
          final max = counts.fold<int>(1, (a, b) => a > b ? a : b);
          final matches = searchTasks(tasks, query: _query, category: _category,
              priority: _priority, completed: _completed);
          final duration = MediaQuery.disableAnimationsOf(context)
              ? Duration.zero : const Duration(milliseconds: 400);
          return ListView(padding: const EdgeInsets.all(24), children: [
            Text('إنجازاتك', style: theme.textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('شوف كل خطوة عملتها الأسبوع ده', style: theme.textTheme.bodyLarge),
            const SizedBox(height: 24),
            Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(
              color: YawmyTheme.forest, borderRadius: BorderRadius.circular(28)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('المهام اللي خلصتها', style: TextStyle(color: YawmyTheme.lime)),
                const SizedBox(height: 8),
                Text('${insights.completed}', style: const TextStyle(color: Colors.white,
                    fontSize: 42, fontWeight: FontWeight.w800)),
                Text('إنجاز المهام المجدولة: ${(insights.scheduled.progress * 100).round()}%',
                    style: const TextStyle(color: Colors.white)),
                const SizedBox(height: 24),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(child: Semantics(label: '${counts[i]} مهام مكتملة', child: Column(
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
                child: const Text('حاول تحميل جلسات التركيز تاني')),
              data: (records) => Card(child: ListTile(
                leading: const Icon(Icons.timer_outlined),
                title: const Text('تركيز الأسبوع'),
                subtitle: Text('${weeklyFocusMinutes(records, ref.watch(clockProvider)())} دقيقة'),
              )),
            ),
            const SizedBox(height: 28),
            Text('كل المهام', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'دور على مهمة')),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 4, children: [
              FilterChip(label: const Text('عالية الأولوية'), selected: _priority != null,
                onSelected: (value) => setState(() => _priority = value ? TaskPriority.high : null)),
              FilterChip(label: const Text('مكتملة'), selected: _completed == true,
                onSelected: (value) => setState(() => _completed = value ? true : null)),
              FilterChip(label: const Text('لسه'), selected: _completed == false,
                onSelected: (value) => setState(() => _completed = value ? false : null)),
            ]),
            DropdownButtonFormField<String>(
              value: _category ?? 'all', decoration: const InputDecoration(labelText: 'التصنيف'),
              items: const [
                DropdownMenuItem(value: 'all', child: Text('الكل')),
                DropdownMenuItem(value: 'work', child: Text('الشغل')),
                DropdownMenuItem(value: 'study', child: Text('الدراسة')),
                DropdownMenuItem(value: 'health', child: Text('الصحة')),
                DropdownMenuItem(value: 'personal', child: Text('شخصي')),
              ],
              onChanged: (value) => setState(() => _category = value == 'all' ? null : value)),
            const SizedBox(height: 16),
            if (matches.isEmpty) const Center(child: Padding(padding: EdgeInsets.all(24),
                child: Text('مفيش نتائج مطابقة'))),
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
