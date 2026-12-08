import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yawmy/features/home/presentation/home_screen.dart';
import 'package:yawmy/features/tasks/domain/task.dart';
import 'package:yawmy/features/tasks/presentation/task_controller.dart';
import 'package:yawmy/l10n/yawmy_strings.dart';
import '../tasks/task_controller_test.dart' show MemoryRepository;

void main() {
  for (final locale in [const Locale('ar', 'EG'), const Locale('en')]) {
    testWidgets('task controls identify their target in ${locale.languageCode}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final now = DateTime(2026, 12, 8);
      final repository = MemoryRepository();
      await repository.save([
        Task(id: 'a', title: 'Read', createdAt: now, dueDate: now),
      ]);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            taskRepositoryProvider.overrideWithValue(repository),
            clockProvider.overrideWithValue(() => now),
          ],
          child: MaterialApp(
            locale: locale,
            supportedLocales: const [Locale('ar', 'EG'), Locale('en')],
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final copy = lookupAppLocalizations(locale);
      await tester.ensureVisible(find.byType(Checkbox));
      await tester.pumpAndSettle();
      expect(find.byType(Checkbox).hitTestable(), findsOneWidget);
      expect(
        tester.widget<Checkbox>(find.byType(Checkbox)).semanticLabel,
        copy.completeTask('Read'),
      );
      expect(
        tester
            .widget<PopupMenuButton<String>>(find.byType(PopupMenuButton<String>))
            .tooltip,
        copy.taskActions('Read'),
      );
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Checkbox>(find.byType(Checkbox)).semanticLabel,
        copy.reopenTask('Read'),
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
