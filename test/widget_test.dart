import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/features/focus/data/active_focus_store.dart';
import 'focus/active_focus_test.dart' show MemoryActiveFocusStore;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yawmy/app/yawmy_app.dart';
import 'package:yawmy/features/tasks/presentation/task_controller.dart';
import 'package:yawmy/features/settings/presentation/preferences_controller.dart';
import 'settings/preferences_test.dart' show MemoryPreferences;
import 'tasks/task_controller_test.dart' show MemoryRepository;

void main() {
  testWidgets('Arabic dashboard and task creation', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesRepositoryProvider.overrideWithValue(MemoryPreferences()),
          activeFocusStoreProvider.overrideWithValue(MemoryActiveFocusStore()),
          taskRepositoryProvider.overrideWithValue(MemoryRepository()),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 8)),
        ],
        child: const YawmyApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('تخطي'));
    await tester.pumpAndSettle();
    expect(find.text('يومك يبدأ هنا'), findsOneWidget);
    await tester.tap(find.text('مهمة جديدة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'قراءة');
    await tester.ensureVisible(find.text('احفظ المهمة'));
    await tester.tap(find.text('احفظ المهمة'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('قراءة'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('قراءة'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('تركيز'));
    await tester.pumpAndSettle();
    expect(find.text('25:00'), findsOneWidget);
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('داكن'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
