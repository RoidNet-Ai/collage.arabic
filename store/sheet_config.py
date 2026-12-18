"""This app's store sheet: its palette names, its copy and its captures.

The kit that renders it lives in RoidNet-Ai/roidnet-workflows under store-sheet.
Nothing in this file is a colour: the five names below are constants in
lib/app_config.dart, which is also where the app's screens get them.

The names and the taglines are the ones the stores carry today: Play's English
title is "Photo Collage Maker & Grid" and Apple's is "Photo Collage Studio
Grid", so the header art (which only Apple shows) uses the Apple name, and the
feature graphic (which only Play shows) sells the same app without a title.
"""

CONFIG = {
    # ground top, ground bottom, pill, accent word, ink
    'palette': ('paper', 'cream', 'plum', 'amber', 'ink'),
    'template': {'fonts': 'flat', 'sub_gap': 40, 'phone': 'fit'},
    'captures': '{root}/fastlane/screenshots/{locale}/raw/{capture}.png',
    'art_shots': ['01', '02', '12', '09', '03', '04', '05', '06'],
    'frames': {
        'en': [
            # A heading has to be readable on the iPad crop too, which shows the
            # top of a screen and not the bottom of it. The caption sheet puts
            # the Arabic caption and the Arabic fonts inside that crop; the
            # editor puts the caption under the collage, out of it.
            {'capture': '04',
             'pill': 'ARABIC TYPE',
             'lines': [[('Arabic captions,', False)], [('shaped properly.', True)]],
             'sub': '{fonts} fonts, {freefonts} of them free'},
            {'capture': '02',
             'pill': '{n} FRAMES',
             'lines': [[('Pick a frame,', False)], [('any shape.', True)]],
             'sub': '{free} free, up to {photos} photos'},
            {'capture': '12',
             'pill': 'OCCASIONS',
             'lines': [[('One tap,', False)], [('done.', True)]],
             'sub': 'Birthday, wedding, baby: layout, colour, caption'},
            {'capture': '09',
             'pill': 'BACKGROUNDS',
             'lines': [[('{gradients} gradients,', False)], [('{colours} colours.', True)]],
             'sub': '{freegradients} gradients and {freecolours} colours free'},
            {'capture': '03',
             'pill': 'FILTERS',
             'lines': [[('Six filters,', False)], [('one tap.', True)]],
             'sub': 'Drag to move, pinch to zoom, adjust the light'},
            {'capture': '01_ar_mode',
             'pill': 'ARABIC MODE',
             'lines': [[('First photo', False)], [('top right.', True)]],
             'sub': 'The Arabic layout, mirrored from the first photo'},
            {'capture': '05',
             'pill': 'FULL QUALITY',
             'lines': [[('Save at', False)], [('{sizes} sizes.', True)]],
             'sub': 'JPG or PNG, up to 4096 px, free'},
            {'capture': '07',
             'pill': 'ON DEVICE',
             'lines': [[('No account,', False)], [('no upload.', True)]],
             'sub': 'No watermark on any save'},
            {'capture': '06',
             'pill': 'SAVED',
             'lines': [[('Done in', False)], [('a minute.', True)]],
             'sub': 'In your gallery, and in Recent'},
            {'capture': '08',
             'pill': 'EVERY FRAME',
             'lines': [[('{n} frames,', False)], [('one grid.', True)]],
             'sub': 'Every shape from 1 to {photos} photos'},
        ],
        'ar': [
            # A heading says what its own screen shows. «الخط العربي كما يجب»
            # promised a judgement, not a feature; the caption sheet shows
            # eight Arabic faces to pick from, so the frame says that.
            {'capture': '04',
             'pill': 'التعليق',
             'lines': [[('تعليق عربي', False)], [('بخطك المفضل.', True)]],
             'sub': '{fonts} خطوط، منها {freefonts} مجاناً'},
            # Nine photos take a plural («صور»); eleven and up take a singular
            # («صورة»). The count comes from the app's own limit, so the
            # agreement has to follow it.
            {'capture': '02',
             'pill': '{n} قالباً',
             'lines': [[('قالب لكل شكل،', False)], [('ولكل عدد صور.', True)]],
             'sub': '{free} مجاناً، وحتى {photos} صور'},
            {'capture': '12',
             'pill': 'المناسبات',
             'lines': [[('مناسبة كاملة،', False)], [('بلمسة واحدة.', True)]],
             'sub': 'عيد ميلاد، زفاف، مولود: القالب واللون والتعليق'},
            {'capture': '09',
             'pill': 'الخلفيات',
             'lines': [[('{gradients} تدرجاً،', False)], [('و{colours} لوناً.', True)]],
             'sub': '{freegradients} تدرجات و{freecolours} ألوان مجاناً'},
            {'capture': '03',
             'pill': 'الفلاتر',
             'lines': [[('ستة فلاتر،', False)], [('لكل صورة.', True)]],
             'sub': 'اسحب للتحريك، واقرص للتكبير، واضبط الإضاءة'},
            {'capture': '01',
             'pill': 'الوضع العربي',
             'lines': [[('الصورة الأولى', False)], [('أعلى اليمين.', True)]],
             'sub': 'الترتيب العربي يبدأ من أول صورة'},
            {'capture': '05',
             'pill': 'جودة أصلية',
             # Muse read «احفظ بأي من 4 أحجام» as stiff. A heading says
             # what the screen does, in the plainest words that fit.
             'lines': [[('{sizes} أحجام', False)], [('للحفظ.', True)]],
             'sub': 'JPG أو PNG، حتى 4096 بكسل، مجاناً'},
            {'capture': '07',
             'pill': 'على جهازك',
             'lines': [[('بلا حساب،', False)], [('وبلا رفع.', True)]],
             'sub': 'بلا علامة مائية على أي صورة محفوظة'},
            {'capture': '06',
             'pill': 'محفوظ',
             'lines': [[('جاهز', False)], [('في دقيقة.', True)]],
             'sub': 'في المعرض، وفي «أحدث التصاميم»'},
            {'capture': '08',
             'pill': 'كل القوالب',
             'lines': [[('{n} قالباً،', False)], [('في مكان واحد.', True)]],
             'sub': 'كل شكل من صورة واحدة إلى {photos} صور'},
        ],
    },
    'brand': {
        'en': ('Photo Collage Studio Grid',
               'Frames, captions, full quality',
               []),
        'ar': ('استوديو الكولاج',
               'دمج صورك بخط عربي',
               []),
    },
    'search': {
        'en': 'photo collage · frames · Arabic captions',
        'ar': 'دمج الصور · قوالب · تعليق عربي',
    },
    'feature': {'en': 'Make a collage', 'ar': 'ادمج صورك'},
    'feature_sub': {'en': '{n} frames, Arabic captions', 'ar': '{n} قالباً وتعليق عربي'},
}
