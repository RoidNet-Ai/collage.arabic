import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../ads/interstitial_ad.dart';
import '../app_config.dart';
import '../collage/draft.dart';
import '../collage/export.dart';
import '../collage/files.dart';
import '../collage/geometry.dart';
import '../collage/model.dart';
import '../collage/painter.dart';
import '../collage/photo_pick.dart';
import '../collage/sample_photos.dart';
import '../collage/templates.dart';
import '../pro.dart';
import '../ui_shared.dart';
import '../upgrade/pro_store.dart';
import 'done_page.dart';
import 'sheets.dart';

/// The editor: the collage itself, then five tools. Photos are placed in
/// reading order, so the first picture a person adds lands in the top-right
/// frame in Arabic and the top-left in English.
class EditorPage extends ConsumerStatefulWidget {
  const EditorPage({
    super.key,
    required this.template,
    this.debugPhotos,
    this.debugCaption,
    this.debugShape,
    this.debugSelect = false,
    this.debugUndimmedSheet = false,
    this.setup,
    this.initialPhotos,
    this.preset,
  });

  /// Photos picked on the home screen, placed on open with a layout that
  /// fits their count exactly.
  final List<Photo>? initialPhotos;

  /// Occasion preset chosen on the home screen.
  final OccasionPreset? preset;

  /// A setup to open with, from the one-tap "same frame, new photos" card.
  final LastSetup? setup;

  final CollageTemplate template;

  /// Test seam: photos to drop into the empty frames so a widget test can
  /// render a finished-looking collage without a gallery.
  @visibleForTesting
  final List<Photo>? debugPhotos;

  /// Test seams for the store captures: a caption and a shape to open with.
  @visibleForTesting
  final String? debugCaption;
  @visibleForTesting
  final CollageShape? debugShape;

  /// Test seam: select the first filled frame, so a capture can show the crop
  /// sheet without a tap that depends on where the canvas landed.
  @visibleForTesting
  final bool debugSelect;

  /// Test seam: open the caption sheet without the barrier dimming the
  /// collage behind it, so a store capture shows both at their true colours.
  @visibleForTesting
  final bool debugUndimmedSheet;

  @override
  ConsumerState<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends ConsumerState<EditorPage> {
  CollageDraft? _draft;
  bool _busy = false;
  double _zoomAtGestureStart = 1;

  CollageDraft get draft => _draft!;

  bool _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Fail-closed gate at the editor door: a Pro frame restored from a
    // deep link or an old setup falls back to a free frame for non-Pro.
    final proOpen = effectivePro(ref.read(proProvider));
    _draft ??= CollageDraft(
      template: proOpen
          ? widget.template
          : Templates.freeFallbackFor(widget.template),
      rtl: Directionality.of(context) == TextDirection.rtl,
    );
    final debugPhotos = widget.debugPhotos;
    final setup = widget.setup;
    if (!_seeded && setup != null) {
      _seeded = true;
      draft.setTemplate(proOpen ? setup.template : Templates.freeFallbackFor(setup.template));
      draft.setShape(setup.shape);
      draft.setBackground(proOpen || freeBackgrounds.contains(setup.background) ? setup.background : freeBackgrounds.first);
      draft.setCaption(setup.caption);
      final setupFont = CaptionFont.all.firstWhere(
        (f) => f.family == setup.fontFamily,
        orElse: () => CaptionFont.all.first,
      );
      draft.setFont(setupFont.pro && !proOpen ? CaptionFont.all.first : setupFont);
      draft.setCaptionScale(setup.captionScale);
      draft.setCaptionColour(setup.captionColour);
      if (setup.gradientId != null) draft.setGradient(setup.gradientId);
      draft.setGapScale(setup.gapScale);
      draft.setRadiusScale(setup.radiusScale);
      draft.setBorderWidth(setup.borderWidth);
      draft.setCaptionShadow(setup.captionShadow);
      draft.clearTouched();
    }
    if (!_seeded && widget.initialPhotos != null && widget.initialPhotos!.isNotEmpty) {
      _seeded = true;
      draft.addPhotos(widget.initialPhotos!);
      final preset = widget.preset;
      if (preset != null) {
        draft.applyPreset(preset, arabic: Directionality.of(context) == TextDirection.rtl);
      }
      draft.clearTouched();
    }
    if (!_seeded && widget.preset != null) {
      _seeded = true;
      draft.applyPreset(widget.preset!, arabic: Directionality.of(context) == TextDirection.rtl);
      draft.clearTouched();
      // An occasion chosen on the home screen normally arrives with the photos
      // the user just picked; a store capture arrives with the same preset and
      // its own photos, so the frame shows the finished preset, not an empty
      // grid.
      final presetPhotos = widget.debugPhotos;
      if (presetPhotos != null && presetPhotos.isNotEmpty) {
        draft.fillPhotos(presetPhotos);
        if (widget.debugSelect) draft.select(0);
      }
    }
    if (!_seeded && debugPhotos != null && debugPhotos.isNotEmpty) {
      _seeded = true;
      if (widget.debugShape != null) draft.setShape(widget.debugShape!);
      if (widget.debugCaption != null) draft.setCaption(widget.debugCaption!);
      draft.fillPhotos(debugPhotos);
      if (widget.debugSelect) draft.select(0);
    }
  }

