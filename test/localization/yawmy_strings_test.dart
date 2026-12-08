import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/l10n/yawmy_strings.dart';

void main() {
  test('generated Arabic and English copy and interpolation', () {
    final ar = lookupAppLocalizations(const Locale('ar'));
    final en = lookupAppLocalizations(const Locale('en'));
    expect(ar.newTask, 'مهمة جديدة');
    expect(en.newTask, 'New task');
    expect(en.progress(2, 3), '2 of 3 tasks');
    expect(ar.minutes(25), '25 دقيقة');
  });
}
