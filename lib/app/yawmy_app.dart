import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/settings/domain/app_preferences.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/settings/presentation/preferences_controller.dart';
import '../features/settings/presentation/settings_screen.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../core/theme/yawmy_theme.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/focus/presentation/focus_screen.dart';

import '../features/insights/presentation/insights_screen.dart';

class YawmyApp extends ConsumerWidget {
  const YawmyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(preferencesProvider);
    final appearance = preferences.valueOrNull?.appearance ?? AppAppearance.system;
    return MaterialApp(
      themeMode: switch (appearance) {
        AppAppearance.system => ThemeMode.system,
        AppAppearance.light => ThemeMode.light,
        AppAppearance.dark => ThemeMode.dark,
      },
      title: 'Yawmy',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'EG'),
      supportedLocales: const [Locale('ar', 'EG'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: YawmyTheme.light,
      darkTheme: YawmyTheme.dark,
      home: preferences.when(
        loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (_, __) => Scaffold(body: Center(child: TextButton(
          onPressed: () => ref.invalidate(preferencesProvider), child: const Text('حاول تاني')))),
        data: (value) => value.onboardingComplete ? const _AppShell() : const OnboardingScreen(),
      ),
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
      body: IndexedStack(index: _index, children: const [HomeScreen(), FocusScreen(), InsightsScreen(), SettingsScreen()]),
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
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings_rounded), label: 'الإعدادات'),
        ],
      ),
    );
  }
}
