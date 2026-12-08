import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/local_preferences_repository.dart';
import '../domain/app_preferences.dart';

final preferencesRepositoryProvider = Provider<PreferencesRepository>(
  (ref) => LocalPreferencesRepository(SharedPreferencesAsync()),
);
final preferencesProvider =
    AsyncNotifierProvider<PreferencesController, AppPreferences>(
      PreferencesController.new,
    );

class PreferencesController extends AsyncNotifier<AppPreferences> {
  bool _saving = false;
  @override
  Future<AppPreferences> build() =>
      ref.watch(preferencesRepositoryProvider).load();

  Future<void> savePreferences({
    AppLanguage? language,
    AppAppearance? appearance,
    bool? onboardingComplete,
  }) async {
    if (_saving || !state.hasValue) throw StateError('Preferences not ready');
    _saving = true;
    try {
      final next = state.requireValue.copyWith(
        language: language,
        appearance: appearance,
        onboardingComplete: onboardingComplete,
      );
      await ref.read(preferencesRepositoryProvider).save(next);
      state = AsyncData(next);
    } finally {
      _saving = false;
    }
  }
}
