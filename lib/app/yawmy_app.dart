import 'package:flutter/material.dart';
import '../l10n/yawmy_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/settings/domain/app_preferences.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/settings/presentation/preferences_controller.dart';
import '../features/settings/presentation/settings_screen.dart';

import '../core/theme/yawmy_theme.dart';
import '../core/widgets/status_panel.dart';
import '../core/widgets/loading_skeleton.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/focus/presentation/focus_screen.dart';

import '../features/insights/presentation/insights_screen.dart';

class YawmyApp extends ConsumerWidget {
  const YawmyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(preferencesProvider);
    final appearance =
        preferences.valueOrNull?.appearance ?? AppAppearance.system;
    final english = preferences.valueOrNull?.language == AppLanguage.english;
    return MaterialApp(
      themeMode: switch (appearance) {
        AppAppearance.system => ThemeMode.system,
        AppAppearance.light => ThemeMode.light,
        AppAppearance.dark => ThemeMode.dark,
      },
      title: 'Yawmy',
      debugShowCheckedModeBanner: false,
      locale: english ? const Locale('en') : const Locale('ar', 'EG'),
      supportedLocales: const [Locale('ar', 'EG'), Locale('en')],
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: english ? YawmyTheme.englishLight : YawmyTheme.light,
      darkTheme: english ? YawmyTheme.englishDark : YawmyTheme.dark,
      home: preferences.when(
        loading:
            () => const Scaffold(
              body: SafeArea(
                child: LoadingSkeleton(layout: SkeletonLayout.settings),
              ),
            ),
        error:
            (_, __) => Scaffold(
              body: SafeArea(
                child: Builder(
                  builder:
                      (context) => Center(
                        child: SingleChildScrollView(
                          child: StatusPanel(
                            icon: Icons.cloud_off_outlined,
                            title: context.yawmy.loadDataError,
                            description: context.yawmy.loadDataHint,
                            actionLabel: context.yawmy.retry,
                            onAction: () => ref.invalidate(preferencesProvider),
                            isError: true,
                          ),
                        ),
                      ),
                ),
              ),
            ),
        data:
            (value) =>
                value.onboardingComplete
                    ? const _AppShell()
                    : const OnboardingScreen(),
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
  int _index = _initialIndex();
  // Focus restores persisted deadlines even before the user opens that tab.
  late final Set<int> _visited = {_index, 1};

  static const _screens = <Widget>[
    HomeScreen(),
    FocusScreen(),
    InsightsScreen(),
    SettingsScreen(),
  ];

  static int _initialIndex() {
    if (!const bool.fromEnvironment('YAWMY_VISUAL_PREVIEW')) return 0;
    final tab = Uri.base.queryParameters['previewTab'];
    return switch (tab) {
      'focus' => 1,
      'insights' => 2,
      'settings' => 3,
      _ => 0,
    };
  }

  static const _icons = [
    Icons.today_outlined,
    Icons.timer_outlined,
    Icons.insights_outlined,
    Icons.settings_outlined,
  ];
  static const _selectedIcons = [
    Icons.today_rounded,
    Icons.timer_rounded,
    Icons.insights_rounded,
    Icons.settings_rounded,
  ];

  void _select(int index) {
    if (index == _index) return;
    setState(() {
      _index = index;
      _visited.add(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.yawmy;
    final labels = [
      copy.appName,
      copy.focusTab,
      copy.insightsTab,
      copy.settingsTab,
    ];
    final wide = MediaQuery.sizeOf(context).width >= 840;
    return Scaffold(
      body: Row(
        children: [
          if (wide) ...[
            SafeArea(
              child: NavigationRail(
                selectedIndex: _index,
                onDestinationSelected: _select,
                labelType: NavigationRailLabelType.all,
                groupAlignment: -0.7,
                leading: Padding(
                  padding: const EdgeInsets.only(top: 20, bottom: 28),
                  child: Semantics(
                    label: copy.appName,
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: YawmyTheme.forest,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.asset('assets/branding/yawmy-mark.png'),
                      ),
                    ),
                  ),
                ),
                destinations: [
                  for (var i = 0; i < labels.length; i++)
                    NavigationRailDestination(
                      icon: Icon(_icons[i]),
                      selectedIcon: Icon(_selectedIcons[i]),
                      label: Text(labels[i]),
                    ),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
          ],
          Expanded(
            key: const ValueKey('application-content'),
            child: IndexedStack(
              index: _index,
              children: [
                for (var i = 0; i < _screens.length; i++)
                  TickerMode(
                    key: ValueKey(i),
                    enabled: i == _index,
                    child:
                        _visited.contains(i)
                            ? _screens[i]
                            : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar:
          wide
              ? null
              : NavigationBar(
                selectedIndex: _index,
                onDestinationSelected: _select,
                destinations: [
                  for (var i = 0; i < labels.length; i++)
                    NavigationDestination(
                      icon: Icon(_icons[i]),
                      selectedIcon: Icon(_selectedIcons[i]),
                      label: labels[i],
                    ),
                ],
              ),
    );
  }
}
