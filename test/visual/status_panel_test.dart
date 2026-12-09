import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/core/widgets/status_panel.dart';

void main() {
  testWidgets('error panel exposes working retry and readable copy', (
    tester,
  ) async {
    var attempts = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatusPanel(
            icon: Icons.cloud_off_outlined,
            title: 'Could not load',
            description: 'Try again',
            actionLabel: 'Retry',
            isError: true,
            onAction: () => attempts++,
          ),
        ),
      ),
    );
    expect(find.text('Could not load'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(attempts, 1);
    expect(tester.takeException(), isNull);
  });
}
