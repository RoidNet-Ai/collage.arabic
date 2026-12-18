import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'crop.dart';
import 'geometry.dart';
import 'model.dart';
import 'stickers.dart';
import 'templates.dart';

/// True when the first strongly-directional character is Arabic or Hebrew.
/// An Arabic caption must shape and align right-to-left even when the phone is
/// in English, and an English caption inside an Arabic app must not.
bool isRtlText(String text) {
  for (final rune in text.runes) {
    if ((rune >= 0x0590 && rune <= 0x08FF) ||
        (rune >= 0xFB1D && rune <= 0xFEFF)) {
      return true;
    }
    if ((rune >= 0x41 && rune <= 0x5A) || (rune >= 0x61 && rune <= 0x7A)) {
      return false;
    }
  }
  return false;
}

/// Draws a collage. The editor, the frame thumbnails and the exported file all
/// go through this painter, so what is saved is exactly what was on screen.
class CollagePainter extends CustomPainter {
  CollagePainter({
    required this.spec,
    required this.images,
    required this.geometry,
    this.selected,
    this.selectionColor = const Color(0xFFD9903F),
    this.showFrameNumbers = false,
    this.rtl = false,
    this.placeholderTints,
    this.emptyColor,
  });

  final CollageSpec spec;
  final List<Bitmap?> images;
  final CollageGeometry geometry;
  final int? selected;
  final Color selectionColor;
  final bool showFrameNumbers;

  /// The app's own direction, which decides the order frames are numbered in.
  final bool rtl;

