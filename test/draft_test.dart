import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:collage_arabic/collage/draft.dart';
import 'package:collage_arabic/collage/model.dart';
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

  test('photos fill the frames in Arabic reading order', () {
    final draft = CollageDraft(
      template: Templates.byId('duo_columns'),
      rtl: true,
    );
    final first = fakePhoto(1);
    final second = fakePhoto(2);
    draft.fillPhotos([first, second]);
    expect(draft.photos[1], same(first));
    expect(draft.photos[0], same(second));
    expect(draft.filled, 2);
  });

  test('English fills left to right', () {
    final draft = CollageDraft(
      template: Templates.byId('duo_columns'),
      rtl: false,
    );
    final first = fakePhoto(1);
    draft.fillPhotos([first, fakePhoto(2)]);
    expect(draft.photos[0], same(first));
  });

  test('extra photos beyond the empty frames are not placed', () {
    final draft = CollageDraft(
      template: Templates.byId('duo_columns'),
      rtl: false,
    );
    final placed = draft.fillPhotos([fakePhoto(1), fakePhoto(2), fakePhoto(3)]);
    expect(placed, 2);
    expect(draft.emptyFrames, 0);
  });

  test('swapping two frames keeps both photos and their crops', () {
    final draft = CollageDraft(
      template: Templates.byId('duo_columns'),
      rtl: false,
    );
    final first = fakePhoto(1);
    final second = fakePhoto(2);
    draft.fillPhotos([first, second]);
    draft.zoomTo(0, 2);
    draft.swapFrames(0, 1);
    expect(draft.photos[0], same(second));
    expect(draft.photos[1], same(first));
    expect(draft.crops[0].zoom, 1);
    expect(draft.crops[1].zoom, 2);
  });

  test('clearing a frame empties it and resets its crop', () {
    final draft = CollageDraft(
      template: Templates.byId('duo_columns'),
      rtl: false,
    );
    draft.fillPhotos([fakePhoto(1)]);
    draft.zoomTo(0, 3);
    draft.clearPhoto(0);
    expect(draft.photos[0], isNull);
    expect(draft.crops[0].isDefault, isTrue);
    expect(draft.isEmpty, isTrue);
  });

  test('a bigger frame keeps the photos already placed', () {
    final draft = CollageDraft(
      template: Templates.byId('duo_columns'),
      rtl: false,
    );
    final first = fakePhoto(1);
    draft.fillPhotos([first]);
    draft.setTemplate(Templates.byId('nine_grid'));
    expect(draft.photos.length, 9);
    expect(draft.photos[0], same(first));
    expect(draft.emptyFrames, 8);
  });

  test('a smaller frame never drops placed photos', () {
    final draft = CollageDraft(template: Templates.byId('nine_grid'), rtl: false);
    draft.fillPhotos([for (var i = 0; i < 9; i++) fakePhoto(i)]);
    final ok = draft.setTemplate(Templates.byId('duo_rows'));
    expect(ok, isFalse);
    expect(draft.photos.length, 9);
    expect(draft.filled, 9);
  });

  test('a caption is part of the spec, not of the photos', () {
    final draft = CollageDraft(
      template: Templates.byId('quad_grid'),
      rtl: false,
      shape: CollageShape.square,
    );
    expect(draft.spec.hasCaption, isFalse);
    draft.setCaption('عيد ميلاد سعيد');
    expect(draft.spec.hasCaption, isTrue);
    expect(draft.spec.shape, CollageShape.square);
  });

  test('the draft reports changes and starts clean', () {
    final draft = CollageDraft(
      template: Templates.byId('duo_columns'),
      rtl: false,
    );
    expect(draft.isDirty, isFalse);
    var notified = 0;
    draft.addListener(() => notified++);
    draft.setBackground(freeBackgrounds[2]);
    expect(notified, 1);
    expect(draft.isDirty, isTrue);
  });
}
