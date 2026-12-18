import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../app_config.dart';
import 'model.dart';

/// Reads a picked file into a [Photo]: the original bytes are kept for the
/// export, the decoded preview is capped so a phone never holds a full-size
/// bitmap for every frame, and the true pixel size comes from the file's own
/// header rather than from the scaled preview.
Future<Photo?> loadPhoto(Uint8List bytes, {int side = AppConfig.previewDecodeSide}) async {
  if (bytes.isEmpty) return null;
  ui.ImmutableBuffer? buffer;
  ui.ImageDescriptor? descriptor;
  try {
    buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    descriptor = await ui.ImageDescriptor.encoded(buffer);
    final original = Size(
      descriptor.width.toDouble(),
      descriptor.height.toDouble(),
    );
    final codec = await descriptor.instantiateCodec(
      targetWidth: original.width > side ? side : null,
      targetHeight: original.height > side ? side : null,
    );
    final frame = await codec.getNextFrame();
    codec.dispose();
    return Photo(bytes: bytes, preview: frame.image, originalSize: original);
  } catch (_) {
    try {
      final codec = await ui.instantiateImageCodec(bytes,
          targetWidth: side, targetHeight: side);
      final frame = await codec.getNextFrame();
      codec.dispose();
      return Photo(
          bytes: bytes,
          preview: frame.image,
          originalSize: Size(frame.image.width.toDouble(),
              frame.image.height.toDouble()));
    } catch (_) {
      return null;
    }
  } finally {
    descriptor?.dispose();
    buffer?.dispose();
  }
}

/// Decodes one photo at the size its frame actually needs on the way out.
/// Decoding every original at full size would put hundreds of megabytes of
/// bitmaps in memory for a nine-frame collage; decoding at frame size keeps
/// the crop sharp without it.
Future<Bitmap?> decodeForFrame(Uint8List bytes, int targetSide) async {
  if (bytes.isEmpty || targetSide <= 0) return null;
  try {
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: targetSide,
      targetHeight: targetSide,
    );
    final frame = await codec.getNextFrame();
    codec.dispose();
    return frame.image;
  } catch (_) {
    return null;
  }
}
