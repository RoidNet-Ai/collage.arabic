import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:collage_arabic/collage/crop.dart';

void main() {
  const image = Size(1200, 900);
  const cell = Size(300, 300);

  test('cover scale fills the frame and never leaves a gap', () {
    final scale = coverScale(image, cell);
    expect(scale, closeTo(1 / 3, 1e-9));
    expect(image.width * scale, greaterThanOrEqualTo(cell.width - 0.001));
    expect(image.height * scale, greaterThanOrEqualTo(cell.height - 0.001));
  });

  test('no crop takes the centre of the picture', () {
    final rect = sourceRect(image: image, cell: cell, crop: const Crop());
    expect(rect.width, closeTo(900, 1e-6));
    expect(rect.height, closeTo(900, 1e-6));
    expect(rect.left, closeTo(150, 1e-6));
    expect(rect.top, closeTo(0, 1e-6));
    expect(rect.center.dx, closeTo(image.width / 2, 1e-6));
  });

  test('zoom crops in without leaving the picture', () {
    final rect = sourceRect(
      image: image,
      cell: cell,
      crop: const Crop(zoom: 2),
    );
    expect(rect.width, closeTo(450, 1e-6));
    expect(rect.height, closeTo(450, 1e-6));
    expect(rect.left, greaterThanOrEqualTo(0));
    expect(rect.right, lessThanOrEqualTo(image.width + 1e-6));
  });

  test('a pan past the edge is clamped to the edge', () {
    final rect = sourceRect(
      image: image,
      cell: cell,
      crop: const Crop(pan: Offset(10, 10)),
    );
    expect(rect.left, closeTo(0, 1e-6));
    expect(rect.top, closeTo(0, 1e-6));
  });

  test('every zoom and pan keeps the source inside the picture', () {
    for (var zoom = 1.0; zoom <= 5.0; zoom += 0.25) {
      for (var pan = -2.0; pan <= 2.0; pan += 0.25) {
        final rect = sourceRect(
          image: image,
          cell: cell,
          crop: Crop(zoom: zoom, pan: Offset(pan, -pan)),
        );
        expect(rect.left, greaterThanOrEqualTo(-1e-6), reason: 'zoom $zoom');
        expect(rect.top, greaterThanOrEqualTo(-1e-6), reason: 'zoom $zoom');
        expect(
          rect.right,
          lessThanOrEqualTo(image.width + 1e-6),
          reason: 'zoom $zoom',
        );
        expect(
          rect.bottom,
          lessThanOrEqualTo(image.height + 1e-6),
          reason: 'zoom $zoom',
        );
        expect(rect.width, greaterThan(0));
        expect(rect.height, greaterThan(0));
      }
    }
  });

  test('zoom is clamped to the supported range', () {
    expect(const Crop().zoomedTo(0.2).zoom, Crop.minZoom);
    expect(const Crop().zoomedTo(99).zoom, Crop.maxZoom);
  });
}
