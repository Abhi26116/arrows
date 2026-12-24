"""Generates the two listing images Play asks for that the app bundle has no
copy of: the 512x512 icon and the 1024x500 feature graphic.

The icon is the app icon at Play's size, so it comes straight from
generate_icons.py and always matches what is on the launcher. The feature
graphic is the game's own 3D board beside the wordmark, cut from the iPad
capture, so run tool/store_screenshots.dart first when the game has changed.

Run from the project root:  python3 tool/generate_store_assets.py
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from generate_icons import draw_icon  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'store/play')

CAPTURE = os.path.join(ROOT, 'store/screenshots/ipad/01_blocks.png')

W, H = 1024, 500
SS = 3  # supersample; PIL has no anti-aliasing

# The board in the capture, as fractions of it: under the combo number, above
# the buttons in the corner.
BOARD = (0.0, 0.175, 0.985, 0.915)

WORDMARK = 'ARROWS'
TAGLINE = 'Clear the board. Order is everything.'


def _font(px, weight):
    """DM Sans at a pixel size. It ships as a variable font, so the weight is
    an axis rather than a separate file, next to one for the optical size."""
    f = ImageFont.truetype(os.path.join(ROOT, 'assets/fonts/DMSans.ttf'), px)
    try:
        f.set_variation_by_axes([
            weight if axis['name'] == b'Weight' else axis['maximum']
            for axis in f.get_variation_axes()
        ])
    except Exception:
        pass  # a static build of the font ignores this and stays regular
    return f


def _scene(w, h):
    """The board on the right, and the light it stands in carried on to the
    left for the words."""
    shot = Image.open(CAPTURE).convert('RGB')
    x0, y0, x1, y1 = BOARD
    board = shot.crop((round(x0 * shot.width), round(y0 * shot.height),
                       round(x1 * shot.width), round(y1 * shot.height)))
    bw = round(board.width * h / board.height)
    board = board.resize((bw, h), Image.LANCZOS)

    # Its left edge, smoothed and pulled across, meets it without a seam.
    edge = board.crop((0, 0, 4, h)).resize((1, h), Image.BOX)
    edge = edge.resize((64, h)).filter(ImageFilter.GaussianBlur(h * 0.03))
    img = edge.resize((w, h), Image.BICUBIC)

    fade = Image.new('L', (bw, 1), 255)
    soft = round(bw * 0.05)
    for x in range(soft):
        fade.putpixel((x, 0), round(255 * x / soft))
    img.paste(board, (w - bw, 0), fade.resize((bw, h)))
    return img


def _text(img, u):
    x = round(52 * u)
    pills = ['600 boards', 'Endless 3D', 'Plays offline']
    f_pill = _font(round(24 * u), 600)

    # Measure first: the pill backgrounds have to be composited as a
    # translucent layer before any glyph is drawn over them.
    probe = ImageDraw.Draw(img)
    boxes, px = [], x
    for p in pills:
        w = probe.textlength(p, font=f_pill) + 34 * u
        boxes.append((px, px + w))
        px += w + 10 * u

    layer = Image.new('RGBA', img.size, (0, 0, 0, 0))
    ld = ImageDraw.Draw(layer)
    top, bot = round(330 * u), round(382 * u)
    for x0, x1 in boxes:
        ld.rounded_rectangle([x0, top, x1, bot], radius=26 * u,
                             fill=(255, 255, 255, 46))
    img = Image.alpha_composite(img.convert('RGBA'), layer).convert('RGB')

    d = ImageDraw.Draw(img)

    # Wordmark, letter-spaced by hand — PIL has no tracking control.
    f = _font(round(102 * u), 800)
    cx, track = x, 7 * u
    for ch in WORDMARK:
        d.text((cx, round(196 * u)), ch, font=f, fill=(255, 255, 255),
               anchor='ls')
        cx += d.textlength(ch, font=f) + track

    d.text((x, round(252 * u)), TAGLINE, font=_font(round(28 * u), 500),
           fill=(200, 232, 244), anchor='la')

    for (x0, _), p in zip(boxes, pills):
        d.text((x0 + 17 * u, (top + bot) / 2), p, font=f_pill,
               fill=(255, 255, 255), anchor='lm')
    return img


def feature_graphic():
    w, h = W * SS, H * SS
    img = _text(_scene(w, h), w / W)
    return img.resize((W, H), Image.LANCZOS)


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)

    icon = os.path.join(OUT, 'icon_512.png')
    draw_icon(512).convert('RGB').save(icon)
    print('play icon      : store/play/icon_512.png  (512x512)')

    fg = os.path.join(OUT, 'feature_graphic.png')
    feature_graphic().save(fg)
    print('feature graphic: store/play/feature_graphic.png  (1024x500)')
