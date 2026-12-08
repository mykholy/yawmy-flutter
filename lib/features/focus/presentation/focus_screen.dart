import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/theme/yawmy_theme.dart';
import '../domain/focus_session.dart';

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  FocusSession _session = FocusSession.idle(const Duration(minutes: 25));
  Timer? _ticker;
  bool _break = false;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _session.deadline != null && !_session.isComplete(DateTime.now())) {
        setState(() {});
      } else if (mounted && _session.deadline != null) {
        setState(() => _session = _session.pause(DateTime.now()));
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _mode(bool value) => setState(() {
    _break = value;
    _session = FocusSession.idle(Duration(minutes: value ? 5 : 25));
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final seconds = (_session.remaining(now).inMilliseconds / 1000).ceil();
    final total = _session.duration.inSeconds;
    final time = '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
    final running = _session.isRunning(now);
    final complete = _session.isComplete(now);
    return Scaffold(
      backgroundColor: YawmyTheme.forest,
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            const Text('وقت التركيز', style: TextStyle(color: Colors.white,
              fontSize: 32, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('سيب المشتتات، وكل دقيقة بتفرق.',
              style: TextStyle(color: Color(0xFFC5D9CD), fontSize: 16)),
            const SizedBox(height: 32),
            Center(child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('تركيز')),
                ButtonSegment(value: true, label: Text('استراحة')),
              ],
              selected: {_break}, onSelectionChanged: running ? null : (values) => _mode(values.single),
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith((states) =>
                  states.contains(WidgetState.selected) ? YawmyTheme.lime : YawmyTheme.forest),
                foregroundColor: WidgetStateProperty.resolveWith((states) =>
                  states.contains(WidgetState.selected) ? YawmyTheme.forest : Colors.white),
              ),
            )),
            const SizedBox(height: 28),
            Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 260), child: AspectRatio(aspectRatio: 1, child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(child: CircularProgressIndicator(
                  value: seconds / total, strokeWidth: 9, strokeCap: StrokeCap.round,
                  color: YawmyTheme.lime, backgroundColor: const Color(0xFF426A5E))),
                Padding(padding: const EdgeInsets.all(32), child: Column(
                  mainAxisSize: MainAxisSize.min, children: [
                    FittedBox(fit: BoxFit.scaleDown, child: Text(time, textDirection: TextDirection.ltr,
                      style: const TextStyle(color: Colors.white, fontSize: 48,
                        fontWeight: FontWeight.w700, fontFamily: 'Manrope'))),
                    const SizedBox(height: 8),
                    Text(complete ? 'عاش! خلصت الجلسة' : 'دقيقة تركيز', textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFFC5D9CD))),
                  ],
                )),
              ],
            )))),
            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: YawmyTheme.lime,
                foregroundColor: YawmyTheme.forest, minimumSize: const Size(0, 54)),
              onPressed: () => setState(() {
                _session = complete ? _session.reset().start(now) :
                    running ? _session.pause(now) : _session.start(now);
              }),
              child: Text(running ? 'وقف مؤقت' : complete ? 'ابدأ تاني' : 'ابدأ التركيز')),
            const SizedBox(height: 12),
            TextButton(onPressed: () => setState(() => _session = _session.reset()),
              child: const Text('إعادة ضبط', style: TextStyle(color: Colors.white))),
          ],
        ),
      ))),
    );
  }
}
