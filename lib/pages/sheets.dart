import 'package:material_ui/material_ui.dart';

import '../app_config.dart';
import '../collage/crop.dart';
import '../collage/draft.dart';
import '../collage/export.dart';
import '../collage/model.dart';
import '../collage/stickers.dart';
import '../collage/template_thumb.dart';
import '../collage/templates.dart';
import '../ui_shared.dart';

Future<T?> _sheet<T>(
  BuildContext context, {
  required Widget Function(BuildContext) builder,
  bool scrollControlled = false,
  Color? barrierColor,
}) {
  return showModalBottomSheet<T>(
    context: context,
    showDragHandle: true,
    isScrollControlled: scrollControlled,
    // A store capture wants the sheet over the collage at its own colours; a
    // barrier over it turns most of the image flat grey. The app always dims.
    barrierColor: barrierColor,
    builder: (sheet) => SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheet).bottom,
        ),
        child: builder(sheet),
      ),
    ),
  );
}

/// The frame picker inside the editor. Locked frames stay visible and lead to
/// the one paywall instead of being hidden.
Future<void> showFramesSheet(
  BuildContext context, {
  required CollageDraft draft,
  required bool pro,
}) {
  return _sheet<void>(
    context,
    builder: (sheet) => SizedBox(
      height: MediaQuery.sizeOf(sheet).height * 0.92,
      child: ListenableBuilder(
        listenable: draft,
        builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
            child: Text(
              context.l.templatesTitle,
              style: Theme.of(sheet).textTheme.titleMedium,
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l.shape,
                  style: Theme.of(sheet).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  context.l.socialSizes,
                  style: Theme.of(sheet).textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final shape in CollageShape.values)
                      ChoiceChip(
                        label: Text('${_shapeName(context, shape)} ${shape.ratio}'),
                        selected: draft.shape == shape,
                        onSelected: (_) => draft.setShape(shape),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                _StyleSliders(draft: draft),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: draft.filled >= 2 ? draft.shufflePhotos : null,
                      icon: const Icon(Icons.shuffle, size: 18),
                      label: Text(context.l.shuffle),
                    ),
                    for (final preset in OccasionPreset.all)
                      ActionChip(
                        label: Text(_occasionName(context, preset.id)),
                        onPressed: () => draft.applyPreset(
                          preset,
                          arabic: context.isArabic,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 110,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.74,
              ),
              itemCount: Templates.all.length,
              itemBuilder: (context, index) {
                final template = Templates.all[index];
                final locked = template.pro && !pro;
                return TemplateThumb(
                  template: template,
                  locked: locked,
                  selected: template.id == draft.template.id,
                  onTap: () {
                    if (locked) return;
                    if (!draft.setTemplate(template)) {
                      notice(context, context.l.layoutTooSmall);
                    }
                  },
                );
              },
            ),
          ),
        ],
        ),
      ),
    ),
  );
}

String _shapeName(BuildContext context, CollageShape shape) =>
    switch (shape) {
      CollageShape.square => context.l.shapeSquare,
      CollageShape.portrait => context.l.shapePortrait,
      CollageShape.post => context.l.shapePost,
      CollageShape.story => context.l.shapeStory,
      CollageShape.tall => context.l.shapeTall2,
      CollageShape.wide => context.l.shapeWide,
      CollageShape.landscape => context.l.shapeLandscape,
    };

String _occasionName(BuildContext context, String id) => switch (id) {
  'birthday' => context.l.occBirthday,
  'wedding' => context.l.occWedding,
  'baby' => context.l.occBaby,
  'graduation' => context.l.occGraduation,
  'travel' => context.l.occTravel,
  'ramadan' => context.l.occRamadan,
  'family' => context.l.occFamily,
  _ => context.l.occStory,
};

