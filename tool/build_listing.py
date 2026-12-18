# -*- coding: utf-8 -*-
"""Builds the store listing for this app and checks every hard limit.

Run from the repo root: python3 tool/build_listing.py
"""
import json
import pathlib
import sys

META = pathlib.Path('fastlane/metadata')
COUNTS = json.loads(pathlib.Path('store/counts.json').read_text(encoding='utf-8'))

PLAY_TITLE_MAX = 30
PLAY_SHORT_MAX = 80
FULL_MAX = 4000
IOS_NAME_MAX = 30
IOS_SUBTITLE_MAX = 30
IOS_KEYWORDS_MAX = 100
IOS_PROMO_MAX = 170

# ---------------------------------------------------------------- Google Play

PLAY_TITLE_EN = "Arabic Photo Collage Maker"
PLAY_SHORT_EN = "Photo collage with Arabic captions, saved at full quality on your phone."
PLAY_FULL_EN = """🎨 Arabic Photo Collage Maker — frames, Arabic captions, full-quality saves

Build a photo collage in a minute: pick your photos, choose a frame, fit each picture, and save the collage at full quality. This photo collage maker is built for Arabic first, so captions shape correctly from right to left and the first photo lands in the top-right frame the way Arabic reads.

✅ {n} photo collage frames: {free} free, from two photos to sixteen
✅ Arabic captions in real Arabic fonts, and English captions that stay left to right
✅ Fit every photo in its frame: drag to move it, pinch to zoom, reset whenever you want
✅ Save your photo collage as JPG or PNG at up to 4096 px on the long side
✅ {freecolours} free background colours, plus more with Pro
✅ Square, 4:5, 9:16 and 16:9 shapes for feed posts and stories
✅ Everything runs on your phone: it works without internet, with no account, no upload, no watermark

🖼️ A photo collage maker that takes Arabic seriously

Most collage makers treat Arabic as an afterthought: the caption comes out disconnected, and the photos fill the frames left to right even when the whole page reads the other way. This photo collage app places your pictures right to left, shapes the caption with the Arabic font you choose, and keeps an English caption reading left to right when you mix both.

✅ Photo order that follows the language: first photo top-right in Arabic, top-left in English
✅ {freefonts} Arabic caption fonts free, {fonts} in all
✅ Caption colour and size you can set to match the paper
✅ Swap any two frames when the order is not what you meant

📐 Photo collage frames for every post

Choose a frame, fill it in reading order, then adjust each photo inside its own slot. A photo collage for a birthday, a photo grid for a trip, a collage for a quick post: the same few taps, and the frame you picked is the frame you get.

✅ Frames for 2, 3, 4, 5, 6, 7, 8, 9, 10, 12 or 16 photos
✅ Crop each picture without leaving the editor
✅ Recent collages stay in the app, ready to send again
✅ Light and dark appearance, Arabic and English interface

💾 A photo collage saved at full quality

Export at 1080, 2048, 3072 or 4096 px on the longest side. Every size is free, in JPG or PNG, written straight to your device. No watermark, no waiting on a server, no sign-in before your first save.

✅ Full resolution on every export, free
✅ JPG for sharing, PNG for keeping
✅ Save to your gallery, then share to any app

⭐ Pro

✅ Remove all ads
✅ {proframes} more photo collage frames
✅ {fonts} caption fonts
✅ All background colours

📥 Start your first photo collage

Pick your photos, choose a frame, write a caption in Arabic or English, and save. Your first photo collage is complete and free.

For support and inquiries: info@roidnet.com"""

