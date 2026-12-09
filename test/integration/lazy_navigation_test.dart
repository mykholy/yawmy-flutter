import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/app/yawmy_app.dart';
import 'package:yawmy/features/focus/data/active_focus_store.dart';
import 'package:yawmy/features/focus/presentation/focus_history_controller.dart';
import 'package:yawmy/features/focus/presentation/focus_screen.dart';
import 'package:yawmy/features/insights/presentation/insights_screen.dart';
import 'package:yawmy/features/settings/domain/app_preferences.dart';
import 'package:yawmy/features/settings/presentation/preferences_controller.dart';
import 'package:yawmy/features/settings/presentation/settings_screen.dart';
import 'package:yawmy/features/tasks/domain/task.dart';
import 'package:yawmy/features/tasks/presentation/task_controller.dart';
import 'package:yawmy/l10n/yawmy_strings.dart';

import '../focus/active_focus_test.dart' show MemoryActiveFocusStore;
import '../focus/focus_history_test.dart' show MemoryFocusHistory;
import '../settings/preferences_test.dart' show MemoryPreferences;
import '../tasks/task_controller_test.dart' show MemoryRepository;

void main() {
  for (final language in AppLanguage.values) {
    testWidgets('lazy tabs preserve search in ${language.name}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final now = DateTime(2026, 12, 8);
      final copy = lookupAppLocalizations(
        language == AppLanguage.english
            ? const Locale('en')
            : const Locale('ar', 'EG'),
      );
      final prefs =
          MemoryPreferences()
            ..value = AppPreferences(
              language: language,
              onboardingComplete: true,
            );
      final repo = MemoryRepository();
      await repo.save([
        Task(id: 'a', title: 'Read', createdAt: now, dueDate: now),
        Task(
          id: 'b',
          title: 'Review',
          createdAt: now,
          dueDate: now,
          priority: TaskPriority.high,
          completedAt: now,
        ),
      ]);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            preferencesRepositoryProvider.overrideWithValue(prefs),
            taskRepositoryProvider.overrideWithValue(repo),
            activeFocusStoreProvider.overrideWithValue(
              MemoryActiveFocusStore(),
            ),
            focusHistoryRepositoryProvider.overrideWithValue(
              MemoryFocusHistory(),
            ),
            clockProvider.overrideWithValue(() => now),
          ],
          child: const YawmyApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FocusScreen, skipOffstage: false), findsOneWidget);
      expect(find.byType(InsightsScreen, skipOffstage: false), findsNothing);
      expect(find.byType(SettingsScreen, skipOffstage: false), findsNothing);
      await tester.tap(find.text(copy.insightsTab));
      await tester.pumpAndSettle();
      final insights = find.byType(InsightsScreen);
      final scrollable =
          find
              .descendant(of: insights, matching: find.byType(Scrollable))
              .first;
      await tester.scrollUntilVisible(
        find.byType(TextField),
        100,
        scrollable: scrollable,
      );
      await tester.enterText(find.byType(TextField), 'missing task');
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(copy.noResults),
        100,
        scrollable: scrollable,
      );
      expect(find.text(copy.noResults), findsOneWidget);
      await tester.tap(find.text(copy.settingsTab));
      await tester.pumpAndSettle();
      expect(find.text(copy.settingsSubtitle), findsOneWidget);
      await tester.tap(find.text(copy.insightsTab));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byType(TextField),
        -100,
        scrollable: scrollable,
      );
      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.controller.text, 'missing task');
      await tester.enterText(find.byType(TextField), 'Review');
      await tester.pumpAndSettle();
      final review = find.descendant(
        of: find.descendant(of: insights, matching: find.byType(ListTile)),
        matching: find.text('Review'),
      );
      await tester.scrollUntilVisible(review, 100, scrollable: scrollable);
      expect(review, findsOneWidget);
      expect(
        find.descendant(
          of: find.descendant(of: insights, matching: find.byType(ListTile)),
          matching: find.text('Read'),
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