/// Spacing, corners and photo border, live over the canvas.
class _StyleSliders extends StatelessWidget {
  const _StyleSliders({required this.draft});
  final CollageDraft draft;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    Widget row(String label, double value, double max, ValueChanged<double> onChanged) {
      return Row(
        children: [
          SizedBox(width: 86, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(child: Slider(value: value.clamp(0, max), min: 0, max: max, onChanged: onChanged)),
        ],
      );
    }

    return Column(
      children: [
        row(l.gap, draft.gapScale, 3, draft.setGapScale),
        row(l.corners, draft.radiusScale, 3, draft.setRadiusScale),
        row(l.border, draft.borderWidth, 0.03, draft.setBorderWidth),
        if (draft.borderWidth > 0)
          Wrap(
            spacing: 10,
            children: [
              for (final colour in captionColours)
                _Swatch(
                  colour: colour,
                  selected: draft.borderColour == colour,
                  onTap: () => draft.setBorderColour(colour),
                ),
            ],
          ),
      ],
    );
  }
}

/// Caption editor: text, face, size and colour, live over the canvas.
Future<void> showCaptionSheet(
  BuildContext context, {
  required CollageDraft draft,
  required bool pro,
  bool undimmed = false,
}) {
  final controller = TextEditingController(text: draft.caption);
  return _sheet<void>(
    context,
    scrollControlled: true,
    barrierColor: undimmed ? const Color(0x00000000) : null,
    builder: (sheet) => ListenableBuilder(
      listenable: draft,
      builder: (context, _) => SingleChildScrollView(
        child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l.caption, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLength: 60,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                hintText: context.l.captionHint,
                border: const OutlineInputBorder(),
                counterText: '',
              ),
              onChanged: draft.setCaption,
            ),
            const SizedBox(height: 14),
            Text(
              context.l.captionFont,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final font in CaptionFont.all)
                  ChoiceChip(
                    label: Text(
                      font.family,
                      style: TextStyle(fontFamily: font.family, fontSize: 15),
                    ),
                    selected: draft.font.id == font.id,
                    avatar: font.pro && !pro
                        ? const Icon(Icons.lock_outline, size: 15)
                        : null,
                    onSelected: (_) {
                      if (font.pro && !pro) {
                        notice(context, context.l.proLockedTitle);
                        return;
                      }
                      draft.setFont(font);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  context.l.captionSize,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                Expanded(
                  child: Slider(
                    value: draft.captionScale,
                    min: 0.6,
                    max: 2,
                    divisions: 14,
                    onChanged: draft.setCaptionScale,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 10,
              children: [
                for (final colour in captionColours)
                  _Swatch(
                    colour: colour,
                    selected: draft.captionColour == colour,
                    onTap: () => draft.setCaptionColour(colour),
                  ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l.captionShadow),
              value: draft.captionShadow,
              onChanged: draft.setCaptionShadow,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      controller.clear();
                      draft.setCaption('');
                    },
                    child: Text(context.l.noCaption),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(sheet).pop(),
                    child: Text(context.l.done),
                  ),
                ),
              ],
            ),
          ],
        ),
        ),
      ),
    ),
  );
}

Future<void> showBackgroundSheet(
  BuildContext context, {
  required CollageDraft draft,
  required bool pro,
}) {
  return _sheet<void>(
    context,
    builder: (sheet) => ListenableBuilder(
      listenable: draft,
      builder: (context, _) => SingleChildScrollView(
        child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l.backgroundColour,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(context.l.gradients, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final gradient in CollageGradient.all)
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      if (gradient.pro && !pro) {
                        notice(context, context.l.proLockedTitle);
                        return;
                      }
                      draft.setGradient(gradient.id);
                    },
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [gradient.from, gradient.to],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: draft.gradientId == gradient.id
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outlineVariant,
                          width: draft.gradientId == gradient.id ? 3 : 1,
                        ),
                      ),
                      child: gradient.pro && !pro
                          ? const Icon(Icons.lock_outline, size: 17)
                          : null,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(context.l.solidColours, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final colour in freeBackgrounds)
                  _Swatch(
                    colour: colour,
                    selected: draft.gradientId == null && draft.background == colour,
                    onTap: () => draft.setBackground(colour),
                  ),
                for (final colour in proBackgrounds)
                  _Swatch(
                    colour: colour,
                    selected: draft.gradientId == null && draft.background == colour,
                    locked: !pro,
                    onTap: () {
                      if (!pro) {
                        notice(context, context.l.proLockedTitle);
                        return;
                      }
                      draft.setBackground(colour);
                    },
                  ),
              ],
            ),
          ],
        ),
        ),
      ),
    ),
  );
}

