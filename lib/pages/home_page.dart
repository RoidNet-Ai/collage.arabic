import 'dart:io';

import 'package:path/path.dart' as p;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../ads/banner_ad_bar.dart';
import '../ads/native_ad_card.dart';
import '../ads/rewarded_ad.dart';
import '../app_config.dart';
import '../collage/export.dart';
import '../collage/files.dart';
import '../collage/geometry.dart';
import '../collage/model.dart';
import '../collage/photo_pick.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../collage/painter.dart';
import '../collage/sample_photos.dart';
import '../collage/template_thumb.dart';
import '../collage/templates.dart';
import '../pro.dart';
import '../ui_shared.dart';
import 'editor_page.dart';

/// The studio's front door: one example collage, one button to start, the
/// frames, and the three steps. Everything a first-time visitor needs is on
/// this screen without a tutorial.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeWelcome());
  }

  /// One simple explanation on first entry, shown once.
  Future<void> _maybeWelcome() async {
    try {
      final prefs = SharedPreferencesAsync();
      if (await prefs.getBool(AppConfig.onboardingKey) == true) return;
      await prefs.setBool(AppConfig.onboardingKey, true);
    } catch (_) {
      return;
    }
    if (!mounted) return;
    final l = context.l;
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        icon: const Icon(Icons.auto_awesome, size: 36),
        title: Text(l.welcomeTitle),
        content: Text(l.welcomeBody),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: Text(l.welcomeStart),
          ),
        ],
      ),
    );
  }

  /// The main path: pick photos first, the layout fits their count.
  Future<void> _pickAndStart({OccasionPreset? preset}) async {
    if (_busy) return;
    final l = context.l;
    setState(() => _busy = true);
    try {
      final result = await PhotoPick.gallery(limit: AppConfig.maxPhotos);
      if (!mounted) return;
      if (result.photos.isEmpty) {
        if (result.failed > 0) notice(context, l.pickFailed);
        return;
      }
      if (result.failed > 0) {
        notice(context, l.somePhotosFailed(result.failed));
      }
      final template = preset != null
          ? Templates.byId(preset.templateId)
          : Templates.forCount(result.photos.length);
      context.push(
        '/editor',
        extra: EditorArgs(
          template: template,
          photos: result.photos,
          preset: preset,
        ),
      );
    } catch (_) {
      if (mounted) notice(context, l.permissionPhotos);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// A saved collage is worth keeping only if it can go out again, so a tap on
  /// a recent thumbnail opens the share sheet with that file.
  Future<void> _sendRecent(BuildContext context, RecentCollage entry) async {
    final l = context.l;
    try {
      final bytes = await entry.file.readAsBytes();
      await CollageFiles.share(
        bytes: bytes,
        name: p.basename(entry.path),
        format: entry.format == 'png' ? CollageFormat.png : CollageFormat.jpg,
      );
    } catch (_) {
      if (context.mounted) notice(context, l.openFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    final recents =
        ref.watch(recentsProvider).asData?.value ?? const <RecentCollage>[];
    final lastSetup = ref.watch(lastSetupProvider).asData?.value;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.brand, style: theme.textTheme.labelLarge),
        actions: const [ProBadge(), SizedBox(width: 4)],
        leading: IconButton(
          tooltip: l.settings,
          onPressed: () => context.push('/settings'),
          icon: const Icon(Icons.settings_outlined),
        ),
      ),
      body: PageWidth(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppConfig.pagePadding,
                    4,
                    AppConfig.pagePadding,
                    24,
                  ),
                  children: [
                    _Hero(sample: Templates.byId('trio_hero')),
                    const SizedBox(height: 20),
                    Text(l.heroTitle, style: theme.textTheme.displaySmall),
                    const SizedBox(height: 8),
                    Text(
                      l.heroBody,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _busy ? null : () => _pickAndStart(),
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: Text(l.pickPhotosStart),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.pickPhotosHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => context.push('/frames'),
                      icon: const Icon(Icons.dashboard_customize_outlined),
                      label: Text(l.chooseFrame),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          Icons.lock_outline,
                          size: 15,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l.privacyLine,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    SectionHeader(title: l.occasions, body: l.occasionsHint),
                    SizedBox(
                      height: 46 * 2,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: OccasionPreset.all.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final preset = OccasionPreset.all[index];
                          final gradient = CollageGradient.byId(
                            preset.gradientId,
                          )!;
                          return InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: _busy
                                ? null
                                : () => _pickAndStart(preset: preset),
                            child: Container(
                              width: 118,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [gradient.from, gradient.to],
                                ),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  const Icon(
                                    Icons.auto_awesome,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _occasionLabel(context, preset.id),
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 22),
                    SectionHeader(title: l.newFeatures),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final (icon, label) in [
                          (Icons.gradient, l.featGradients),
                          (Icons.filter_vintage_outlined, l.featFilters),
                          (Icons.celebration_outlined, l.featOccasions),
                          (Icons.undo, l.featUndo),
                          (Icons.aspect_ratio, l.featShapes),
                          (Icons.photo_library_outlined, l.featSample),
                        ])
                          Chip(
                            avatar: Icon(icon, size: 17),
                            label: Text(label),
                          ),
                      ],
                    ),
                    if (lastSetup != null) ...[
                      const SizedBox(height: 14),
                      _ReuseCard(
                        setup: lastSetup,
                        onTap: () => context.push(
                          '/editor',
                          extra: EditorArgs(
                            template: lastSetup.template,
                            setup: lastSetup,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 26),
                    SectionHeader(
                      title: l.templatesTitle,
                      body: l.framesIntro,
                      trailing: TextButton(
                        onPressed: () => context.push('/frames'),
                        child: Text(l.seeAll),
                      ),
                    ),
                    SizedBox(
                      height: 75 * 2,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.zero,
                        itemCount: Templates.free.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final template = Templates.free[index];
                          return SizedBox(
                            width: 104,
                            child: TemplateThumb(
                              template: template,
                              onTap: () =>
                                  context.push('/editor', extra: template),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 26),
                    SectionHeader(title: l.howTitle),
                    _Step(number: 1, text: l.how1),
                    _Step(number: 2, text: l.how2),
                    _Step(number: 3, text: l.how3),
                    const SizedBox(height: 20),
                    SectionHeader(
                      title: l.recent,
                      body: recents.isEmpty ? l.recentEmpty : null,
                    ),
                    _RecentStrip(
                      recents: recents,
                      onSend: (entry) => _sendRecent(context, entry),
                      onEdit: (entry) => context.push(
                        '/editor',
                        extra: EditorArgs(template: entry.template),
                      ),
                      onDelete: (entry) async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (dialog) => AlertDialog(
                            title: Text(l.recentDeleteTitle),
                            content: Text(l.recentDeleteBody),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(dialog).pop(false),
                                child: Text(l.cancel),
                              ),
                              TextButton(
                                onPressed: () => Navigator.of(dialog).pop(true),
                                child: Text(l.recentDelete),
                              ),
                            ],
                          ),
                        );
                        if (ok == true) {
                          await ref
                              .read(recentsProvider.notifier)
                              .remove(entry);
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    const _RewardedCard(),
                    const SizedBox(height: 12),
                    const _ProTeaser(),
                    const NativeAdCard(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      // Slim bottom bar with the banner fully above it (fleet rule).
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BannerAdBar(),
          NavigationBar(
            height: 60,
            selectedIndex: 0,
            onDestinationSelected: (index) {
              if (index == 1) context.push('/frames');
              if (index == 2) context.push('/settings');
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                label: l.homeTab,
              ),
              NavigationDestination(
                icon: const Icon(Icons.dashboard_customize_outlined),
                label: l.framesTab,
              ),
              NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                label: l.settings,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The example collage on the front screen. It is the app's own painter, the
/// app's own frames and the app's own drawn sample pictures, so what a visitor
/// sees here is exactly what the app makes: a print of three pictures with an
/// Arabic caption, in a white matte.
class _Hero extends StatelessWidget {
  const _Hero({required this.sample});

  final CollageTemplate sample;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final rtl = context.isArabic;
    final spec = CollageSpec(
      template: sample,
      shape: CollageShape.portrait,
      background: dark ? scheme.surfaceContainerHigh : const Color(0xFFFFFFFF),
      crops: const [],
      caption: rtl ? AppConfig.sampleCaptionAr : AppConfig.sampleCaptionEn,
      fontFamily: 'Almarai',
      captionScale: 0.9,
      captionColour: dark ? scheme.onSurface : AppConfig.ink,
    );
    final geometry = CollageGeometry.forWidth(spec, 360);
    final drawn = SamplePhotos.all().take(sample.photoCount).toList();
    final ordered = <Bitmap?>[...(rtl ? drawn.reversed : drawn)];
    return Container(
      height: 78 * 4,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? scheme.surfaceContainerHigh : const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.18),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: geometry.canvas.width,
            height: geometry.canvas.height,
            child: CustomPaint(
              painter: CollagePainter(
                spec: spec,
                images: ordered,
                geometry: geometry,
                rtl: rtl,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Text(
              context.num(number),
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(text, style: theme.textTheme.bodyMedium),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentStrip extends StatelessWidget {
  const _RecentStrip({
    required this.recents,
    required this.onSend,
    required this.onDelete,
    required this.onEdit,
  });

  final List<RecentCollage> recents;
  final void Function(RecentCollage) onSend;
  final void Function(RecentCollage) onDelete;
  final void Function(RecentCollage) onEdit;

  @override
  Widget build(BuildContext context) {
    if (recents.isEmpty) {
      return Container(
        height: 46 * 2,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: Icon(
          Icons.photo_library_outlined,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      );
    }
    return SizedBox(
      height: 44 * 4,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: recents.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final entry = recents[index];
          return Column(
            children: [
              InkWell(
                onTap: () => onSend(entry),
                borderRadius: BorderRadius.circular(14),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 86,
                    height: 54 * 2,
                    child: Image.file(
                      File(entry.path),
                      fit: BoxFit.cover,
                      errorBuilder: (context, _, _) => ColoredBox(
                        color: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHigh,
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: () => onEdit(entry),
                    child: Text(context.l.edit),
                  ),
                  TextButton(
                    onPressed: () => onDelete(entry),
                    child: Text(context.l.recentDelete),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProTeaser extends ConsumerWidget {
  const _ProTeaser();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(proProvider);
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (store.pro) return const SizedBox.shrink();
        final theme = Theme.of(context);
        return Material(
          color: theme.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const ProPage())),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome, color: theme.colorScheme.primary),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l.proTitle,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          context.l.proMore,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                  forwardChevron(context),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// One tap back into the last collage's frame, shape and caption style, with
/// the photos left to pick. It sits under the start button, never in front of
/// it: the three steps stay the only path to a first save.
class _ReuseCard extends StatelessWidget {
  const _ReuseCard({required this.setup, required this.onTap});

  final LastSetup setup;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          child: Row(
            children: [
              SizedBox(
                width: 52,
                height: 52,
                child: TemplateThumb(
                  template: setup.template,
                  showCount: false,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.reuseTitle, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      l.reuseBody,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rewarded entry, visible on home before any free limit: one video opens
/// the Pro frames, fonts and colours for this collage. Hidden for Pro.
class _RewardedCard extends ConsumerWidget {
  const _RewardedCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(proProvider);
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (store.pro) return const SizedBox.shrink();
        final l = context.l;
        final theme = Theme.of(context);
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.play_circle_outline,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l.rewardedTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                l.rewardedBody,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final earned = await RewardedAds.show();
                  if (context.mounted) {
                    notice(context, earned ? l.rewardedDone : l.rewardedFailed);
                  }
                },
                icon: const Icon(Icons.play_arrow),
                label: Text(l.rewardedWatch),
              ),
            ],
          ),
        );
      },
    );
  }
}

String _occasionLabel(BuildContext context, String id) => switch (id) {
  'birthday' => context.l.occBirthday,
  'wedding' => context.l.occWedding,
  'baby' => context.l.occBaby,
  'graduation' => context.l.occGraduation,
  'travel' => context.l.occTravel,
  'ramadan' => context.l.occRamadan,
  'family' => context.l.occFamily,
  _ => context.l.occStory,
};
