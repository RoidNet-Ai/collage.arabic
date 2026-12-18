// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get brand => 'Collage Studio';

  @override
  String get tagline =>
      'Frames, Arabic type, full-quality export. All on your phone.';

  @override
  String get heroTitle => 'A collage in a minute';

  @override
  String get heroBody =>
      'Pick photos, choose a frame, fit each picture, then save.';

  @override
  String get startCollage => 'Start a collage';

  @override
  String get templatesTitle => 'Frames';

  @override
  String templatesIntro(int frames, int free) {
    return '$frames frames, $free of them free, and every one saves at full quality.';
  }

  @override
  String get free => 'Free';

  @override
  String get pro => 'Pro';

  @override
  String proTeaser(int proframes, int profonts) {
    return '$proframes more frames, $profonts more fonts, every colour, and no ads.';
  }

  @override
  String get recent => 'Recent collages';

  @override
  String get recentEmpty => 'Collages you save stay here, ready to send again.';

  @override
  String get howTitle => 'How it works';

  @override
  String get how1 => 'Choose photos from your gallery or the camera.';

  @override
  String get how2 =>
      'Fit each photo in its frame: drag to move it, pinch to zoom.';

  @override
  String get how3 =>
      'Save as JPG or PNG at full quality, then send it anywhere.';

  @override
  String get privacyLine =>
      'On your device only. No account, no upload, no watermark.';

  @override
  String get openPro => 'See Pro';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get theme => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get photos => 'Photos';

  @override
  String get layoutTool => 'Frame';

  @override
  String get caption => 'Caption';

  @override
  String get background => 'Background';

  @override
  String get crop => 'Crop';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get replacePhoto => 'Replace photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get fitPhoto => 'Reset crop';

  @override
  String get swapPhoto => 'Swap with another frame';

  @override
  String get swapHint => 'Tap the frame you want to swap with.';

  @override
  String get choosePhotos => 'Choose photos';

  @override
  String get fromGallery => 'Gallery';

  @override
  String get fromCamera => 'Camera';

  @override
  String get emptyHint => 'Tap any frame to add a photo.';

  @override
  String get export => 'Save';

  @override
  String get exportTitle => 'Save your collage';

  @override
  String get formatLabel => 'Format';

  @override
  String get resolution => 'Size';

  @override
  String get fullQuality => 'Full quality';

  @override
  String get saveToDevice => 'Save to device';

  @override
  String get share => 'Share';

  @override
  String get saved => 'Saved to your device.';

  @override
  String get exportError => 'Could not save the collage. Try again.';

  @override
  String get savedTitle => 'Your collage is saved';

  @override
  String get savedBody =>
      'It is in your gallery, and in Recent inside the app.';

  @override
  String get newCollage => 'New collage';

  @override
  String get shareError => 'Could not share. Try again.';

  @override
  String get captionHint => 'Write a caption (optional)';

  @override
  String get captionFont => 'Font';

  @override
  String get captionSize => 'Size';

  @override
  String get captionColour => 'Caption colour';

  @override
  String get noCaption => 'No caption';

  @override
  String get backgroundColour => 'Background colour';

  @override
  String get shape => 'Shape';

  @override
  String get shapeSquare => 'Square';

  @override
  String get shapePortrait => 'Portrait';

  @override
  String get shapeStory => 'Story';

  @override
  String get shapeWide => 'Wide';

  @override
  String get shapeTall => 'Tall';

  @override
  String get zoom => 'Zoom';

  @override
  String get rotate => 'Rotate';

  @override
  String get discardTitle => 'Leave without saving?';

  @override
  String get discardBody => 'Your collage is not saved yet.';

  @override
  String get discard => 'Leave';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get privacy => 'App privacy';

  @override
  String get terms => 'Terms of use';

  @override
  String get ourApps => 'More apps by RoidNet';

  @override
  String get shareApp => 'Share the app';

  @override
  String get rateApp => 'Rate the app';

  @override
  String get contact => 'Contact us on WhatsApp';

  @override
  String get about => 'About';

  @override
  String versionLabel(String v) {
    return 'Version $v';
  }

  @override
  String get proTitle => 'Pro';

  @override
  String get proRestore => 'Restore purchases';

  @override
  String get proContinue => 'Continue';

  @override
  String get proUnavailable =>
      'The store is not available right now. Try again in a moment.';

  @override
  String get proOwned => 'Pro is active. Thank you.';

  @override
  String get benefitAds => 'Remove all ads';

  @override
  String benefitFrames(int proframes) {
    return '$proframes extra frames';
  }

  @override
  String get benefitFonts => '4 more caption fonts';

  @override
  String get benefitColours => 'Every background colour';

  @override
  String get proIntro => 'No account needed. Cancel any time in your store.';

  @override
  String get priceUnavailable => 'Price unavailable';

  @override
  String get pickFailed => 'Could not open that photo. Try another one.';

  @override
  String get cellsFull => 'Every frame already has a photo.';

  @override
  String get needPhotos => 'Add at least one photo first.';

  @override
  String get permissionPhotos =>
      'Allow photo access in the system settings to pick pictures.';

  @override
  String get fewerPhotos =>
      'You picked fewer photos than the frame holds, so the rest stay empty.';

  @override
  String resolutionNote(String px) {
    return 'Longest side $px pixels.';
  }

  @override
  String sizeEstimate(String mb) {
    return 'About $mb MB';
  }

  @override
  String get proLockedTitle => 'This frame is part of Pro';

  @override
  String proLockedBody(int proframes, int profonts) {
    return 'Free frames stay free. Pro adds $proframes more frames, $profonts more fonts, every background colour, and removes ads.';
  }

  @override
  String get seePro => 'See Pro';

  @override
  String get notNow => 'Not now';

  @override
  String photoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String frameCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frames',
      one: '1 frame',
    );
    return '$_temp0';
  }

  @override
  String frame(String n) {
    return 'Frame $n';
  }

  @override
  String get recentDelete => 'Delete';

  @override
  String get recentDeleteTitle => 'Remove from the app?';

  @override
  String get recentDeleteBody => 'The copy in your gallery is not touched.';

  @override
  String get restored => 'Purchases restored.';

  @override
  String get noPurchases => 'No purchase found for this account.';

  @override
  String get restoreFailed => 'Could not restore purchases.';

  @override
  String get cancel => 'Cancel';

  @override
  String get done => 'Done';

  @override
  String get close => 'Close';

  @override
  String get save => 'Save';

  @override
  String get retry => 'Try again';

  @override
  String get loading => 'Loading';

  @override
  String get dragHint => 'Drag to move, pinch to zoom';

  @override
  String get tapToSelect => 'Tap a photo to adjust it';

  @override
  String get editorTitle => 'Your collage';

  @override
  String get fillAll => 'Fill every frame';

  @override
  String get colours => 'Colours';

  @override
  String get fonts => 'Fonts';

  @override
  String get firstSaveNote =>
      'Your first save is complete: no account, no watermark, no upgrade wall.';

  @override
  String get openFailed => 'Could not open that file.';

  @override
  String get aboutBody =>
      'A collage studio for Arabic and English captions. Photos are read from your gallery, arranged and exported on this device only. There is no account, no server and no analytics on what you make.';

  @override
  String get privacyBody =>
      'Photos never leave the device: they are read, arranged and saved locally. Ads are served by Google AdMob and are non-personalised on iOS. Purchases are handled by Google Play or the App Store through RevenueCat.';

  @override
  String get aspectHint => 'The shape of the saved image.';

  @override
  String get selectFrameFirst => 'Tap a photo first.';

  @override
  String get swapMode => 'Swap mode: tap another frame';

  @override
  String get cancelSwap => 'Cancel swap';

  @override
  String get cameraDenied =>
      'Camera access is off. You can pick from the gallery instead.';

  @override
  String get textColour => 'Text colour';

  @override
  String get planWeekly => 'Weekly';

  @override
  String get planMonthly => 'Monthly';

  @override
  String get planYearly => 'Yearly';

  @override
  String get planLifetime => 'Lifetime';

  @override
  String get bestValue => 'Best value';

  @override
  String get proActive => 'Active';

  @override
  String get buy => 'Buy';

  @override
  String get seeAll => 'See all';

  @override
  String get adLabel => 'Ad';

  @override
  String get adjustments => 'Adjust';

  @override
  String get brightness => 'Light';

  @override
  String get contrast => 'Contrast';

  @override
  String get warmth => 'Warmth';

  @override
  String get flip => 'Flip';

  @override
  String get resetAdjust => 'Reset the adjustments';

  @override
  String get stickers => 'Stickers';

  @override
  String get reuseTitle => 'Same frame, new photos';

  @override
  String get reuseBody =>
      'One tap brings back your last frame, shape and caption.';

  @override
  String get discountTitle => 'Wait, a special offer';

  @override
  String get discountSub =>
      'A lower price for the same Pro. This offer shows once.';

  @override
  String get rewardedTitle => 'Watch a video, use a Pro frame';

  @override
  String get rewardedBody =>
      'One video opens all Pro frames, fonts and colours for this collage.';

  @override
  String get rewardedWatch => 'Watch the video';

  @override
  String get rewardedDone => 'Pro frames are open for this collage.';

  @override
  String get rewardedFailed =>
      'The video is not ready yet. Try again in a moment.';

  @override
  String get homeTab => 'Home';

  @override
  String get framesTab => 'Frames';

  @override
  String get subscriptionNote =>
      'Subscriptions renew automatically until you cancel in your store settings. Lifetime is paid once.';

  @override
  String get pickPhotosStart => 'Pick photos and start';

  @override
  String get pickPhotosHint =>
      'Pick 1 to 9 photos. The layout fits your photos by itself.';

  @override
  String get chooseFrame => 'Choose a frame first';

  @override
  String get occasions => 'Occasions';

  @override
  String get occasionsHint => 'One tap: layout, colours and caption are ready.';

  @override
  String get occBirthday => 'Birthday';

  @override
  String get occWedding => 'Wedding';

  @override
  String get occBaby => 'New baby';

  @override
  String get occGraduation => 'Graduation';

  @override
  String get occTravel => 'Travel';

  @override
  String get occRamadan => 'Ramadan';

  @override
  String get occFamily => 'Family';

  @override
  String get occStory => 'Story';

  @override
  String get newFeatures => 'New in this version';

  @override
  String get featGradients => 'Gradient backgrounds';

  @override
  String get featFilters => 'Photo filters';

  @override
  String get featOccasions => 'Occasion designs';

  @override
  String get featUndo => 'Undo and redo';

  @override
  String get featShapes => 'Social sizes';

  @override
  String get featSample => 'Try sample photos';

  @override
  String get samplePhotos => 'Sample photos';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get shuffle => 'Shuffle photos';

  @override
  String get gap => 'Spacing';

  @override
  String get corners => 'Corners';

  @override
  String get border => 'Photo border';

  @override
  String get gradients => 'Gradients';

  @override
  String get solidColours => 'Solid colours';

  @override
  String get filters => 'Filters';

  @override
  String get filterNone => 'Original';

  @override
  String get filterWarm => 'Warm';

  @override
  String get filterCool => 'Cool';

  @override
  String get filterMono => 'Black and white';

  @override
  String get filterSepia => 'Sepia';

  @override
  String get filterVivid => 'Vivid';

  @override
  String get filterSoft => 'Soft';

  @override
  String get saturation => 'Colour strength';

  @override
  String get captionShadow => 'Text shadow';

  @override
  String get shapePost => 'Post';

  @override
  String get shapeTall2 => 'Tall';

  @override
  String get shapeLandscape => 'Landscape';

  @override
  String get socialSizes => 'Sizes for social apps';

  @override
  String get layoutTooSmall =>
      'This layout holds fewer photos than you added. Your photos stay as they are.';

  @override
  String photosAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos added',
      one: '1 photo added',
    );
    return '$_temp0';
  }

  @override
  String somePhotosFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos could not be opened and were skipped.',
      one: '1 photo could not be opened and was skipped.',
    );
    return '$_temp0';
  }

  @override
  String get maxPhotos => 'You can add up to 9 photos.';

  @override
  String get edit => 'Edit';

  @override
  String get shareRecent => 'Share';

  @override
  String get welcomeTitle => 'Welcome to Collage Studio';

  @override
  String get welcomeBody =>
      'Pick photos and the layout fits them by itself. Then add a caption, colours and stickers, and save at full quality. No account, no watermark.';

  @override
  String get welcomeStart => 'Start now';

  @override
  String get howItWorks => 'How it works';

  @override
  String get contactEmail => 'Email support';

  @override
  String get contactWhatsapp => 'WhatsApp support';

  @override
  String get swapAction => 'Swap';

  @override
  String get replaceAction => 'Replace';

  @override
  String get deleteAction => 'Delete';

  @override
  String get adjustAction => 'Adjust';

  @override
  String get addMorePhotos => 'Add more photos';

  @override
  String get allFrames => 'All';
}
