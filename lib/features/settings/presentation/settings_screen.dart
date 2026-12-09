import 'package:flutter/material.dart';
import '../../../core/widgets/status_panel.dart';
import '../../../core/widgets/loading_skeleton.dart';
import '../../../l10n/yawmy_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/app_preferences.dart';
import 'preferences_controller.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});
  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _saving = false;

  Future<void> _save({AppAppearance? appearance, AppLanguage? language}) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(preferencesProvider.notifier)
          .savePreferences(appearance: appearance, language: language);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.yawmy.saveError)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(preferencesProvider);
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: state.when(
            loading:
                () => const LoadingSkeleton(layout: SkeletonLayout.settings),
            error:
                (_, __) => StatusPanel(
                  icon: Icons.cloud_off_outlined,
                  title: context.yawmy.loadDataError,
                  description: context.yawmy.loadDataHint,
                  actionLabel: context.yawmy.retry,
                  onAction: () => ref.invalidate(preferencesProvider),
                  isError: true,
                ),
            data:
                (preferences) => ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text(
                      context.yawmy.settingsTab,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.yawmy.settingsSubtitle,
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 24),
                    if (_saving) ...[
                      const LinearProgressIndicator(minHeight: 3),
                      const SizedBox(height: 12),
                    ],
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.yawmy.appearance,
                              style: theme.textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            for (final option in AppAppearance.values)
                              RadioListTile<AppAppearance>(
                                value: option,
                                groupValue: preferences.appearance,
                                secondary: Icon(switch (option) {
                                  AppAppearance.system =>
                                    Icons.devices_outlined,
                                  AppAppearance.light =>
                                    Icons.light_mode_outlined,
                                  AppAppearance.dark =>
                                    Icons.dark_mode_outlined,
                                }),
                                title: Text(switch (option) {
                                  AppAppearance.system =>
                                    context.yawmy.systemAppearance,
                                  AppAppearance.light =>
                                    context.yawmy.lightAppearance,
                                  AppAppearance.dark =>
                                    context.yawmy.darkAppearance,
                                }),
                                onChanged:
                                    _saving
                                        ? null
                                        : (value) {
                                          if (value != null)
                                            _save(appearance: value);
                                        },
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.yawmy.language,
                              style: theme.textTheme.titleLarge,
                            ),
                            for (final option in AppLanguage.values)
                              RadioListTile<AppLanguage>(
                                value: option,
                                groupValue: preferences.language,
                                secondary: const Icon(Icons.translate_rounded),
                                title: Text(
                                  option == AppLanguage.arabic
                                      ? 'العربية'
                                      : 'English',
                                ),
                                onChanged:
                                    _saving
                                        ? null
                                        : (value) {
                                          if (value != null)
                                            _save(language: value);
                                        },
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.lock_outline),
                        title: Text(context.yawmy.privacyTitle),
                        subtitle: Text(context.yawmy.privacySubtitle),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Center(child: Text('Yawmy · 0.1.0')),
                  ],
                ),
          ),
        ),
      ),
    );
  }
}
