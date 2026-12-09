import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/widgets/organic_artwork.dart';
import '../../../l10n/yawmy_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/focus_record.dart';
import '../data/active_focus_store.dart';
import 'focus_history_controller.dart';
import '../../../core/theme/yawmy_theme.dart';
import '../domain/focus_session.dart';

final focusClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

class FocusScreen extends ConsumerStatefulWidget {
  const FocusScreen({super.key});

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen> {
  FocusSession _session = FocusSession.idle(const Duration(minutes: 25));
  Timer? _ticker;
  bool _break = false;
  FocusRecord? _unsaved;
  bool _saving = false;
  bool _ready = false;
  bool _changing = false;
  bool _loadFailed = false;

  DateTime _now() => ref.read(focusClockProvider)();

  Future<void> _restore() async {
    try {
      final saved = await ref.read(activeFocusStoreProvider).load();
      if (!mounted) return;
      setState(() {
        if (saved != null) {
          _session = saved;
          _break = saved.duration.inMinutes == 5;
        }
        _ready = true;
        _loadFailed = false;
      });
      _tick();
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  Future<void> _change(FocusSession next) async {
    if (!_ready || _changing || _unsaved != null) return;
    // A user action can arrive between the deadline and the periodic tick.
    // Settle an expired work session before permitting it to be overwritten.
    final now = _now();
    if (!_break && _session.deadline != null && _session.isComplete(now)) {
      _tick();
      return;
    }
    setState(() => _changing = true);
    try {
      await ref.read(activeFocusStoreProvider).save(next);
      if (mounted) {
        setState(() {
          _session = next;
          _break = next.duration.inMinutes == 5;
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.yawmy.saveError)));
      }
    } finally {
      if (mounted) setState(() => _changing = false);
    }
  }

  Future<void> _saveCompleted() async {
    final record = _unsaved;
    if (record == null || _saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(focusHistoryProvider.notifier).record(record);
      await ref.read(activeFocusStoreProvider).save(_session);
      if (mounted) setState(() => _unsaved = null);
    } catch (_) {
      // Retain the record for explicit retry rather than silently losing it.
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void initState() {
    super.initState();
    unawaited(_restore());
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted || !_ready || _changing || _session.deadline == null) return;
    final now = _now();
    if (!_session.isComplete(now)) {
      setState(() {});
      return;
    }
    final end = _session.deadline;
    if (!_break && end != null) {
      setState(() {
        _unsaved = FocusRecord(
          id: end.toUtc().microsecondsSinceEpoch.toString(),
          completedAt: end,
          minutes: _session.duration.inMinutes,
        );
        _session = _session.pause(now);
      });
      unawaited(_saveCompleted());
    } else {
      unawaited(_change(_session.pause(now)));
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _mode(bool value) =>
      _change(FocusSession.idle(Duration(minutes: value ? 5 : 25)));

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return Scaffold(
        body: Center(
          child:
              _loadFailed
                  ? TextButton(
                    onPressed: _restore,
                    child: Text(context.yawmy.retry),
                  )
                  : const CircularProgressIndicator(),
        ),
      );
    }
    final now = _now();
    final seconds = (_session.remaining(now).inMilliseconds / 1000).ceil();
    final total = _session.duration.inSeconds;
    final time =
        '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
    final running = _session.isRunning(now);
    final complete = _session.isComplete(now);
    return Scaffold(
      backgroundColor: YawmyTheme.forest,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 24),
                Text(
                  context.yawmy.focusTitle,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.yawmy.focusSubtitle,
                  style: TextStyle(color: Color(0xFFC5D9CD), fontSize: 16),
                ),
                const SizedBox(height: 32),
                Center(
                  child: SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(
                        value: false,
                        label: Text(context.yawmy.focusTab),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text(context.yawmy.breakMode),
                      ),
                    ],
                    selected: {_break},
                    onSelectionChanged:
                        running || _unsaved != null || _changing
                            ? null
                            : (values) => _mode(values.single),
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith(
                        (states) =>
                            states.contains(WidgetState.selected)
                                ? YawmyTheme.lime
                                : YawmyTheme.forest,
                      ),
                      foregroundColor: WidgetStateProperty.resolveWith(
                        (states) =>
                            states.contains(WidgetState.selected)
                                ? YawmyTheme.forest
                                : Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 260),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Positioned.fill(
                            child: ClipOval(
                              child: RepaintBoundary(
                                child: CustomPaint(
                                  painter: OrganicCurvesPainter(variant: 1),
                                ),
                              ),
                            ),
                          ),
                          SizedBox.expand(
                            child: CircularProgressIndicator(
                              value: seconds / total,
                              strokeWidth: 9,
                              strokeCap: StrokeCap.round,
                              color: YawmyTheme.lime,
                              backgroundColor: const Color(0xFF426A5E),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    time,
                                    textDirection: TextDirection.ltr,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 48,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'Manrope',
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  complete
                                      ? context.yawmy.sessionComplete
                                      : context.yawmy.focusMinutesLabel,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFFC5D9CD),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: YawmyTheme.lime,
                    foregroundColor: YawmyTheme.forest,
                    minimumSize: const Size(0, 54),
                  ),
                  onPressed:
                      _unsaved != null || _changing
                          ? null
                          : () => _change(
                            complete
                                ? _session.reset().start(_now())
                                : running
                                ? _session.pause(_now())
                                : _session.start(_now()),
                          ),
                  child: Text(
                    running
                        ? context.yawmy.pause
                        : complete
                        ? context.yawmy.startAgain
                        : context.yawmy.startFocus,
                  ),
                ),
                const SizedBox(height: 12),
                if (_unsaved != null)
                  TextButton(
                    onPressed: _saving ? null : _saveCompleted,
                    child: Text(
                      _saving
                          ? context.yawmy.savingSession
                          : context.yawmy.retrySaveSession,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                TextButton(
                  onPressed:
                      _unsaved != null || _changing
                          ? null
                          : () => _change(_session.reset()),
                  child: Text(
                    context.yawmy.reset,
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
