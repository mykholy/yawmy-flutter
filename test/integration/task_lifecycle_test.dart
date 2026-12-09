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
  testWidgets(
    'Arabic user creates, completes, edits, deletes and restores a task',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final preferences =
          MemoryPreferences()
            ..value = const AppPreferences(onboardingComplete: true);
      final tasks = MemoryRepository();
      final focus = MemoryActiveFocusStore();
      final history = MemoryFocusHistory();
      Widget app() => ProviderScope(
        overrides: [
          preferencesRepositoryProvider.overrideWithValue(preferences),
          taskRepositoryProvider.overrideWithValue(tasks),
          activeFocusStoreProvider.overrideWithValue(focus),
          focusHistoryRepositoryProvider.overrideWithValue(history),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 8)),
        ],
        child: const YawmyApp(),
      );
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tester.tap(find.text('مهمة جديدة'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'مراجعة التصميم');
      await tester.ensureVisible(find.text('احفظ المهمة'));
      await tester.tap(find.text('احفظ المهمة'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('مراجعة التصميم'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      final tile = find.ancestor(
        of: find.text('مراجعة التصميم'),
        matching: find.byType(ListTile),
      );
      final checkbox = find.descendant(
        of: tile,
        matching: find.byType(Checkbox),
      );
      await tester.tap(checkbox);
      await tester.pumpAndSettle();
      expect(tester.widget<Checkbox>(checkbox).value, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('مراجعة التصميم'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.widget<Checkbox>(checkbox).value, isTrue);
      Future<void> action(String value) async {
        final menu = find.byType(PopupMenuButton<String>);
        await tester.ensureVisible(menu);
        await tester.tap(menu);
        await tester.pumpAndSettle();
        await tester.tap(
          find.byWidgetPredicate(
            (widget) =>
                widget is PopupMenuItem<String> && widget.value == value,
          ),
        );
        await tester.pumpAndSettle();
      }

      final id = tasks.tasks.single.id;
      await action('edit');
      await tester.enterText(find.byType(EditableText), 'مراجعة نهائية');
      await tester.ensureVisible(find.text('احفظ المهمة'));
      await tester.tap(find.text('احفظ المهمة'));
      await tester.pumpAndSettle();
      expect(tasks.tasks.single.title, 'مراجعة نهائية');
      expect(tasks.tasks.single.id, id);
      expect(tasks.tasks.single.isCompleted, isTrue);
      await tester.scrollUntilVisible(
        find.text('مراجعة نهائية'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      tasks.fail = true;
      await action('delete');
      expect(tasks.tasks.single.id, id);
      expect(find.text("حصلت مشكلة في الحفظ، جرب تاني"), findsOneWidget);
      ScaffoldMessenger.of(
        tester.element(find.byType(Scaffold).last),
      ).hideCurrentSnackBar();
      await tester.pumpAndSettle();
      tasks.fail = false;
      await action('delete');
      expect(tasks.tasks, isEmpty);
      await tester.tap(find.text("تراجع"));
      await tester.pumpAndSettle();
      expect(tasks.tasks.single.id, id);
      expect(tasks.tasks.single.title, 'مراجعة نهائية');
      expect(tasks.tasks.single.isCompleted, isTrue);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
