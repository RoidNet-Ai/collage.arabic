// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get brand => 'استوديو الكولاج';

  @override
  String get tagline => 'قوالب وخطوط عربية وحفظ بجودة أصلية. كل شيء على هاتفك.';

  @override
  String get heroTitle => 'دمج صورك في دقيقة';

  @override
  String get heroBody => 'اختر صورك، واختر القالب، واضبط كل صورة، ثم احفظ.';

  @override
  String get startCollage => 'ابدأ دمج الصور';

  @override
  String get templatesTitle => 'القوالب';

  @override
  String templatesIntro(int frames, int free) {
    return '$frames قالباً، منها $free مجاناً، وكلها تُحفظ بجودة أصلية.';
  }

  @override
  String get free => 'مجاني';

  @override
  String get pro => 'برو';

  @override
  String proTeaser(int proframes, int profonts) {
    return '$proframes قالباً إضافياً، و$profonts خطوط إضافية، وجميع الألوان، ومن دون إعلانات.';
  }

  @override
  String get recent => 'أحدث التصاميم';

  @override
  String get recentEmpty =>
      'التصاميم التي تحفظها تظهر هنا، جاهزة للإرسال مرة أخرى.';

  @override
  String get howTitle => 'كيف يعمل التطبيق';

  @override
  String get how1 => 'اختر الصور من المعرض أو الكاميرا.';

  @override
  String get how2 =>
      'اضبط كل صورة داخل قالبها: اسحب لتحريكها، واقرص بإصبعيك للتكبير.';

  @override
  String get how3 =>
      'احفظ بصيغة JPG أو PNG بجودة أصلية، ثم أرسلها إلى أي تطبيق.';

  @override
  String get privacyLine =>
      'على هاتفك فقط. بلا حساب، وبلا رفع، وبلا علامة مائية.';

  @override
  String get openPro => 'عرض برو';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get theme => 'المظهر';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get photos => 'الصور';

  @override
  String get layoutTool => 'القالب';

  @override
  String get caption => 'التعليق';

  @override
  String get background => 'الخلفية';

  @override
  String get crop => 'القص';

  @override
  String get addPhoto => 'أضف صورة';

  @override
  String get replacePhoto => 'استبدال الصورة';

  @override
  String get removePhoto => 'حذف الصورة';

  @override
  String get fitPhoto => 'إعادة ضبط القص';

  @override
  String get swapPhoto => 'استبدال مع قالب آخر';

  @override
  String get swapHint => 'اضغط على القالب الذي تريد الاستبدال معه.';

  @override
  String get choosePhotos => 'اختيار الصور';

  @override
  String get fromGallery => 'المعرض';

  @override
  String get fromCamera => 'الكاميرا';

  @override
  String get emptyHint => 'اضغط على أي قالب لإضافة صورة.';

  @override
  String get export => 'حفظ';

  @override
  String get exportTitle => 'حفظ الصورة المدموجة';

  @override
  String get formatLabel => 'الصيغة';

  @override
  String get resolution => 'الحجم';

  @override
  String get fullQuality => 'جودة أصلية';

  @override
  String get saveToDevice => 'حفظ على الجهاز';

  @override
  String get share => 'مشاركة';

  @override
  String get saved => 'تم الحفظ على جهازك.';

  @override
  String get exportError => 'تعذر حفظ الصورة المدموجة. حاول مرة أخرى.';

  @override
  String get savedTitle => 'تم حفظ صورتك المدموجة';

  @override
  String get savedBody => 'تجده في المعرض، وفي أحدث التصاميم داخل التطبيق.';

  @override
  String get newCollage => 'دمج جديد';

  @override
  String get shareError => 'تعذر الإرسال. حاول مرة أخرى.';

  @override
  String get captionHint => 'اكتب تعليقاً (اختياري)';

  @override
  String get captionFont => 'الخط';

  @override
  String get captionSize => 'الحجم';

  @override
  String get captionColour => 'لون التعليق';

  @override
  String get noCaption => 'بلا تعليق';

  @override
  String get backgroundColour => 'لون الخلفية';

  @override
  String get shape => 'الشكل';

  @override
  String get shapeSquare => 'مربع';

  @override
  String get shapePortrait => 'طولي';

  @override
  String get shapeStory => 'قصة';

  @override
  String get shapeWide => 'عريض';

  @override
  String get shapeTall => 'طويل';

  @override
  String get zoom => 'تكبير';

  @override
  String get rotate => 'تدوير';

  @override
  String get discardTitle => 'الخروج بلا حفظ؟';

  @override
  String get discardBody => 'لم تُحفظ الصورة المدموجة بعد.';

  @override
  String get discard => 'خروج';

  @override
  String get keepEditing => 'متابعة التعديل';

  @override
  String get privacy => 'خصوصية التطبيق';

  @override
  String get terms => 'شروط الاستخدام';

  @override
  String get ourApps => 'تطبيقات أخرى من RoidNet';

  @override
  String get shareApp => 'مشاركة التطبيق';

  @override
  String get rateApp => 'تقييم التطبيق';

  @override
  String get contact => 'تواصل معنا على واتساب';

  @override
  String get about => 'عن التطبيق';

  @override
  String versionLabel(String v) {
    return 'الإصدار $v';
  }

  @override
  String get proTitle => 'برو';

  @override
  String get proRestore => 'استعادة المشتريات';

  @override
  String get proContinue => 'متابعة';

  @override
  String get proUnavailable => 'المتجر غير متاح الآن. حاول بعد قليل.';

  @override
  String get proOwned => 'برو مفعّل. شكراً لك.';

  @override
  String get benefitAds => 'إزالة جميع الإعلانات';

  @override
  String benefitFrames(int proframes) {
    return '$proframes قالباً إضافياً';
  }

  @override
  String get benefitFonts => '4 خطوط إضافية للتعليق';

  @override
  String get benefitColours => 'جميع ألوان الخلفية';

  @override
  String get proIntro => 'بلا حاجة إلى حساب. ألغِ في أي وقت من المتجر.';

  @override
  String get priceUnavailable => 'السعر غير متاح';

  @override
  String get pickFailed => 'تعذر فتح هذه الصورة. جرّب صورة أخرى.';

  @override
  String get cellsFull => 'جميع القوالب تحتوي صوراً بالفعل.';

  @override
  String get needPhotos => 'أضف صورة واحدة على الأقل.';

  @override
  String get permissionPhotos =>
      'اسمح بالوصول إلى الصور من إعدادات النظام لاختيار الصور.';

  @override
  String get fewerPhotos =>
      'اخترت صوراً أقل من عدد القوالب، وستبقى البقية فارغة.';

  @override
  String resolutionNote(String px) {
    return 'أطول ضلع $px بكسل.';
  }

  @override
  String sizeEstimate(String mb) {
    return 'حوالي $mb ميغابايت';
  }

  @override
  String get proLockedTitle => 'هذا القالب ضمن برو';

  @override
  String proLockedBody(int proframes, int profonts) {
    return 'القوالب المجانية تبقى مجانية. برو يضيف $proframes قالباً و$profonts خطوط إضافية وجميع ألوان الخلفية، ويزيل الإعلانات.';
  }

  @override
  String get seePro => 'عرض برو';

  @override
  String get notNow => 'ليس الآن';

  @override
  String photoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صورة',
      many: '$count صورة',
      few: '$count صور',
      two: 'صورتان',
      one: 'صورة واحدة',
      zero: 'لا صور',
    );
    return '$_temp0';
  }

  @override
  String frameCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قالب',
      many: '$count قالباً',
      few: '$count قوالب',
      two: 'قالبان',
      one: 'قالب واحد',
      zero: 'لا قوالب',
    );
    return '$_temp0';
  }

  @override
  String frame(String n) {
    return 'قالب $n';
  }

  @override
  String get recentDelete => 'حذف';

  @override
  String get recentDeleteTitle => 'حذف من التطبيق؟';

  @override
  String get recentDeleteBody => 'النسخة الموجودة في المعرض لا تتأثر.';

  @override
  String get restored => 'تمت استعادة المشتريات.';

  @override
  String get noPurchases => 'لا توجد مشتريات على هذا الحساب.';

  @override
  String get restoreFailed => 'تعذر استعادة المشتريات.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get done => 'تم';

  @override
  String get close => 'إغلاق';

  @override
  String get save => 'حفظ';

  @override
  String get retry => 'حاول مرة أخرى';

  @override
  String get loading => 'جارٍ التحميل';

  @override
  String get dragHint => 'اسحب للتحريك، واقرص بإصبعيك للتكبير.';

  @override
  String get tapToSelect => 'اضغط على صورة لتعديلها.';

  @override
  String get editorTitle => 'تصميمك';

  @override
  String get fillAll => 'املأ جميع القوالب';

  @override
  String get colours => 'الألوان';

  @override
  String get fonts => 'الخطوط';

  @override
  String get firstSaveNote =>
      'الحفظ الأول كامل: بلا حساب، وبلا علامة مائية، وبلا شرط ترقية.';

  @override
  String get openFailed => 'تعذر فتح الملف.';

  @override
  String get aboutBody =>
      'استوديو لدمج الصور بخطوط عربية وإنجليزية. تُقرأ الصور من معرضك وتُرتب وتُحفظ على هذا الجهاز فقط. لا يوجد حساب، ولا خادم، ولا تتبع لما تصممه.';

  @override
  String get privacyBody =>
      'لا تغادر الصور الجهاز: تُقرأ وتُرتب وتُحفظ محلياً. تُعرض الإعلانات عبر Google AdMob وهي غير مخصصة على iOS. تُدار المشتريات عبر Google Play أو App Store من خلال RevenueCat.';

  @override
  String get aspectHint => 'شكل الصورة المحفوظة.';

  @override
  String get selectFrameFirst => 'اضغط على صورة أولاً.';

  @override
  String get swapMode => 'وضع الاستبدال: اضغط على قالب آخر.';

  @override
  String get cancelSwap => 'إلغاء الاستبدال';

  @override
  String get cameraDenied =>
      'الكاميرا غير مسموح بها. يمكنك الاختيار من المعرض.';

  @override
  String get textColour => 'لون الخط';

  @override
  String get planWeekly => 'أسبوعي';

  @override
  String get planMonthly => 'شهري';

  @override
  String get planYearly => 'سنوي';

  @override
  String get planLifetime => 'دائم';

  @override
  String get bestValue => 'أفضل قيمة';

  @override
  String get proActive => 'مفعّل';

  @override
  String get buy => 'شراء';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get adLabel => 'إعلان';

  @override
  String get adjustments => 'التعديل';

  @override
  String get brightness => 'الإضاءة';

  @override
  String get contrast => 'التباين';

  @override
  String get warmth => 'الدفء';

  @override
  String get flip => 'انعكاس';

  @override
  String get resetAdjust => 'إعادة ضبط التعديل';

  @override
  String get stickers => 'الملصقات';

  @override
  String get reuseTitle => 'القالب نفسه، صور جديدة';

  @override
  String get reuseBody => 'بلمسة واحدة: آخر قالب وشكل وتعليق، وتختار الصور.';

  @override
  String get discountTitle => 'انتظر، عرض خاص';

  @override
  String get discountSub => 'سعر أقل لنفس Pro. يظهر هذا العرض مرة واحدة.';

  @override
  String get rewardedTitle => 'شاهد فيديو واستخدم إطار Pro';

  @override
  String get rewardedBody =>
      'فيديو واحد يفتح كل إطارات Pro وخطوطها وألوانها لهذه الصورة.';

  @override
  String get rewardedWatch => 'شاهد الفيديو';

  @override
  String get rewardedDone => 'إطارات Pro مفتوحة لهذه الصورة.';

  @override
  String get rewardedFailed => 'الفيديو غير جاهز بعد. حاول بعد قليل.';

  @override
  String get homeTab => 'الرئيسية';

  @override
  String get framesTab => 'الإطارات';

  @override
  String get subscriptionNote =>
      'تتجدد الاشتراكات تلقائياً حتى تلغيها من إعدادات المتجر. مدى الحياة يُدفع مرة واحدة.';

  @override
  String get pickPhotosStart => 'اختر صورًا وابدأ';

  @override
  String get pickPhotosHint =>
      'اختر من 1 إلى 9 صور، والقالب يتظبط على عدد صورك بنفسه.';

  @override
  String get chooseFrame => 'اختر قالبًا أولًا';

  @override
  String get occasions => 'المناسبات';

  @override
  String get occasionsHint => 'بلمسة واحدة: القالب والألوان والتعليق جاهزة.';

  @override
  String get occBirthday => 'عيد ميلاد';

  @override
  String get occWedding => 'زواج';

  @override
  String get occBaby => 'مولود جديد';

  @override
  String get occGraduation => 'تخرج';

  @override
  String get occTravel => 'سفر';

  @override
  String get occRamadan => 'رمضان';

  @override
  String get occFamily => 'عائلة';

  @override
  String get occStory => 'قصة';

  @override
  String get newFeatures => 'جديد في هذا الإصدار';

  @override
  String get featGradients => 'خلفيات متدرجة';

  @override
  String get featFilters => 'فلاتر للصور';

  @override
  String get featOccasions => 'تصاميم مناسبات';

  @override
  String get featUndo => 'تراجع وإعادة';

  @override
  String get featShapes => 'مقاسات سوشيال';

  @override
  String get featSample => 'جرّب صورًا جاهزة';

  @override
  String get samplePhotos => 'صور جاهزة للتجربة';

  @override
  String get undo => 'تراجع';

  @override
  String get redo => 'إعادة';

  @override
  String get shuffle => 'خلط الصور';

  @override
  String get gap => 'التباعد';

  @override
  String get corners => 'الزوايا';

  @override
  String get border => 'إطار الصور';

  @override
  String get gradients => 'خلفيات متدرجة';

  @override
  String get solidColours => 'ألوان ثابتة';

  @override
  String get filters => 'الفلاتر';

  @override
  String get filterNone => 'الأصلية';

  @override
  String get filterWarm => 'دافئ';

  @override
  String get filterCool => 'بارد';

  @override
  String get filterMono => 'أبيض وأسود';

  @override
  String get filterSepia => 'قديم';

  @override
  String get filterVivid => 'حيوي';

  @override
  String get filterSoft => 'ناعم';

  @override
  String get saturation => 'قوة الألوان';

  @override
  String get captionShadow => 'ظل النص';

  @override
  String get shapePost => 'منشور';

  @override
  String get shapeTall2 => 'طويل';

  @override
  String get shapeLandscape => 'أفقي';

  @override
  String get socialSizes => 'مقاسات لتطبيقات التواصل';

  @override
  String get layoutTooSmall =>
      'هذا القالب أصغر من عدد صورك، فبقيت صورك كما هي.';

  @override
  String photosAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُضيفت $count صورة',
      many: 'أُضيفت $count صورة',
      few: 'أُضيفت $count صور',
      two: 'أُضيفت صورتان',
      one: 'أُضيفت صورة واحدة',
      zero: 'لم تُضف صور',
    );
    return '$_temp0';
  }

  @override
  String somePhotosFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعذر فتح $count صورة فتخطيناها.',
      many: 'تعذر فتح $count صورة فتخطيناها.',
      few: 'تعذر فتح $count صور فتخطيناها.',
      two: 'تعذر فتح صورتين فتخطيناهما.',
      one: 'تعذر فتح صورة واحدة فتخطيناها.',
      zero: 'تعذر فتح بعض الصور فتخطيناها.',
    );
    return '$_temp0';
  }

  @override
  String get maxPhotos => 'يمكنك إضافة 9 صور كحد أقصى.';

  @override
  String get edit => 'تعديل';

  @override
  String get shareRecent => 'مشاركة';

  @override
  String get welcomeTitle => 'أهلًا بك في استوديو الكولاج';

  @override
  String get welcomeBody =>
      'اختر صورك وسيتظبط القالب على عددها بنفسه. ثم أضف تعليقًا وألوانًا وملصقات، واحفظ بجودة أصلية. بلا حساب وبلا علامة مائية.';

  @override
  String get welcomeStart => 'ابدأ الآن';

  @override
  String get howItWorks => 'كيف يعمل التطبيق';

  @override
  String get contactEmail => 'الدعم بالبريد';

  @override
  String get contactWhatsapp => 'الدعم على واتساب';

  @override
  String get swapAction => 'تبديل';

  @override
  String get replaceAction => 'استبدال';

  @override
  String get deleteAction => 'حذف';

  @override
  String get adjustAction => 'تعديل';

  @override
  String get addMorePhotos => 'أضف صورًا أخرى';

  @override
  String get allFrames => 'الكل';
}
