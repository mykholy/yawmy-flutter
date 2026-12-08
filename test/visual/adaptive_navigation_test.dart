import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
  for (final language in AppLanguage.values) {
    testWidgets(
      'adaptive navigation preserves selected screen in ${language.name}',
      (tester) async {
        tester.view.physicalSize = const Size(1024, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final prefs =
            MemoryPreferences()
              ..value = AppPreferences(
                language: language,
                onboardingComplete: true,
              );
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              preferencesRepositoryProvider.overrideWithValue(prefs),
              taskRepositoryProvider.overrideWithValue(MemoryRepository()),
              activeFocusStoreProvider.overrideWithValue(
                MemoryActiveFocusStore(),
              ),
              focusHistoryRepositoryProvider.overrideWithValue(
                MemoryFocusHistory(),
              ),
            ],
            child: const YawmyApp(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(NavigationRail), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);
        final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
        rail.onDestinationSelected!(1);
        await tester.pumpAndSettle();
        expect(find.text('25:00'), findsOneWidget);
        tester.view.physicalSize = const Size(390, 844);
        await tester.pumpAndSettle();
        expect(find.byType(NavigationRail), findsNothing);
        expect(
          tester
              .widget<NavigationBar>(find.byType(NavigationBar))
              .selectedIndex,
          1,
        );
        expect(find.text('25:00'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
