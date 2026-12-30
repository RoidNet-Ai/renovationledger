import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/ads/banner_ad_bar.dart';
import 'core/ads/fullscreen_ads.dart';
import 'core/double_back_exit.dart';
import 'core/theme.dart';
import 'data/store.dart';
import 'ui/intro.dart';
import 'ui/library_page.dart';
import 'ui/paywall.dart';
import 'ui/records_page.dart';
import 'ui/settings_page.dart';
import 'ui/signature_page.dart';
import 'ui/tools_page.dart';
import 'ui/widgets.dart';

/// The controller is reachable from every screen and rebuilds its subtree
/// when a record, a setting or a checklist answer changes.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this widget');
    return scope!.notifier!;
  }
}

class RoidApp extends StatefulWidget {
  const RoidApp({super.key, required this.controller, this.showIntro = false});
  final AppController controller;
  final bool showIntro;

  @override
  State<RoidApp> createState() => _RoidAppState();
}

class _RoidAppState extends State<RoidApp> with WidgetsBindingObserver {
  bool _resumed = true;
  DateTime? _backgroundAt;
  late bool _intro = widget.showIntro;
  bool _paywallShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final resumed = state == AppLifecycleState.resumed;
    if (!resumed) {
      _backgroundAt = DateTime.now();
    } else if (_backgroundAt != null) {
      // App-open ad on warm resume only, never cold start.
      FullscreenAds.maybeShowAppOpen(
          DateTime.now().difference(_backgroundAt!));
      _backgroundAt = null;
    }
    if (resumed != _resumed) setState(() => _resumed = resumed);
  }

  Future<void> _afterIntro() async {
    setState(() => _intro = false);
    unawaited(_rememberIntroSeen());
    // The paywall once, right after onboarding. Closing it shows the
    // discount; closing that goes home.
    if (_paywallShown) return;
    _paywallShown = true;
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('paywall_seen') ?? false) return;
    await prefs.setBool('paywall_seen', true);
    if (!mounted) return;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    // The navigator lives under MaterialApp; use its context via the
    // root shell key so the sheet opens above home.
    final navigatorContext = RootShell.navigatorKey.currentContext;
    if (navigatorContext != null && navigatorContext.mounted) {
      await showPaywall(navigatorContext);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return AppScope(
      controller: controller,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final language = controller.language;
          final chosen = language == 'system' ? null : Locale(language);
          final arabic = controller.arabic;
          return TickerMode(
            enabled: _resumed,
            child: MaterialApp(
              navigatorKey: RootShell.navigatorKey,
              title: controller.spec.nameEn,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.build(controller.spec, Brightness.light,
                  arabic: arabic),
              darkTheme: AppTheme.build(controller.spec, Brightness.dark,
                  arabic: arabic),
              locale: chosen,
              supportedLocales: const [Locale('en'), Locale('ar')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              builder: (context, child) {
                final c = AppScope.of(context);
                return ColoredBox(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: Column(
                    children: [
                      if (c.exampleActive)
                        SafeArea(
                            bottom: false, child: const ExampleNotice()),
                      Expanded(child: child ?? const SizedBox.shrink()),
                    ],
                  ),
                );
              },
              home: _intro
                  ? IntroPages(onDone: _afterIntro)
                  : const RootShell(),
            ),
          );
        },
      ),
    );
  }
}

Future<void> _rememberIntroSeen() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('intro_seen', true);
}

/// The shell: five tabs, a slim bottom bar with the banner above it on
/// every tab (collapsing when unfilled), and double-back to exit.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;
  final DoubleBackExit _doubleBack = DoubleBackExit();

  static const List<({String id, Widget page, IconData icon, IconData selectedIcon})>
      _tabs = [
    (id: 'home', page: SignaturePage(), icon: Icons.home_outlined, selectedIcon: Icons.home),
    (id: 'records', page: RecordsPage(), icon: Icons.receipt_long_outlined, selectedIcon: Icons.receipt_long),
    (id: 'tools', page: ToolsPage(), icon: Icons.summarize_outlined, selectedIcon: Icons.summarize),
    (id: 'library', page: LibraryPage(), icon: Icons.menu_book_outlined, selectedIcon: Icons.menu_book),
    (id: 'settings', page: SettingsPage(), icon: Icons.tune_outlined, selectedIcon: Icons.tune),
  ];

  String _label(String id, AppController c) {
    final s = c.strings;
    return switch (id) {
      'home' => s.t('tabHome'),
      'records' => s.t('tabRecords'),
      'tools' => s.t('tabTools'),
      'library' => s.t('tabLibrary'),
      _ => s.t('tabSettings'),
    };
  }

  void _onBack(bool didPop) {
    if (didPop) return;
    if (_index != 0) {
      // Back from another tab returns home first.
      setState(() => _index = 0);
      _doubleBack.reset();
      return;
    }
    if (_doubleBack.registerPress(DateTime.now())) {
      SystemNavigator.pop();
      return;
    }
    final s = AppScope.of(context).strings;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(s.t('exitNotice')),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => _onBack(didPop),
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: _index,
            children: [for (final tab in _tabs) tab.page],
          ),
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BannerAdBar(),
            NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) {
                setState(() => _index = i);
                _doubleBack.reset();
              },
              destinations: [
                for (final tab in _tabs)
                  NavigationDestination(
                    icon: Icon(tab.icon),
                    selectedIcon: Icon(tab.selectedIcon),
                    label: _label(tab.id, c),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
