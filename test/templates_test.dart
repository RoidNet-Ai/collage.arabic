import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:collage_arabic/app_config.dart';
import 'package:collage_arabic/collage/templates.dart';

void main() {
  test('twenty-four free frames and eighteen Pro frames, all ids unique', () {
    expect(Templates.free.length, 24);
    expect(Templates.pro.length, 18);
    final ids = Templates.all.map((t) => t.id).toList();
    expect(ids.toSet().length, ids.length);
    expect(Templates.pro.every((t) => t.pro), isTrue);
    expect(Templates.free.every((t) => !t.pro), isTrue);
  });

  test('every frame stays inside the canvas', () {
    for (final template in Templates.all) {
      for (final frame in template.frames) {
        expect(frame.x, greaterThanOrEqualTo(0), reason: template.id);
        expect(frame.y, greaterThanOrEqualTo(0), reason: template.id);
        expect(frame.w, greaterThan(0), reason: template.id);
        expect(frame.h, greaterThan(0), reason: template.id);
        expect(frame.x + frame.w, lessThanOrEqualTo(1.0001), reason: template.id);
        expect(frame.y + frame.h, lessThanOrEqualTo(1.0001), reason: template.id);
      }
    }
  });

  test('every frame holds at least one photo and never more than the picker', () {
    for (final template in Templates.all) {
      expect(template.photoCount, greaterThanOrEqualTo(1), reason: template.id);
      expect(template.photoCount, lessThanOrEqualTo(AppConfig.maxPhotos),
          reason: '${template.id} has ${template.photoCount} slots, and no '
              'picker in the app will ever add more than '
              '${AppConfig.maxPhotos}: the extra slots could only ever show '
              'empty frames');
    }
  });

  test('placement order covers every frame exactly once', () {
    for (final template in Templates.all) {
      for (final rtl in [true, false]) {
        final order = template.placementOrder(rtl: rtl);
        expect(order.toSet().length, template.photoCount, reason: template.id);
        expect(order.length, template.photoCount, reason: template.id);
      }
    }
  });

  test('Arabic places the first photo on the right, English on the left', () {
    final template = Templates.byId('duo_columns');
    final ltr = template.placementOrder(rtl: false);
    final rtl = template.placementOrder(rtl: true);
    expect(ltr.first, 0);
    expect(rtl.first, 1);
  });

  test('a three-column grid reads right to left in Arabic', () {
    final template = Templates.byId('trio_columns');
    final rtl = template.placementOrder(rtl: true);
    final frames = template.frames;
    // The first three placements are the top row, right to left.
    expect(frames[rtl[0]].x, greaterThan(frames[rtl[1]].x));
    expect(frames[rtl[1]].x, greaterThan(frames[rtl[2]].x));
  });

  test('rows come before columns in reading order', () {
    final template = Templates.byId('nine_grid');
    final order = template.placementOrder(rtl: false);
    final frames = template.frames;
    for (var i = 0; i < order.length - 1; i++) {
      final a = frames[order[i]];
      final b = frames[order[i + 1]];
      if ((a.y - b.y).abs() <= 0.06) {
        expect(a.x, lessThanOrEqualTo(b.x));
      } else {
        expect(a.y, lessThan(b.y));
      }
    }
  });

  test('an unknown id falls back to a real template', () {
    expect(Templates.byId('nope').frames, isNotEmpty);
  });

  test('frames convert to a canvas rect without losing the fractions', () {
    const frame = Frame(0.25, 0.5, 0.5, 0.25);
    final rect = frame.toRect(const Size(400, 800));
    expect(rect, const Rect.fromLTWH(100, 400, 200, 200));
  });
}