PLAY_TITLE_AR = "دمج الصور: تركيب صور بالعربي"
PLAY_SHORT_AR = "دمج الصور بتعليق عربي وحفظ بجودة أصلية على هاتفك."
PLAY_FULL_AR = """🎨 دمج الصور — صور مدموجة بتعليق عربي وحفظ بجودة أصلية

ادمج صورك في دقيقة: اختر صورك، واختر القالب، واضبط كل صورة، ثم احفظ دمج الصور بجودة أصلية. تطبيق دمج الصور هذا مبني للعربية أولاً، فيظهر التعليق متصلاً من اليمين إلى اليسار، وتأتي الصورة الأولى في القالب الأيمن العلوي كما تُقرأ العربية.

✅ {n} قالب دمج صور: {free} مجاناً، من صورتين حتى 16 صورة
✅ تعليق عربي بخطوط عربية حقيقية، وتعليق إنجليزي يبقى من اليسار إلى اليمين
✅ اضبط كل صورة داخل قالبها: اسحب لتحريكها، واقرص للتكبير، وأعد الضبط متى شئت
✅ احفظ دمج الصور بصيغة JPG أو PNG حتى 4096 بكسل على الضلع الأطول
✅ {freecolours} ألوان خلفية مجانية، وأكثر مع برو
✅ أشكال 1:1 و4:5 و9:16 و16:9 للمنشورات والستوري
✅ كل شيء على هاتفك: يعمل بلا إنترنت، وبلا حساب، وبلا رفع، وبلا علامة مائية

🖼️ تطبيق دمج الصور يهتم بالعربية فعلاً

معظم تطبيقات دمج الصور تتعامل مع العربية كإضافة لاحقة: يظهر التعليق مقطوع الحروف، وتُملأ القوالب من اليسار إلى اليمين بينما الصفحة كلها تُقرأ في الاتجاه الآخر. هذا التطبيق يرتب صورك من اليمين إلى اليسار، ويصل حروف التعليق بالخط العربي الذي تختاره، ويُبقي التعليق الإنجليزي من اليسار إلى اليمين عندما تجمع اللغتين.

✅ ترتيب الصور يتبع اللغة: الصورة الأولى أعلى اليمين بالعربية، وأعلى اليسار بالإنجليزية
✅ خطا المراعي وأميري للتعليق مجاناً، وتجوال وعارف رقعة مع برو
✅ لون التعليق وحجمه بما يناسب الخلفية
✅ استبدال أي قالبين إذا لم يكن الترتيب كما أردت

📐 قوالب دمج الصور لكل منشور

اختر القالب، واملأه بترتيب القراءة، ثم اضبط كل صورة داخل مكانها. صورة مدموجة لعيد ميلاد، أو شبكة صور لرحلة، أو دمج سريع لمنشور: الخطوات نفسها، والقالب الذي اخترته هو ما ستحصل عليه.

✅ قوالب من صورتين حتى 16 صورة
✅ قص كل صورة دون مغادرة المحرر
✅ أحدث التصاميم تبقى داخل التطبيق جاهزة للإرسال مرة أخرى
✅ مظهر فاتح وداكن، وواجهة عربية وإنجليزية

💾 دمج الصور بجودة أصلية

صدّر بحجم 1080 أو 2048 أو 3072 أو 4096 بكسل على الضلع الأطول. كل الأحجام مجانية، بصيغة JPG أو PNG، وتُكتب مباشرة على جهازك. بلا علامة مائية، وبلا انتظار لخادم، وبلا تسجيل قبل أول حفظ.

✅ الدقة الكاملة في كل تصدير، مجاناً
✅ JPG للمشاركة، وPNG للحفظ
✅ احفظ في المعرض ثم أرسل إلى أي تطبيق

⭐ برو

✅ إزالة جميع الإعلانات
✅ {proframes} قالب دمج صور إضافياً
✅ {fonts} خطوط للتعليق، منها {freefonts} مجاناً
✅ جميع ألوان الخلفية

📥 ابدأ أول دمج صور لك

اختر صورك، واختر القالب، واكتب تعليقاً بالعربية أو الإنجليزية، ثم احفظ. أول دمج صور لك كامل ومجاني.

للدعم والاستفسارات: info@roidnet.com"""

