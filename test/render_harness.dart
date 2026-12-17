import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:collage_arabic/collage/model.dart';
import 'package:collage_arabic/collage/photo_io.dart';

/// Loads every font the app draws with, from files in this repository. A test
/// may only load fonts the repository carries: reading one out of the SDK
/// cache is green on a machine that has the SDK and fails on a runner.
Future<void> loadAppFonts() async {
  for (final (family, path) in [
    ('Almarai', 'assets/fonts/Almarai-Regular.ttf'),
    ('Almarai', 'assets/fonts/Almarai-Bold.ttf'),
    ('Almarai', 'assets/fonts/Almarai-ExtraBold.ttf'),
    ('Amiri', 'assets/fonts/Amiri-Regular.ttf'),
    ('Tajawal', 'assets/fonts/Tajawal-Regular.ttf'),
    ('ArefRuqaa', 'assets/fonts/ArefRuqaa-Regular.ttf'),
    ('Cairo', 'assets/fonts/Cairo-Variable.ttf'),
    ('ReemKufi', 'assets/fonts/ReemKufi-Variable.ttf'),
    ('Rakkas', 'assets/fonts/Rakkas-Regular.ttf'),
    ('ElMessiri', 'assets/fonts/ElMessiri-Variable.ttf'),
    ('MaterialIcons', 'assets/fonts/MaterialIcons-Regular.otf'),
  ]) {
    final file = File(path);
    if (!file.existsSync()) {
      fail('$path is missing, so a render would show empty squares.');
    }
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
    await loader.load();
  }
}

/// Captures the widget under [key] as a PNG in /downloads when VISUAL_QA is
/// on. Off by default so a normal `flutter test` writes nothing.
Future<void> shot(
  WidgetTester tester,
  Key key,
  String name, {
  double pixelRatio = 2,
}) async {
  if (!const bool.fromEnvironment('VISUAL_QA')) return;
  final render = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  final image = await tester.runAsync(
    () => render.toImage(pixelRatio: pixelRatio),
  );
  final png = await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.png),
  );
  image!.dispose();
  final file = File('/downloads/$name');
  file.writeAsBytesSync(png!.buffer.asUint8List());
}

/// A photo-like bitmap: a solid field with a darker band and a big number,
/// encoded as PNG and loaded through the app's own loader, so a test exercises
/// the same decode path a phone does.
Future<Photo> syntheticPhoto(
  WidgetTester tester, {
  required Color colour,
  required int label,
  Size size = const Size(1200, 900),
}) async {
  final bytes = await tester.runAsync(() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = colour,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.72, size.width, size.height * 0.28),
      Paint()..color = const Color(0x33000000),
    );
    final painter = TextPainter(
      text: TextSpan(
        text: '$label',
        style: const TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 320,
          fontFamily: 'Almarai',
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset((size.width - painter.width) / 2, size.height * 0.22),
    );
    final picture = recorder.endRecording();
    final rendered = await picture.toImage(
      size.width.round(),
      size.height.round(),
    );
    final data = await rendered.toByteData(format: ui.ImageByteFormat.png);
    rendered.dispose();
    picture.dispose();
    return data!.buffer.asUint8List();
  });
  // Decoding goes through the engine, so it needs the real event loop.
  final photo = await tester.runAsync(
    () => loadPhoto(Uint8List.fromList(bytes!)),
  );
  return photo!;
}

/// Turns a drawn sample into the same [Photo] a picked file becomes: encoded to
/// PNG bytes, then read back through the app's own loader.
Future<Photo> photoFrom(WidgetTester tester, Bitmap image) async {
  final photo = await tester.runAsync(() async {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return loadPhoto(data!.buffer.asUint8List());
  });
  return photo!;
}
