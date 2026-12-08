import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/core/theme/yawmy_theme.dart';
import 'package:yawmy/features/home/presentation/home_screen.dart';
import 'package:yawmy/features/tasks/domain/task.dart';
import 'package:yawmy/features/tasks/presentation/task_controller.dart';
import '../tasks/task_controller_test.dart' show MemoryRepository;

void main() {
  final date = DateTime(2026, 12, 8);

  for (final width in [320.0, 390.0, 768.0]) {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      testWidgets('dashboard width $width theme ${brightness.name}', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 720);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repository = MemoryRepository();
        await repository.save([
          Task(
            id: '1',
            title: 'مراجعة المشروع وكتابة الملاحظات المهمة',
            createdAt: date,
            dueDate: date,
          ),
          Task(
            id: '2',
            title: 'قراءة',
            createdAt: date,
            dueDate: date,
            completedAt: date,
          ),
        ]);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              taskRepositoryProvider.overrideWithValue(repository),
              clockProvider.overrideWithValue(() => date),
            ],
            child: MaterialApp(
              locale: const Locale('ar', 'EG'),
              supportedLocales: const [Locale('ar', 'EG'), Locale('en')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              theme:
                  brightness == Brightness.dark
                      ? YawmyTheme.dark
                      : YawmyTheme.light,
              builder:
                  (context, child) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      disableAnimations: true,
                      textScaler: const TextScaler.linear(1.2),
                    ),
                    child: child!,
                  ),
              home: const HomeScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('يومك يبدأ هنا'), findsOneWidget);
        final home = tester.element(find.byType(HomeScreen));
        expect(Directionality.of(home), TextDirection.rtl);
        expect(Theme.of(home).brightness, brightness);
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(
          find.text('قراءة'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('قراءة'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  }
}
