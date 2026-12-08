import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../core/theme/yawmy_theme.dart';
import '../features/home/presentation/home_screen.dart';

class YawmyApp extends StatelessWidget {
  const YawmyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yawmy',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'EG'),
      supportedLocales: const [Locale('ar', 'EG'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: YawmyTheme.light,
      darkTheme: YawmyTheme.dark,
      home: const HomeScreen(),
    );
  }
}
