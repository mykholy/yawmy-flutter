import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/local_focus_history.dart';
import '../domain/focus_record.dart';

final focusHistoryRepositoryProvider = Provider<FocusHistoryRepository>(
  (ref) => LocalFocusHistory(SharedPreferencesAsync()),
);
final focusHistoryProvider =
    AsyncNotifierProvider<FocusHistoryController, List<FocusRecord>>(
      FocusHistoryController.new,
    );

class FocusHistoryController extends AsyncNotifier<List<FocusRecord>> {
  bool _writing = false;
  @override
  Future<List<FocusRecord>> build() =>
      ref.watch(focusHistoryRepositoryProvider).load();

  Future<void> record(FocusRecord record) async {
    if (_writing) throw StateError('Focus history write in progress');
    _writing = true;
    try {
      final existing = await future;
      if (existing.any((item) => item.id == record.id)) return;
      final next = List<FocusRecord>.unmodifiable([...existing, record]);
      await ref.read(focusHistoryRepositoryProvider).save(next);
      state = AsyncData(next);
    } finally {
      _writing = false;
    }
  }
}
