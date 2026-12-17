import 'package:material_ui/material_ui.dart';

/// How one photo sits inside its frame: [zoom] is a multiple of the
/// cover fit (1.0 fills the frame exactly), and [pan] shifts the picture in
/// cell-relative units, so (1, 0) moves it one frame width to the right.
/// Both numbers are resolution-free, which is why the same crop gives the
/// same picture in the editor and in the exported file.
class Crop {
  const Crop({this.zoom = 1, this.pan = Offset.zero});

  final double zoom;
  final Offset pan;

  static const minZoom = 1.0;
  static const maxZoom = 5.0;

  Crop copyWith({double? zoom, Offset? pan}) =>
      Crop(zoom: zoom ?? this.zoom, pan: pan ?? this.pan);

  bool get isDefault => zoom == 1 && pan == Offset.zero;

  /// Applies a drag of [delta] cell-relative units, clamped to the range that
  /// keeps the frame covered.
  Crop panned(Offset delta) => copyWith(pan: pan + delta);

  Crop zoomedTo(double value) => copyWith(zoom: value.clamp(minZoom, maxZoom));

  Crop reset() => const Crop();
}

/// The scale that makes an image of [image] cover a frame of [cell].
double coverScale(Size image, Size cell) {
  if (image.width <= 0 || image.height <= 0) return 1;
  final sx = cell.width / image.width;
  final sy = cell.height / image.height;
  return sx > sy ? sx : sy;
}

/// The largest pan, in cell-relative units, that still covers the frame.
Offset maxPan(Size image, Size cell, double zoom) {
  final s = coverScale(image, cell) * zoom;
  final overW = (image.width * s - cell.width) / 2;
  final overH = (image.height * s - cell.height) / 2;
  return Offset(
    cell.width == 0 ? 0 : overW / cell.width,
    cell.height == 0 ? 0 : overH / cell.height,
  );
}

/// The part of [image] that fills [cell] under [crop], in image pixels.
/// This is the single source of truth for the visible crop: the painter draws
/// exactly this rectangle, and nothing else decides it.
Rect sourceRect({
  required Size image,
  required Size cell,
  required Crop crop,
}) {
  final zoom = crop.zoom.clamp(Crop.minZoom, Crop.maxZoom);
  final s = coverScale(image, cell) * zoom;
  final scaled = Size(image.width * s, image.height * s);
  final limit = maxPan(image, cell, zoom);
  final shift = Offset(
    (crop.pan.dx * cell.width).clamp(-limit.dx * cell.width, limit.dx * cell.width),
    (crop.pan.dy * cell.height).clamp(-limit.dy * cell.height, limit.dy * cell.height),
  );
  final left = (cell.width - scaled.width) / 2 + shift.dx;
  final top = (cell.height - scaled.height) / 2 + shift.dy;
  return Rect.fromLTWH(
    -left / s,
    -top / s,
    cell.width / s,
    cell.height / s,
  );
}

/// Where the picture's own top-left lands inside the frame, for tests and for
/// keeping a drag from running past the edge.
Offset imageOrigin({required Size image, required Size cell, required Crop crop}) {
  final zoom = crop.zoom.clamp(Crop.minZoom, Crop.maxZoom);
  final s = coverScale(image, cell) * zoom;
  final limit = maxPan(image, cell, zoom);
  final shift = Offset(
    (crop.pan.dx * cell.width).clamp(-limit.dx * cell.width, limit.dx * cell.width),
    (crop.pan.dy * cell.height).clamp(-limit.dy * cell.height, limit.dy * cell.height),
  );
  return Offset(
    (cell.width - image.width * s) / 2 + shift.dx,
    (cell.height - image.height * s) / 2 + shift.dy,
  );
}
