"""The iPad set: a tablet render of the app, in a tablet frame.

The shared kit composes one phone-shaped device for every size it writes, so
the iPad frames it produced were a phone screenshot inside a phone bezel on a
tablet canvas: cropped at the bottom, and carrying the phone template's dark
corner glow, which at 2064 px wide is a grey wash beside the device rather than
a shadow. Apple's iPad slots are shown on an iPad, next to apps whose shots are
tablet screens, so this set is built here instead:

  * the screen is the app's own tablet layout, captured by
    test/store_captures_test.dart with --dart-define=TABLET=true, which lays
    the app out at 1032x1376 points (iPad Pro 13in at 2x) and writes
    fastlane/screenshots/<locale>/raw-ipad/;
  * the device is 3:4 with a tablet's tighter corner radius, not 9:19.5;
  * the ground keeps the app's glows but the dark one is replaced by a wash of
    the app's own accent, so nothing grey is left beside the device.

Palette, counts and copy are the same config the kit renders from, and the same
four gates run. If the kit grows a tablet composition, this file should go
rather than grow.
"""
from __future__ import annotations

import os

from PIL import Image, ImageDraw

from sheet import artkit as K
from sheet import counts as C
from sheet import gates as G
from sheet import palette as P

SHOT = {'en': 'en-US', 'ar': 'ar-SA'}

# iPad Pro 13in portrait, the size Apple asks for.
IPAD = (2064, 2752)


def _frames_for(config, lang):
    frames = config['frames']
    return frames[lang] if isinstance(frames, dict) else frames


def _ground(W, H, palette):
    """The app's two-tone ground, with the app's accent where the dark glow was."""
    top, bottom, _pill_col, accent, _ink = palette
    img = K.vertical(W, H, top, bottom).convert('RGBA')
    light = K.radial_glow(int(W * 1.1), (255, 255, 255), 40)
    img.alpha_composite(light, (int(W * 0.52), int(-H * 0.12)))
    warm = K.radial_glow(int(W * 0.95), accent, 24)
    img.alpha_composite(warm, (int(-W * 0.42), int(H * 0.60)))
    return img


def tablet(screen: Image.Image, width: int, bezel_ratio: float = 0.011) -> Image.Image:
    """A tablet screen inside a slim dark bezel with the corners a tablet has.

    The screen keeps its own aspect (3:4 for an iPad capture), so nothing is
    stretched to a phone's proportions.
    """
    bez = max(10, int(width * bezel_ratio))
    inner_w = width - 2 * bez
    inner_h = int(inner_w * screen.height / screen.width)
    shot = screen.convert('RGB').resize((inner_w, inner_h), Image.LANCZOS)
    h = inner_h + 2 * bez
    frame = Image.new('RGBA', (width, h), (14, 14, 18, 255))
    r = int(width * 0.028)
    frame.paste(K.rounded(shot, r), (bez, bez), K.rounded(shot, r))
    frame = K.rounded(frame, int(width * 0.040))
    d = ImageDraw.Draw(frame)
    d.rounded_rectangle([1, 1, width - 2, h - 2], radius=int(width * 0.040),
                        outline=(255, 255, 255, 46), width=2)
    return frame


