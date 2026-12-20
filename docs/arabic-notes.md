# Arabic notes - Collage Studio

Read this before adding or changing an Arabic string in this app.

## What an audit found (20 December 2026)

Strings changed: 6 - 2 wrong word, 4 wrong name.

Wrong word, twice, the same word: `pickPhotosHint` and `welcomeBody` wrote
يتظبط / سيتظبط for "fits itself". The verb is ضبط, so it is يتضبط - the ظ is a
dialect spelling that never belongs in a written app, and the sentence now reads
والقالب يضبط نفسه على عدد صورك.

Wrong name, the app's own core object: "frame" was القالب everywhere
(`templatesTitle`, `layoutTool`, `frame`, the whole editor) and إطار in the tab
bar (`framesTab`) and in the three rewarded-video strings (`rewardedTitle`,
`rewardedBody`, `rewardedDone`). إطار is also what `border` means - "Photo
border" is إطار الصور - so the tab bar named the app's central object with the
word for a border, while every screen behind it said القالب. The tab and the
three Pro strings say قالب / قوالب now; إطار is left for the border alone.

## The central noun: كولاج, decided

"Collage" was named three ways - دمج in the start lines, تصميم in Recent and the
editor title, الصورة المدموجة in the save and discard dialogs. It has one name
now: كولاج for the object everywhere (hero, start, Recent, editor title, save,
save error, saved, discard, new, and the two rewarded strings). دمج is kept for
the act of merging - aboutBody's "استوديو لدمج الصور" - and for nothing else.

The transliteration is deliberate: it is the word people search for, and unlike
إطار or قالب it cannot be confused with a border or a template. القالب is the
template, إطار is the photo border, and neither means a collage.

## How the audit was done, and what it did not do

`app_en.arb` and `app_ar.arb` have the same 222 keys, so the pair was taken by
key - a key cannot drift the way a positional dump can. All 222 read. The Arabic
outside the ARB is in `lib/collage/templates.dart` (frame names) and
`lib/app_config.dart` (app name); both read, and the frame names carry no
sentences to get wrong.

## How much was looked at

222 of 222 ARB keys, plus the two places Arabic lives outside it. Everything
this app can show a reader was compared; there is no sample here.

Gates, run here: Flutter 3.50.3, `flutter analyze` no issues, `flutter test` 85
of 85. `flutter gen-l10n` regenerated `app_localizations_ar.dart` and changed
only the six strings above. `app_localizations.dart` (the generated base class)
was left as committed: the newer SDK rewrites its delegate imports, which is
toolchain drift and not this change.
