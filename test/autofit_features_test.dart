import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:collage_arabic/collage/crop.dart';
import 'package:collage_arabic/collage/draft.dart';
import 'package:collage_arabic/collage/model.dart';
import 'package:collage_arabic/collage/sample_photos.dart';
import 'package:collage_arabic/collage/templates.dart';

Future<Photo> fakePhoto(int seed) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 64, 64),
    Paint()..color = Color(0xFF000000 + seed * 0x111111),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(64, 64);
  picture.dispose();
  return Photo(
    bytes: Uint8List(0),
    preview: image,
    originalSize: const Size(64, 64),
  );
}

Future<List<Photo>> fakePhotos(int n) async =>
    [for (var i = 0; i < n; i++) await fakePhoto(i + 1)];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('forCount gives an exact free layout for 1-9 photos', () {
    for (var n = 1; n <= 9; n++) {
      final template = Templates.forCount(n);
      expect(template.photoCount, n, reason: 'count $n');
      expect(template.pro, isFalse, reason: 'count $n');
    }
  });

  test('4 photos picked into a 2-slot layout all show (owner 2026-12-18)',
      () async {
    final draft = CollageDraft(
      template: Templates.byId('duo_columns'),
      rtl: true,
    );
    final placed = draft.addPhotos(await fakePhotos(4));
    expect(placed, 4);
    expect(draft.filled, 4);
    expect(draft.template.photoCount, 4);
    expect(draft.emptyFrames, 0);
    draft.dispose();
  });

  test('every count 1-9 fills exactly, from a 2-slot start', () async {
    for (var n = 1; n <= 9; n++) {
      final draft = CollageDraft(
        template: Templates.byId('duo_columns'),
        rtl: n.isEven,
      );
      final placed = draft.addPhotos(await fakePhotos(n));
      expect(placed, n, reason: 'count $n');
      expect(draft.filled, n, reason: 'count $n');
      expect(draft.template.photoCount, greaterThanOrEqualTo(n));
      draft.dispose();
    }
  });

  test('adding more later grows again instead of refusing', () async {
    final draft = CollageDraft(
      template: Templates.byId('duo_columns'),
      rtl: false,
    );
    draft.addPhotos(await fakePhotos(2));
    expect(draft.filled, 2);
    expect(draft.emptyFrames, 0);
    final placed = draft.addPhotos(await fakePhotos(2));
    expect(placed, 2);
    expect(draft.filled, 4);
    expect(draft.template.photoCount, 4);
    draft.dispose();
  });

  test('a smaller layout never throws placed photos away', () async {
    final draft = CollageDraft(
      template: Templates.byId('quad_grid'),
      rtl: false,
    );
    draft.addPhotos(await fakePhotos(4));
    final ok = draft.setTemplate(Templates.byId('duo_columns'));
    expect(ok, isFalse);
    expect(draft.filled, 4);
    expect(draft.template.id, 'quad_grid');
    draft.dispose();
  });

  test('locked Pro layout falls back to same slot count, never 2', () {
    for (final template in Templates.pro) {
      final fallback = Templates.freeFallbackFor(template);
      expect(fallback.pro, isFalse, reason: template.id);
      if (template.photoCount <= 9) {
        expect(fallback.photoCount, template.photoCount,
            reason: template.id);
      }
    }
    // The exact regression: a 4-slot Pro layout must not become duo.
    expect(
      Templates.freeFallbackFor(Templates.byId('hero_four')).photoCount,
      4,
    );
  });

  test('undo and redo restore photos and layout', () async {
    final draft = CollageDraft(
      template: Templates.byId('duo_columns'),
      rtl: false,
    );
    draft.addPhotos(await fakePhotos(4));
    expect(draft.filled, 4);
    draft.undo();
    expect(draft.filled, 0);
    expect(draft.template.id, 'duo_columns');
    draft.redo();
    expect(draft.filled, 4);
    expect(draft.template.photoCount, 4);
    draft.dispose();
  });

  test('occasion preset applies layout, gradient, caption, sticker',
      () async {
    final draft = CollageDraft(
      template: Templates.byId('duo_columns'),
      rtl: true,
    );
    draft.addPhotos(await fakePhotos(4));
    draft.applyPreset(OccasionPreset.byId('birthday')!, arabic: true);
    expect(draft.gradientId, 'sunset');
    expect(draft.caption, 'عيد ميلاد سعيد');
    expect(draft.captionShadow, isTrue);
    expect(draft.filled, 4);
    draft.dispose();
  });

  test('filters and saturation produce a colour matrix', () {
    expect(const PhotoAdjust().colourMatrix, isNull);
    for (final id in PhotoAdjust.filterIds.skip(1)) {
      expect(const PhotoAdjust().withFilter(id).colourMatrix, isNotNull,
          reason: id);
    }
    final mono = const PhotoAdjust().withFilter('mono');
    expect(mono.saturation, -1);
  });

  test('gradients: 6 free, 6 pro, ids unique', () {
    expect(CollageGradient.all.length, 12);
    expect(CollageGradient.all.where((g) => !g.pro).length, 6);
    expect(CollageGradient.all.map((g) => g.id).toSet().length, 12);
  });

  test('sample photos provide 9 real photos for try-it and QA', () async {
    final photos = await SamplePhotos.asPhotos(9);
    expect(photos.length, 9);
    for (final photo in photos) {
      expect(photo.bytes, isNotEmpty);
      photo.dispose();
    }
  });

  test('no entry point truncates picks to the current slot count', () {
    final editor = File('lib/pages/editor_page.dart').readAsStringSync();
    final home = File('lib/pages/home_page.dart').readAsStringSync();
    expect(editor.contains('limit: draft.emptyFrames'), isFalse);
    expect(editor.contains('Templates.free.first'), isFalse);
    expect(editor.contains('draft.addPhotos'), isTrue);
    expect(home.contains('PhotoPick.gallery'), isTrue);
    expect(home.contains('Templates.forCount'), isTrue);
  });
}
