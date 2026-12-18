import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Everything app-specific lives here: names, package, colours, limits and
/// the external links with their UTM source. Nothing in the app hardcodes a
/// value that belongs to the product.
abstract final class AppConfig {
  static const nameEn = 'Collage Studio';
  static const nameAr = 'استوديو الكولاج';
  static const packageName = 'com.roidnet.collage.arabic';
  static const packageSuffix = 'collage.arabic';

  /// Terracotta ink on warm paper. Deliberately not the palette of any other
  /// RoidNet app: this one is a print studio, not a utility screen.
  static const seed = Color(0xFF8A3A2E);
  static const paper = Color(0xFFFBF4EA);
  static const cream = Color(0xFFF4EADD);
  static const plum = Color(0xFF8A3A2E);
  static const ink = Color(0xFF241A14);
  static const ochre = Color(0xFFD9903F);
  static const amber = Color(0xFFA9651F);

  static const pageWidth = 640.0;
  static const pagePadding = 20.0;
  static const localeKey = 'app.locale';
  static const themeKey = 'app.theme';
  static const recentsKey = 'app.recents';

  /// The frame, shape and caption style of the last collage saved here, so the
  /// next one can start from it with one tap.
  static const lastSetupKey = 'app.lastSetup';

  /// Export sizes offered, longest side in pixels. Every size is free: the
  /// promise is a complete first save at original quality, so quality is
  /// never what the paid tier sells.
  static const exportSides = [1080, 2048, 3072, 4096];
  static const defaultExportSide = 3072;

  /// Preview decodes are capped so a nine-photo collage of 12 MP photos does
  /// not hold 400 MB of bitmaps.
  static const previewDecodeSide = 1400;

  /// The most photos one collage takes. Every entry point (home pick, editor
  /// add, deep link, saved setup) stops here, and the store copy prints this
  /// number instead of typing its own: a layout with more slots than this
  /// cannot be filled, so a frame that promises more is a false listing.
  static const maxPhotos = 9;

  static const maxRecents = 30;

  // In-app contact is WhatsApp only, on the owner's Syrian number, and the
  // number is never displayed as text (fleet rule, 2026-12-15). The prefilled
  // message is the approved app-development text.
  // Arabic UI: WhatsApp with the app-development message. English UI:
  // support email first; WhatsApp is only a secondary settings entry with an
  // app-support message, never a development-services pitch (2026-12-18).
  static Uri whatsappUriFor({required bool arabic}) => Uri.https(
    'wa.me',
    '/963933025098',
    {
      'text': arabic
          ? 'السلام عليكم، أنا قادم من تطبيق ($nameAr) وأرغب في الاستفسار عن خدمات تطوير التطبيقات مخصصة.'
          : 'Hello, I need help with the ($nameEn) app.',
    },
  );

  static Uri get supportEmailUri => Uri(
    scheme: 'mailto',
    path: supportEmail,
    queryParameters: {'subject': '$nameEn support'},
  );

  static final website = Uri.https('roidnet.com', '/', {
    'utm_source': packageSuffix,
  });
  static final terms = Uri.https('roidnet.com', '/links/app-terms.html', {
    'utm_source': packageSuffix,
  });
  static final portfolioPrivacy = Uri.https(
    'roidnet.com',
    '/links/app-privacy.html',
    {'utm_source': packageSuffix},
  );
  static final ourApps = Uri.https('roidnet.com', '/links/apps.html', {
    'utm_source': packageSuffix,
  });
  static final playStore = Uri.https('play.google.com', '/store/apps/details', {
    'id': packageName,
  });

  static Uri get privacy => portfolioPrivacy;

  /// Short, plain-language version used by the About screen.
  /// The caption the front screen shows in its example collage. It is content
  /// for the picture, not UI copy, so it lives with the app's own values.
  static const sampleCaptionEn = 'Sweet moments';
  static const sampleCaptionAr = 'لحظات حلوة';

  static const appStoreId = '6849205419';

  /// Where a rate prompt should land: the App Store on iOS once the record
  /// exists, and Google Play everywhere else.
  static Uri get rateApp {
    if (defaultTargetPlatform == TargetPlatform.iOS && appStoreId.isNotEmpty) {
      return Uri.https('apps.apple.com', '/app/id$appStoreId');
    }
    return playStore;
  }

  static const supportEmail = 'info@roidnet.com';
  static const developerName = 'RoidNet';
  static const version = '1.1.0';
  static const onboardingKey = 'app.onboarding.v2';
}
