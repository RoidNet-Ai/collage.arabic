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

## Third read, 21 December 2026 (a third reader, full ARB, gates run)

222 keys in en and 222 in ar, all read again by key. The Arabic outside the ARB
(`lib/collage/templates.dart` frame names, `lib/app_config.dart` app name) was
read again too.

Strings changed: 3, all Arabic.

- wrong name, and it is the same one the earlier pass retired: `savedBody` said
  تجده في المعرض، وفي أحدث التصاميم داخل التطبيق. "Recent" is أحدث الكولاجات in
  `recent`, and تصميم is one of the three names this app gave up for كولاج. One
  string kept the old name. Now أحدث الكولاجات.
- grammar: `swapPhoto` said استبدال مع قالب آخر and `swapHint` said القالب الذي
  تريد الاستبدال معه. استبدال governs ب, not مع - استبدال بقالب آخر, الاستبدال به.
  Meaning was never in doubt; it read as a translation of "swap with".

Left alone on purpose: `shapeStory` says قصة for the 9:16 "Story" shape. It is the
product's own naming, the way ستوري is what people say, and it is consistent with
itself; it is not a defect. `textColour` (لون الخط) duplicates `captionColour`
(لون التعليق) for one object, but `textColour` is defined in the ARB and read by
no widget - a dead key, so renaming it would change nothing a reader sees.

## How much was looked at (third read)

222 of 222 ARB keys, plus the two places Arabic lives outside it. No sample. The
frame names in `templates.dart` are short labels with no sentences to get wrong.

Gates, run here on Flutter 3.50.3: `flutter gen-l10n` regenerated
`app_localizations_ar.dart` from the ARB and changed only the three strings above;
`app_localizations.dart` (the generated base class) was reverted to what is
committed, because the newer SDK rewrites its delegate imports and that is
toolchain drift, not this change. `flutter analyze --no-fatal-infos` no issues.
`flutter test -j 4` 85 of 85 pass; with 8 parallel workers the Dart compiler
crashed loading `reuse_test.dart` ("The Dart compiler exited unexpectedly"), which
is this machine's memory, not the code - the same suite passes at four workers.

## A class half-fixed looks done

Read the strings as a class, not one at a time. Three classes have bitten this
audit four separate times: a count with its noun dropped ("{n}" where the English
says "{n} questions"), one label for two different actions, and one thing named
two ways in the same app. When you fix one member of a class, find every other
member in the same file before you close the app - the next reader will not
re-open it, and a half-fixed class reads exactly like a finished one. In this
fleet the count strings are the ones most often left half-fixed: check every
string whose English contains a number.
