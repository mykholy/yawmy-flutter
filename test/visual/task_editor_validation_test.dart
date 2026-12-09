import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/features/home/presentation/widgets/task_editor.dart';
import 'package:yawmy/l10n/yawmy_strings.dart';
import 'package:yawmy/features/tasks/domain/task.dart';

void main() {
  for (final locale in [const Locale('en'), const Locale('ar', 'EG')]) {
    testWidgets('draft survives failed save in ${locale.languageCode}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final copy = lookupAppLocalizations(locale);
      var attempts = 0;
      TaskDraft? saved;
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: const [Locale('en'), Locale('ar', 'EG')],
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: Builder(
              builder:
                  (context) => TextButton(
                    onPressed:
                        () => showModalBottomSheet<TaskDraft>(
                          context: context,
                          isScrollControlled: true,
                          builder:
                              (_) => TaskEditor(
                                date: DateTime(2026, 12, 20),
                                onSave: (draft) async {
                                  attempts++;
                                  if (attempts == 1) {
                                    throw StateError('offline write');
                                  }
                                  saved = draft;
                                },
                              ),
                        ),
                    child: const Text('Open editor'),
                  ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open editor'));
      await tester.pumpAndSettle();
      Future<void> submit() async {
        await tester.ensureVisible(find.text(copy.saveTask));
        await tester.pumpAndSettle();
        await tester.tap(find.text(copy.saveTask));
        await tester.pumpAndSettle();
      }

      await submit();
      expect(find.text(copy.taskNameRequired), findsOneWidget);
      expect(attempts, 0);
      await tester.ensureVisible(find.byType(TextFormField));
      await tester.enterText(find.byType(TextFormField), '  Read  ');
      await tester.ensureVisible(
        find.widgetWithText(ChoiceChip, copy.categoryWork),
      );
      await tester.tap(find.widgetWithText(ChoiceChip, copy.categoryWork));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.widgetWithText(ChoiceChip, copy.priorityHigh),
      );
      await tester.tap(find.widgetWithText(ChoiceChip, copy.priorityHigh));
      await tester.pumpAndSettle();
      await submit();
      expect(find.text(copy.taskDraftSaveFailed), findsOneWidget);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        '  Read  ',
      );
      expect(attempts, 1);
      await submit();
      expect(find.byType(TaskEditor), findsNothing);
      expect(saved?.title, 'Read');
      expect(saved?.category, 'work');
      expect(saved?.priority, TaskPriority.high);
      expect(attempts, 2);
      expect(tester.takeException(), isNull);
    });
  }
}
