import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import 'package:collage_arabic/collage/draft.dart';
import 'package:collage_arabic/collage/export.dart';
import 'package:collage_arabic/collage/model.dart';
import 'package:collage_arabic/collage/templates.dart';

import 'render_harness.dart';

const _red = Color(0xFFB33A2E);
const _green = Color(0xFF2F5D46);
const _blue = Color(0xFF2B4C7E);
const _amber = Color(0xFFC98A2E);

void main() {
  testWidgets('a four-photo collage saves at the size it promises', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    final draft = CollageDraft(
      template: Templates.byId('quad_grid'),
      rtl: false,
      shape: CollageShape.portrait,
    );
    draft.fillPhotos([
      await syntheticPhoto(tester, colour: _red, label: 1),
      await syntheticPhoto(tester, colour: _green, label: 2),
      await syntheticPhoto(tester, colour: _blue, label: 3),
      await syntheticPhoto(tester, colour: _amber, label: 4),
    ]);

    final result = await tester.runAsync(
      () => renderCollage(
        spec: draft.spec,
        photos: draft.photos,
        longSide: 600,
        format: CollageFormat.jpg,
      ),
    );
    // The longest side is the number the person chose; the shape decides
    // the other one, so a 4:5 portrait is 480 wide at 600 tall.
    expect(result!.width, 480);
    expect(result.height, 600);
    final decoded = img.decodeJpg(result.bytes)!;
    expect(decoded.width, 480);
    expect(decoded.height, 600);

    // The top-left frame holds the first photo, and the first photo is red.
    final pixel = decoded.getPixel(40, 40);
    expect((pixel.r - 0xB3).abs(), lessThan(30));
    expect((pixel.g - 0x3A).abs(), lessThan(30));
    expect((pixel.b - 0x2E).abs(), lessThan(30));

    // The gap between frames shows the paper, not a photo.
    final gap = decoded.getPixel(240, 300);
    expect(gap.r, greaterThan(0xD0));
  });

  testWidgets('a PNG export carries the PNG signature', (tester) async {
    await tester.runAsync(loadAppFonts);
    final draft = CollageDraft(template: Templates.byId('duo_rows'), rtl: true);
    draft.fillPhotos([await syntheticPhoto(tester, colour: _green, label: 1)]);
    final result = await tester.runAsync(
      () => renderCollage(
        spec: draft.spec,
        photos: draft.photos,
        longSide: 400,
        format: CollageFormat.png,
      ),
    );
    expect(result!.format.extension, 'png');
    expect(result.bytes.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
    expect(result.width, 320);
    expect(result.height, 400);
  });

  testWidgets('an empty frame stays empty instead of borrowing a photo', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    final draft = CollageDraft(template: Templates.byId('duo_rows'), rtl: false);
    draft.fillPhotos([await syntheticPhoto(tester, colour: _red, label: 1)]);
    final result = await tester.runAsync(
      () => renderCollage(
        spec: draft.spec,
        photos: draft.photos,
        longSide: 400,
        format: CollageFormat.jpg,
      ),
    );
    final decoded = img.decodeJpg(result!.bytes)!;
    expect(decoded.getPixel(160, 80).r, greaterThan(0x90));
    expect(decoded.getPixel(160, 320).r, greaterThan(0xD0));
  });

  test('every shape saves at its own ratio', () {
    final draft = CollageDraft(
      template: Templates.byId('duo_rows'),
      rtl: true,
    );
    for (final shape in CollageShape.values) {
      draft.setShape(shape);
      final size = canvasSizeFor(draft.spec, 900);
      final longest = size.width > size.height ? size.width : size.height;
      expect(longest, 900, reason: '${shape.name} keeps the longest side');
      expect(
        size.width / size.height,
        closeTo(shape.aspect, 0.01),
        reason: '${shape.name} saves at ${shape.aspect}',
      );
    }
  });

  testWidgets('a caption adds a band under the photos', (tester) async {
    await tester.runAsync(loadAppFonts);
    final draft = CollageDraft(
      template: Templates.byId('duo_rows'),
      rtl: true,
      shape: CollageShape.square,
    );
    draft.fillPhotos([await syntheticPhoto(tester, colour: _red, label: 1)]);
    final plain = canvasSizeFor(draft.spec, 500);
    draft.setCaption('كل عام وأنت بخير');
    final captioned = canvasSizeFor(draft.spec, 500);
    // The longest side stays the number the person chose, so a caption makes
    // the file taller and the collage narrower rather than shrinking photos.
    expect(plain.height, 500);
    expect(captioned.height, 500);
    expect(captioned.width, lessThan(plain.width));
    expect(
      captioned.width / captioned.height,
      lessThan(plain.width / plain.height),
    );
  });
}