PLAY_CHANGELOG_EN = """First release.
- {n} photo collage frames, {free} of them free
- Arabic captions in Arabic fonts, right-to-left photo order
- Per-photo crop with drag and pinch
- Save as JPG or PNG up to 4096 px on the device"""
PLAY_CHANGELOG_AR = """الإصدار الأول.
- {n} قالب دمج صور، منها {free} مجاناً
- تعليق عربي بخطوط عربية، وترتيب صور من اليمين إلى اليسار
- قص كل صورة بالسحب والقرص
- حفظ بصيغة JPG أو PNG حتى 4096 بكسل على الجهاز"""

# ------------------------------------------------------------- App Store

IOS_NAME_EN = "Arabic Photo Collage"
IOS_SUBTITLE_EN = "Frames, captions, full quality"
IOS_KEYWORDS_EN = "collagemaker,photogrid,picturelayout,montage,دمج,الصور,كولاج,تجميع,إطار,تعليق,خطوط,قص"
IOS_PROMO_EN = "Your first collage is complete and free: no account, no watermark, full-quality save. {n} frames, and Arabic captions that read right to left."
IOS_DESC_EN = """Arabic Photo Collage makes a collage with Arabic captions and saves it at full quality, on your phone.

Pick your photos, choose a frame, fit each picture, write a caption, and save. The app is built for Arabic first: photos fill the frames from right to left, so the first picture you choose lands top-right, and the caption shapes with a real Arabic font instead of falling apart letter by letter. An English caption stays left to right when you mix both languages.

FRAMES AND CROPPING
- {n} frames, {free} of them free, from two photos to sixteen
- Drag a photo to move it, pinch to zoom, reset the crop whenever you want
- Swap two frames when the order is not what you meant
- Square, 4:5, 9:16 and 16:9 shapes for feed posts and stories

CAPTIONS
- {freefonts} Arabic caption fonts free, {fonts} in all
- Caption colour and size, set to match the paper
- Arabic and English captions in the same collage

PAPER
- {freecolours} free background colours, more with Pro
- Light and dark appearance, Arabic and English interface

SAVING
- JPG or PNG at 1080, 2048, 3072 or 4096 px on the longest side
- Every size is free, written straight to your device
- No account, no upload, no watermark, and your first collage is complete without paying

PRO
- Remove all ads
- {proframes} more frames
- {fonts} caption fonts
- All background colours

Everything happens on your phone. Your photos are read, arranged and saved locally; the app has no server of its own and no account to create.

For support: info@roidnet.com
Terms of Use: https://roidnet.com/links/app-terms.html"""

IOS_NAME_AR = "دمج الصور بالعربي"
IOS_SUBTITLE_AR = "دمج صورك بخط عربي"
IOS_KEYWORDS_AR = "كولاج,تجميع,تركيب,إطارات,تصميم,خطوط,تعليقات,قص,تحرير,ألبوم,بطاقة,معايدة,ذكرى"
IOS_PROMO_AR = "أول دمج لك كامل ومجاني: بلا حساب، وبلا علامة مائية، وبجودة أصلية. {n} قالباً، وتعليق عربي يُقرأ من اليمين إلى اليسار."
IOS_DESC_AR = """دمج الصور بالعربي يجمع صورك في صورة واحدة بتعليق عربي ويحفظها بجودة أصلية على هاتفك.

اختر صورك، واختر القالب، واضبط كل صورة، واكتب تعليقاً، ثم احفظ. التطبيق مبني للعربية أولاً: تُملأ القوالب من اليمين إلى اليسار، فتأتي الصورة الأولى أعلى اليمين، ويتصل التعليق بخط عربي حقيقي بدل أن تتفرق حروفه. ويبقى التعليق الإنجليزي من اليسار إلى اليمين إذا جمعت اللغتين.

القوالب والقص
- {n} قالباً، منها {free} مجاناً، من صورتين حتى 16 صورة
- اسحب الصورة لتحريكها، واقرص للتكبير، وأعد ضبط القص متى شئت
- استبدل قالبين إذا لم يكن الترتيب كما أردت
- أشكال 1:1 و4:5 و9:16 و16:9 للمنشورات والستوري

التعليق
- خطا المراعي وأميري مجاناً، وتجوال وعارف رقعة مع برو
- لون التعليق وحجمه بما يناسب الخلفية
- تعليق عربي وإنجليزي في الصورة المدموجة نفسها

الخلفية
- {freecolours} ألوان مجانية، وأكثر مع برو
- مظهر فاتح وداكن، وواجهة عربية وإنجليزية

الحفظ
- JPG أو PNG بحجم 1080 أو 2048 أو 3072 أو 4096 بكسل على الضلع الأطول
- كل الأحجام مجانية، وتُكتب مباشرة على جهازك
- بلا حساب، وبلا رفع، وبلا علامة مائية، وأول صورة مدموجة لك كاملة دون دفع

برو
- إزالة جميع الإعلانات
- {proframes} قالباً إضافياً
- {fonts} خطوط للتعليق، منها {freefonts} مجاناً
- جميع ألوان الخلفية

كل شيء يحدث على هاتفك. تُقرأ صورك وتُرتب وتُحفظ محلياً؛ ولا يوجد خادم خاص بالتطبيق ولا حساب تُنشئه.

للدعم: info@roidnet.com
شروط الاستخدام: https://roidnet.com/links/app-terms.html"""

