import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../app_config.dart';
import 'model.dart';
import 'photo_io.dart';

/// The one gallery/camera picking path, shared by home and the editor so
/// every entry point behaves the same: multi-pick up to 9, decode with the
/// native HEIC fallback, and report how many files could not be opened.
class PickResult {
  const PickResult(this.photos, this.failed);
  final List<Photo> photos;
  final int failed;
}

abstract final class PhotoPick {
  static final _picker = ImagePicker();

  static Future<PickResult> gallery({int limit = AppConfig.maxPhotos}) async {
    final files = await _picker.pickMultiImage(
      requestFullMetadata: false,
      limit: limit.clamp(1, AppConfig.maxPhotos),
    );
    final photos = <Photo>[];
    var failed = 0;
    for (final file in files.take(AppConfig.maxPhotos)) {
      try {
        final photo = await loadPhoto(await file.readAsBytes());
        if (photo == null) {
          failed++;
        } else {
          photos.add(photo);
        }
      } catch (_) {
        failed++;
      }
    }
    return PickResult(photos, failed);
  }

  static Future<Photo?> camera() async {
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      requestFullMetadata: false,
    );
    if (file == null) return null;
    return loadPhoto(await file.readAsBytes());
  }
}

/// True when the platform refused photo/camera access.
bool isPermissionError(Object error) => error is PlatformException;
