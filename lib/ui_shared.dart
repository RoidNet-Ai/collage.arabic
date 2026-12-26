import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_config.dart';
import 'collage/model.dart';
import 'collage/templates.dart';
import 'collage/files.dart';
import 'l10n/app_localizations.dart';
import 'ads/rewarded_ad.dart';
import 'upgrade/pro_store.dart';

final prefsProvider = Provider<SharedPreferencesAsync>(
  (ref) => SharedPreferencesAsync(),
);

/// The app's language. Arabic is the default for this product: it is the
/// Arabic-first collage studio, and an English phone still opens in Arabic
/// only if the person chose English before. A first run follows the phone.
final languageProvider = NotifierProvider<AppLanguage, String>(AppLanguage.new);

class AppLanguage extends Notifier<String> {
  @override
  String build() =>
      WidgetsBinding.instance.platformDispatcher.locale.languageCode == 'en'
      ? 'en'
      : 'ar';

  Future<void> restore() async {
    try {
      final code = await ref.read(prefsProvider).getString(AppConfig.localeKey);
      if (ref.mounted && (code == 'ar' || code == 'en')) state = code!;
    } catch (_) {
      // The session stays usable without a stored choice.
    }
  }

  Future<void> select(String code) async {
    state = code;
    try {
      await ref.read(prefsProvider).setString(AppConfig.localeKey, code);
    } catch (_) {
      // Keep the language for this session.
    }
  }
}

final themeModeProvider = NotifierProvider<AppThemeMode, ThemeMode>(
  AppThemeMode.new,
);

class AppThemeMode extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  Future<void> restore() async {
    try {
      final stored = await ref
          .read(prefsProvider)
          .getString(AppConfig.themeKey);
      if (!ref.mounted) return;
      state = switch (stored) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    } catch (_) {
      // System default is the safe fallback.
    }
  }

  Future<void> select(ThemeMode mode) async {
    state = mode;
    try {
      await ref.read(prefsProvider).setString(AppConfig.themeKey, mode.name);
    } catch (_) {
      // Keep the choice for this session.
    }
  }
}

/// The store the whole app reads: one instance, so a purchase on the paywall
/// is seen by every screen that holds content back.
final proProvider = Provider<ProStore>((ref) => ProStore.instance);

/// Paid content is open for Pro, or for this collage after a rewarded
/// video. Ads still show for a rewarded unlock; only Pro removes them.
bool effectivePro(ProStore store) => store.pro || RewardUnlock.active.value;

/// Collages saved on this device, newest first.
final recentsProvider =
    AsyncNotifierProvider<RecentsNotifier, List<RecentCollage>>(
      RecentsNotifier.new,
    );

class RecentsNotifier extends AsyncNotifier<List<RecentCollage>> {
  @override
  Future<List<RecentCollage>> build() => CollageFiles.load();

  Future<void> refresh() async {
    state = AsyncData(await CollageFiles.load());
  }

  Future<void> remove(RecentCollage entry) async {
    await CollageFiles.remove(entry);
    await refresh();
  }
}

/// The setup of the last collage saved here, read once and refreshed after a
/// save, so the home screen can offer the same frame again in one tap.
final lastSetupProvider = AsyncNotifierProvider<LastSetupNotifier, LastSetup?>(
  LastSetupNotifier.new,
);

class LastSetupNotifier extends AsyncNotifier<LastSetup?> {
  @override
  Future<LastSetup?> build() => CollageFiles.loadSetup();

  Future<void> refresh() async {
    state = AsyncData(await CollageFiles.loadSetup());
  }
}

/// The sentences that name a count take it from the app's own data, so a
/// number in the interface cannot drift from what ships.
extension CopyCounts on AppLocalizations {
  String get framesIntro =>
      templatesIntro(Templates.all.length, Templates.free.length);

  String get proMore => proTeaser(
    Templates.pro.length,
    CaptionFont.all.where((f) => f.pro).length,
  );

  String get proFramesBenefit => benefitFrames(Templates.pro.length);

  String get proLocked => proLockedBody(
    Templates.pro.length,
    CaptionFont.all.where((f) => f.pro).length,
  );
}

extension L10n on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this)!;
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';
}

