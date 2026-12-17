import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app_config.dart';
import '../collage/template_thumb.dart';
import '../collage/templates.dart';
import '../pro.dart';
import '../ui_shared.dart';

/// Every frame the app has, free first. A locked frame still shows what it
/// looks like: hiding Pro frames is how an upgrade page becomes a mystery.
class FramesPage extends ConsumerWidget {
  const FramesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final store = ref.watch(proProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.templatesTitle)),
      body: ListenableBuilder(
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
                child: Text(
                  l.framesIntro,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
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
                  final template = Templates.all[index];
                  final locked = template.pro && !store.pro;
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
                }, childCount: Templates.all.length),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  Future<void> _locked(BuildContext context) async {
    final l = context.l;
    final go = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.proLockedTitle, style: Theme.of(sheet).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              l.proLocked,
              style: Theme.of(sheet).textTheme.bodyMedium?.copyWith(
                color: Theme.of(sheet).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => Navigator.of(sheet).pop(true),
              child: Text(l.seePro),
            ),
            TextButton(
              onPressed: () => Navigator.of(sheet).pop(false),
              child: Text(l.notNow),
            ),
          ],
        ),
      ),
    );
    if (go == true && context.mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const ProPage()),
      );
    }
  }
}
