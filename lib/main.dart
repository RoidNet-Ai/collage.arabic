import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'ads/ads_init.dart';
import 'ads/app_open_ad.dart';
import 'ads/interstitial_ad.dart';
import 'ads/rewarded_ad.dart';
import 'app_config.dart';
import 'collage/model.dart';
import 'collage/sample_photos.dart';
import 'collage/templates.dart';
import 'l10n/app_localizations.dart';
import 'l10n/delegates.dart';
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
            return EditorPage(
              template: extra.template,
              setup: extra.setup,
              initialPhotos: extra.photos,
              preset: extra.preset,
            );
          }
          return EditorPage(
            template: extra is CollageTemplate ? extra : Templates.byId('quad_grid'),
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
      // Deep link: collagestudio://start/<count> opens the editor with that
      // many sample photos through the same add-photos path as a gallery
      // pick (also the release-proof entry). /occasion/<id> likewise.
      GoRoute(
        path: '/start/:count',
        builder: (_, state) {
          final count =
              (int.tryParse(state.pathParameters['count'] ?? '4') ?? 4)
                  .clamp(1, AppConfig.maxPhotos);
          return _SampleStartPage(count: count);
        },
      ),
      GoRoute(
        path: '/occasion/:id',
        builder: (_, state) {
          final preset = OccasionPreset.byId(state.pathParameters['id'] ?? '');
          return _SampleStartPage(
            count: preset == null
                ? 4
                : Templates.byId(preset.templateId).photoCount,
            preset: preset,
          );
        },
      ),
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
      localizationsDelegates: appLocalizationsDelegates,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: mode,
    );
  }
}


/// Opens the editor seeded with sample photos (deep-link entry).
class _SampleStartPage extends StatefulWidget {
  const _SampleStartPage({required this.count, this.preset});
  final int count;
  final OccasionPreset? preset;

  @override
  State<_SampleStartPage> createState() => _SampleStartPageState();
}

class _SampleStartPageState extends State<_SampleStartPage> {
  List<Photo>? _photos;

  @override
  void initState() {
    super.initState();
    SamplePhotos.asPhotos(widget.count).then((photos) {
      if (mounted) setState(() => _photos = photos);
    });
  }

  @override
  Widget build(BuildContext context) {
    final photos = _photos;
    if (photos == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return EditorPage(
      template: widget.preset != null
          ? Templates.byId(widget.preset!.templateId)
          : Templates.forCount(widget.count),
      initialPhotos: photos,
      preset: widget.preset,
    );
  }
}
