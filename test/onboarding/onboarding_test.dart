import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/features/onboarding/presentation/onboarding_screen.dart';
import 'package:yawmy/features/settings/presentation/preferences_controller.dart';
import '../settings/preferences_test.dart' show MemoryPreferences;

void main() {
  testWidgets('three onboarding steps persist completion', (tester) async {
    final repo = MemoryPreferences();
    final container = ProviderContainer(
      overrides: [preferencesRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    await container.read(preferencesProvider.future);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          locale: Locale('ar', 'EG'),
          supportedLocales: [Locale('ar', 'EG'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: OnboardingScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('يلا نبدأ'));
    await tester.pumpAndSettle();
    expect(repo.value.onboardingComplete, isTrue);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
