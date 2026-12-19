import 'package:flutter/foundation.dart';

/// The AdMob identifiers this app is wired to.
///
/// Identifiers live-verified via AdMob API 2026-12-18 (run 50319043837):
/// 2 apps / 10 units, one per format per platform. There is no fallback to Google's test publisher
/// and no test unit in any build. Fill these from the app's own record once
/// the units exist, and ads turn on with no other change.
class AdConfig {
  AdConfig._();

  /// Google's test publisher. Nothing in this app may point at it.
  static const String testPublisher = 'ca-app-pub-3940256099942544';

  static const String androidAppId = 'ca-app-pub-1953373847953177~7376905361';
  static const String iosAppId = 'ca-app-pub-1953373847953177~7823270109';

  static const String androidBannerUnitId =
      'ca-app-pub-1953373847953177/2161071857';
  static const String iosBannerUnitId =
      'ca-app-pub-1953373847953177/4342035143';
  static const String androidInterstitialUnitId =
      'ca-app-pub-1953373847953177/1666247832';
  static const String iosInterstitialUnitId =
      'ca-app-pub-1953373847953177/9482681187';
  static const String androidRewardedUnitId =
      'ca-app-pub-1953373847953177/5388678452';
  static const String iosRewardedUnitId =
      'ca-app-pub-1953373847953177/3884025090';
  static const String androidNativeUnitId =
      'ca-app-pub-1953373847953177/9353166163';
  static const String iosNativeUnitId =
      'ca-app-pub-1953373847953177/5543436171';
  static const String androidAppOpenUnitId =
      'ca-app-pub-1953373847953177/8673317341';
  static const String iosAppOpenUnitId =
      'ca-app-pub-1953373847953177/5664010623';

  /// Ads are non-personalised on iOS, always: no tracking permission is
  /// asked for and no advertising identifier is used, so the app needs no
  /// ATT prompt and no tracking declaration.
  static bool nonPersonalized = true;

  static bool get isIos => defaultTargetPlatform == TargetPlatform.iOS;

  static String get appId => isIos ? iosAppId : androidAppId;

  static String get bannerUnitId =>
      isIos ? iosBannerUnitId : androidBannerUnitId;
  static String get interstitialUnitId =>
      isIos ? iosInterstitialUnitId : androidInterstitialUnitId;
  static String get rewardedUnitId =>
      isIos ? iosRewardedUnitId : androidRewardedUnitId;
  static String get nativeUnitId =>
      isIos ? iosNativeUnitId : androidNativeUnitId;
  static String get appOpenUnitId =>
      isIos ? iosAppOpenUnitId : androidAppOpenUnitId;

  /// Capture builds run with ads off: a store screenshot may not carry an ad.
  static const bool captureMode =
      bool.fromEnvironment('CAPTURE_MODE') && !kReleaseMode;

  /// True only when every identifier this app uses is a real one.
  static bool get isConfigured =>
      !captureMode &&
      [
        androidAppId,
        iosAppId,
        androidBannerUnitId,
        iosBannerUnitId,
        androidInterstitialUnitId,
        iosInterstitialUnitId,
        androidRewardedUnitId,
        iosRewardedUnitId,
        androidNativeUnitId,
        iosNativeUnitId,
        androidAppOpenUnitId,
        iosAppOpenUnitId,
      ].every(isReal);

  static final RegExp _shape = RegExp(r'^ca-app-pub-\d{16}[~/]\d+$');

  /// A real AdMob id: the publisher and unit shape, and not the test
  /// publisher.
  static bool isReal(String id) =>
      _shape.hasMatch(id) && !id.startsWith(testPublisher);
}
