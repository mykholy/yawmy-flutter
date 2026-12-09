import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/core/widgets/status_panel.dart';
import 'package:yawmy/features/home/presentation/home_screen.dart';
import 'package:yawmy/features/tasks/domain/task.dart';
import 'package:yawmy/features/tasks/domain/task_repository.dart';
import 'package:yawmy/features/tasks/presentation/task_controller.dart';
import 'package:yawmy/l10n/yawmy_strings.dart';

class _RetryRepository implements TaskRepository {
  int attempts = 0;

  @override
  Future<List<Task>> load() async {
    attempts++;
    if (attempts == 1) throw StateError('temporary storage error');
    return [];
  }

  @override
  Future<void> save(List<Task> tasks) async {}
}

void main() {
  testWidgets('dashboard recovers from a load failure on retry', (
    tester,
  ) async {
    final repository = _RetryRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          taskRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: const [Locale('en'), Locale('ar', 'EG')],
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final panel = find.byType(StatusPanel);
    expect(panel, findsOneWidget);
    final copy = lookupAppLocalizations(const Locale('en'));
    expect(find.text(copy.loadTasksError), findsOneWidget);
    await tester.tap(find.text(copy.retry));
    await tester.pumpAndSettle();
    expect(repository.attempts, 2);
    expect(panel, findsNothing);
    expect(find.text(copy.homeHeadline), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