def compose(screen: Image.Image, W: int, H: int, palette, pill: str,
            lines: list[list[tuple[str, bool]]], sub: str, lang: str) -> Image.Image:
    """One iPad frame: pill, headline with an accent word, subline, tablet.

    The type is set against the tablet canvas (not the phone's 1320-wide unit),
    so the copy reads at the same weight on a 2064 px shot as the phone set
    does at 1179, and the device still gets most of the frame.
    """
    top, _bottom, pill_col, accent, text_col = palette
    u = W / 1560.0
    img = _ground(W, H, palette)
    d = ImageDraw.Draw(img)

    pf = K.font(lang, int(54 * u), 'black')
    label = pill.upper() if lang == 'en' else pill
    pw = K.tw(d, label, pf, lang) + int(76 * u)
    ph = int(88 * u)
    px, py = (W - pw) / 2, 96 * u
    d.rounded_rectangle([px, py, px + pw, py + ph], radius=ph / 2,
                        fill=pill_col + (255,))
    d.text((px + pw / 2, py + ph / 2), label, font=pf, fill=top + (255,),
           anchor='mm', **_kw(lang))

    size = int(112 * u)
    while size > int(56 * u):
        hf = K.font(lang, size, 'black')
        widest = max(sum(K.tw(d, t, hf, lang) for t, _ in line)
                     + int(22 * u) * max(0, len(line) - 1) for line in lines)
        if widest <= W * 0.86:
            break
        size -= int(4 * u)
    hf = K.font(lang, size, 'black')
    y = py + ph + int(46 * u)
    lead = 1.16 if lang == 'en' else 1.33
    for line in lines:
        total = sum(K.tw(d, t, hf, lang) for t, _ in line) + \
            int(22 * u) * max(0, len(line) - 1)
        x = (W - total) / 2
        for text, is_accent in line:
            col = accent if is_accent else text_col
            d.text((x, y), text, font=hf, fill=col + (255,),
                   stroke_width=1 if lang == 'en' else 0,
                   stroke_fill=col + (255,), **_kw(lang))
            x += K.tw(d, text, hf, lang) + int(22 * u)
        y += int(size * lead)

    y += int(K.SUB_GAP_U * u)
    sf = K.font(lang, int(40 * u), 'bold')
    for line in K.wrap(d, sub, sf, lang, int(W * 0.86)):
        d.text((W / 2, y), line, font=sf, fill=text_col + (235,),
               anchor='ma', **_kw(lang))
        y += int(54 * u)

    # The whole device, all four corners in view: on a tablet canvas a bleed
    # cuts the bottom of a sheet (the colour and filter panels run to the
    # screen's edge), and a frame may not clip what its heading points at.
    bottom_margin = int(34 * u)
    avail = H - int(y) - int(24 * u) - bottom_margin
    dev_w = min(int(W * 0.84), int(avail * 3 / 4))
    dev = tablet(screen, dev_w)
    x = int((W - dev.width) / 2)
    top_y = int(y) + int(24 * u) + max(0, (avail - dev.height) // 2)
    K.paste_shadow(img, dev, x, top_y, blur=int(34 * u), alpha=105,
                   dy=int(18 * u))
    return img.convert('RGB')


def _kw(lang: str) -> dict:
    return {'direction': 'rtl', 'language': 'ar'} if lang == 'ar' else {}


def render(app_root, config):
    palette = P.store_palette(app_root, tuple(config['palette']))
    template = config.get('template', {})
    K.FONTS = os.path.join(app_root, 'assets', 'fonts')
    K.FONT_LAYOUT = template.get('fonts', 'flat')
    K.SUB_GAP_U = template.get('sub_gap', 40)
    K.DISPLAY = template.get('display', 'noto')
    nums = C.load(app_root)
    W, H = IPAD
    for lang, loc in SHOT.items():
        frames = _frames_for(config, lang)
        G.store_limits(frames)
        G.captures_are_showable(app_root, [f['capture'] for f in frames])
        G.prices_are_traceable(app_root, frames)
        for i, frame in enumerate(frames, start=1):
            path = (f'{app_root}/fastlane/screenshots/{loc}/raw-ipad/'
                    f'{frame["capture"]}.png')
            if not os.path.exists(path):
                raise SystemExit(
                    f'missing tablet capture {path}\n'
                    'Capture the tablet set first:\n'
                    '  flutter test --dart-define=CAPTURES=true '
                    '--dart-define=TABLET=true test/store_captures_test.dart')
            shot = Image.open(path).convert('RGB')
            pill = C.fill(frame['pill'], nums)
            sub = C.fill(frame['sub'], nums)
            lines = [[(C.fill(t, nums), a) for t, a in line]
                     for line in frame['lines']]
            out = f'{app_root}/fastlane/screenshots/{loc}/ipad13/{i:02d}.png'
            os.makedirs(os.path.dirname(out), exist_ok=True)
            compose(shot, W, H, palette, pill, lines, sub, lang).save(
                out, 'PNG', compress_level=3)
            print(f'{out}  {W}x{H} (tablet {frame["capture"]})')
