import 'dart:io';

import 'package:collage_arabic/review_prompt.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const day = 24 * 60 * 60 * 1000;
  group('rating eligibility: value moment, 90 days, cap 3', () {
    test('first ask allowed', () {
      expect(
        reviewPromptEligible(shownCount: 0, lastShownMs: 0, nowMs: 100 * day),
        isTrue,
      );
    });
    test('blocked inside 90 days', () {
      expect(
        reviewPromptEligible(
          shownCount: 1,
          lastShownMs: 100 * day,
          nowMs: 189 * day,
        ),
        isFalse,
      );
    });
    test('allowed again at 90 days', () {
      expect(
        reviewPromptEligible(
          shownCount: 1,
          lastShownMs: 100 * day,
          nowMs: 190 * day,
        ),
        isTrue,
      );
    });
    test('hard cap of 3 ever', () {
      expect(
        reviewPromptEligible(
          shownCount: 3,
          lastShownMs: 0,
          nowMs: 10000 * day,
        ),
        isFalse,
      );
    });
  });

  test('prompt fires only from the saved screen, never at launch', () {
    final done = File('lib/pages/done_page.dart').readAsStringSync();
    expect(done, contains('maybeAskAfterSave'));
    for (final path in ['lib/main.dart', 'lib/pages/home_page.dart']) {
      final src = File(path).readAsStringSync();
      expect(src, isNot(contains('maybeAskAfterSave')), reason: path);
      expect(src, isNot(contains('requestReview')), reason: path);
    }
    final settings = File('lib/pages/settings_page.dart').readAsStringSync();
    expect(settings, contains('rateFromSettings'));
  });
}
