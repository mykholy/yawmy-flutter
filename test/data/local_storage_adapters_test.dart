import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yawmy/features/focus/data/active_focus_store.dart';
import 'package:yawmy/features/focus/data/local_focus_history.dart';
import 'package:yawmy/features/focus/domain/focus_record.dart';
import 'package:yawmy/features/focus/domain/focus_session.dart';
import 'package:yawmy/features/settings/data/local_preferences_repository.dart';
import 'package:yawmy/features/settings/domain/app_preferences.dart';

/// In-memory storage boundary; tests exercise the production JSON adapters.
class FakeStringPreferences implements SharedPreferencesAsync {
  final Map<String, String> values = {};
  final Set<String> writeFailures = {};
  bool get failWrites => writeFailures.isNotEmpty;

  @override
  Future<String?> getString(String key) async => values[key];

  @override
  Future<void> setString(String key, String value) async {
    if (failWrites) throw StateError('write failed');
    values[key] = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeStringPreferences prefs;
  setUp(() => prefs = FakeStringPreferences());
  final now = DateTime.utc(2026, 12, 8);

  test('settings persist across repository instances', () async {
    final repo = LocalPreferencesRepository(prefs);
    expect((await repo.load()).language, AppLanguage.arabic);
    await repo.save(
      const AppPreferences(
        language: AppLanguage.english,
        appearance: AppAppearance.dark,
        onboardingComplete: true,
      ),
    );
    final restored = await LocalPreferencesRepository(prefs).load();
    expect(restored.language, AppLanguage.english);
    expect(restored.appearance, AppAppearance.dark);
    expect(restored.onboardingComplete, isTrue);
  });

  test('active focus deadline survives a new repository instance', () async {
    final store = LocalActiveFocusStore(prefs);
    expect(await store.load(), isNull);
    await store.save(FocusSession.idle(const Duration(minutes: 25)).start(now));
    final restored = await LocalActiveFocusStore(prefs).load();
    expect(
      restored!.remaining(now.add(const Duration(minutes: 3))),
      const Duration(minutes: 22),
    );
  });

  test('focus history round trip and immutable loaded records', () async {
    final store = LocalFocusHistory(prefs);
    expect(await store.load(), isEmpty);
    final record = FocusRecord(id: 'session-1', completedAt: now, minutes: 25);
    await store.save([record]);
    final restored = await LocalFocusHistory(prefs).load();
    expect(restored.single.toJson(), record.toJson());
    expect(() => restored.add(record), throwsUnsupportedError);
  });

  test(
    'malformed persisted data fails explicitly without overwriting it',
    () async {
      for (final key in [
        LocalPreferencesRepository.key,
        LocalActiveFocusStore.key,
        LocalFocusHistory.key,
      ]) {
        prefs.values[key] = '{broken';
      }
      await expectLater(
        LocalPreferencesRepository(prefs).load(),
        throwsFormatException,
      );
      await expectLater(
        LocalActiveFocusStore(prefs).load(),
        throwsFormatException,
      );
      await expectLater(LocalFocusHistory(prefs).load(), throwsFormatException);
      expect(prefs.values.values, everyElement('{broken'));
    },
  );

  test('failed settings write preserves previous value', () async {
    final repo = LocalPreferencesRepository(prefs);
    await repo.save(const AppPreferences(appearance: AppAppearance.light));
    prefs.writeFailures.add(LocalPreferencesRepository.key);
    await expectLater(
      repo.save(const AppPreferences(appearance: AppAppearance.dark)),
      throwsStateError,
    );
    expect((await repo.load()).appearance, AppAppearance.light);
  });
}
