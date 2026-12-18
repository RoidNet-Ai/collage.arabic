// Owner-rules guard (Muhammad, 2026-12-15), adapted from the fleet template.
// Fails on: Arabic-Indic digits in lib/ (including ARB), a Turkish (+90)
// number in lib/, the WhatsApp number written outside AppConfig, a WhatsApp
// message that is not the approved app-development text, a fat bottom bar, an
// icon-only delete/edit action, a reserved banner placeholder, and a missing
// first-entry explanation. Fix the app rather than weakening the test.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final libDir = Directory('lib');
  final files = libDir
      .listSync(recursive: true)
      .whereType<File>()
      .where(
        (f) =>
            f.path.endsWith('.dart') ||
            f.path.endsWith('.arb') ||
            f.path.endsWith('.json'),
      )
      .toList();
  String read(File f) => f.readAsStringSync();
  bool isConfig(File f) => f.path.endsWith('app_config.dart');

  test('no Arabic-Indic digits in lib (Latin 0-9 only)', () {
    for (final f in files) {
      for (final rune in read(f).runes) {
        final eastern =
            (rune >= 0x0660 && rune <= 0x0669) ||
            (rune >= 0x06F0 && rune <= 0x06F9);
        expect(
          eastern,
          isFalse,
          reason: '${f.path} contains Arabic-Indic digits; use 0-9',
        );
      }
    }
  });

  test('no Turkish number and no number rendered as text', () {
    final turkish = RegExp(r'\+90[\s-]?5|9055\d|0090');
    final rendered = RegExp(r'Text\([^)]*(whatsappNumber|contactPhone)');
    for (final f in files.where((f) => f.path.endsWith('.dart'))) {
      final src = read(f);
      expect(
        turkish.hasMatch(src),
        isFalse,
        reason: '${f.path} contains a Turkish (+90) number',
      );
      expect(
        rendered.hasMatch(src),
        isFalse,
        reason: '${f.path} renders a phone number as text',
      );
      if (!isConfig(f)) {
        expect(
          src.contains('+963') || src.contains('963933'),
          isFalse,
          reason: '${f.path} hardcodes the WhatsApp number outside AppConfig',
        );
      }
    }
  });

  test('no Arabic-locale NumberFormat (digit conversion)', () {
    final arabicFormat = RegExp(r"NumberFormat[^;]*'ar");
    for (final f in files.where((f) => f.path.endsWith('.dart'))) {
      expect(
        arabicFormat.hasMatch(read(f)),
        isFalse,
        reason: "${f.path} formats numbers with an Arabic locale; use 'en'",
      );
    }
  });

  test('WhatsApp message is the approved app-development text', () {
    final all = files.map(read).join('\n');
    expect(
      all.contains('أرغب في الاستفسار عن خدمات تطوير التطبيقات'),
      isTrue,
      reason: 'approved Arabic WhatsApp message missing',
    );
    // English/US UI: support email first, WhatsApp secondary with an
    // app-support message, never selling development services (2026-12-18).
    expect(
      all.contains('inquire about custom app development'),
      isFalse,
      reason: 'English WhatsApp must not sell development services',
    );
    expect(all.contains('info@roidnet.com'), isTrue,
        reason: 'support email missing');
    expect(all.contains('I need help with the'), isTrue,
        reason: 'English WhatsApp support message missing');
    expect(
      all.contains('ملاحظات تطبيق'),
      isFalse,
      reason: 'app-notes WhatsApp message is forbidden',
    );
  });

  test('slim bottom bar (no fat height literal)', () {
    final fat = RegExp(r'height:\s*(8\d|9\d|1\d\d)(\.0)?\b');
    for (final f in files.where((f) => f.path.endsWith('.dart'))) {
      final src = read(f);
      final hasBar =
          src.contains('NavigationBar') ||
          src.contains('BottomNavigationBar') ||
          src.contains('bottomNavigationBar');
      if (hasBar) {
        expect(
          fat.hasMatch(src),
          isFalse,
          reason: '${f.path} sets a fat bottom-bar height; keep it slim',
        );
      }
    }
  });

  test('edit and delete are clear text actions, not icon-only', () {
    for (final f in files.where((f) => f.path.endsWith('.dart'))) {
      final src = read(f);
      final hasIcon =
          src.contains('Icons.delete') ||
          src.contains('Icons.edit') ||
          src.contains('Icons.remove_circle');
      if (hasIcon) {
        final hasText =
            src.contains('Text(') &&
            (src.contains('removePhoto') ||
                src.contains('deleteAction') ||
                src.contains('recentDelete') ||
                src.contains('حذف') ||
                src.contains('تعديل'));
        expect(
          hasText,
          isTrue,
          reason: '${f.path} has an icon-only delete; add a clear text action',
        );
      }
    }
  });

  test('no reserved banner placeholder height', () {
    final reserved = RegExp(
      r'(banner|BannerAd|adWidget)[^;]{0,200}SizedBox\(\s*height:\s*[4-9]\d',
      dotAll: true,
    );
    for (final f in files.where((f) => f.path.endsWith('.dart'))) {
      expect(
        reserved.hasMatch(read(f)),
        isFalse,
        reason: '${f.path} reserves empty banner space; collapse to shrink',
      );
    }
  });

  test('first-entry explanation strings exist', () {
    final arb = files.where((f) => f.path.endsWith('.arb')).toList();
    expect(arb, isNotEmpty);
    final all = arb.map(read).join('\n').toLowerCase();
    expect(
      all.contains('howtitle') || all.contains('howitworks'),
      isTrue,
      reason: 'no first-entry explanation strings in the ARB files',
    );
    expect(
      all.contains('privacylin'),
      isTrue,
      reason: 'no privacy line for the first screen',
    );
  });

  test('discount paywall, rewarded entry and native MediaView factory', () {
    final all = files.map(read).join('\n');
    expect(all.contains('pro_yearly_discount'), isTrue);
    expect(all.contains('pro_lifetime_discount'), isTrue);
    expect(all.contains('ProPage(discount: true)'), isTrue,
        reason: 'closing the first paywall must show the discount offer');
    expect(all.contains('RewardedAds.show'), isTrue,
        reason: 'rewarded entry must be reachable');
    expect(all.contains("factoryId: 'listTile'"), isTrue,
        reason: 'native ad must use the own MediaView factory');
    expect(all.contains('nativeTemplateStyle'), isFalse,
        reason: 'native template style is forbidden (MediaView rule)');
    final kt = File(
      'android/app/src/main/kotlin/com/roidnet/collage/arabic/'
      'ListTileNativeAdFactory.kt',
    ).readAsStringSync();
    expect(kt.contains('MediaView'), isTrue);
    expect(kt.contains('mediaView = mediaView'), isTrue);
    final swift = File('ios/Runner/AppDelegate.swift').readAsStringSync();
    expect(swift.contains('MediaView()'), isTrue);
    expect(File('ios/Runner/PrivacyInfo.xcprivacy').existsSync(), isTrue);
    expect(
      File('fastlane/metadata/android/en-US/images/icon.png').existsSync(),
      isTrue,
    );
  });

  test('picked photos auto-fit a bigger frame, ads wired, no Arabic in title', () {
    final editor = File('lib/pages/editor_page.dart').readAsStringSync();
    expect(editor.contains('addPhotos'), isTrue);
    expect(editor.contains('draft.filled'), isTrue);
    final ads = File('lib/ads/ad_config.dart').readAsStringSync();
    expect(ads.contains("= '';"), isFalse);
    for (final f in [
      'fastlane/metadata/android/en-US/title.txt',
      'fastlane/metadata/ios/en-US/name.txt',
      'fastlane/metadata/android/ar/title.txt',
      'fastlane/metadata/ios/ar-SA/name.txt',
    ]) {
      final title = File(f).readAsStringSync();
      expect(title.contains('Arabic'), isFalse, reason: f);
      expect(title.contains('عربي'), isFalse, reason: f);
    }
  });

  test('ready-made texts belong to this app only (2026-12-18 yds rule)', () {
    final notes = File('store/app_review_notes.txt').readAsStringSync();
    expect(notes.contains('Photo Collage Studio Grid'), isTrue);
    for (final id in [
      'pro_weekly', 'pro_monthly', 'pro_yearly', 'pro_lifetime',
      'pro_yearly_discount', 'pro_lifetime_discount',
    ]) {
      expect(notes.contains('com.roidnet.collage.arabic.$id'), isTrue,
          reason: 'review notes must name full product id $id');
    }
    final texts = [
      notes,
      File('fastlane/metadata/ios/en-US/description.txt').readAsStringSync(),
      File('fastlane/metadata/ios/ar-SA/description.txt').readAsStringSync(),
      File('fastlane/metadata/android/en-US/full_description.txt')
          .readAsStringSync(),
      File('fastlane/metadata/android/ar/full_description.txt')
          .readAsStringSync(),
      files.map(read).join('\n'),
    ].join('\n').toLowerCase();
    for (final foreign in [
      'home cleaning', 'budget planner', 'walking plan', 'meal plan',
      'nclex', 'asvab', 'ielts', 'security+', 'bedtime stories',
      'islamic quiz', 'travel packing', 'arabic photo collage',
      'دمج الصور بالعربي', '36 frames', '18 free',
    ]) {
      expect(texts.contains(foreign), isFalse,
          reason: 'foreign app text found: $foreign');
    }
    for (final f in [
      'fastlane/metadata/ios/en-US/description.txt',
      'fastlane/metadata/ios/ar-SA/description.txt',
    ]) {
      final d = File(f).readAsStringSync();
      expect(d.contains('(EULA)'), isTrue, reason: f);
      expect(d.contains('app-terms.html'), isTrue, reason: f);
      expect(d.contains('app-privacy.html'), isTrue, reason: f);
    }
    // iOS ads are non-personalised: no ATT text, no tracking manifest.
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    expect(plist.contains('NSUserTrackingUsageDescription'), isFalse);
    final privacy =
        File('ios/Runner/PrivacyInfo.xcprivacy').readAsStringSync();
    expect(privacy.contains('NSPrivacyTrackingDomains'), isFalse);
    expect(
        privacy.contains(
            '<key>NSPrivacyTracking</key>\n\t<false/>'),
        isTrue);
    final config = File('lib/app_config.dart').readAsStringSync();
    expect(config.contains("appStoreId = '6849205419'"), isTrue);
    final store = File('lib/upgrade/pro_store.dart').readAsStringSync();
    expect(store.contains('Future<void> retry()'), isTrue,
        reason: 'paywall Retry must re-run RevenueCat init');
  });
}
