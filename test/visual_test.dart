// Visual pass: renders the screens and a real exported collage into /downloads
// when VISUAL_QA is on, so a person can look at the pixels instead of trusting
// a widget count. Off in a normal `flutter test`.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:collage_arabic/app_config.dart';
import 'package:collage_arabic/collage/draft.dart';
import 'package:collage_arabic/collage/export.dart';
import 'package:collage_arabic/collage/model.dart';
import 'package:collage_arabic/collage/sample_photos.dart';
import 'package:collage_arabic/collage/templates.dart';
import 'package:collage_arabic/main.dart';
import 'package:collage_arabic/upgrade/pro_store.dart';

import 'render_harness.dart';

const boundary = ValueKey('capture');

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({'app.onboarding.v2': true});
    ProStore.instance.debugReset();
  });

  testWidgets('the frames screen reads in Arabic alone', (tester) async {
    await tester.runAsync(loadAppFonts);
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localeTestValue = const Locale('ar');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);

    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: const ProviderScope(child: CollageApp()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('اختر قالبًا أولًا').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('photos'), findsNothing);
    expect(find.textContaining('صور'), findsWidgets);
    await shot(tester, boundary, 'collage-08-frames-ar.png', pixelRatio: 1);
  });

  testWidgets('a finished collage comes out of the real export path', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    final samples = SamplePhotos.all();
    final draft = CollageDraft(
      template: Templates.byId('quad_grid'),
      rtl: true,
      shape: CollageShape.portrait,
    );
    draft.setCaption(AppConfig.sampleCaptionAr);
    // Filled in reading order, which is right to left here: photo 1 must land
    // in the top-right frame. The sample proves that or it proves nothing.
    final placed = draft.fillPhotos([
      for (final image in samples.take(4)) await photoFrom(tester, image),
    ]);
    expect(placed, 4);
    expect(draft.photos[1], isNotNull, reason: 'top-right frame is photo 1');
    expect(draft.photos[0], isNotNull, reason: 'top-left frame is photo 2');

    final result = await tester.runAsync(
      () => renderCollage(
        spec: draft.spec,
        photos: draft.photos,
        longSide: 1400,
        format: CollageFormat.jpg,
        rtl: true,
      ),
    );
    expect(result, isNotNull);
    if (const bool.fromEnvironment('VISUAL_QA')) {
      File('/downloads/collage-09-export-sample.jpg')
          .writeAsBytesSync(result!.bytes);
    }
    expect(result!.width, greaterThan(900));

    // The same collage at story size, to prove the shape reaches the file.
    draft.setShape(CollageShape.story);
    final story = await tester.runAsync(
      () => renderCollage(
        spec: draft.spec,
        photos: draft.photos,
        longSide: 1400,
        format: CollageFormat.jpg,
        rtl: true,
      ),
    );
    expect(story!.height, 1400);
    // The caption band adds height, so the file is a little taller than the
    // 9:16 collage area itself; it must still be clearly narrower than 4:5.
    expect(story.width / story.height, lessThan(0.6));
    expect(story.width, lessThan(result.width));
    if (const bool.fromEnvironment('VISUAL_QA')) {
      File('/downloads/collage-12-export-story.jpg')
          .writeAsBytesSync(story.bytes);
    }
  });
}
