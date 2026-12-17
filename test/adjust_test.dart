import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:collage_arabic/collage/crop.dart';
import 'package:collage_arabic/collage/draft.dart';
import 'package:collage_arabic/collage/model.dart';
import 'package:collage_arabic/collage/stickers.dart';
import 'package:collage_arabic/collage/templates.dart';

Photo fakePhoto(int id) {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    const ui.Rect.fromLTWH(0, 0, 10, 10),
    ui.Paint()..color = const Color(0xFF000000),
  );
  return Photo(
    bytes: Uint8List.fromList([id]),
    preview: recorder.endRecording().toImageSync(10, 10),
    originalSize: const Size(1000, 800),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('an untouched photo carries no colour matrix', () {
    expect(const PhotoAdjust().isDefault, isTrue);
    expect(const PhotoAdjust().colourMatrix, isNull);
  });

  test('light lifts every channel and contrast scales it', () {
    final lighter = const PhotoAdjust().withBrightness(0.2).colourMatrix!;
    expect(lighter[4], greaterThan(0));
    expect(lighter[0], 1);
    final punchy = const PhotoAdjust().withContrast(0.4).colourMatrix!;
    expect(punchy[0], closeTo(1.4, 1e-9));
    // Contrast pulls the middle back to where it was, so the picture does not
    // simply get brighter.
    expect(punchy[4], lessThan(0));
  });

  test('warmth lifts red and drops blue by the same amount', () {
    final warm = const PhotoAdjust().withWarmth(0.3).colourMatrix!;
    expect(warm[4], greaterThan(0));
    expect(warm[14], lessThan(0));
    expect(warm[4], closeTo(-warm[14], 1e-9));
  });

  test('adjustments stay inside their range', () {
    expect(const PhotoAdjust().withBrightness(9).brightness, PhotoAdjust.max);
    expect(const PhotoAdjust().withContrast(-9).contrast, PhotoAdjust.min);
  });

  test('a quarter turn comes back to where it started after four', () {
    var adjust = const PhotoAdjust();
    for (var i = 0; i < 4; i++) {
      expect(adjust.quarterTurns, i);
      expect(adjust.isRotated, i.isOdd);
      adjust = adjust.rotated();
    }
    expect(adjust.quarterTurns, 0);
  });

  test('a mirror flips and flips back', () {
    final once = const PhotoAdjust().flipped();
    expect(once.flipH, isTrue);
    expect(once.flipped().flipH, isFalse);
  });

  test('the draft hands its adjustments and stickers to the painter', () {
    final draft = CollageDraft(template: Templates.byId('duo_columns'), rtl: true);
    draft.setPhoto(0, fakePhoto(1));
    draft.setAdjust(0, const PhotoAdjust().withWarmth(0.2).rotated());
    draft.setSticker(0, 'star');
    final spec = draft.spec;
    expect(spec.adjusts[0].warmth, 0.2);
    expect(spec.adjusts[0].quarterTurns, 1);
    expect(spec.stickers[0], 'star');
    // A second frame is untouched.
    expect(spec.adjusts[1].isDefault, isTrue);
    expect(spec.stickers[1], isNull);
  });

  test('rotating and flipping go through the draft', () {
    final draft = CollageDraft(template: Templates.byId('duo_columns'), rtl: true);
    draft.rotatePhoto(1);
    draft.flipPhoto(1);
    expect(draft.adjustAt(1).quarterTurns, 1);
    expect(draft.adjustAt(1).flipH, isTrue);
    draft.resetAdjust(1);
    expect(draft.adjustAt(1).isDefault, isTrue);
  });

  test('an unknown sticker is refused rather than drawn as nothing', () {
    final draft = CollageDraft(template: Templates.byId('duo_columns'), rtl: true);
    draft.setSticker(0, 'not-a-sticker');
    expect(draft.stickerAt(0), isNull);
    draft.setSticker(0, 'crescent');
    expect(draft.stickerAt(0), 'crescent');
    draft.setSticker(0, null);
    expect(draft.stickerAt(0), isNull);
  });

  test('clearing a photo takes its adjustment and sticker with it', () {
    final draft = CollageDraft(template: Templates.byId('duo_columns'), rtl: true);
    draft.setPhoto(0, fakePhoto(1));
    draft.setAdjust(0, const PhotoAdjust().withContrast(0.2));
    draft.setSticker(0, 'sun');
    draft.clearPhoto(0);
    expect(draft.adjustAt(0).isDefault, isTrue);
    expect(draft.stickerAt(0), isNull);
  });

  test('swapping two frames carries their adjustments and stickers', () {
    final draft = CollageDraft(template: Templates.byId('duo_columns'), rtl: true);
    draft.setPhoto(0, fakePhoto(1));
    draft.setPhoto(1, fakePhoto(2));
    draft.setAdjust(0, const PhotoAdjust().withBrightness(0.1));
    draft.setSticker(0, 'heart');
    draft.swapFrames(0, 1);
    expect(draft.adjustAt(1).brightness, 0.1);
    expect(draft.stickerAt(1), 'heart');
    expect(draft.adjustAt(0).isDefault, isTrue);
  });

  test('every sticker id is unique and paints without throwing', () {
    expect(Stickers.all.toSet().length, Stickers.all.length);
    for (final id in Stickers.all) {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      paintSticker(
        canvas,
        const Rect.fromLTWH(0, 0, 200, 200),
        id,
        const Color(0xFF241A14),
      );
      final picture = recorder.endRecording();
      expect(picture, isNotNull, reason: id);
      picture.dispose();
    }
  });
}
