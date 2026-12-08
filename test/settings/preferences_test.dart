import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yawmy/features/settings/domain/app_preferences.dart';
import 'package:yawmy/features/settings/presentation/preferences_controller.dart';

class MemoryPreferences implements PreferencesRepository {
  AppPreferences value = const AppPreferences();
  bool fail = false;
  @override
  Future<AppPreferences> load() async => value;
  @override
  Future<void> save(AppPreferences preferences) async {
    if (fail) throw StateError('write failed');
    value = preferences;
  }
}

void main() {
  test('defaults are Arabic and system theme', () {
    const value = AppPreferences();
    expect(value.language, AppLanguage.arabic);
    expect(value.appearance, AppAppearance.system);
    expect(value.onboardingComplete, isFalse);
  });
  test('round trip preserves all settings', () {
    const value = AppPreferences(
      language: AppLanguage.english,
      appearance: AppAppearance.dark,
      onboardingComplete: true,
    );
    expect(AppPreferences.fromJson(value.toJson()).toJson(), value.toJson());
  });
  test('unknown enum values safely fall back', () {
    final value = AppPreferences.fromJson({
      'language': 'future',
      'appearance': 'future',
    });
    expect(value.language, AppLanguage.arabic);
    expect(value.appearance, AppAppearance.system);
  });
  test('controller persists updates and retains state on failure', () async {
    final repository = MemoryPreferences();
    final container = ProviderContainer(
      overrides: [preferencesRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    await container.read(preferencesProvider.future);
    final controller = container.read(preferencesProvider.notifier);
    await controller.savePreferences(appearance: AppAppearance.dark);
    expect(repository.value.appearance, AppAppearance.dark);
    repository.fail = true;
    await expectLater(
      controller.savePreferences(language: AppLanguage.english),
      throwsStateError,
    );
    expect(
      container.read(preferencesProvider).requireValue.language,
      AppLanguage.arabic,
    );
  });
}
