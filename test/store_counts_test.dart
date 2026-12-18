// The counts the store sheet prints, read from the app's own data.
//
// The sheet fills every number in its copy from store/counts.json, and this
// test writes that file from the templates, the fonts and the palette the app
// actually ships. A number in a store frame can therefore not drift from the
// app: there is nowhere to type it.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:collage_arabic/app_config.dart';
import 'package:collage_arabic/collage/model.dart';
import 'package:collage_arabic/collage/templates.dart';

void main() {
  test('the store counts match what the app ships', () {
    // The photo count is the app's own limit, not the largest layout: a
    // template with more slots than the picker accepts cannot be filled, so
    // printing its slot count would promise photos the app refuses.
    final counts = <String, String>{
      'n': '${Templates.all.length}',
      'free': '${Templates.free.length}',
      'proframes': '${Templates.pro.length}',
      'photos': '${AppConfig.maxPhotos}',
      'sizes': '${AppConfig.exportSides.length}',
      'fonts': '${CaptionFont.all.length}',
      'freefonts': '${CaptionFont.all.where((f) => !f.pro).length}',
      'colours': '${freeBackgrounds.length + proBackgrounds.length}',
      'freecolours': '${freeBackgrounds.length}',
      'gradients': '${CollageGradient.all.length}',
      'freegradients': '${CollageGradient.all.where((g) => !g.pro).length}',
    };

    expect(counts['n'], '42');
    expect(counts['free'], '24');
    expect(counts['proframes'], '18');
    expect(counts['photos'], '9');
    expect(counts['sizes'], '4');
    expect(counts['fonts'], '8');
    expect(counts['colours'], '22');
    expect(counts['freefonts'], '4');
    expect(counts['freecolours'], '10');
    expect(counts['gradients'], '12');
    expect(counts['freegradients'], '6');

    final file = File('store/counts.json');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(counts)}\n',
    );
    expect(file.existsSync(), isTrue);
  });
}
