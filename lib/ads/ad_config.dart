import 'package:flutter/foundation.dart';

/// The AdMob identifiers this app is wired to.
///
/// This app has no AdMob record yet, so every identifier below is empty and
/// [isConfigured] is false: the ad widgets stay in the tree, load nothing and
/// collapse to zero height. There is no fallback to Google's test publisher
/// and no test unit in any build. Fill these from the app's own record once
/// the units exist, and ads turn on with no other change.
class AdConfig {
  AdConfig._();

  /// Google's test publisher. Nothing in this app may point at it.
  static const String testPublisher = 'ca-app-pub-3940256099942544';

  static const String androidAppId = '';
  static const String iosAppId = '';

  static const String androidBannerUnitId = '';
  static const String iosBannerUnitId = '';
  static const String androidInterstitialUnitId = '';
  static const String iosInterstitialUnitId = '';
  static const String androidRewardedUnitId = '';
  static const String iosRewardedUnitId = '';
  static const String androidNativeUnitId = '';
  static const String iosNativeUnitId = '';
  static const String androidAppOpenUnitId = '';
  static const String iosAppOpenUnitId = '';

  /// Ads are non-personalised on iOS, always: no tracking permission is
  /// asked for and no advertising identifier is used, so the app needs no
  /// ATT prompt and no tracking declaration.
  static bool nonPersonalized = false;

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
  static const bool captureMode = bool.fromEnvironment('CAPTURE_MODE');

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
