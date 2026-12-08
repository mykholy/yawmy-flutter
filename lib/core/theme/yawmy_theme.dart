import 'package:flutter/material.dart';

abstract final class YawmyTheme {
  static const forest = Color(0xFF123D33);
  static const lime = Color(0xFFDDF5AD);
  static const ivory = Color(0xFFF8F9F5);
  static const night = Color(0xFF152720);

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData get englishLight => _build(Brightness.light, english: true);
  static ThemeData get englishDark => _build(Brightness.dark, english: true);

  static ThemeData _build(Brightness brightness, {bool english = false}) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: forest,
      brightness: brightness,
      primary: dark ? lime : forest,
      surface: dark ? night : ivory,
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: english ? 'Manrope' : 'Alexandria',
      fontFamilyFallback: english ? const ['Alexandria'] : const ['Manrope'],
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: scheme.surface,
        indicatorColor: dark ? const Color(0xFF304F43) : lime,
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            fontFamily: english ? 'Manrope' : 'Alexandria',
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
          ),
        ),
      ),
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      visualDensity: VisualDensity.standard,
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
