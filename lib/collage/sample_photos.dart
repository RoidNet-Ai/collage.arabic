import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'model.dart';

/// The pictures the front screen shows.
///
/// They are drawn here, not fetched and not shipped as files: no licence to
/// clear, nothing to download, and the same code renders them at any size. The
/// point is that a stranger sees a finished collage rather than colour blocks,
/// so each one is a recognisable scene drawn from plain shapes.
abstract final class SamplePhotos {
  static List<Bitmap>? _cache;

  /// Three sample pictures, drawn once and reused. [Bitmap]s are engine images,
  /// so the collage painter treats them exactly like a photo the person picked.
  static List<Bitmap> all() => _cache ??= [
    _draw(_sunset, const Size(720, 900)),
    _draw(_textile, const Size(720, 900)),
    _draw(_coffee, const Size(720, 900)),
    _draw(_arches, const Size(720, 900)),
  ];

  static Bitmap _draw(void Function(Canvas, Size) scene, Size size) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.clipRect(Offset.zero & size);
    scene(canvas, size);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(size.width.round(), size.height.round());
    picture.dispose();
    return image;
  }

  /// A warm evening landscape: sky, sun and three hills.
  static void _sunset(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF7D9A8), Color(0xFFEFA96B), Color(0xFFC4643F)],
          stops: [0, 0.55, 1],
        ).createShader(rect),
    );
    canvas.drawCircle(
      Offset(size.width * 0.62, size.height * 0.38),
      size.width * 0.16,
      Paint()..color = const Color(0xFFFFF0C4),
    );
    final hill = Paint()..color = const Color(0xFF6B3A34);
    final back = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.6,
        size.width * 0.62,
        size.height * 0.74,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height * 0.83,
        size.width,
        size.height * 0.7,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(back, hill);
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * 0.85)
        ..quadraticBezierTo(
          size.width * 0.45,
          size.height * 0.74,
          size.width,
          size.height * 0.88,
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
      Paint()..color = const Color(0xFF3F2320),
    );
  }

  /// A printed textile: a diamond grid on cream, with a woven border.
  static void _textile(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFF4E7D3),
    );
    final plum = Paint()..color = const Color(0xFF8A3A2E);
    final ochre = Paint()..color = const Color(0xFFD9903F);
    final step = size.width / 5;
    for (var row = 0; row < 6; row++) {
      for (var col = 0; col < 5; col++) {
        final cx = col * step + step / 2 + (row.isEven ? 0 : step / 2);
        final cy = row * step * 0.9 + step * 0.6;
        final r = step * 0.3;
        final path = Path()
          ..moveTo(cx, cy - r)
          ..lineTo(cx + r, cy)
          ..lineTo(cx, cy + r)
          ..lineTo(cx - r, cy)
          ..close();
        canvas.drawPath(path, (row + col).isEven ? plum : ochre);
      }
    }
    final border = Paint()..color = const Color(0xFF8A3A2E);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.06),
      border,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.94, size.width, size.height * 0.06),
      border,
    );
  }

  /// A row of arches, the shape a courtyard or a printed card is built from.
  static void _arches(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF2F3E46),
    );
    final paint = Paint()..color = const Color(0xFFD9A85F);
    final width = size.width / 4;
    for (var i = 0; i < 4; i++) {
      final left = i * width;
      final arch = Path()
        ..moveTo(left, size.height)
        ..lineTo(left, size.height * 0.55)
        ..arcTo(
          Rect.fromLTWH(left, size.height * 0.55 - width / 2, width, width),
          math.pi,
          math.pi,
          false,
        )
        ..lineTo(left + width, size.height)
        ..close();
      canvas.drawPath(arch, paint);
      // A thin line at the springing keeps the row reading as arches rather
      // than as scallops.
      canvas.drawRect(
        Rect.fromLTWH(left, size.height * 0.55, width, size.height * 0.012),
        Paint()..color = const Color(0xFF2F3E46),
      );
    }
  }

  /// A cup on a saucer, the way a still life is set up.
  static void _coffee(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEBDAC6), Color(0xFFD9BFA4)],
        ).createShader(rect),
    );
    // Kept left of centre with the handle inside the safe area: a frame crops
    // the sides, and a cup whose handle is cut looks like a mistake.
    final centre = Offset(size.width * 0.46, size.height * 0.56);
    canvas.drawCircle(
      centre,
      size.width * 0.36,
      Paint()..color = const Color(0xFFFBF7F1),
    );
    canvas.drawCircle(
      centre,
      size.width * 0.26,
      Paint()..color = const Color(0xFF8A3A2E),
    );
    canvas.drawCircle(
      centre,
      size.width * 0.2,
      Paint()..color = const Color(0xFF5E2A22),
    );
    canvas.drawArc(
      Rect.fromCircle(
        center: centre + Offset(size.width * 0.26, 0),
        radius: size.width * 0.075,
      ),
      -math.pi / 2,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.035
        ..color = const Color(0xFF8A3A2E),
    );
    final steam = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.012
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x88FFFFFF);
    for (final dx in [-0.09, 0.0, 0.09]) {
      canvas.drawPath(
        Path()
          ..moveTo(centre.dx + size.width * dx, centre.dy - size.height * 0.2)
          ..quadraticBezierTo(
            centre.dx + size.width * (dx + 0.05),
            centre.dy - size.height * 0.3,
            centre.dx + size.width * dx,
            centre.dy - size.height * 0.4,
          ),
        steam,
      );
    }
  }
}
