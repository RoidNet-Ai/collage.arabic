import 'package:material_ui/material_ui.dart';

import 'model.dart';
import 'templates.dart';

/// Where everything sits for a given collage width. One place computes the
/// rectangles, so the painter, the tap targets and the export cannot disagree
/// about where a frame is.
class CollageGeometry {
  const CollageGeometry({
    required this.canvas,
    required this.collageArea,
    required this.frames,
    required this.gap,
    required this.radius,
    required this.matte,
    required this.captionHeight,
  });

  final Size canvas;
  final Rect collageArea;
  final List<Rect> frames;
  final double gap;
  final double radius;
  final double matte;
  final double captionHeight;

  static const double captionBand = 0.2;

  /// Lays out [spec] for a collage area [width] wide. The height follows from
  /// the shape, and a caption adds a band under the photos.
  factory CollageGeometry.forWidth(CollageSpec spec, double width) {
    final area = Rect.fromLTWH(0, 0, width, width / spec.shape.aspect);
    final paper = spec.template.style == CollageStyle.paper;
    final gap = width * (paper ? 0.028 : 0.014) * spec.gapScale.clamp(0, 3);
    final radius = width * (paper ? 0.008 : 0.022) * spec.radiusScale.clamp(0, 3);
    final matte = paper ? width * 0.024 : 0.0;
    final captionHeight = spec.hasCaption ? width * captionBand : 0.0;
    final frames = <Rect>[
      for (final frame in spec.template.frames)
        _inset(frame.toRect(area.size), gap / 2),
    ];
    return CollageGeometry(
      canvas: Size(width, area.height + captionHeight),
      collageArea: area,
      frames: frames,
      gap: gap,
      radius: radius,
      matte: matte,
      captionHeight: captionHeight,
    );
  }

  /// The largest width that fits inside [available], keeping the collage's
  /// proportions and leaving room for the caption band.
  static double widthFor(CollageSpec spec, Size available) {
    final ratio =
        1 / spec.shape.aspect + (spec.hasCaption ? captionBand : 0.0);
    final byWidth = available.width;
    final byHeight = available.height / ratio;
    final width = byWidth < byHeight ? byWidth : byHeight;
    return width <= 0 ? 1 : width;
  }

  static Rect _inset(Rect rect, double amount) => Rect.fromLTRB(
    rect.left + amount,
    rect.top + amount,
    rect.right - amount,
    rect.bottom - amount,
  );
}