/// Crop controls for the selected frame. The canvas itself takes the gesture;
/// this sheet is for people who would rather nudge than pinch.
Future<void> showCropSheet(
  BuildContext context, {
  required CollageDraft draft,
  required int index,
  VoidCallback? onReplace,
}) {
  return _sheet<void>(
    context,
    builder: (sheet) => ListenableBuilder(
      listenable: draft,
      builder: (context, _) {
        final crop = draft.crops[index];
        final adjust = draft.adjustAt(index);
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l.frame((index + 1).toString()),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                context.l.dragHint,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              Row(
                children: [
                  Text(
                    context.l.zoom,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  Expanded(
                    child: Slider(
                      value: crop.zoom,
                      min: 1,
                      max: 4,
                      onChanged: (value) => draft.zoomTo(index, value),
                    ),
                  ),
                  Text(context.num((crop.zoom * 100).round())),
                ],
              ),
              Text(
                context.l.filters,
                style: Theme.of(sheet).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final id in PhotoAdjust.filterIds)
                    ActionChip(
                      label: Text(_filterName(context, id)),
                      onPressed: () =>
                          draft.setAdjust(index, adjust.withFilter(id)),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                context.l.adjustments,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              _AdjustSlider(
                label: context.l.brightness,
                value: adjust.brightness,
                onChanged: (value) =>
                    draft.setAdjust(index, adjust.withBrightness(value)),
              ),
              _AdjustSlider(
                label: context.l.contrast,
                value: adjust.contrast,
                onChanged: (value) =>
                    draft.setAdjust(index, adjust.withContrast(value)),
              ),
              _AdjustSlider(
                label: context.l.warmth,
                value: adjust.warmth,
                onChanged: (value) =>
                    draft.setAdjust(index, adjust.withWarmth(value)),
              ),
              Row(
                children: [
                  SizedBox(
                    width: 96,
                    child: Text(context.l.saturation,
                        style: Theme.of(sheet).textTheme.bodySmall),
                  ),
                  Expanded(
                    child: Slider(
                      value: adjust.saturation.clamp(-1, 0.6),
                      min: -1,
                      max: 0.6,
                      onChanged: (value) => draft.setAdjust(
                          index, adjust.withSaturation(value)),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () => draft.rotatePhoto(index),
                    icon: const Icon(Icons.rotate_90_degrees_cw_outlined, size: 18),
                    label: Text(context.l.rotate),
                  ),
                  TextButton.icon(
                    onPressed: () => draft.flipPhoto(index),
                    icon: const Icon(Icons.flip_outlined, size: 18),
                    label: Text(context.l.flip),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: context.l.resetAdjust,
                    onPressed: () => draft.resetAdjust(index),
                    icon: const Icon(Icons.restart_alt, size: 20),
                  ),
                ],
              ),
              Text(
                context.l.stickers,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 56,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: Stickers.all.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final id = i == 0 ? null : Stickers.all[i - 1];
                    final chosen = draft.stickerAt(index) == id;
                    return _StickerChip(
                      id: id,
                      colour: draft.captionColour,
                      selected: chosen,
                      onTap: () => draft.setSticker(index, id),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => draft.resetCrop(index),
                      icon: const Icon(Icons.restart_alt, size: 18),
                      label: Text(context.l.fitPhoto),
                    ),
                  ),
                  if (onReplace != null) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(sheet).pop();
                          onReplace();
                        },
                        icon: const Icon(Icons.swap_horiz, size: 18),
                        label: Text(context.l.replaceAction),
                      ),
                    ),
                  ],
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        draft.clearPhoto(index);
                        Navigator.of(sheet).pop();
                      },
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: Text(context.l.removePhoto),
                    ),
                  ),
                ],
              ),
            ],
          ),
          ),
        );
      },
    ),
  );
}

