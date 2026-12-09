import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/features/settings/domain/app_preferences.dart';
import 'package:yawmy/features/settings/presentation/preferences_controller.dart';
import 'package:yawmy/features/settings/presentation/settings_screen.dart';
import 'package:yawmy/l10n/yawmy_strings.dart';

class _DelayedPreferences implements PreferencesRepository {
  AppPreferences value = const AppPreferences(language: AppLanguage.english);
  Completer<void>? pending;
  int writes = 0;

  @override
  Future<AppPreferences> load() async => value;

  @override
  Future<void> save(AppPreferences preferences) async {
    writes++;
    pending = Completer<void>();
    await pending!.future;
    value = preferences;
  }
}

void main() {
  testWidgets('settings disables concurrent save and retries failed write', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _DelayedPreferences();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: const [Locale('en'), Locale('ar', 'EG')],
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(body: SettingsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final copy = lookupAppLocalizations(const Locale('en'));
    await tester.tap(find.text(copy.darkAppearance));
    await tester.pump();
    expect(repository.writes, 1);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    final controls = tester.widgetList<RadioListTile<AppAppearance>>(
      find.byType(RadioListTile<AppAppearance>),
    );
    expect(controls.every((control) => control.onChanged == null), isTrue);
    repository.pending!.completeError(StateError('storage failure'));
    await tester.pumpAndSettle();
    expect(find.text(copy.saveError), findsOneWidget);
    expect(repository.value.appearance, AppAppearance.system);
    await tester.tap(find.text(copy.darkAppearance));
    await tester.pump();
    expect(repository.writes, 2);
    repository.pending!.complete();
    await tester.pumpAndSettle();
    expect(repository.value.appearance, AppAppearance.dark);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
