import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/core/theme/yawmy_theme.dart';
import 'package:yawmy/features/home/presentation/widgets/task_editor.dart';

void main() {
  for (final width in [320.0, 390.0, 768.0]) {
    for (final dark in [false, true]) {
      testWidgets('task editor $width dark=$dark at 150 percent text', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 720);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ar', 'EG'),
            supportedLocales: const [Locale('ar', 'EG'), Locale('en')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: dark ? YawmyTheme.dark : YawmyTheme.light,
            builder:
                (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: const TextScaler.linear(1.5),
                    disableAnimations: true,
                  ),
                  child: child!,
                ),
            home: Scaffold(body: TaskEditor(date: DateTime(2026, 12, 8))),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(TextFormField), findsOneWidget);
        await tester.ensureVisible(find.text('احفظ المهمة'));
        await tester.pumpAndSettle();
        expect(find.text('احفظ المهمة'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  }
}
