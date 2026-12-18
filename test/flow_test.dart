import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:collage_arabic/collage/model.dart';
import 'package:collage_arabic/collage/template_thumb.dart';
import 'package:collage_arabic/collage/templates.dart';
import 'package:collage_arabic/l10n/app_localizations.dart';
import 'package:collage_arabic/l10n/delegates.dart';
import 'package:collage_arabic/main.dart';
import 'package:collage_arabic/pages/editor_page.dart';
import 'package:collage_arabic/ui_shared.dart';
import 'package:collage_arabic/upgrade/pro_store.dart';

import 'render_harness.dart';

const boundary = ValueKey('capture');

void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> pumpApp(WidgetTester tester, {String locale = 'en'}) async {
  tester.platformDispatcher.localeTestValue = Locale(locale);
  addTearDown(tester.platformDispatcher.clearLocaleTestValue);
  await tester.pumpWidget(
    RepaintBoundary(
      key: boundary,
      child: const ProviderScope(child: CollageApp()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> pumpEditor(
  WidgetTester tester, {
  required CollageTemplate template,
  required List<Photo> photos,
  String locale = 'ar',
}) async {
  tester.platformDispatcher.localeTestValue = Locale(locale);
  addTearDown(tester.platformDispatcher.clearLocaleTestValue);
  // The boundary sits above the MaterialApp so a modal sheet is captured too.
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
          home: EditorPage(template: template, debugPhotos: photos),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData({'app.onboarding.v2': true});
    ProStore.instance.debugReset();
  });

  testWidgets('the home screen starts a collage in two taps', (tester) async {
    await tester.runAsync(loadAppFonts);
    phone(tester);
    await pumpApp(tester);

    expect(find.text('Pick photos and start'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Occasions'), 200);
    expect(find.text('Occasions'), findsWidgets);
    await shot(tester, boundary, 'collage-01-home-en.png', pixelRatio: 1);

    await tester.tap(find.text('Choose a frame first').first);
    await tester.pumpAndSettle();
    expect(find.text('Frames'), findsOneWidget);
    // The grid builds lazily, so only the visible frames exist as widgets.
    expect(find.byType(TemplateThumb), findsWidgets);
    expect(Templates.all.length, 42);
    await shot(tester, boundary, 'collage-02-frames-en.png', pixelRatio: 1);

    await tester.tap(find.byType(TemplateThumb).first);
    await tester.pumpAndSettle();
    expect(find.text('Photos'), findsOneWidget);
    expect(find.text('Caption'), findsOneWidget);
    expect(find.text('Crop'), findsOneWidget);
    await shot(tester, boundary, 'collage-03-editor-empty-en.png', pixelRatio: 1);
  });

  testWidgets('the app opens in Arabic and reads right to left', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    phone(tester);
    await pumpApp(tester, locale: 'ar');

    expect(find.text('اختر صورًا وابدأ'), findsWidgets);
    expect(Directionality.of(tester.element(find.text('اختر صورًا وابدأ').first)),
        TextDirection.rtl);
    await shot(tester, boundary, 'collage-04-home-ar.png', pixelRatio: 1);
  });

  testWidgets('a filled collage renders with its photos in the frames', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    phone(tester);
    final photos = [
      await syntheticPhoto(tester, colour: const Color(0xFFB33A2E), label: 1),
      await syntheticPhoto(tester, colour: const Color(0xFF2F5D46), label: 2),
      await syntheticPhoto(tester, colour: const Color(0xFF2B4C7E), label: 3),
    ];
    await pumpEditor(
      tester,
      template: Templates.byId('trio_hero'),
      photos: photos,
    );

    expect(find.text('الصور'), findsOneWidget);
    expect(find.text('القالب'), findsOneWidget);
    await shot(tester, boundary, 'collage-05-editor-ar.png', pixelRatio: 1);
  });

  testWidgets('the shape picker changes the ratio of the collage', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    phone(tester);
    await pumpEditor(
      tester,
      template: Templates.byId('duo_rows'),
      photos: [
        await syntheticPhoto(tester, colour: const Color(0xFFB33A2E), label: 1),
      ],
    );

    await tester.tap(find.text('القالب'));
    await tester.pumpAndSettle();
    expect(find.textContaining('4:5'), findsWidgets);
    await tester.tap(find.textContaining('9:16').first);
    await tester.pumpAndSettle();
    final selected = tester.widget<ChoiceChip>(
      find.ancestor(of: find.textContaining('9:16').first, matching: find.byType(ChoiceChip)),
    );
    expect(selected.selected, isTrue);
    await shot(tester, boundary, 'collage-10-shape-picker-ar.png', pixelRatio: 1);

    await tester.tapAt(const Offset(12, 12));
    await tester.pumpAndSettle();
    await shot(tester, boundary, 'collage-11-editor-story-ar.png', pixelRatio: 1);
  });

  testWidgets('a Pro frame is marked and does not open for a free user', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    phone(tester);
    await pumpApp(tester);
    await tester.tap(find.text('Choose a frame first').first);
    await tester.pumpAndSettle();

    final locked = find.byWidgetPredicate(
      (widget) => widget is TemplateThumb && widget.locked,
    );
    // The Pro frames sit below the eighteen free ones, and the grid builds
    // lazily, so scroll until one exists.
    for (var i = 0; i < 12 && locked.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pumpAndSettle();
    }
    expect(locked, findsWidgets);
    await tester.ensureVisible(locked.first);
    await tester.pumpAndSettle();
    await tester.tap(locked.first);
    await tester.pumpAndSettle();
    expect(find.text('This frame is part of Pro'), findsOneWidget);
    await shot(tester, boundary, 'collage-06-pro-locked-en.png', pixelRatio: 1);
  });

  testWidgets('settings switches the app language', (tester) async {
    await tester.runAsync(loadAppFonts);
    phone(tester);
    await pumpApp(tester);
    await tester.tap(find.byIcon(Icons.settings_outlined).first);
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.text('الإعدادات'), findsOneWidget);
    await shot(tester, boundary, 'collage-07-settings-ar.png', pixelRatio: 1);
  });
}