IOS_NOTES_EN = """Our First Release
- {n} frames with Arabic captions, right-to-left photo order
- Per-photo crop with drag and pinch
- Save as JPG or PNG up to 4096 px, on the device
- Arabic and English interface, light and dark"""
IOS_NOTES_AR = """إصدارنا الأول
- {n} قالباً مع تعليق عربي وترتيب صور من اليمين إلى اليسار
- قص كل صورة بالسحب والقرص
- حفظ بصيغة JPG أو PNG حتى 4096 بكسل على الجهاز
- واجهة عربية وإنجليزية، ومظهر فاتح وداكن"""


def write(rel, text):
    path = META / rel
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text.strip() + "\n", encoding='utf-8')


def main():
    problems = []

    def limit(name, value, maximum):
        if len(value) > maximum:
            problems.append(f'{name} is {len(value)} chars, limit {maximum}')

    limit('Play title EN', PLAY_TITLE_EN, PLAY_TITLE_MAX)
    limit('Play title AR', PLAY_TITLE_AR, PLAY_TITLE_MAX)
    limit('Play short EN', PLAY_SHORT_EN, PLAY_SHORT_MAX)
    limit('Play short AR', PLAY_SHORT_AR, PLAY_SHORT_MAX)
    limit('Play full EN', PLAY_FULL_EN, FULL_MAX)
    limit('Play full AR', PLAY_FULL_AR, FULL_MAX)
    limit('iOS name EN', IOS_NAME_EN, IOS_NAME_MAX)
    limit('iOS name AR', IOS_NAME_AR, IOS_NAME_MAX)
    limit('iOS subtitle EN', IOS_SUBTITLE_EN, IOS_SUBTITLE_MAX)
    limit('iOS subtitle AR', IOS_SUBTITLE_AR, IOS_SUBTITLE_MAX)
    limit('iOS keywords EN', IOS_KEYWORDS_EN, IOS_KEYWORDS_MAX)
    limit('iOS keywords AR', IOS_KEYWORDS_AR, IOS_KEYWORDS_MAX)
    filled = {
        'Play full EN': PLAY_FULL_EN.format(**COUNTS),
        'Play full AR': PLAY_FULL_AR.format(**COUNTS),
        'iOS promo EN': IOS_PROMO_EN.format(**COUNTS),
        'iOS promo AR': IOS_PROMO_AR.format(**COUNTS),
        'iOS description EN': IOS_DESC_EN.format(**COUNTS),
        'iOS description AR': IOS_DESC_AR.format(**COUNTS),
    }
    limit('iOS promo EN', filled['iOS promo EN'], IOS_PROMO_MAX)
    limit('iOS promo AR', filled['iOS promo AR'], IOS_PROMO_MAX)
    limit('iOS description EN', filled['iOS description EN'], FULL_MAX)
    limit('iOS description AR', filled['iOS description AR'], FULL_MAX)

    # A number typed into the copy is how the last count went stale: the promo
    # still said 24 frames after the app had 36. Refuse the old counts by name.
    for name, text in filled.items():
        for stale in ('24 frames', '24 قالب', '12 frames', '12 قالب'):
            if stale in text:
                problems.append(f'{name} still says "{stale}" instead of reading store/counts.json')

    # Apple: the subtitle must not repeat a word from the name, and the keyword
    # field must not repeat either, must have no spaces and no emoji.
    name_words = {w.lower() for w in IOS_NAME_EN.split()}
    for word in IOS_SUBTITLE_EN.replace(',', ' ').split():
        if word.lower() in name_words:
            problems.append(f'iOS subtitle repeats the name word "{word}"')
    keyword_words = {w.strip().lower() for w in IOS_KEYWORDS_EN.split(',')}
    for word in keyword_words:
        if word in name_words:
            problems.append(f'iOS keyword "{word}" already appears in the name')
        if ' ' in word:
            problems.append(f'iOS keyword "{word}" contains a space')

    if problems:
        print('listing build failed:')
        for p in problems:
            print('  -', p)
        return 1

    write('android/en-US/title.txt', PLAY_TITLE_EN)
    write('android/en-US/short_description.txt', PLAY_SHORT_EN)
    write('android/en-US/full_description.txt', PLAY_FULL_EN.format(**COUNTS))
    write('android/en-US/changelogs/default.txt', PLAY_CHANGELOG_EN.format(**COUNTS))
    write('android/ar/title.txt', PLAY_TITLE_AR)
    write('android/ar/short_description.txt', PLAY_SHORT_AR)
    write('android/ar/full_description.txt', PLAY_FULL_AR.format(**COUNTS))
    write('android/ar/changelogs/default.txt', PLAY_CHANGELOG_AR.format(**COUNTS))

    write('ios/en-US/name.txt', IOS_NAME_EN)
    write('ios/en-US/subtitle.txt', IOS_SUBTITLE_EN)
    write('ios/en-US/keywords.txt', IOS_KEYWORDS_EN)
    write('ios/en-US/promotional_text.txt', IOS_PROMO_EN.format(**COUNTS))
    write('ios/en-US/description.txt', IOS_DESC_EN.format(**COUNTS))
    write('ios/en-US/release_notes.txt', IOS_NOTES_EN.format(**COUNTS))
    write('ios/ar-SA/name.txt', IOS_NAME_AR)
    write('ios/ar-SA/subtitle.txt', IOS_SUBTITLE_AR)
    write('ios/ar-SA/keywords.txt', IOS_KEYWORDS_AR)
    write('ios/ar-SA/promotional_text.txt', IOS_PROMO_AR.format(**COUNTS))
    write('ios/ar-SA/description.txt', IOS_DESC_AR.format(**COUNTS))
    write('ios/ar-SA/release_notes.txt', IOS_NOTES_AR.format(**COUNTS))

    print('listing written')
    for label, value in [
        ('Play title EN', PLAY_TITLE_EN),
        ('Play title AR', PLAY_TITLE_AR),
        ('Play short EN', PLAY_SHORT_EN),
        ('Play short AR', PLAY_SHORT_AR),
        ('Play full EN', filled['Play full EN']),
        ('Play full AR', filled['Play full AR']),
        ('iOS name EN', IOS_NAME_EN),
        ('iOS name AR', IOS_NAME_AR),
        ('iOS subtitle EN', IOS_SUBTITLE_EN),
        ('iOS subtitle AR', IOS_SUBTITLE_AR),
        ('iOS keywords EN', IOS_KEYWORDS_EN),
        ('iOS keywords AR', IOS_KEYWORDS_AR),
        ('iOS promo EN', filled['iOS promo EN']),
        ('iOS promo AR', filled['iOS promo AR']),
    ]:
        print(f'  {label}: {len(value)} chars')
    return 0


if __name__ == '__main__':
    sys.exit(main())
