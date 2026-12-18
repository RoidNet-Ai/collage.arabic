import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'ads/ads_init.dart';
import 'ads/app_open_ad.dart';
import 'ads/interstitial_ad.dart';
import 'ads/rewarded_ad.dart';
import 'collage/templates.dart';
import 'l10n/app_localizations.dart';
import 'pages/done_page.dart';
import 'pages/editor_page.dart';
import 'pages/frames_page.dart';
import 'pages/home_page.dart';
import 'pages/settings_page.dart';
import 'ui_shared.dart';
import 'upgrade/pro_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Consent and the ads SDK run beside the first frame, never in front of it.
  // start() does not throw: a build that cannot initialise ads runs with them
  // off instead of taking the app down.
  unawaited(AdsInit.start());
  // The store is read beside the first frame too: a slow or missing store
  // never holds the app back, and the free app works without one.
  unawaited(ProStore.instance.start());
  runApp(const ProviderScope(child: CollageApp()));
}

class CollageApp extends ConsumerStatefulWidget {
  const CollageApp({super.key});

  @override
  ConsumerState<CollageApp> createState() => _CollageAppState();
}

class _CollageAppState extends ConsumerState<CollageApp>
    with WidgetsBindingObserver {
  late final GoRouter _router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const HomePage()),
      GoRoute(path: '/frames', builder: (_, _) => const FramesPage()),
      GoRoute(
        path: '/editor',
        builder: (_, state) {
          final extra = state.extra;
          if (extra is EditorArgs) {
            return EditorPage(template: extra.template, setup: extra.setup);
          }
          return EditorPage(
            template: extra is CollageTemplate ? extra : Templates.free[4],
          );
        },
      ),
      GoRoute(
        path: '/done',
        builder: (_, state) => state.extra is DoneArgs
            ? DonePage(args: state.extra! as DoneArgs)
            : const FramesPage(),
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
    ],
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Stored choices are read after the first frame so nothing blocks launch.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(languageProvider.notifier).restore();
      ref.read(themeModeProvider.notifier).restore();
    });
    AdsInit.whenReady().then((_) {
      InterstitialAds.preload();
      AppOpenAds.preload();
      RewardedAds.preload();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      AppOpenAds.noteBackgrounded();
    }
    if (state == AppLifecycleState.resumed) {
      AppOpenAds.maybeShowOnResume(
        pro: ProStore.instance.pro,
        allowed: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(languageProvider);
    final mode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.brand,
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      locale: Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: mode,
    );
  }
}
