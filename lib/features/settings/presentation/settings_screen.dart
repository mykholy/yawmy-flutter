import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/app_preferences.dart';
import 'preferences_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(preferencesProvider);
    return SafeArea(child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: TextButton(
          onPressed: () => ref.invalidate(preferencesProvider),
          child: const Text('حاول تاني'))),
        data: (preferences) => ListView(padding: const EdgeInsets.all(24), children: [
          Text('الإعدادات', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('خلي يومي على مزاجك', style: theme.textTheme.bodyLarge),
          const SizedBox(height: 24),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('المظهر', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              for (final option in AppAppearance.values)
                RadioListTile<AppAppearance>(
                  value: option, groupValue: preferences.appearance,
                  title: Text(switch (option) {
                    AppAppearance.system => 'حسب الجهاز',
                    AppAppearance.light => 'فاتح',
                    AppAppearance.dark => 'داكن',
                  }),
                  onChanged: (value) async {
                    if (value == null) return;
                    try {
                      await ref.read(preferencesProvider.notifier).savePreferences(appearance: value);
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('حصلت مشكلة في الحفظ، جرب تاني')));
                      }
                    }
                  },
                ),
            ],
          ))),
          const SizedBox(height: 16),
          const Card(child: ListTile(leading: Icon(Icons.lock_outline),
            title: Text('خصوصيتك مهمة'), subtitle: Text('مهامك محفوظة على جهازك.'))),
          const SizedBox(height: 16),
          const Center(child: Text('Yawmy · 0.1.0')),
        ]),
      ),
    )));
  }
}
