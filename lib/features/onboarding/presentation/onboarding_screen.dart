import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/yawmy_theme.dart';
import '../../settings/presentation/preferences_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _index = 0;
  bool _saving = false;
  static const _slides = [
    (Icons.checklist_rounded, 'يومك على مزاجك', 'رتب مهامك في مكان واحد، وابدأ باللي مهم.'),
    (Icons.timer_outlined, 'ركز على اللي بتحبه', 'خصص وقت للتركيز ووقت للراحة، من غير ضغط.'),
    (Icons.auto_graph_rounded, 'كل خطوة بتفرق', 'تابع إنجازاتك واحتفل بالتقدم، مهما كان بسيط.'),
  ];

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(preferencesProvider.notifier).savePreferences(onboardingComplete: true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('حصلت مشكلة في الحفظ، جرب تاني')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final motion = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 280);
    final slide = _slides[_index];
    return Scaffold(body: SafeArea(child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: LayoutBuilder(builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: (constraints.maxHeight - 48).clamp(0.0, double.infinity)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center, children: [
              Row(children: [
                Text('يومي', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const Spacer(),
                TextButton(onPressed: _saving ? null : _finish, child: const Text('تخطي')),
              ]),
              const SizedBox(height: 32),
              AnimatedSwitcher(duration: motion, child: Column(
                key: ValueKey(_index), children: [
                  Container(width: 188, height: 188, decoration: BoxDecoration(
                    color: YawmyTheme.forest, borderRadius: BorderRadius.circular(56)),
                    child: Icon(slide.$1, size: 90, color: YawmyTheme.lime)),
                  const SizedBox(height: 32),
                  Text(slide.$2, textAlign: TextAlign.center, style: theme.textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  Text(slide.$3, textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
                ],
              )),
              const SizedBox(height: 32),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var i = 0; i < _slides.length; i++)
                  AnimatedContainer(duration: motion, width: i == _index ? 28 : 8, height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(color: i == _index ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(8))),
              ]),
              const SizedBox(height: 32),
              FilledButton(onPressed: _saving ? null : () {
                if (_index == _slides.length - 1) {
                  _finish();
                } else {
                  setState(() => _index++);
                }
              }, style: FilledButton.styleFrom(minimumSize: const Size(0, 54)),
                child: Text(_index == _slides.length - 1 ? 'يلا نبدأ' : 'التالي')),
              if (_index > 0) TextButton(onPressed: _saving ? null : () => setState(() => _index--),
                child: const Text('السابق')),
            ],
          ),
        ),
      )),
    ))));
  }
}
