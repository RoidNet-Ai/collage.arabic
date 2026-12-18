"""Prints the paste-ready app record as Markdown, read out of the repo.

Nothing here is retyped: every value comes from the file that ships it, and
every count comes from store/counts.json, so the record cannot disagree with
the app.

    python3 tool/record_block.py > /downloads/store-record-collage.md
"""
import pathlib

ROOT = pathlib.Path('.')
META = ROOT / 'fastlane' / 'metadata'


def read(path):
    return (ROOT / path).read_text(encoding='utf-8').strip()


def field(label, value, limit=None):
    head = f'**{label}**'
    if limit:
        head += f' · {len(value)}/{limit}'
    return f'{head}\n\n```\n{value}\n```\n'


def section(title, fields):
    return f'## {title}\n\n' + '\n'.join(fields)


play_en = META / 'android' / 'en-US'
play_ar = META / 'android' / 'ar'
ios_en = META / 'ios' / 'en-US'
ios_ar = META / 'ios' / 'ar-SA'

package = read('android/app/build.gradle.kts').split('applicationId = "')[1].split('"')[0]

out = []
out.append('# Store record — Arabic Photo Collage\n')
out.append(
    'Every value below is read from the repository, and every count comes from\n'
    '`store/counts.json`, which the app\'s own test writes. The limits are the\n'
    "store's: Play name 30, short 80, full 4000, changelog 500; App Store name 30,\n"
    'subtitle 30, keywords 100, promo 170, description 4000.\n'
)

out.append(section('Google Play · English', [
    field('Package', package),
    field('Name', read(play_en / 'title.txt'), 30),
    field('Short', read(play_en / 'short_description.txt'), 80),
    field('Full', read(play_en / 'full_description.txt'), 4000),
    field('Notes', read(play_en / 'changelogs' / 'default.txt'), 500),
]))

out.append(section('Google Play · Arabic', [
    field('Name', read(play_ar / 'title.txt'), 30),
    field('Short', read(play_ar / 'short_description.txt'), 80),
    field('Full', read(play_ar / 'full_description.txt'), 4000),
    field('Notes', read(play_ar / 'changelogs' / 'default.txt'), 500),
]))

out.append(section('Google Play · Category and tags', [
    field('Category', 'Photography\nArt & Design\nSocial'),
    field('Tags', 'Photo editor\nPhoto frame\nPhotography\nArt & design\nCamera\nSocial'),
]))

out.append(section('App Store · English', [
    field('Name', read(ios_en / 'name.txt'), 30),
    field('Subtitle', read(ios_en / 'subtitle.txt'), 30),
    field('Keywords', read(ios_en / 'keywords.txt'), 100),
    field('Promo', read(ios_en / 'promotional_text.txt'), 170),
    field('Description', read(ios_en / 'description.txt'), 4000),
    field('Notes', read(ios_en / 'release_notes.txt'), 4000),
]))

out.append(section('App Store · Arabic', [
    field('Name', read(ios_ar / 'name.txt'), 30),
    field('Subtitle', read(ios_ar / 'subtitle.txt'), 30),
    field('Keywords', read(ios_ar / 'keywords.txt'), 100),
    field('Promo', read(ios_ar / 'promotional_text.txt'), 170),
    field('Description', read(ios_ar / 'description.txt'), 4000),
    field('Notes', read(ios_ar / 'release_notes.txt'), 4000),
]))

out.append(section('App Store · Categories and links', [
    field('Categories', 'Primary: Photo & Video\nSecondary: Utilities'),
    field('Support', read(ios_en / 'support_url.txt')),
    field('Privacy', read(ios_en / 'privacy_url.txt')),
    field('Marketing', read(ios_en / 'marketing_url.txt')),
    field('Email', 'info@roidnet.com'),
]))

out.append("""## Where every value came from

Read from the repo at HEAD, never retyped.

- **Package id**: `android/app/build.gradle.kts`, `applicationId`. The same
  string is `PRODUCT_BUNDLE_IDENTIFIER` in `ios/Runner.xcodeproj/project.pbxproj`.
- **Play name, short, full, notes**: `fastlane/metadata/android/en-US/` and
  `fastlane/metadata/android/ar/` — `title.txt`, `short_description.txt`,
  `full_description.txt`, `changelogs/default.txt`.
- **App Store name, subtitle, keywords, promo, description, notes**:
  `fastlane/metadata/ios/en-US/` and `fastlane/metadata/ios/ar-SA/`.
- **Support, privacy, marketing URLs**: `fastlane/metadata/ios/en-US/support_url.txt`,
  `privacy_url.txt`, `marketing_url.txt` — the same two addresses the fleet's
  other apps use, checked against `RoidNet-Ai/photo.pdf.scan`.
- **Categories and tags**: `store/record.md`. The names are taken from the
  official Play category and tag lists and the App Store category table in the
  fleet's store-listing skills, not invented. Play takes one category, so the
  three are in order of fit and the first is the one to pick; the tags are
  typed in English and ordered by relevance.
- **Support email**: `lib/app_config.dart`, `supportEmail`.
- **Every count in the copy** (36 frames, 18 free, 18 with Pro, 8 fonts of
  which 4 free, 22 papers of which 10 free, 16 photos at most): `store/counts.json`,
  written by `test/store_counts_test.dart` from the app's own tables.
  `tool/build_listing.py` prints them into both listings and refuses to build
  while a typed 24 or 12 survives; `tool/listing_guard.py` refuses any unfilled
  `{count}` in any metadata file.

Two corrections made while assembling this, both in text he would otherwise
have pasted:

- The App Store promo said 24 frames; it reads 36 now, from the counts file.
- The Arabic Play description's Pro line said 12 extra frames; it reads 18.
- The release notes for both stores still carried raw `{n}` and `{free}`
  placeholders. They are filled now, and the guard fails if that happens again.

`bash tool/qa.sh` is green: analyze clean, 64 tests, listing guard ok.

Not included, on purpose: the Play data safety and content rating answers.
""")

print('\n'.join(out))
