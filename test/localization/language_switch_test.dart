import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yawmy/app/yawmy_app.dart';
import 'package:yawmy/features/settings/domain/app_preferences.dart';
import 'package:yawmy/features/settings/presentation/preferences_controller.dart';
import 'package:yawmy/features/tasks/presentation/task_controller.dart';
import 'package:yawmy/features/focus/data/active_focus_store.dart';
import 'package:yawmy/features/focus/presentation/focus_history_controller.dart';
import '../settings/preferences_test.dart' show MemoryPreferences;
import '../tasks/task_controller_test.dart' show MemoryRepository;
import '../focus/active_focus_test.dart' show MemoryActiveFocusStore;
import '../focus/focus_history_test.dart' show MemoryFocusHistory;

void main() {
  testWidgets('language switch persists and updates direction and typography', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final preferences =
        MemoryPreferences()
          ..value = const AppPreferences(onboardingComplete: true);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesRepositoryProvider.overrideWithValue(preferences),
          taskRepositoryProvider.overrideWithValue(MemoryRepository()),
          activeFocusStoreProvider.overrideWithValue(MemoryActiveFocusStore()),
          focusHistoryRepositoryProvider.overrideWithValue(
            MemoryFocusHistory(),
          ),
        ],
        child: const YawmyApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      Directionality.of(tester.element(find.text('يومك يبدأ هنا'))),
      TextDirection.rtl,
    );
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('English'));
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(preferences.value.language, AppLanguage.english);
    expect(find.text('Settings'), findsWidgets);
    await tester.tap(find.text('Yawmy').last);
    await tester.pumpAndSettle();
    final heading = tester.element(find.text('Make today count'));
    expect(Directionality.of(heading), TextDirection.ltr);
    expect(Theme.of(heading).textTheme.bodyMedium?.fontFamily, 'Manrope');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
