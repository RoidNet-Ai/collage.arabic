import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import 'geometry.dart';
import 'model.dart';
import 'painter.dart';
import 'photo_io.dart';

enum CollageFormat { jpg, png }

extension CollageFormatInfo on CollageFormat {
  String get mime => this == CollageFormat.jpg ? 'image/jpeg' : 'image/png';
  String get extension => this == CollageFormat.jpg ? 'jpg' : 'png';
}

class ExportResult {
  const ExportResult({
    required this.bytes,
    required this.width,
    required this.height,
    required this.format,
  });

  final Uint8List bytes;
  final int width;
  final int height;
  final CollageFormat format;

  double get megabytes => bytes.lengthInBytes / (1024 * 1024);
}

/// The canvas size for a given longest side: the shape decides the other
/// dimension, and a caption makes the file taller.
({double width, double height}) canvasSizeFor(CollageSpec spec, int longSide) {
  final probe = CollageGeometry.forWidth(spec, 1000);
  final scale = longSide / math.max(probe.canvas.width, probe.canvas.height);
  return (
    width: (probe.canvas.width * scale).roundToDouble(),
    height: (probe.canvas.height * scale).roundToDouble(),
  );
}

/// Paints [spec] at [longSide] pixels and encodes it. Every photo is decoded
/// at the size its own frame needs, one collage at a time.
Future<ExportResult> renderCollage({
  required CollageSpec spec,
  required List<Photo?> photos,
  required int longSide,
  required CollageFormat format,
  bool rtl = false,
}) async {
  final size = canvasSizeFor(spec, longSide);
  final geometry = CollageGeometry.forWidth(spec, size.width);
  final images = <Bitmap?>[];
  final decoded = <Bitmap>[];
  try {
    for (var i = 0; i < geometry.frames.length; i++) {
      final photo = i < photos.length ? photos[i] : null;
      if (photo == null) {
        images.add(null);
        continue;
      }
      final frame = geometry.frames[i];
      final crop = i < spec.crops.length ? spec.crops[i] : null;
      final zoom = crop?.zoom ?? 1;
      final needed = math.max(
        frame.width * zoom,
        frame.height * zoom,
      ).ceil();
      final full = math.max(
        photo.originalSize.width,
        photo.originalSize.height,
      ).toInt();
      final target = needed > full ? full : needed;
      final image = await decodeForFrame(photo.bytes, target);
      if (image != null) decoded.add(image);
      images.add(image);
    }

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    CollagePainter(
      spec: spec,
      images: images,
      geometry: geometry,
      rtl: rtl,
    ).paint(canvas, geometry.canvas);
    final picture = recorder.endRecording();
    final rendered = await picture.toImage(
      size.width.round(),
      size.height.round(),
    );
    picture.dispose();
    try {
      final bytes = await _encode(rendered, format);
      return ExportResult(
        bytes: bytes,
        width: size.width.round(),
        height: size.height.round(),
        format: format,
      );
    } finally {
      rendered.dispose();
    }
  } finally {
    for (final image in decoded) {
      image.dispose();
    }
  }
}

Future<Uint8List> _encode(ui.Image image, CollageFormat format) async {
  if (format == CollageFormat.png) {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }
  final raw = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  final rgba = raw!.buffer.asUint8List();
  final raster = img.Image.fromBytes(
    width: image.width,
    height: image.height,
    bytes: rgba.buffer,
    numChannels: 4,
    order: img.ChannelOrder.rgba,
  );
  return Uint8List.fromList(img.encodeJpg(raster, quality: 92));
}
