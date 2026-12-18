import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';
import 'ads_init.dart';

/// Session unlock from a rewarded ad: all Pro frames, fonts and colours
/// open for the current collage only. It never grants the Pro entitlement
/// and it ends when the app process ends.
abstract final class RewardUnlock {
  static final ValueNotifier<bool> active = ValueNotifier<bool>(false);
}

/// Rewarded ads, preloaded and shown only from a clear button the user
/// taps before any free limit is hit.
abstract final class RewardedAds {
  static RewardedAd? _ad;
  static bool _loading = false;

  static bool get ready => _ad != null;

  static Future<void> preload() async {
    if (_ad != null || _loading || kIsWeb || !AdConfig.isConfigured) return;
    _loading = true;
    try {
      await AdsInit.whenReady();
      await RewardedAd.load(
        adUnitId: AdConfig.rewardedUnitId,
        request: AdRequest(nonPersonalizedAds: AdConfig.nonPersonalized),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            _ad = ad;
            _loading = false;
            debugPrint('${AdsInit.logTag}: rewarded loaded');
          },
          onAdFailedToLoad: (error) {
            _loading = false;
            debugPrint('${AdsInit.logTag}: rewarded ${error.code} ${error.message}');
          },
        ),
      );
    } catch (e) {
      _loading = false;
      debugPrint('${AdsInit.logTag}: rewarded load threw $e');
    }
  }

  /// True only when the reward was earned.
  static Future<bool> show() async {
    final ad = _ad;
    if (ad == null) {
      await preload();
      return false;
    }
    _ad = null;
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        preload();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        preload();
      },
    );
    await ad.show(
      onUserEarnedReward: (_, _) {
        earned = true;
        RewardUnlock.active.value = true;
      },
    );
    return earned;
  }
}
