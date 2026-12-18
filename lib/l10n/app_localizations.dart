import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @brand.
  ///
  /// In en, this message translates to:
  /// **'Arabic Photo Collage'**
  String get brand;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Frames, Arabic type, full-quality export. All on your phone.'**
  String get tagline;

  /// No description provided for @heroTitle.
  ///
  /// In en, this message translates to:
  /// **'A collage in a minute'**
  String get heroTitle;

  /// No description provided for @heroBody.
  ///
  /// In en, this message translates to:
  /// **'Pick photos, choose a frame, fit each picture, then save.'**
  String get heroBody;

  /// No description provided for @startCollage.
  ///
  /// In en, this message translates to:
  /// **'Start a collage'**
  String get startCollage;

  /// No description provided for @templatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Frames'**
  String get templatesTitle;

  /// No description provided for @templatesIntro.
  ///
  /// In en, this message translates to:
  /// **'{frames} frames, {free} of them free, and every one saves at full quality.'**
  String templatesIntro(int frames, int free);

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @pro.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get pro;

  /// No description provided for @proTeaser.
  ///
  /// In en, this message translates to:
  /// **'{proframes} more frames, {profonts} more fonts, every colour, and no ads.'**
  String proTeaser(int proframes, int profonts);

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recent collages'**
  String get recent;

  /// No description provided for @recentEmpty.
  ///
  /// In en, this message translates to:
  /// **'Collages you save stay here, ready to send again.'**
  String get recentEmpty;

  /// No description provided for @howTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get howTitle;

  /// No description provided for @how1.
  ///
  /// In en, this message translates to:
  /// **'Choose photos from your gallery or the camera.'**
  String get how1;

  /// No description provided for @how2.
  ///
  /// In en, this message translates to:
  /// **'Fit each photo in its frame: drag to move it, pinch to zoom.'**
  String get how2;

  /// No description provided for @how3.
  ///
  /// In en, this message translates to:
  /// **'Save as JPG or PNG at full quality, then send it anywhere.'**
  String get how3;

  /// No description provided for @privacyLine.
  ///
  /// In en, this message translates to:
  /// **'On your device only. No account, no upload, no watermark.'**
  String get privacyLine;

  /// No description provided for @openPro.
  ///
  /// In en, this message translates to:
  /// **'See Pro'**
  String get openPro;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @layoutTool.
  ///
  /// In en, this message translates to:
  /// **'Frame'**
  String get layoutTool;

  /// No description provided for @caption.
  ///
  /// In en, this message translates to:
  /// **'Caption'**
  String get caption;

  /// No description provided for @background.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get background;

  /// No description provided for @crop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get crop;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @replacePhoto.
  ///
  /// In en, this message translates to:
  /// **'Replace photo'**
  String get replacePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @fitPhoto.
  ///
  /// In en, this message translates to:
  /// **'Reset crop'**
  String get fitPhoto;

  /// No description provided for @swapPhoto.
  ///
  /// In en, this message translates to:
  /// **'Swap with another frame'**
  String get swapPhoto;

  /// No description provided for @swapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the frame you want to swap with.'**
  String get swapHint;

  /// No description provided for @choosePhotos.
  ///
  /// In en, this message translates to:
  /// **'Choose photos'**
  String get choosePhotos;

  /// No description provided for @fromGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get fromGallery;

  /// No description provided for @fromCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get fromCamera;

  /// No description provided for @emptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any frame to add a photo.'**
  String get emptyHint;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get export;

  /// No description provided for @exportTitle.
  ///
  /// In en, this message translates to:
  /// **'Save your collage'**
  String get exportTitle;

  /// No description provided for @formatLabel.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get formatLabel;

  /// No description provided for @resolution.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get resolution;

  /// No description provided for @fullQuality.
  ///
  /// In en, this message translates to:
  /// **'Full quality'**
  String get fullQuality;

  /// No description provided for @saveToDevice.
  ///
  /// In en, this message translates to:
  /// **'Save to device'**
  String get saveToDevice;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your device.'**
  String get saved;

  /// No description provided for @exportError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the collage. Try again.'**
  String get exportError;

  /// No description provided for @savedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your collage is saved'**
  String get savedTitle;

  /// No description provided for @savedBody.
  ///
  /// In en, this message translates to:
  /// **'It is in your gallery, and in Recent inside the app.'**
  String get savedBody;

  /// No description provided for @newCollage.
  ///
  /// In en, this message translates to:
  /// **'New collage'**
  String get newCollage;

  /// No description provided for @shareError.
  ///
  /// In en, this message translates to:
  /// **'Could not share. Try again.'**
  String get shareError;

  /// No description provided for @captionHint.
  ///
  /// In en, this message translates to:
  /// **'Write a caption (optional)'**
  String get captionHint;

  /// No description provided for @captionFont.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get captionFont;

  /// No description provided for @captionSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get captionSize;

  /// No description provided for @captionColour.
  ///
  /// In en, this message translates to:
  /// **'Caption colour'**
  String get captionColour;

  /// No description provided for @noCaption.
  ///
  /// In en, this message translates to:
  /// **'No caption'**
  String get noCaption;

  /// No description provided for @backgroundColour.
  ///
  /// In en, this message translates to:
  /// **'Background colour'**
  String get backgroundColour;

  /// No description provided for @shape.
  ///
  /// In en, this message translates to:
  /// **'Shape'**
  String get shape;

  /// No description provided for @shapeSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get shapeSquare;

  /// No description provided for @shapePortrait.
  ///
  /// In en, this message translates to:
  /// **'Portrait'**
  String get shapePortrait;

  /// No description provided for @shapeStory.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get shapeStory;

  /// No description provided for @shapeWide.
  ///
  /// In en, this message translates to:
  /// **'Wide'**
  String get shapeWide;

  /// No description provided for @shapeTall.
  ///
  /// In en, this message translates to:
  /// **'Tall'**
  String get shapeTall;

  /// No description provided for @zoom.
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get zoom;

  /// No description provided for @rotate.
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get rotate;

  /// No description provided for @discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In en, this message translates to:
  /// **'Your collage is not saved yet.'**
  String get discardBody;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'App privacy'**
  String get privacy;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get terms;

  /// No description provided for @ourApps.
  ///
  /// In en, this message translates to:
  /// **'More apps by RoidNet'**
  String get ourApps;

  /// No description provided for @shareApp.
  ///
  /// In en, this message translates to:
  /// **'Share the app'**
  String get shareApp;

  /// No description provided for @rateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate the app'**
  String get rateApp;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact us on WhatsApp'**
  String get contact;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {v}'**
  String versionLabel(String v);

  /// No description provided for @proTitle.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get proTitle;

  /// No description provided for @proRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get proRestore;

  /// No description provided for @proContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get proContinue;

  /// No description provided for @proUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The store is not available right now. Try again in a moment.'**
  String get proUnavailable;

  /// No description provided for @proOwned.
  ///
  /// In en, this message translates to:
  /// **'Pro is active. Thank you.'**
  String get proOwned;

  /// No description provided for @benefitAds.
  ///
  /// In en, this message translates to:
  /// **'Remove all ads'**
  String get benefitAds;

  /// No description provided for @benefitFrames.
  ///
  /// In en, this message translates to:
  /// **'{proframes} extra frames'**
  String benefitFrames(int proframes);

  /// No description provided for @benefitFonts.
  ///
  /// In en, this message translates to:
  /// **'Two more caption fonts'**
  String get benefitFonts;

  /// No description provided for @benefitColours.
  ///
  /// In en, this message translates to:
  /// **'Every background colour'**
  String get benefitColours;

  /// No description provided for @proIntro.
  ///
  /// In en, this message translates to:
  /// **'One purchase. No account needed.'**
  String get proIntro;

  /// No description provided for @priceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Price unavailable'**
  String get priceUnavailable;

  /// No description provided for @pickFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open that photo. Try another one.'**
  String get pickFailed;

  /// No description provided for @cellsFull.
  ///
  /// In en, this message translates to:
  /// **'Every frame already has a photo.'**
  String get cellsFull;

  /// No description provided for @needPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add at least one photo first.'**
  String get needPhotos;

  /// No description provided for @permissionPhotos.
  ///
  /// In en, this message translates to:
  /// **'Allow photo access in the system settings to pick pictures.'**
  String get permissionPhotos;

  /// No description provided for @fewerPhotos.
  ///
  /// In en, this message translates to:
  /// **'You picked fewer photos than the frame holds, so the rest stay empty.'**
  String get fewerPhotos;

  /// No description provided for @resolutionNote.
  ///
  /// In en, this message translates to:
  /// **'Longest side {px} pixels.'**
  String resolutionNote(String px);

  /// No description provided for @sizeEstimate.
  ///
  /// In en, this message translates to:
  /// **'About {mb} MB'**
  String sizeEstimate(String mb);

  /// No description provided for @proLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'This frame is part of Pro'**
  String get proLockedTitle;

  /// No description provided for @proLockedBody.
  ///
  /// In en, this message translates to:
  /// **'Free frames stay free. Pro adds {proframes} more frames, {profonts} more fonts, every background colour, and removes ads.'**
  String proLockedBody(int proframes, int profonts);

  /// No description provided for @seePro.
  ///
  /// In en, this message translates to:
  /// **'See Pro'**
  String get seePro;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @photoCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 photo} other{{count} photos}}'**
  String photoCount(int count);

  /// No description provided for @frameCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 frame} other{{count} frames}}'**
  String frameCount(int count);

  /// No description provided for @frame.
  ///
  /// In en, this message translates to:
  /// **'Frame {n}'**
  String frame(String n);

  /// No description provided for @recentDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get recentDelete;

  /// No description provided for @recentDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove from the app?'**
  String get recentDeleteTitle;

  /// No description provided for @recentDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The copy in your gallery is not touched.'**
  String get recentDeleteBody;

  /// No description provided for @restored.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored.'**
  String get restored;

  /// No description provided for @noPurchases.
  ///
  /// In en, this message translates to:
  /// **'No purchase found for this account.'**
  String get noPurchases;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore purchases.'**
  String get restoreFailed;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @dragHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to move, pinch to zoom'**
  String get dragHint;

  /// No description provided for @tapToSelect.
  ///
  /// In en, this message translates to:
  /// **'Tap a photo to adjust it'**
  String get tapToSelect;

  /// No description provided for @editorTitle.
  ///
  /// In en, this message translates to:
  /// **'Your collage'**
  String get editorTitle;

  /// No description provided for @fillAll.
  ///
  /// In en, this message translates to:
  /// **'Fill every frame'**
  String get fillAll;

  /// No description provided for @colours.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get colours;

  /// No description provided for @fonts.
  ///
  /// In en, this message translates to:
  /// **'Fonts'**
  String get fonts;

  /// No description provided for @firstSaveNote.
  ///
  /// In en, this message translates to:
  /// **'Your first save is complete: no account, no watermark, no upgrade wall.'**
  String get firstSaveNote;

  /// No description provided for @openFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open that file.'**
  String get openFailed;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'A collage studio for Arabic and English captions. Photos are read from your gallery, arranged and exported on this device only. There is no account, no server and no analytics on what you make.'**
  String get aboutBody;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'Photos never leave the device: they are read, arranged and saved locally. Ads are served by Google AdMob and are non-personalised on iOS. Purchases are handled by Google Play or the App Store through RevenueCat.'**
  String get privacyBody;

  /// No description provided for @aspectHint.
  ///
  /// In en, this message translates to:
  /// **'The shape of the saved image.'**
  String get aspectHint;

  /// No description provided for @selectFrameFirst.
  ///
  /// In en, this message translates to:
  /// **'Tap a photo first.'**
  String get selectFrameFirst;

  /// No description provided for @swapMode.
  ///
  /// In en, this message translates to:
  /// **'Swap mode: tap another frame'**
  String get swapMode;

  /// No description provided for @cancelSwap.
  ///
  /// In en, this message translates to:
  /// **'Cancel swap'**
  String get cancelSwap;

  /// No description provided for @cameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off. You can pick from the gallery instead.'**
  String get cameraDenied;

  /// No description provided for @textColour.
  ///
  /// In en, this message translates to:
  /// **'Text colour'**
  String get textColour;

  /// No description provided for @planWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get planWeekly;

  /// No description provided for @planMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get planMonthly;

  /// No description provided for @planYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get planYearly;

  /// No description provided for @planLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get planLifetime;

  /// No description provided for @bestValue.
  ///
  /// In en, this message translates to:
  /// **'Best value'**
  String get bestValue;

  /// No description provided for @proActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get proActive;

  /// No description provided for @buy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get buy;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @adLabel.
  ///
  /// In en, this message translates to:
  /// **'Ad'**
  String get adLabel;

  /// No description provided for @adjustments.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get adjustments;

  /// No description provided for @brightness.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get brightness;

  /// No description provided for @contrast.
  ///
  /// In en, this message translates to:
  /// **'Contrast'**
  String get contrast;

  /// No description provided for @warmth.
  ///
  /// In en, this message translates to:
  /// **'Warmth'**
  String get warmth;

  /// No description provided for @flip.
  ///
  /// In en, this message translates to:
  /// **'Flip'**
  String get flip;

  /// No description provided for @resetAdjust.
  ///
  /// In en, this message translates to:
  /// **'Reset the adjustments'**
  String get resetAdjust;

  /// No description provided for @stickers.
  ///
  /// In en, this message translates to:
  /// **'Stickers'**
  String get stickers;

  /// No description provided for @reuseTitle.
  ///
  /// In en, this message translates to:
  /// **'Same frame, new photos'**
  String get reuseTitle;

  /// No description provided for @reuseBody.
  ///
  /// In en, this message translates to:
  /// **'One tap brings back your last frame, shape and caption.'**
  String get reuseBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );

  String get discountTitle;

  String get discountSub;

  String get rewardedTitle;

  String get rewardedBody;

  String get rewardedWatch;

  String get rewardedDone;

  String get rewardedFailed;

  String get homeTab;

  String get framesTab;

  String get subscriptionNote;
}
