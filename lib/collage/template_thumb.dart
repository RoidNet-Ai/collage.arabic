import 'package:material_ui/material_ui.dart';

import '../ui_shared.dart';

import 'geometry.dart';
import 'model.dart';
import 'painter.dart';
import 'templates.dart';

/// The paper tints a frame is previewed in. They come from the theme, so the
/// picker reads as part of the app rather than as a diagram.
List<Color> placeholderTints(ColorScheme scheme) => [
  scheme.primary.withValues(alpha: 0.62),
  scheme.secondary.withValues(alpha: 0.55),
  scheme.primary.withValues(alpha: 0.34),
  scheme.secondary.withValues(alpha: 0.34),
  scheme.primary.withValues(alpha: 0.48),
  scheme.secondary.withValues(alpha: 0.68),
  scheme.primary.withValues(alpha: 0.26),
  scheme.secondary.withValues(alpha: 0.44),
];

/// A frame drawn as a design: same painter as the editor, placeholder tints
/// instead of photos.
class TemplateThumb extends StatelessWidget {
  const TemplateThumb({
    super.key,
    required this.template,
    this.selected = false,
    this.locked = false,
    this.onTap,
    this.showCount = true,
  });

  final CollageTemplate template;
  final bool selected;
  final bool locked;
  final VoidCallback? onTap;
  final bool showCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final spec = CollageSpec(
      template: template,
      shape: CollageShape.portrait,
      background: scheme.surfaceContainerHigh,
      crops: const [],
      caption: '',
      fontFamily: 'Almarai',
      captionScale: 1,
      captionColour: scheme.onSurface,
    );
    final geometry = CollageGeometry.forWidth(spec, 300);
    return Semantics(
      button: onTap != null,
      label: context.l.photoCount(template.photoCount.toString()),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? scheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      FittedBox(
                        fit: BoxFit.cover,
                        child: SizedBox(
                          width: geometry.canvas.width,
                          height: geometry.canvas.height,
                          child: CustomPaint(
                            painter: CollagePainter(
                              spec: spec,
                              images: List<Bitmap?>.filled(
                                template.photoCount,
                                null,
                              ),
                              geometry: geometry,
                              placeholderTints: placeholderTints(scheme),
                            ),
                          ),
                        ),
                      ),
                      if (locked)
                        PositionedDirectional(
                          top: 6,
                          end: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.lock_outline,
                                  size: 11,
                                  color: scheme.onPrimary,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  context.l.pro,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.onPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (showCount)
                Padding(
                  padding: const EdgeInsets.only(top: 6, bottom: 2),
                  child: Text(
                    context.l.photoCount(template.photoCount.toString()),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
