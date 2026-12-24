// Writes the raw screens the store sheet composes around.
//
//     flutter test --dart-define=CAPTURES=true test/store_captures_test.dart
//     flutter test --dart-define=CAPTURES=true --dart-define=TABLET=true \
//         test/store_captures_test.dart
//
// Each capture is a real app screen in both locales: at 1179x2556 for the
// phone sheet, and with TABLET at 2064x2752 (an iPad Pro 13in at 2x, so the
// app lays out at 1032x1376 logical points) for the iPad sheet. The tablet set
// is a tablet render of the app, not the phone set enlarged. The screens go to
// fastlane/screenshots/<locale>/raw/NN.png and .../raw-ipad/NN.png.
// store/make_art.py refuses a capture that is not declared ok in
// store/captures.json, so this file and that one move together.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:collage_arabic/app_config.dart';
import 'package:collage_arabic/collage/draft.dart';
import 'package:collage_arabic/collage/files.dart';
import 'package:collage_arabic/collage/export.dart';
import 'package:collage_arabic/collage/model.dart';
import 'package:collage_arabic/collage/sample_photos.dart';
import 'package:collage_arabic/collage/templates.dart';
import 'package:collage_arabic/iap_config.dart';
import 'package:collage_arabic/l10n/app_localizations.dart';
import 'package:collage_arabic/l10n/delegates.dart';
import 'package:collage_arabic/main.dart';
import 'package:collage_arabic/pages/done_page.dart';
import 'package:collage_arabic/pages/editor_page.dart';
import 'package:collage_arabic/pro.dart';
import 'package:collage_arabic/ui_shared.dart';
import 'package:collage_arabic/upgrade/pro_store.dart';

import 'render_harness.dart';

const boundary = ValueKey('capture');
const _on = bool.fromEnvironment('CAPTURES');
const _tablet = bool.fromEnvironment('TABLET');
const _shot = {'en': 'en-US', 'ar': 'ar-SA'};

// The tablet capture is the iPad Pro 13in portrait canvas the store asks for,
// at its own 2x, so the app sees 1032x1376 points and lays itself out for a
// tablet instead of being scaled up from a phone.
const _phoneSize = Size(1179, 2556);
const _tabletSize = Size(2064, 2752);
const _phoneRatio = 3.0;
const _tabletRatio = 2.0;
const _size = _tablet ? _tabletSize : _phoneSize;
const _ratio = _tablet ? _tabletRatio : _phoneRatio;
const _rawDir = _tablet ? 'raw-ipad' : 'raw';

