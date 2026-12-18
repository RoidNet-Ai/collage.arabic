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
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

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
  Widget build(BuildContext context, WidgetRef ref) {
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
      body: SafeArea(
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
                    onPressed: () => context.push('/frames'),
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(l.startCollage),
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
                    height: 150,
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
                            onTap: () => context.push(
                              '/editor',
                              extra: template,
                            ),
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
                    onDelete: (entry) async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (dialog) => AlertDialog(
                          title: Text(l.recentDeleteTitle),
                          content: Text(l.recentDeleteBody),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(dialog).pop(false),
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
                        await ref.read(recentsProvider.notifier).remove(entry);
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
            const BannerAdBar(),
          ],
        ),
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
    final ordered = <Bitmap?>[
      ...(rtl ? drawn.reversed : drawn),
    ];
    return Container(
      height: 312,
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
  const _RecentStrip({required this.recents, required this.onSend, required this.onDelete});

  final List<RecentCollage> recents;
  final void Function(RecentCollage) onSend;
  final void Function(RecentCollage) onDelete;

  @override
  Widget build(BuildContext context) {
    if (recents.isEmpty) {
      return Container(
        height: 92,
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
      height: 148,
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
                height: 108,
                child: Image.file(
                  File(entry.path),
                  fit: BoxFit.cover,
                  errorBuilder: (context, _, _) => ColoredBox(
                    color: Theme.of(context).colorScheme.surfaceContainerHigh,
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
              ),
              TextButton(
                onPressed: () => onDelete(entry),
                child: Text(context.l.recentDelete),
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
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ProPage()),
            ),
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
                        Text(context.l.proTitle, style: theme.textTheme.titleMedium),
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
                  Icon(Icons.play_circle_outline, color: theme.colorScheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(l.rewardedTitle, style: theme.textTheme.titleMedium),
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
