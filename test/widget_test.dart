import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yawmy/app/yawmy_app.dart';

void main() {
  testWidgets('Arabic-first app renders without exceptions', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: YawmyApp()));
    await tester.pumpAndSettle();
    expect(find.text('يومي'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
