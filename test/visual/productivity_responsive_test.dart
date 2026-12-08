import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/features/focus/data/active_focus_store.dart';
import '../focus/active_focus_test.dart' show MemoryActiveFocusStore;
import 'package:yawmy/core/theme/yawmy_theme.dart';
import 'package:yawmy/features/focus/presentation/focus_screen.dart';
import 'package:yawmy/features/insights/presentation/insights_screen.dart';
import 'package:yawmy/features/tasks/presentation/task_controller.dart';
import '../tasks/task_controller_test.dart' show MemoryRepository;

void main() {
  for (final width in [320.0, 390.0, 768.0]) {
    testWidgets('focus and insights adapt at $width with larger text', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Widget app(Widget screen) => ProviderScope(
        overrides: [
          activeFocusStoreProvider.overrideWithValue(MemoryActiveFocusStore()),
          taskRepositoryProvider.overrideWithValue(MemoryRepository()),
        ],
        child: MaterialApp(
          locale: const Locale('ar', 'EG'),
          supportedLocales: const [Locale('ar', 'EG'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: YawmyTheme.dark,
          builder:
              (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.5),
                  disableAnimations: true,
                ),
                child: child!,
              ),
          home: Scaffold(body: screen),
        ),
      );
      await tester.pumpWidget(app(const FocusScreen()));
      await tester.pumpAndSettle();
      expect(find.text('25:00'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(app(const InsightsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('إنجازاتك'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
