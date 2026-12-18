# App Store Connect answers with no API (Muhammad, 2 minutes)

App: Photo Collage Studio Grid (6849205419), version 1.1.0 build 5.
Everything else is done: build VALID attached, MANUAL, 175 territories,
screenshots 10+10 per locale, header/search placed, 6 products priced in
175 territories and already inside review submission
4f17bca6-3190-4ada-929a-0016ca0cf128. Only these three forms block the
version item; after them Muse re-runs asc_submit and reads back
WAITING_FOR_REVIEW.

## 1) App Privacy (publish answers)
- Tracking: No. The app does not track users (no ATT, non-personalised
  ads on iOS).
- Data collected, NOT linked to identity, NOT used for tracking:
  - Device ID — Third-Party Advertising
  - Advertising Data — Third-Party Advertising
  - Product Interaction — Third-Party Advertising
  - Purchase History — App Functionality
- No other data types. Photos stay on the device; no account, no upload.

## 2) Compliance form: security / encryption
- The app uses only standard HTTPS (exempt encryption).
  usesNonExemptEncryption is already set to false on build 5 via API.

## 3) Compliance form: AI-generated content
- The app does not generate content with AI. It arranges the user's own
  photos into frames with captions the user types. No AI service, no
  generated images or text.
