import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yawmy/app/yawmy_app.dart';
import 'package:yawmy/features/tasks/presentation/task_controller.dart';
import 'tasks/task_controller_test.dart' show MemoryRepository;

void main() {
  testWidgets('Arabic dashboard and task creation', (tester) async {
    await tester.pumpWidget(ProviderScope(overrides: [
      taskRepositoryProvider.overrideWithValue(MemoryRepository()),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 8)),
    ], child: const YawmyApp()));
    await tester.pumpAndSettle();
    expect(find.text('يومك يبدأ هنا'), findsOneWidget);
    await tester.tap(find.text('مهمة جديدة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'قراءة');
    await tester.ensureVisible(find.text('احفظ المهمة'));
    await tester.tap(find.text('احفظ المهمة'));
    await tester.pumpAndSettle();
    expect(find.text('قراءة'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('تركيز'));
    await tester.pumpAndSettle();
    expect(find.text('25:00'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
