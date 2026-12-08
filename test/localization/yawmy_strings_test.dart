import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/l10n/yawmy_strings.dart';

void main() {
  test('English and Arabic navigation and copy', () {
    const ar = YawmyStrings(false);
    const en = YawmyStrings(true);
    expect(ar.message28, 'مهمة جديدة');
    expect(en.message28, 'New task');
    expect(en.progress(2, 3), '2 of 3 tasks');
    expect(ar.minutes(25), '25 دقيقة');
  });
}
