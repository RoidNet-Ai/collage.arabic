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

## Open item, not changed

"Collage" itself is named three ways: دمج in the start and new-collage lines
(ابدأ دمج الصور, دمج جديد), تصميم in Recent and the editor title (أحدث
التصاميم, تصميمك), and الصورة المدموجة in the save and discard dialogs. It is
the app's central noun and it should have one name. It was left alone because
all three read naturally in their own sentence and choosing one is a product
decision, not a correction - but a reader who saves a الصورة المدموجة and then
looks for it under أحدث التصاميم is being asked to guess.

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