  @override
  void dispose() {
    _draft?.dispose();
    super.dispose();
  }

  Future<void> _leave() async {
    if (!draft.isDirty || draft.saved) {
      context.pop();
      return;
    }
    final leave = await confirmAction(
      context,
      title: context.l.discardTitle,
      body: context.l.discardBody,
      confirmLabel: context.l.discard,
      cancelLabel: context.l.keepEditing,
    );
    if (leave && mounted) context.pop();
  }

  Future<void> _pickInto(int index) async {
    // Gallery from an empty frame is multi-pick too: picking 4 photos here
    // grows the layout to 4 slots instead of keeping only the first.
    await _fillEmpty();
  }

  Future<void> _replace(int index) async {
    final l = context.l;
    try {
      final result = await PhotoPick.gallery(limit: 1);
      if (result.photos.isNotEmpty) {
        draft.setPhoto(index, result.photos.first);
        for (final extra in result.photos.skip(1)) {
          extra.dispose();
        }
      } else if (result.failed > 0 && mounted) {
        notice(context, l.pickFailed);
      }
    } catch (_) {
      if (mounted) notice(context, l.permissionPhotos);
    }
  }

  Future<void> _pickCamera(int index) async {
    final l = context.l;
    try {
      final photo = await PhotoPick.camera();
      if (photo != null) draft.setPhoto(index, photo);
    } catch (_) {
      if (mounted) notice(context, l.cameraDenied);
    }
  }

  Future<void> _fillEmpty() async {
    final l = context.l;
    if (draft.filled >= AppConfig.maxPhotos) {
      notice(context, l.maxPhotos);
      return;
    }
    try {
      final result = await PhotoPick.gallery(
          limit: AppConfig.maxPhotos - draft.filled);
      if (result.photos.isEmpty) {
        if (result.failed > 0 && mounted) notice(context, l.pickFailed);
        return;
      }
      if (!mounted) return;
      // addPhotos grows the layout to fit every picked photo: no picked
      // photo is ever silently dropped, from any entry point.
      final placed = draft.addPhotos(result.photos);
      for (final extra in result.photos.skip(placed)) {
        extra.dispose();
      }
      if (result.failed > 0 && mounted) {
        notice(context, l.somePhotosFailed(result.failed));
      }
    } catch (_) {
      if (mounted) notice(context, l.permissionPhotos);
    }
  }

  Future<void> _fillSample() async {
    final count = draft.template.photoCount.clamp(1, AppConfig.maxPhotos);
    final photos = await SamplePhotos.asPhotos(count);
    if (!mounted) return;
    final placed = draft.addPhotos(photos);
    for (final extra in photos.skip(placed)) {
      extra.dispose();
    }
  }

  Future<void> _tapFrame(int index) async {
    if (draft.swapMode) {
      draft.swapFrames(draft.selected ?? index, index);
      return;
    }
    if (draft.photos[index] == null) {
      await _showAddSheet(index);
      return;
    }
    draft.select(index);
  }

