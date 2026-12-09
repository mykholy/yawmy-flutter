import 'package:flutter/material.dart';
import '../../../core/widgets/organic_artwork.dart';
import '../../../l10n/yawmy_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../settings/presentation/preferences_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _index = 0;
  bool _saving = false;
  List<(IconData, String, String)> _slides(BuildContext context) => [
    (
      Icons.checklist_rounded,
      context.yawmy.onboardPlanTitle,
      context.yawmy.onboardPlanSubtitle,
    ),
    (
      Icons.timer_outlined,
      context.yawmy.onboardFocusTitle,
      context.yawmy.onboardFocusSubtitle,
    ),
    (
      Icons.auto_graph_rounded,
      context.yawmy.onboardProgressTitle,
      context.yawmy.onboardProgressSubtitle,
    ),
  ];

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(preferencesProvider.notifier)
          .savePreferences(onboardingComplete: true);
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
    final motion =
        MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 280);
    final slides = _slides(context);
    final slide = slides[_index];
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: LayoutBuilder(
              builder:
                  (context, constraints) => SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - 48).clamp(
                          0.0,
                          double.infinity,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  'assets/branding/yawmy-mark.png',
                                  width: 44,
                                  height: 44,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                context.yawmy.appName,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: _saving ? null : _finish,
                                child: Text(context.yawmy.skip),
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),
                          AnimatedSwitcher(
                            duration: motion,
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder:
                                (child, animation) => FadeTransition(
                                  opacity: animation,
                                  child: ScaleTransition(
                                    scale: Tween<double>(
                                      begin: 0.96,
                                      end: 1,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                ),
                            child: Column(
                              key: ValueKey(_index),
                              children: [
                                OrganicArtwork(icon: slide.$1, variant: _index),
                                const SizedBox(height: 32),
                                Text(
                                  slide.$2,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.headlineMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  slide.$3,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 32),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (var i = 0; i < slides.length; i++)
                                AnimatedContainer(
                                  duration: motion,
                                  width: i == _index ? 28 : 8,
                                  height: 8,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        i == _index
                                            ? theme.colorScheme.primary
                                            : theme.colorScheme.outlineVariant,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 32),
                          FilledButton(
                            onPressed:
                                _saving
                                    ? null
                                    : () {
                                      if (_index == slides.length - 1) {
                                        _finish();
                                      } else {
                                        setState(() => _index++);
                                      }
                                    },
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 54),
                            ),
                            child: Text(
                              _index == slides.length - 1
                                  ? context.yawmy.getStarted
                                  : context.yawmy.next,
                            ),
                          ),
                          if (_index > 0)
                            TextButton(
                              onPressed:
                                  _saving
                                      ? null
                                      : () => setState(() => _index--),
                              child: Text(context.yawmy.back),
                            ),
                        ],
                      ),
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
