import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_config.dart';

/// Store rating, final rule (Muhammad, 2026-12-18): ask only after a
/// real value moment — here, a collage saved successfully (the Done
/// screen) — never at launch, never during editing. At most once per
/// 90 days, at most 3 times ever, persisted before requesting. No
/// incentives, no satisfaction pre-screening. Official Google/Apple
/// UI first with a 3-second timeout; silent skip if it does not
/// respond. The settings rate button answers every press: official UI
/// once per session, otherwise the store page directly.
bool reviewPromptEligible({
  required int shownCount,
  required int lastShownMs,
  required int nowMs,
}) {
  if (shownCount >= 3) return false;
  const ninetyDaysMs = 90 * 24 * 60 * 60 * 1000;
  if (lastShownMs > 0 && nowMs - lastShownMs < ninetyDaysMs) return false;
  return true;
}

abstract final class ReviewPrompt {
  static const _countKey = 'review_prompt_count';
  static const _lastKey = 'review_prompt_last_ms';
  static bool _settingsTriedThisSession = false;

  /// Call only from the saved-collage screen, a few seconds after it
  /// is shown and while it is still the current screen.
  static Future<void> maybeAskAfterSave() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final eligible = reviewPromptEligible(
        shownCount: prefs.getInt(_countKey) ?? 0,
        lastShownMs: prefs.getInt(_lastKey) ?? 0,
        nowMs: nowMs,
      );
      if (!eligible) return;
      await prefs.setInt(_countKey, (prefs.getInt(_countKey) ?? 0) + 1);
      await prefs.setInt(_lastKey, nowMs);
      await _officialUi();
    } catch (_) {
      // Best-effort only; never block the app.
    }
  }

  /// Settings rate button: every press responds. First press tries
  /// the official in-app review UI (3s timeout); any later press, or
  /// a failure, opens the store page.
  static Future<void> rateFromSettings() async {
    if (!_settingsTriedThisSession) {
      _settingsTriedThisSession = true;
      if (await _officialUi()) return;
    }
    try {
      await launchUrl(AppConfig.rateApp, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  static Future<bool> _officialUi() async {
    try {
      final review = InAppReview.instance;
      final available = await review
          .isAvailable()
          .timeout(const Duration(seconds: 3), onTimeout: () => false);
      if (!available) return false;
      await review
          .requestReview()
          .timeout(const Duration(seconds: 3), onTimeout: () {});
      return true;
    } catch (_) {
      return false;
    }
  }
}
