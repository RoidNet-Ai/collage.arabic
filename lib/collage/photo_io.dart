import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../app_config.dart';
import 'model.dart';

/// Native transcode channel (Android): HEIC/HEIF/AVIF and very large camera
/// files that the Flutter codec cannot open are decoded by the platform
/// (ImageDecoder/BitmapFactory, EXIF orientation applied) and handed back as
/// JPEG bytes. Without this, such photos silently failed to appear.
const _transcodeChannel = MethodChannel('collage/photo_transcode');

Future<Uint8List?> _transcodeNative(Uint8List bytes) async {
  try {
    return await _transcodeChannel.invokeMethod<Uint8List>('transcode', {
      'bytes': bytes,
      'maxSide': 4096,
    });
  } catch (_) {
    return null;
  }
}

Future<Photo?> _decode(Uint8List bytes, int side) async {
  ui.ImmutableBuffer? buffer;
  ui.ImageDescriptor? descriptor;
  try {
    buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    descriptor = await ui.ImageDescriptor.encoded(buffer);
    final original = Size(
      descriptor.width.toDouble(),
      descriptor.height.toDouble(),
    );
    // Cap only the long side: capping both sides distorts the preview.
    final longSide = original.width > original.height
        ? original.width
        : original.height;
    final codec = await descriptor.instantiateCodec(
      targetWidth: longSide > side && original.width >= original.height
          ? side
          : null,
      targetHeight: longSide > side && original.height > original.width
          ? side
          : null,
    );
    final frame = await codec.getNextFrame();
    codec.dispose();
    return Photo(bytes: bytes, preview: frame.image, originalSize: original);
  } catch (_) {
    return null;
  } finally {
    descriptor?.dispose();
    buffer?.dispose();
  }
}

/// Reads a picked file into a [Photo]: original bytes are kept for export,
/// the preview decode is capped on the long side, and anything the Flutter
/// codec rejects (HEIC/HEIF/AVIF, huge files) is transcoded natively and
/// retried, so a picked photo never silently disappears.
Future<Photo?> loadPhoto(
  Uint8List bytes, {
  int side = AppConfig.previewDecodeSide,
}) async {
  if (bytes.isEmpty) return null;
  final direct = await _decode(bytes, side);
  if (direct != null) return direct;
  final transcoded = await _transcodeNative(bytes);
  if (transcoded == null || transcoded.isEmpty) return null;
  return _decode(transcoded, side);
}

/// Decodes one photo at the size its frame needs on export.
Future<Bitmap?> decodeForFrame(Uint8List bytes, int targetSide) async {
  if (bytes.isEmpty || targetSide <= 0) return null;
  Future<Bitmap?> attempt(Uint8List data) async {
    final photo = await _decode(data, targetSide);
    return photo?.preview;
  }
  return await attempt(bytes) ??
      await (() async {
        final transcoded = await _transcodeNative(bytes);
        return transcoded == null ? null : attempt(transcoded);
      })();
}