/// When this run started, so a frame older than it is one this run did not write.
final DateTime runStart = DateTime.now();

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({'app.onboarding.v2': true});
    ProStore.instance.debugReset();
  });

  for (final locale in ['en', 'ar']) {
    testWidgets('captures for $locale', (tester) async {
      await tester.runAsync(loadAppFonts);
      tester.view.physicalSize = _size;
      tester.view.devicePixelRatio = _ratio;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.localeTestValue = Locale(locale);
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);

      final caption = locale == 'ar'
          ? AppConfig.sampleCaptionAr
          : AppConfig.sampleCaptionEn;
      // The English screen proves the other half of the promise: an Arabic
      // caption shapes correctly even when the interface is English.
      const heroCaption = AppConfig.sampleCaptionAr;
      final samples = SamplePhotos.all();
      // Fresh decodes each time: a draft owns its photos and disposes them when
      // its screen goes away, so a shared list would hand a later screen a
      // disposed bitmap.
      Future<List<Photo>> makePhotos() async => [
        for (final image in samples.take(3)) await photoFrom(tester, image),
      ];
      var photos = await makePhotos();

      // 01 the collage itself: first photo top right, Arabic caption.
      await pumpEditor(
        tester,
        locale: locale,
        template: Templates.byId('trio_hero'),
        photos: photos,
        caption: heroCaption,
        select: true,
      );
      await save(tester, locale, '01');

      // 02 the frame sheet, with the shape chips.
      await tester.tap(find.byIcon(Icons.dashboard_customize_outlined));
      await tester.pumpAndSettle();
      await save(tester, locale, '02');
      await close(tester);

      // 03 the crop sheet for the selected frame.
      await tester.tap(find.byIcon(Icons.crop_free));
      await tester.pumpAndSettle();
      await save(tester, locale, '03');
      await close(tester);

      // 04 the caption sheet with the Arabic fonts.
      // A fresh editor that opens its caption sheet without the barrier: the
      // dimmed copy turned most of the frame flat grey.
      photos = await makePhotos();
      await pumpEditor(
        tester,
        locale: locale,
        template: Templates.byId('trio_hero'),
        photos: photos,
        caption: caption,
        undimmedSheet: true,
      );
      await tester.tap(find.byIcon(Icons.text_fields));
      await tester.pumpAndSettle();
      await save(tester, locale, '04');
      await close(tester);

      // 05 the export sheet: format and size, all free.
      await tester.tap(find.byIcon(Icons.download_outlined).first);
      await tester.pumpAndSettle();
      await save(tester, locale, '05');
      await close(tester);

      // 06 the saved screen, from a real export of the same collage.
      photos = await makePhotos();
      final draft = CollageDraft(
        template: Templates.byId('trio_hero'),
        rtl: locale == 'ar',
      );
      draft.setCaption(caption);
      for (var i = 0; i < photos.length; i++) {
        draft.setPhoto(i, photos[i]);
      }
      final result = await tester.runAsync(
        () => renderCollage(
          spec: draft.spec,
          photos: draft.photos,
          longSide: 1400,
          format: CollageFormat.jpg,
          rtl: locale == 'ar',
        ),
      );
      await pumpPage(
        tester,
        locale,
        DonePage(
          args: DoneArgs(
            result: result!,
            name: 'collage-sample.jpg',
            template: draft.template,
          ),
        ),
      );
      await save(tester, locale, '06');

      // 07 the home screen.
      await pumpApp(tester, locale);
      await save(tester, locale, '07');

      // 08 the whole frame set: the Frames tab, not the pick button. Tapping
      // the first FilledButton lands on the picker, which has no gallery in a
      // test, so the frame used to come out as the home screen with a dead
      // button. The nav destination is the screen the frame is about.
      await tester.tap(find.byType(NavigationDestination).at(1));
      await tester.pumpAndSettle();
      await save(tester, locale, '08');

      // 09 the background colours, back in the editor.
      photos = await makePhotos();
      await pumpEditor(
        tester,
        locale: locale,
        template: Templates.byId('trio_hero'),
        photos: photos,
        caption: caption,
      );
      await tester.tap(find.byIcon(Icons.palette_outlined));
      await tester.pumpAndSettle();
      await save(tester, locale, '09');
      await close(tester);

      // 10 settings: language and appearance.
      await pumpApp(tester, locale);
      await tester.tap(find.byIcon(Icons.settings_outlined).first);
      await tester.pumpAndSettle();
      await save(tester, locale, '10');

      // 11 the home screen with the one-tap reuse card, which only exists
      // after a save. The setup is written the way a save writes it.
      await CollageFiles.keepSetup(
        CollageDraft(
          template: Templates.byId('trio_hero'),
          rtl: locale == 'ar',
        ).spec,
      );
      // A fresh scope and a fresh app: the settings screen above is where the
      // last capture left the router, and the reuse card is read once.
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: ProviderScope(key: UniqueKey(), child: const CollageApp()),
        ),
      );
      await tester.pumpAndSettle();
      await save(tester, locale, '11');

      // 12 an occasion preset: layout, gradient, caption and sticker applied
      // together from one tap, with the preset's own photos in place.
      final occasion = OccasionPreset.all.first;
      // The preset's layout holds as many photos as the preset was written
      // for; a slot left empty would show a plus sign in a store frame.
      photos = [
        for (final image in SamplePhotos.all().take(4))
          await photoFrom(tester, image),
      ];
      await pumpEditor(
        tester,
        locale: locale,
        template: Templates.byId(occasion.templateId),
        photos: photos,
        preset: occasion,
      );
      await save(tester, locale, '12');

      // 15 the paywall with prices on the plans. The store is not reachable
      // from a widget test, so the prices the store returns are seeded; the
      // frame is what Apple reviews the subscriptions against, so it must not
      // be the "store is not available" branch. store/seeded.json records
      // where these prices came from and what has to be re-checked.
      ProStore.instance.debugSetPrices({
        IAPConfig.weekly: r'$1.99',
        IAPConfig.monthly: r'$3.99',
        IAPConfig.yearly: r'$19.99',
        IAPConfig.lifetime: r'$39.99',
      });
      // The paywall keeps a pulse running, so pumpAndSettle never settles;
      // pump a fixed span instead, which is also what a phone shows.
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: ProviderScope(
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: Locale(locale),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: appLocalizationsDelegates,
              theme: buildTheme(Brightness.light),
              home: const ProPage(),
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 150)),
      );
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 220));
      }
      await save(tester, locale, '15');
      ProStore.instance.debugReset();

      // The English set opens with the app's Arabic mode, which is the one
      // thing an English-first collage maker cannot show: the same collage
      // with the first photo top right and an Arabic caption. Written last so
      // the screens above stay in the locale under test.
      if (locale == 'en') {
        photos = await makePhotos();
        await pumpEditor(
          tester,
          locale: 'ar',
          template: Templates.byId('trio_hero'),
          photos: photos,
          caption: heroCaption,
          select: true,
        );
        await save(tester, 'en', '01_ar_mode');
      }
    });
  }
}

