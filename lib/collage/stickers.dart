import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The sticker set. Every motif is drawn from a path at paint time, so the app
/// ships no sticker images and a sticker stays sharp at 4096 px.
abstract final class Stickers {
  static const all = <String>[
    'crescent',
    'star',
    'rosette',
    'heart',
    'lantern',
    'palm',
    'arch',
    'dots',
    'wave',
    'sun',
    'cup',
    'zigzag',
  ];

  static bool has(String id) => all.contains(id);
}

/// Draws [id] in the corner of [frame], sized against the frame so a sticker
/// looks the same in the editor and in the saved file.
void paintSticker(Canvas canvas, Rect frame, String id, Color colour) {
  final side = math.min(frame.width, frame.height);
  if (side < 12) return;
  final size = side * 0.22;
  final inset = side * 0.07;
  final box = Rect.fromLTWH(
    frame.right - inset - size,
    frame.bottom - inset - size,
    size,
    size,
  );
  canvas.save();
  canvas.translate(box.left, box.top);
  canvas.scale(size);
  final fill = Paint()
    ..color = colour
    ..isAntiAlias = true;
  final stroke = Paint()
    ..color = colour
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.09
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;
  switch (id) {
    case 'crescent':
      canvas.drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addOval(Rect.fromCircle(center: const Offset(0.5, 0.5), radius: 0.44)),
          Path()..addOval(Rect.fromCircle(center: const Offset(0.66, 0.44), radius: 0.38)),
        ),
        fill,
      );
    case 'star':
      canvas.drawPath(_star(const Offset(0.5, 0.52), 0.46, 0.19), fill);
    case 'rosette':
      for (var i = 0; i < 8; i++) {
        canvas.save();
        canvas.translate(0.5, 0.5);
        canvas.rotate(i * math.pi / 4);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 0.24), width: 0.3, height: 0.46),
          fill,
        );
        canvas.restore();
      }
    case 'heart':
      canvas.drawPath(_heart(const Offset(0.5, 0.52), 0.44), fill);
    case 'lantern':
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: const Offset(0.5, 0.56), width: 0.52, height: 0.58),
          const Radius.circular(0.12),
        ),
        fill,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: const Offset(0.5, 0.18), width: 0.36, height: 0.16),
          const Radius.circular(0.08),
        ),
        fill,
      );
      canvas.drawCircle(const Offset(0.5, 0.06), 0.05, fill);
    case 'palm':
      for (var i = 0; i < 5; i++) {
        canvas.save();
        canvas.translate(0.5, 0.82);
        canvas.rotate(-0.9 + i * 0.45);
        canvas.drawPath(
          Path()
            ..moveTo(0, 0)
            ..quadraticBezierTo(0.12, -0.4, 0, -0.76)
            ..quadraticBezierTo(-0.12, -0.4, 0, 0)
            ..close(),
          fill,
        );
        canvas.restore();
      }
    case 'arch':
      canvas.drawPath(
        Path()
          ..moveTo(0.14, 0.92)
          ..lineTo(0.14, 0.46)
          ..arcToPoint(const Offset(0.86, 0.46), radius: const Radius.circular(0.36))
          ..lineTo(0.86, 0.92),
        stroke,
      );
    case 'dots':
      for (var r = 0; r < 3; r++) {
        for (var c = 0; c < 3; c++) {
          canvas.drawCircle(Offset(0.18 + c * 0.32, 0.18 + r * 0.32), 0.09, fill);
        }
      }
    case 'wave':
      canvas.drawPath(
        Path()
          ..moveTo(0.04, 0.62)
          ..quadraticBezierTo(0.27, 0.2, 0.5, 0.55)
          ..quadraticBezierTo(0.73, 0.9, 0.96, 0.48),
        stroke,
      );
    case 'sun':
      canvas.drawCircle(const Offset(0.5, 0.5), 0.24, fill);
      for (var i = 0; i < 8; i++) {
        canvas.save();
        canvas.translate(0.5, 0.5);
        canvas.rotate(i * math.pi / 4);
        canvas.drawLine(const Offset(0, -0.34), const Offset(0, -0.46), stroke);
        canvas.restore();
      }
    case 'cup':
      canvas.drawPath(
        Path()
          ..moveTo(0.16, 0.34)
          ..lineTo(0.68, 0.34)
          ..lineTo(0.6, 0.86)
          ..lineTo(0.24, 0.86)
          ..close(),
        fill,
      );
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(0.74, 0.56), radius: 0.16),
        -math.pi / 2,
        math.pi,
        false,
        stroke,
      );
    case 'zigzag':
      final path = Path()..moveTo(0.06, 0.62);
      for (var i = 0; i < 4; i++) {
        path.lineTo(0.17 + i * 0.22, i.isEven ? 0.4 : 0.68);
        path.lineTo(0.28 + i * 0.22, i.isEven ? 0.62 : 0.4);
      }
      canvas.drawPath(path, stroke);
  }
  canvas.restore();
}

Path _star(Offset centre, double outer, double inner) {
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final radius = i.isEven ? outer : inner;
    final angle = -math.pi / 2 + i * math.pi / 5;
    final point = centre + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
    if (i == 0) {
      path.moveTo(point.dx, point.dy);
    } else {
      path.lineTo(point.dx, point.dy);
    }
  }
  return path..close();
}

Path _heart(Offset centre, double size) {
  final top = centre.dy - size * 0.35;
  return Path()
    ..moveTo(centre.dx, centre.dy + size * 0.6)
    ..cubicTo(
      centre.dx - size * 1.1,
      centre.dy - size * 0.1,
      centre.dx - size * 0.45,
      top - size * 0.6,
      centre.dx,
      centre.dy - size * 0.22,
    )
    ..cubicTo(
      centre.dx + size * 0.45,
      top - size * 0.6,
      centre.dx + size * 1.1,
      centre.dy - size * 0.1,
      centre.dx,
      centre.dy + size * 0.6,
    )
    ..close();
}
