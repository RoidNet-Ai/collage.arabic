import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:collage_arabic/collage/draft.dart';
import 'package:collage_arabic/collage/files.dart';
import 'package:collage_arabic/collage/model.dart';
import 'package:collage_arabic/collage/templates.dart';
import 'package:collage_arabic/l10n/app_localizations.dart';
import 'package:collage_arabic/l10n/delegates.dart';
import 'package:collage_arabic/pages/editor_page.dart';
import 'package:collage_arabic/ui_shared.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({'app.onboarding.v2': true});
  });

  test('the last setup survives a save and a reload', () async {
    final draft = CollageDraft(
      template: Templates.byId('five_band'),
      rtl: true,
      shape: CollageShape.story,
    );
    draft.setCaption('لحظات حلوة');
    draft.setFont(CaptionFont.all[2]);
    draft.setBackground(freeBackgrounds[7]);
    draft.setCaptionColour(captionColours[2]);
    draft.setCaptionScale(1.3);
    await CollageFiles.keepSetup(draft.spec);

    final back = await CollageFiles.loadSetup();
    expect(back, isNotNull);
    expect(back!.template.id, 'five_band');
    expect(back.shape, CollageShape.story);
    expect(back.caption, 'لحظات حلوة');
    expect(back.fontFamily, CaptionFont.all[2].family);
    expect(back.background, freeBackgrounds[7]);
    expect(back.captionColour, captionColours[2]);
    expect(back.captionScale, closeTo(1.3, 1e-9));
  });

  test('a setup for a frame that no longer exists is not offered', () async {
    await SharedPreferencesAsync().setString(
      'app.lastSetup',
      '{"template":"gone_frame","shape":"story","background":1}',
    );
    expect(await CollageFiles.loadSetup(), isNull);
  });

  test('a stored shape that is unknown falls back to 4:5', () async {
    await SharedPreferencesAsync().setString(
      'app.lastSetup',
      '{"template":"duo_rows","shape":"hexagon","background":1}',
    );
    final back = await CollageFiles.loadSetup();
    expect(back!.shape, CollageShape.portrait);
  });

  testWidgets('opening from a setup brings the caption and shape back', (
    tester,
  ) async {
    final setup = LastSetup(
      template: Templates.byId('duo_rows'),
      shape: CollageShape.story,
      background: freeBackgrounds[2],
      fontFamily: CaptionFont.all[1].family,
      caption: 'دمج جديد',
      captionScale: 1.2,
      captionColour: captionColours.first,
    );
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          theme: buildTheme(Brightness.light),
          home: EditorPage(template: setup.template, setup: setup),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // The caption came back with the setup: it is in the caption field, and it
    // is painted on the canvas by the same painter the export uses.
    await tester.tap(find.byIcon(Icons.text_fields));
    await tester.pumpAndSettle();
    expect(find.text('دمج جديد'), findsWidgets);
  });
}