String _filterName(BuildContext context, String id) => switch (id) {
  'warm' => context.l.filterWarm,
  'cool' => context.l.filterCool,
  'mono' => context.l.filterMono,
  'sepia' => context.l.filterSepia,
  'vivid' => context.l.filterVivid,
  'soft' => context.l.filterSoft,
  _ => context.l.filterNone,
};

class ExportChoice {
  const ExportChoice({required this.format, required this.longSide});

  final CollageFormat format;
  final int longSide;
}

Future<ExportChoice?> showExportSheet(
  BuildContext context, {
  required int initialSide,
  required CollageSpec spec,
}) {
  var format = CollageFormat.jpg;
  var side = initialSide;
  return _sheet<ExportChoice>(
    context,
    builder: (sheet) => StatefulBuilder(
      builder: (context, setState) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l.exportTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              context.l.firstSaveNote,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 18),
            Text(context.l.formatLabel, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            SegmentedButton<CollageFormat>(
              segments: const [
                ButtonSegment(value: CollageFormat.jpg, label: Text('JPG')),
                ButtonSegment(value: CollageFormat.png, label: Text('PNG')),
              ],
              selected: {format},
              onSelectionChanged: (value) =>
                  setState(() => format = value.first),
            ),
            const SizedBox(height: 18),
            Text(context.l.resolution, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final option in AppConfig.exportSides)
                  ChoiceChip(
                    label: Text('${option}px'),
                    selected: side == option,
                    onSelected: (_) => setState(() => side = option),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              context.l.resolutionNote(side.toString()),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => Navigator.of(sheet).pop(
                ExportChoice(format: format, longSide: side),
              ),
              icon: const Icon(Icons.download_outlined),
              label: Text(context.l.saveToDevice),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.colour,
    required this.selected,
    required this.onTap,
    this.locked = false,
  });

  final Color colour;
  final bool selected;
  final VoidCallback onTap;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: colour,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 3 : 1,
          ),
        ),
        child: locked
            ? Icon(
                Icons.lock_outline,
                size: 17,
                color: colour.computeLuminance() > 0.5
                    ? const Color(0x99000000)
                    : const Color(0xCCFFFFFF),
              )
            : null,
      ),
    );
  }
}

class _AdjustSlider extends StatelessWidget {
  const _AdjustSlider({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 96,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: PhotoAdjust.min,
            max: PhotoAdjust.max,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 34,
          child: Text(
            context.num((value * 100).round()),
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _StickerChip extends StatelessWidget {
  const _StickerChip({
    required this.id,
    required this.colour,
    required this.selected,
    required this.onTap,
  });

  final String? id;
  final Color colour;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Center(
          child: id == null
              ? Icon(Icons.block, size: 20, color: scheme.onSurfaceVariant)
              : CustomPaint(
                  size: const Size(30, 30),
                  painter: _StickerPainter(id: id!, colour: colour),
                ),
        ),
      ),
    );
  }
}

class _StickerPainter extends CustomPainter {
  const _StickerPainter({required this.id, required this.colour});

  final String id;
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    // The painter draws a sticker in the bottom-right corner of the rect it is
    // given, so the rect is grown up and to the left of the chip itself.
    paintSticker(
      canvas,
      Rect.fromLTWH(-size.width * 2, -size.height * 2, size.width * 3, size.height * 3),
      id,
      colour,
    );
  }

  @override
  bool shouldRepaint(_StickerPainter old) => old.id != id || old.colour != colour;
}
