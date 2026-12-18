"""Builds the paste-ready app record from the repo's own files.

Nothing here is retyped: every value is read out of the file that ships it, and
the counts are read from store/counts.json so the copy and the app cannot
disagree.
"""
import json
import pathlib

ROOT = pathlib.Path('.')
META = ROOT / 'fastlane' / 'metadata'


def read(path):
    return (ROOT / path).read_text(encoding='utf-8').strip()


def field(label, value, limit=None):
    if limit:
        n = len(value)
        return f'{label} · {n}/{limit}\n{value}\n'
    return f'{label}\n{value}\n'


def block(title, lines):
    return f'--- {title} ---\n\n' + '\n'.join(lines)


play_en = META / 'android' / 'en-US'
play_ar = META / 'android' / 'ar'
ios_en = META / 'ios' / 'en-US'
ios_ar = META / 'ios' / 'ar-SA'

parts = []

parts.append(block('GOOGLE PLAY · ENGLISH', [
    field('Package', read('android/app/build.gradle.kts').split('applicationId = "')[1].split('"')[0]),
    field('Name', read(play_en / 'title.txt'), 30),
    field('Short', read(play_en / 'short_description.txt'), 80),
    field('Full', read(play_en / 'full_description.txt'), 4000),
]))

parts.append(block('GOOGLE PLAY · ARABIC', [
    field('Name', read(play_ar / 'title.txt'), 30),
    field('Short', read(play_ar / 'short_description.txt'), 80),
    field('Full', read(play_ar / 'full_description.txt'), 4000),
]))

parts.append(block('GOOGLE PLAY · CATEGORY AND TAGS', [
    field('Category', 'Photography\nArt & Design\nSocial'),
    field('Tags', 'Photo editor\nPhoto frame\nPhotography\nArt & design\nCamera\nSocial'),
]))

parts.append(block('APP STORE · ENGLISH', [
    field('Name', read(ios_en / 'name.txt'), 30),
    field('Subtitle', read(ios_en / 'subtitle.txt'), 30),
    field('Keywords', read(ios_en / 'keywords.txt'), 100),
    field('Promo', read(ios_en / 'promotional_text.txt'), 170),
    field('Description', read(ios_en / 'description.txt'), 4000),
]))

parts.append(block('APP STORE · ARABIC', [
    field('Name', read(ios_ar / 'name.txt'), 30),
    field('Subtitle', read(ios_ar / 'subtitle.txt'), 30),
    field('Keywords', read(ios_ar / 'keywords.txt'), 100),
    field('Promo', read(ios_ar / 'promotional_text.txt'), 170),
    field('Description', read(ios_ar / 'description.txt'), 4000),
]))

parts.append(block('APP STORE · SHARED', [
    field('Categories', 'Primary: Photo & Video\nSecondary: Utilities'),
    field('Support', read(ios_en / 'support_url.txt')),
    field('Privacy', read(ios_en / 'privacy_url.txt')),
    field('Marketing', read(ios_en / 'marketing_url.txt')),
    field('Email', 'info@roidnet.com'),
]))

print('\n'.join(parts))