extension Digits on BuildContext {
  /// Latin digits (0-9) in every language, Arabic included: the fleet rule,
  /// and the reason no number here goes through a locale number formatter.
  String num(int value) => '$value';
}

/// The status bar sits on the app's own surface, so its icons are chosen from
/// that colour instead of from a theme default.
SystemUiOverlayStyle overlayStyleFor(Color surface) {
  final dark = surface.computeLuminance() > 0.5;
  final icons = dark ? Brightness.dark : Brightness.light;
  return SystemUiOverlayStyle(
    statusBarColor: surface,
    statusBarIconBrightness: icons,
    statusBarBrightness: dark ? Brightness.light : Brightness.dark,
    systemNavigationBarColor: surface,
    systemNavigationBarIconBrightness: icons,
  );
}

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colours =
      ColorScheme.fromSeed(
        seedColor: AppConfig.seed,
        brightness: brightness,
      ).copyWith(
        primary: dark ? const Color(0xFFE7B49E) : AppConfig.plum,
        onPrimary: dark ? const Color(0xFF3A160F) : Colors.white,
        secondary: dark ? const Color(0xFFE9C07A) : AppConfig.amber,
        onSecondary: dark ? const Color(0xFF3A2A10) : Colors.white,
        surface: dark ? const Color(0xFF17110E) : AppConfig.paper,
        onSurface: dark ? const Color(0xFFF6EDE3) : AppConfig.ink,
        surfaceContainerLow: dark ? const Color(0xFF211913) : AppConfig.cream,
        surfaceContainerHigh: dark
            ? const Color(0xFF2B211A)
            : const Color(0xFFEFE2D2),
        outline: dark ? const Color(0xFF7A6555) : const Color(0xFF8C7A67),
        outlineVariant: dark
            ? const Color(0xFF4A3A2E)
            : const Color(0xFFDCCBB6),
      );
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Almarai',
    colorScheme: colours,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  return base.copyWith(
    scaffoldBackgroundColor: colours.surface,
    textTheme: base.textTheme.copyWith(
      displaySmall: base.textTheme.displaySmall?.copyWith(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        height: 1.2,
      ),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        height: 1.25,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(
        fontSize: 15.5,
        height: 1.55,
      ),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      shape: shape,
      elevation: 0,
      color: colours.surfaceContainerLow,
      margin: EdgeInsets.zero,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colours.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: overlayStyleFor(colours.surface),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 54),
        shape: shape,
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          fontFamily: 'Almarai',
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 54),
        shape: shape,
        side: BorderSide(color: colours.outlineVariant),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colours.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerTheme: DividerThemeData(
      color: colours.outlineVariant,
      thickness: 1,
      space: 1,
    ),
  );
}

/// A chevron that points the way the language reads.
Widget forwardChevron(BuildContext context) => Icon(
  Directionality.of(context) == TextDirection.rtl
      ? Icons.chevron_left
      : Icons.chevron_right,
  size: 20,
);

void notice(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  required String cancelLabel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(false),
          child: Text(cancelLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialog).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// A section heading with its one-line explanation. Every screen here is a
/// studio: a title, a short line, then the work.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.body,
    this.trailing,
  });

  final String title;
  final String? body;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The title scales down rather than breaking: a single Arabic word has no
                // space to wrap at, and Flutter breaks it between letters instead.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
                if (body != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      body!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A tappable row used by Settings and the About screen.
class StudioTile extends StatelessWidget {
  const StudioTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 22, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.bodyLarge),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) trailing! else forwardChevron(context),
          ],
        ),
      ),
    );
  }
}

/// Opens a link in the system browser. A phone with no browser is a notice,
/// not a crash.
Future<void> openExternal(
  BuildContext context,
  Uri uri, {
  String? failure,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = failure ?? AppLocalizations.of(context)!.openFailed;
  try {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) {
      messenger
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  } catch (_) {
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// A page's content, held at the app's page width and centred on a wide screen.
///
/// The phone layout is the layout: on an iPad the same card stretched to 1032
/// points is a phone screen pulled wide, which is what a tablet listing must
/// not show. Below [AppConfig.pageWidth] this changes nothing.
class PageWidth extends StatelessWidget {
  const PageWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppConfig.pageWidth),
      child: child,
    ),
  );
}