Future<void> save(WidgetTester tester, String locale, String name) async {
  if (!_on) return;
  final render = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(boundary),
  );
  final image = await tester.runAsync(() => render.toImage(pixelRatio: _ratio));
  final png = await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.png),
  );
  image!.dispose();
  final dir = Directory('fastlane/screenshots/${_shot[locale]}/$_rawDir')
    ..createSync(recursive: true);
  final frame = File('${dir.path}/$name.png')
    ..writeAsBytesSync(png!.buffer.asUint8List());
  // The capture is on, so this frame is the output of the test. If it is not
  // there, or older than this run, the shot was asked for and nothing was
  // captured - which the test would otherwise report as a pass.
  expect(frame.existsSync(), isTrue,
      reason: 'CAPTURES is on and ${frame.path} was not written - the shot was '
          'asked for and the run produced nothing');
  expect(
      frame.lastModifiedSync()
          .isAfter(runStart.subtract(const Duration(seconds: 5))),
      isTrue,
      reason: '${frame.path} is older than this run, so this run did not write it');
}

/// Closes a modal sheet by tapping the barrier above it.
Future<void> close(WidgetTester tester) async {
  await tester.tapAt(const Offset(6, 6));
  await tester.pumpAndSettle();
}

Future<void> pumpApp(WidgetTester tester, String locale) async {
  await tester.pumpWidget(
    RepaintBoundary(
      key: boundary,
      child: const ProviderScope(child: CollageApp()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> pumpPage(
  WidgetTester tester,
  String locale,
  Widget page,
) async {
  await tester.pumpWidget(
    RepaintBoundary(
      key: boundary,
      child: ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(locale),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          theme: buildTheme(Brightness.light),
          home: page,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> pumpEditor(
  WidgetTester tester, {
  required String locale,
  required CollageTemplate template,
  required List<Photo> photos,
  String? caption,
  bool select = false,
  OccasionPreset? preset,
  bool undimmedSheet = false,
}) async {
  await tester.pumpWidget(
    RepaintBoundary(
      key: boundary,
      child: ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(locale),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          theme: buildTheme(Brightness.light),
          home: EditorPage(
            template: template,
            debugPhotos: photos,
            debugCaption: caption,
            debugSelect: select,
            preset: preset,
            debugUndimmedSheet: undimmedSheet,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