  Future<void> _showAddSheet(int index) async {
    final l = context.l;
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l.addPhoto,
                style: Theme.of(sheet).textTheme.titleMedium,
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => Navigator.of(sheet).pop('gallery'),
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(l.choosePhotos),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(sheet).pop('camera'),
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(l.fromCamera),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(sheet).pop('sample'),
                icon: const Icon(Icons.auto_awesome_outlined),
                label: Text(l.samplePhotos),
              ),
            ],
          ),
        ),
      ),
    );
    if (choice == 'gallery') await _pickInto(index);
    if (choice == 'camera') await _pickCamera(index);
    if (choice == 'sample') await _fillSample();
  }

  Future<void> _openFrameSheet() async {
    final pro = effectivePro(ref.read(proProvider));
    await showFramesSheet(context, draft: draft, pro: pro);
  }

  Future<void> _export() async {
    final l = context.l;
    if (draft.isEmpty) {
      notice(context, l.needPhotos);
      return;
    }
    final choice = await showExportSheet(
      context,
      initialSide: AppConfig.defaultExportSide,
      spec: draft.spec,
    );
    if (choice == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final result = await renderCollage(
        spec: draft.spec,
        photos: draft.photos,
        longSide: choice.longSide,
        format: choice.format,
        rtl: draft.rtl,
      );
      final name = CollageFiles.fileName(DateTime.now(), choice.format);
      final saved = await CollageFiles.saveToDevice(
        bytes: result.bytes,
        name: name,
        format: choice.format,
      );
      if (!mounted) return;
      if (!saved) {
        // The person closed the system dialog; nothing was written.
        setState(() => _busy = false);
        return;
      }
      final entry = await CollageFiles.keep(
        bytes: result.bytes,
        name: name,
        template: draft.template,
        result: result,
      );
      draft.markSaved();
      await CollageFiles.keepSetup(draft.spec);
      unawaited(ref.read(recentsProvider.notifier).refresh());
      unawaited(ref.read(lastSetupProvider.notifier).refresh());
      if (!mounted) return;
      setState(() => _busy = false);
      notice(context, l.saved);
      // One interstitial after a successful export, never for Pro.
      await InterstitialAds.maybeShowAfterExport(
        pro: ProStore.instance.pro,
      );
      if (!mounted) return;
      context.push(
        '/done',
        extra: DoneArgs(
          result: result,
          name: name,
          template: draft.template,
          recent: entry,
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        notice(context, l.exportError);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    final store = ref.watch(proProvider);
    return ListenableBuilder(
      listenable: draft,
      builder: (context, _) => PopScope(
        canPop: !draft.isDirty || draft.saved,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _leave();
        },
        child: Scaffold(
          appBar: AppBar(
            leading: BackButton(onPressed: _leave),
            title: Text(
              '${draft.filled}/${draft.template.photoCount}',
              style: theme.textTheme.titleMedium,
            ),
            actions: [
              IconButton(
                tooltip: l.undo,
                onPressed: draft.canUndo ? draft.undo : null,
                icon: const Icon(Icons.undo),
              ),
              IconButton(
                tooltip: l.redo,
                onPressed: draft.canRedo ? draft.redo : null,
                icon: const Icon(Icons.redo),
              ),
              IconButton(
                tooltip: l.export,
                onPressed: _busy ? null : _export,
                icon: const Icon(Icons.download_outlined),
              ),
              const ProBadge(),
              const SizedBox(width: 4),
            ],
          ),
          body: SafeArea(
            top: false,
            child: Stack(
              children: [
                Column(
                  children: [
                    Expanded(child: _stage(theme)),
                    if (!draft.swapMode &&
                        draft.selected != null &&
                        draft.photos[draft.selected!] != null)
                      _selectedBar(theme),
                    if (draft.swapMode)
                      _SwapBar(
                        label: l.swapMode,
                        cancelLabel: l.cancelSwap,
                        onCancel: draft.toggleSwap,
                      )
                    else
                      _toolbar(theme, effectivePro(store)),
                  ],
                ),
                if (_busy)
                  ColoredBox(
                    color: theme.colorScheme.scrim.withValues(alpha: 0.28),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: 14),
                            Text(l.loading),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stage(ThemeData theme) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final spec = draft.spec;
        final width = CollageGeometry.widthFor(
          spec,
          Size(constraints.maxWidth - 10, constraints.maxHeight - 8),
        );
        final geometry = CollageGeometry.forWidth(spec, width);
        return Center(
          child: SizedBox(
            width: geometry.canvas.width,
            height: geometry.canvas.height,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: CollagePainter(
                      spec: spec,
                      images: draft.images,
                      geometry: geometry,
                      selected: draft.selected,
                      selectionColor: theme.colorScheme.primary,
                      showFrameNumbers: draft.isEmpty,
                      rtl: draft.rtl,
                      emptyColor: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                for (var i = 0; i < geometry.frames.length; i++)
                  _cell(geometry.frames[i], i),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _cell(Rect rect, int index) {
    final filled = draft.photos[index] != null;
    return Positioned.fromRect(
      rect: rect,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _tapFrame(index),
        onDoubleTap: filled ? () => draft.resetCrop(index) : null,
        onLongPress: filled
            ? () {
                draft.select(index);
                draft.toggleSwap();
              }
            : null,
        onScaleStart: filled
            ? (_) {
                _zoomAtGestureStart = draft.crops[index].zoom;
                draft.select(index);
              }
            : null,
        onScaleUpdate: filled
            ? (details) {
                draft.zoomTo(index, _zoomAtGestureStart * details.scale);
                final delta = details.focalPointDelta;
                if (delta != Offset.zero && rect.width > 0 && rect.height > 0) {
                  draft.panBy(
                    index,
                    Offset(delta.dx / rect.width, delta.dy / rect.height),
                  );
                }
              }
            : null,
        child: const SizedBox.expand(),
      ),
    );
  }

  Widget _selectedBar(ThemeData theme) {
    final l = context.l;
    final index = draft.selected!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      color: theme.colorScheme.primary.withValues(alpha: 0.08),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          TextButton.icon(
            onPressed: () => _replace(index),
            icon: const Icon(Icons.swap_horiz, size: 18),
            label: Text(l.replaceAction),
          ),
          TextButton.icon(
            onPressed: draft.toggleSwap,
            icon: const Icon(Icons.compare_arrows, size: 18),
            label: Text(l.swapAction),
          ),
          TextButton.icon(
            onPressed: () => showCropSheet(
              context,
              draft: draft,
              index: index,
              onReplace: () => _replace(index),
            ),
            icon: const Icon(Icons.tune, size: 18),
            label: Text(l.adjustAction),
          ),
          TextButton.icon(
            onPressed: () => draft.clearPhoto(index),
            icon: const Icon(Icons.delete_outline, size: 18),
            label: Text(l.deleteAction),
          ),
        ],
        ),
      ),
    );
  }

  Widget _toolbar(ThemeData theme, bool pro) {
    final l = context.l;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          _Tool(
            icon: Icons.add_photo_alternate_outlined,
            label: l.photos,
            onTap: _fillEmpty,
          ),
          _Tool(
            icon: Icons.dashboard_customize_outlined,
            label: l.layoutTool,
            onTap: _openFrameSheet,
          ),
          _Tool(
            icon: Icons.text_fields,
            label: l.caption,
            onTap: () => showCaptionSheet(
                context,
                draft: draft,
                pro: pro,
                undimmed: widget.debugUndimmedSheet,
              ),
          ),
          _Tool(
            icon: Icons.palette_outlined,
            label: l.background,
            onTap: () => showBackgroundSheet(context, draft: draft, pro: pro),
          ),
          _Tool(
            icon: Icons.crop_free,
            label: l.crop,
            onTap: () {
              final index = draft.selected;
              if (index == null) {
                notice(context, l.selectFrameFirst);
                return;
              }
              showCropSheet(context, draft: draft, index: index, onReplace: () => _replace(index));
            },
          ),
        ],
      ),
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 21, color: theme.colorScheme.onSurface),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwapBar extends StatelessWidget {
  const _SwapBar({
    required this.label,
    required this.cancelLabel,
    required this.onCancel,
  });

  final String label;
  final String cancelLabel;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.1),
      ),
      child: Row(
        children: [
          Icon(Icons.swap_horiz, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: theme.textTheme.bodySmall)),
          TextButton(onPressed: onCancel, child: Text(cancelLabel)),
        ],
      ),
    );
  }
}

/// What the editor can be opened with: a frame, and optionally the setup of
/// the last collage so the same shape and caption come back in one tap.
class EditorArgs {
  const EditorArgs({
    required this.template,
    this.setup,
    this.photos,
    this.preset,
  });

  final CollageTemplate template;
  final LastSetup? setup;
  final List<Photo>? photos;
  final OccasionPreset? preset;
}