  /// When set, frames without a photo are filled with these tints instead of
  /// showing the empty style. Used by the frame picker, where a layout should
  /// read as a design and not as a to-do list.
  final List<Color>? placeholderTints;
  final Color? emptyColor;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / geometry.canvas.width;
    canvas.save();
    canvas.scale(scale);
    final bgRect = Rect.fromLTWH(
      0,
      0,
      geometry.canvas.width,
      geometry.canvas.height,
    );
    final gradient = CollageGradient.byId(spec.gradientId);
    if (gradient != null) {
      canvas.drawRect(
        bgRect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [gradient.from, gradient.to],
          ).createShader(bgRect),
      );
    } else {
      canvas.drawRect(bgRect, Paint()..color = spec.background);
    }
    for (var i = 0; i < geometry.frames.length; i++) {
      _paintFrame(canvas, i);
    }
    if (spec.hasCaption) _paintCaption(canvas);
    final index = selected;
    if (index != null && index < geometry.frames.length) {
      final rect = geometry.frames[index];
      final radius = Radius.circular(geometry.radius + geometry.matte);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.inflate(geometry.matte), radius),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.5, geometry.canvas.width * 0.006)
          ..color = selectionColor,
      );
    }
    canvas.restore();
  }

  void _paintFrame(Canvas canvas, int index) {
    final rect = geometry.frames[index];
    final paper = spec.template.style == CollageStyle.paper;
    final outer = paper ? rect.inflate(geometry.matte) : rect;
    final radius = Radius.circular(
      geometry.radius + (paper ? geometry.matte : 0),
    );
    final image = index < images.length ? images[index] : null;

    if (paper) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(outer, radius),
        Paint()
          ..color = const Color(0x33000000)
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            geometry.canvas.width * 0.006,
          ),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(outer, radius),
        Paint()..color = const Color(0xFFFDFBF7),
      );
    }

    if (image != null) {
      final adjust = index < spec.adjusts.length
          ? spec.adjusts[index]
          : const PhotoAdjust();
      // A quarter turn swaps the cell the crop is fitted to, so the picture
      // fills the frame instead of hanging over its edge.
      final cell = adjust.isRotated ? Size(rect.height, rect.width) : rect.size;
      final source = sourceRect(
        image: Size(image.width.toDouble(), image.height.toDouble()),
        cell: cell,
        crop: index < spec.crops.length ? spec.crops[index] : const Crop(),
      );
      final paint = Paint()..filterQuality = FilterQuality.high;
      final matrix = adjust.colourMatrix;
      if (matrix != null) paint.colorFilter = ColorFilter.matrix(matrix);
      canvas.save();
      canvas.clipRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(geometry.radius)),
      );
      if (adjust.quarterTurns != 0 || adjust.flipH) {
        canvas.translate(rect.center.dx, rect.center.dy);
        canvas.rotate(adjust.quarterTurns * math.pi / 2);
        if (adjust.flipH) canvas.scale(-1, 1);
        canvas.translate(-rect.center.dx, -rect.center.dy);
      }
      canvas.drawImageRect(
        image,
        source,
        Rect.fromCenter(
          center: rect.center,
          width: cell.width,
          height: cell.height,
        ),
        paint,
      );
      if (spec.borderWidth > 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            rect.deflate(geometry.canvas.width * spec.borderWidth / 2),
            Radius.circular(geometry.radius),
          ),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = geometry.canvas.width * spec.borderWidth
            ..color = spec.borderColour,
        );
      }
      final sticker = index < spec.stickers.length ? spec.stickers[index] : null;
      if (sticker != null) {
        paintSticker(
          canvas,
          rect,
          sticker,
          spec.captionColour.withValues(alpha: 0.92),
        );
      }
      canvas.restore();
      return;
    }

    final tints = placeholderTints;
    if (tints != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(geometry.radius)),
        Paint()..color = tints[index % tints.length],
      );
      return;
    }

    final empty = emptyColor ?? const Color(0xFF241A14);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(geometry.radius)),
      Paint()..color = empty.withValues(alpha: 0.06),
    );
    _dashedRRect(
      canvas,
      RRect.fromRectAndRadius(rect.deflate(1), Radius.circular(geometry.radius)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, geometry.canvas.width * 0.004)
        ..color = empty.withValues(alpha: 0.35),
    );
    _paintPlus(canvas, rect, empty);
    if (showFrameNumbers) _paintNumber(canvas, rect, index, empty);
  }

  void _paintPlus(Canvas canvas, Rect rect, Color color) {
    final side = math.min(rect.width, rect.height);
    if (side < 24) return;
    final arm = side * 0.09;
    final centre = rect.center;
    final paint = Paint()
      ..color = color.withValues(alpha: 0.45)
      ..strokeWidth = math.max(1.5, side * 0.02)
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(centre - Offset(arm, 0), centre + Offset(arm, 0), paint);
    canvas.drawLine(centre - Offset(0, arm), centre + Offset(0, arm), paint);
  }

  void _paintNumber(Canvas canvas, Rect rect, int index, Color color) {
    final order = spec.template.placementOrder(rtl: rtl);
    final position = order.indexOf(index);
    if (position < 0) return;
    final radius = math.min(rect.width, rect.height) * 0.1;
    if (radius < 8) return;
    final centre = rect.topLeft + Offset(radius * 1.35, radius * 1.35);
    canvas.drawCircle(
      centre,
      radius,
      Paint()..color = color.withValues(alpha: 0.1),
    );
    final text = TextPainter(
      text: TextSpan(
        text: '${position + 1}',
        style: TextStyle(
          color: color.withValues(alpha: 0.6),
          fontSize: radius * 1.1,
          fontWeight: FontWeight.w700,
          fontFamily: 'Almarai',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, centre - Offset(text.width / 2, text.height / 2));
  }

  void _paintCaption(Canvas canvas) {
    final width = geometry.canvas.width;
    final band = geometry.captionHeight;
    final size = (width * 0.062 * spec.captionScale).clamp(
      width * 0.03,
      width * 0.16,
    );
    final painter = TextPainter(
      text: TextSpan(
        text: spec.caption.trim(),
        style: TextStyle(
          color: spec.captionColour,
          fontFamily: spec.fontFamily,
          fontSize: size,
          fontWeight: FontWeight.w700,
          height: 1.3,
          shadows: spec.captionShadow
              ? [
                  Shadow(
                    color: const Color(0x66000000),
                    offset: Offset(size * 0.04, size * 0.05),
                    blurRadius: size * 0.08,
                  ),
                ]
              : null,
        ),
      ),
      textDirection: isRtlText(spec.caption)
          ? TextDirection.rtl
          : TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: 2,
      ellipsis: '...',
    )..layout(maxWidth: width - width * 0.08);
    final top = geometry.collageArea.height + (band - painter.height) / 2;
    painter.paint(canvas, Offset((width - painter.width) / 2, top));
  }

  void _dashedRRect(Canvas canvas, RRect rrect, Paint paint) {
    final path = Path()..addRRect(rrect);
    final dash = math.max(4.0, rrect.width * 0.06);
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + dash * 0.6;
      }
    }
  }

  @override
  bool shouldRepaint(CollagePainter old) =>
      old.spec != spec ||
      old.images != images ||
      old.selected != selected ||
      old.rtl != rtl ||
      old.geometry.canvas != geometry.canvas ||
      old.showFrameNumbers != showFrameNumbers;
}
