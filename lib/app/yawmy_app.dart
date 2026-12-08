import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../core/theme/yawmy_theme.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/focus/presentation/focus_screen.dart';

import '../features/insights/presentation/insights_screen.dart';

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
      home: const _AppShell(),
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell();
  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: const [HomeScreen(), FocusScreen(), InsightsScreen()]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today_rounded), label: 'يومي'),
          NavigationDestination(icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer_rounded), label: 'تركيز'),
          NavigationDestination(icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded), label: 'إنجازاتي'),
        ],
      ),
    );
  }
}
