import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../ads/banner_ad_bar.dart';
import '../app_config.dart';
import '../collage/export.dart';
import '../collage/files.dart';
import '../collage/templates.dart';
import '../pro.dart';
import '../review_prompt.dart';
import '../ui_shared.dart';

class DoneArgs {
  const DoneArgs({
    required this.result,
    required this.name,
    required this.template,
    this.recent,
  });

  final ExportResult result;
  final String name;
  final CollageTemplate template;
  final RecentCollage? recent;
}

/// After a save: the file that was made, the two things people do next
/// (send it, make another), and only then the Pro card. Nothing was withheld
/// to get here.
class DonePage extends ConsumerStatefulWidget {
  const DonePage({super.key, required this.args});

  final DoneArgs args;

  @override
  ConsumerState<DonePage> createState() => _DonePageState();
}

class _DonePageState extends ConsumerState<DonePage> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Value moment: the collage is saved. Ask a few seconds in, only
    // while this screen is still current (90-day interval, cap 3).
    Future.delayed(const Duration(seconds: 4), () {
      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent != true) return;
      ReviewPrompt.maybeAskAfterSave();
    });
  }

  Future<void> _saveAgain() async {
    final l = context.l;
    setState(() => _busy = true);
    try {
      final ok = await CollageFiles.saveToDevice(
        bytes: widget.args.result.bytes,
        name: widget.args.name,
        format: widget.args.result.format,
      );
      if (mounted && ok) notice(context, l.saved);
    } catch (_) {
      if (mounted) notice(context, l.exportError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share(Rect? anchor) async {
    final l = context.l;
    setState(() => _busy = true);
    try {
      await CollageFiles.share(
        bytes: widget.args.result.bytes,
        name: widget.args.name,
        format: widget.args.result.format,
        anchor: anchor,
      );
    } catch (_) {
      if (mounted) notice(context, l.shareError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    final result = widget.args.result;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l.savedTitle),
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
                    8,
                    AppConfig.pagePadding,
                    24,
                  ),
                  children: [
                    Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: MediaQuery.sizeOf(context).height * 0.46,
                          ),
                          child: Image.memory(
                            result.bytes,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(l.savedBody, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 4),
                    Text(
                      '${result.width} x ${result.height} - '
                      '${result.megabytes.toStringAsFixed(1)} MB',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Builder(
                      builder: (button) => OutlinedButton.icon(
                        onPressed: _busy
                            ? null
                            : () {
                                final render = button.findRenderObject();
                                final anchor =
                                    render is RenderBox && render.hasSize
                                    ? render.localToGlobal(Offset.zero) &
                                          render.size
                                    : null;
                                _share(anchor);
                              },
                        icon: const Icon(Icons.ios_share),
                        label: Text(l.share),
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _saveAgain,
                      icon: const Icon(Icons.download_outlined),
                      label: Text(l.saveToDevice),
                    ),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: () => context.go('/frames'),
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: Text(l.newCollage),
                    ),
                    const SizedBox(height: 18),
                    const _DoneProCard(),
                  ],
                ),
              ),
              const BannerAdBar(),
            ],
          ),
        ),
      ),
    );
  }
}

class _DoneProCard extends ConsumerWidget {
  const _DoneProCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(proProvider);
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (store.pro) return const SizedBox.shrink();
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
                  Icon(Icons.auto_awesome, color: theme.colorScheme.primary),
                  const SizedBox(width: 10),
                  Text(context.l.proTitle, style: theme.textTheme.titleMedium),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                context.l.proMore,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const ProPage()),
                ),
                child: Text(context.l.seePro),
              ),
            ],
          ),
        );
      },
    );
  }
}
