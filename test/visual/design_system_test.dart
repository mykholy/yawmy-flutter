import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yawmy/core/theme/yawmy_theme.dart';

void main() {
  for (final theme in [
    YawmyTheme.light,
    YawmyTheme.dark,
    YawmyTheme.englishLight,
    YawmyTheme.englishDark,
  ]) {
    test(
      'design tokens for ${theme.brightness} ${theme.textTheme.bodyMedium?.fontFamily}',
      () {
        final scheme = theme.colorScheme;
        expect(
          theme.filledButtonTheme.style!.minimumSize!.resolve({})!.height,
          greaterThanOrEqualTo(48),
        );
        final foreground = scheme.onPrimary.computeLuminance();
        final background = scheme.primary.computeLuminance();
        final contrast =
            foreground > background
                ? (foreground + 0.05) / (background + 0.05)
                : (background + 0.05) / (foreground + 0.05);
        expect(contrast, greaterThanOrEqualTo(4.5));
        expect(
          theme.inputDecorationTheme.errorBorder!.borderSide.color,
          scheme.error,
        );
        expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);
      },
    );
  }
}
