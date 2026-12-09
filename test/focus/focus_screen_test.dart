import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/features/focus/data/active_focus_store.dart';
import 'package:yawmy/features/focus/presentation/focus_history_controller.dart';
import 'package:yawmy/features/focus/presentation/focus_screen.dart';
import 'package:yawmy/l10n/yawmy_strings.dart';

import 'active_focus_test.dart' show MemoryActiveFocusStore;
import 'focus_history_test.dart' show MemoryFocusHistory;

void main() {
  testWidgets('expired focus survives reset before tick', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var now = DateTime.utc(2026, 12, 8);
    final active = MemoryActiveFocusStore();
    final history = MemoryFocusHistory();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeFocusStoreProvider.overrideWithValue(active),
          focusHistoryRepositoryProvider.overrideWithValue(history),
          focusClockProvider.overrideWithValue(() => now),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: const [Locale('en'), Locale('ar', 'EG')],
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const FocusScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(active.session!.deadline, now.add(const Duration(minutes: 25)));
    now = now.add(const Duration(minutes: 25, seconds: 1));
    final copy = lookupAppLocalizations(const Locale('en'));
    await tester.tap(find.text(copy.reset));
    await tester.pumpAndSettle();
    expect(history.records, hasLength(1));
    expect(history.records.single.minutes, 25);
    expect(active.session!.deadline, isNull);
    await tester.tap(find.text(copy.reset));
    await tester.pumpAndSettle();
    expect(history.records, hasLength(1));
    expect(find.text('25:00'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('focus pause and break mode persist', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var now = DateTime.utc(2026, 12, 8);
    final active = MemoryActiveFocusStore();
    final history = MemoryFocusHistory();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeFocusStoreProvider.overrideWithValue(active),
          focusHistoryRepositoryProvider.overrideWithValue(history),
          focusClockProvider.overrideWithValue(() => now),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: const [Locale('en'), Locale('ar', 'EG')],
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const FocusScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    now = now.add(const Duration(minutes: 5));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(active.session!.remaining(now), const Duration(minutes: 20));
    final copy = lookupAppLocalizations(const Locale('en'));
    await tester.tap(find.text(copy.breakMode));
    await tester.pumpAndSettle();
    expect(active.session!.duration, const Duration(minutes: 5));
    expect(history.records, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
