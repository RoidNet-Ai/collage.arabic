import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../ads/native_ad_card.dart';
import '../ads/rewarded_ad.dart';
import '../app_config.dart';
import '../collage/template_thumb.dart';
import '../collage/templates.dart';
import '../pro.dart';
import '../ui_shared.dart';

/// Every frame the app has, free first. A locked frame still shows what it
/// looks like: hiding Pro frames is how an upgrade page becomes a mystery.
class FramesPage extends ConsumerStatefulWidget {
  const FramesPage({super.key});

  @override
  ConsumerState<FramesPage> createState() => _FramesPageState();
}

class _FramesPageState extends ConsumerState<FramesPage> {
  int? _count;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final store = ref.watch(proProvider);
    final shown = _count == null
        ? Templates.all
        : Templates.all.where((t) => t.photoCount == _count).toList();
    return Scaffold(
      appBar: AppBar(title: Text(l.templatesTitle)),
      body: PageWidth(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) => CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppConfig.pagePadding,
                    4,
                    AppConfig.pagePadding,
                    14,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.framesIntro,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            label: Text(l.allFrames),
                            selected: _count == null,
                            onSelected: (_) => setState(() => _count = null),
                          ),
                          for (var n = 1; n <= 9; n++)
                            ChoiceChip(
                              label: Text(l.photoCount(n)),
                              selected: _count == n,
                              onSelected: (_) => setState(() => _count = n),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConfig.pagePadding,
                ),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 132,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.72,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final template = shown[index];
                    final locked = template.pro && !effectivePro(store);
                    final thumb = TemplateThumb(
                      template: template,
                      locked: locked,
                      onTap: () => locked
                          ? _locked(context)
                          : context.push('/editor', extra: template),
                    );
                    if (!template.forStory) return thumb;
                    return Stack(
                      children: [
                        Positioned.fill(child: thumb),
                        Positioned(
                          top: 6,
                          left: 6,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.surface.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              ),
                              child: Text(
                                '9:16',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }, childCount: shown.length),
                ),
              ),
              if (!store.pro)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppConfig.pagePadding,
                    ),
                    child: NativeAdCard(),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _locked(BuildContext context) async {
    final l = context.l;
    final go = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.proLockedTitle,
              style: Theme.of(sheet).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              l.proLocked,
              style: Theme.of(sheet).textTheme.bodyMedium?.copyWith(
                color: Theme.of(sheet).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => Navigator.of(sheet).pop('pro'),
              child: Text(l.seePro),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(sheet).pop('rewarded'),
              icon: const Icon(Icons.play_circle_outline),
              label: Text(l.rewardedWatch),
            ),
            TextButton(
              onPressed: () => Navigator.of(sheet).pop('later'),
              child: Text(l.notNow),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (go == 'pro') {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const ProPage()));
    } else if (go == 'rewarded') {
      final earned = await RewardedAds.show();
      if (context.mounted) {
        notice(context, earned ? l.rewardedDone : l.rewardedFailed);
      }
    }
  }
}
