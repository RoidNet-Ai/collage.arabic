# Collage Studio (com.roidnet.collage.arabic)

A collage studio for Arabic and English captions, built on the RoidNet Flutter
backbone. Photos are read from the gallery, arranged in a frame and exported on
the device: no account, no upload, no watermark, and the first save is complete
and at full quality.

## What v1 does

- 24 frames: 12 free, 12 Pro. Every layout is drawn from plain rectangles, so
  there is no template image asset and every frame prints at any resolution.
- Photos are placed in reading order: right to left in Arabic, left to right in
  English.
- Per-photo crop: drag to move, pinch to zoom, double tap to reset, plus a zoom
  slider for people who would rather nudge.
- Caption with Arabic typography: Almarai and Amiri free, Tajawal and Aref Ruqaa
  with Pro. The caption's direction follows its own text, so an English caption
  inside the Arabic app still reads correctly.
- Background palette: six free colours, eight Pro.
- Shapes: square, 4:5, 9:16, 16:9.
- Export JPG or PNG at 1080/2048/3072/4096 px on the longest side, saved through
  the system save dialog and kept in Recent for sending again.
- Settings in Arabic and English, light and dark, privacy and terms links,
  WhatsApp contact, restore purchases.

## What is deliberately not gated

Export quality, frame count for the free frames, the watermark question, and
whether the first save is usable. Pro sells more frames, two more fonts, more
paper and no ads. The paywall appears after a completed save.

## Wiring still to do (owner actions)

- AdMob app + units for this package: fill `lib/ads/ad_config.dart`. Until then
  `AdConfig.isConfigured` is false, every ad widget stays in the tree and
  collapses, and no build falls back to Google's test publisher.
- RevenueCat project and products (`pro_weekly`, `pro_monthly`, `pro_yearly`,
  `pro_lifetime`, entitlement `pro`), then build with
  `--dart-define=RC_ANDROID_KEY=... --dart-define=RC_IOS_KEY=...`. With no key
  the paid tier stays locked and the free app keeps working.
- Store records (Play, App Store Connect) and signing secrets.

## The gate

    bash tool/qa.sh

One command, and it is the gate: it clears orphaned test processes, runs
`flutter analyze`, runs the whole suite in one process, and runs the store
listing guard. It prints `QA PASSED` with the test count, and exits non-zero
with `QA FAILED: <step>` on the first problem.

    export PATH=/tmp/fl/flutter/bin:$PATH FLUTTER_ROOT=/tmp/fl/flutter
    flutter test --dart-define=VISUAL_QA=true test/flow_test.dart   # writes /downloads screenshots
    flutter test --dart-define=CAPTURES=true test/store_captures_test.dart  # writes the store captures
    flutter test --dart-define=CAPTURES=true --dart-define=TABLET=true \
        test/store_captures_test.dart   # the iPad captures, at 2064x2752

Why the orphan step exists: a test run killed by a timeout leaves its
`flutter_tester` processes alive, holding hundreds of megabytes. On a 2 GB box
the next compile then dies with "The Dart compiler exited unexpectedly", which
reads like a codegen bug and is not one. The testers are cleared first so the
gate reports the app, not the leftovers.

`.github/workflows/qa.yml` runs the same steps and is committed ready, but this
org's private repositories get no Actions runner (a one-step `echo` workflow
fails the same way, while the org's public repo runs fine), so the gate is
local until that changes. On a store release it is what a Codemagic lane runs,
next to the iOS build.

## Structure

- `lib/collage/` — templates, crop maths, geometry, painter, draft state,
  export, file handling. The painter draws the editor preview, the frame
  thumbnails and the exported file, so what is saved is what was on screen.
- `lib/pages/` — home, frames, editor, sheets, saved, settings.
- `lib/ads/`, `lib/upgrade/` — the fleet ad and RevenueCat wiring, unchanged in
  behaviour: fail closed, never invent a price, never reserve ad space.
- `lib/l10n/` — English and Arabic ARB files; no string is hardcoded in a page.
