import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/core/widgets/loading_skeleton.dart';

void main() {
  testWidgets('reduced motion skeleton settles without repeating frames', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        builder:
            (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
        home: const Scaffold(
          body: LoadingSkeleton(layout: SkeletonLayout.dashboard),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ShaderMask), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('animated shimmer is disposed when content arrives', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: LoadingSkeleton(layout: SkeletonLayout.insights)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(ShaderMask), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
