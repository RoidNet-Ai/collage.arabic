# The app record: the fields that are typed into a console, not into fastlane

Read from here when filling Play Console and App Store Connect, so the two
stores and the app say the same thing.

- Package id / bundle id: `com.roidnet.collage.arabic` (android/app/build.gradle.kts
  `applicationId`, ios/Runner.xcodeproj `PRODUCT_BUNDLE_IDENTIFIER`).
- Play category, in order of fit: Photography, Art & Design, Social.
  Play takes one; Photography is the one.
- Play tags, most relevant first: Photo editor, Photo frame, Photography,
  Art & design, Camera, Social. All six are exact names from Play's official
  tag list; the tags are typed in English even for the Arabic listing.
- App Store categories: primary Photo & Video, secondary Utilities.
- App Store support URL: https://roidnet.com/
- App Store privacy policy URL: https://roidnet.com/links/app-privacy.html
- Support email: info@roidnet.com (lib/app_config.dart `supportEmail`).
- The counts in the copy are not typed here: they come from store/counts.json.

- Copyright: 2026 RoidNet
- App Store marketing URL: https://roidnet.com/
- Terms of Use: https://roidnet.com/links/app-terms.html
- Products (Play + Apple + RevenueCat, entitlement `pro`, offering `default`,
  discount offering `discount`): pro_weekly $1.99, pro_monthly $3.99,
  pro_yearly $19.99, pro_lifetime $39.99, pro_yearly_discount $14.99,
  pro_lifetime_discount $29.99. Competitor study: docs/competitor-study.md.
- Play icon: fastlane/metadata/android/<locale>/images/icon.png (512).
