"""Writes every size of the app icon, for iOS, Android and the game's websites.

The icon is drawn once, large, by tool/app_icon.dart; this only makes it
smaller. After a change to the drawing:

    flutter test tool/app_icon.dart
    python3 tool/generate_icons.py
    python3 tool/generate_store_assets.py

Run from the project root.
"""
import json
import os

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MASTER = os.path.join(ROOT, 'assets/icon/app_icon.png')
LAYERS = os.path.join(ROOT, 'tool/icon')

DENSITIES = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}


def icon(size):
    """The icon, square and opaque: the stores and iOS cut the corners."""
    return Image.open(MASTER).convert('RGB').resize((size, size),
                                                    Image.LANCZOS)


def _layer(name, size):
    return Image.open(os.path.join(LAYERS, f'{name}.png')).resize(
        (size, size), Image.LANCZOS)


def write_ios():
    folder = os.path.join(ROOT, 'ios/Runner/Assets.xcassets/AppIcon.appiconset')
    with open(os.path.join(folder, 'Contents.json')) as f:
        contents = json.load(f)
    written = set()
    for entry in contents['images']:
        name = entry['filename']
        if name in written:
            continue
        px = round(float(entry['size'].split('x')[0]) *
                   float(entry['scale'].rstrip('x')))
        icon(px).save(os.path.join(folder, name), optimize=True)
        written.add(name)
    return len(written)


def write_android():
    res = os.path.join(ROOT, 'android/app/src/main/res')
    count = 0
    for density, scale in DENSITIES.items():
        # Android 7 and older.
        icon(round(48 * scale)).save(
            os.path.join(res, f'mipmap-{density}/ic_launcher.png'),
            optimize=True)
        px = round(108 * scale)
        folder = os.path.join(res, f'drawable-{density}')
        _layer('background', px).convert('RGB').save(
            os.path.join(folder, 'ic_launcher_background.png'), optimize=True)
        for name in ('foreground', 'monochrome'):
            _layer(name, px).save(
                os.path.join(folder, f'ic_launcher_{name}.png'), optimize=True)
        count += 4
    return count


def write_sites():
    icon(512).save(os.path.join(ROOT, 'store/link-site/icon.png'),
                   optimize=True)
    icon(192).save(os.path.join(ROOT, 'store/apps-site/icons/arrows.jpg'),
                   quality=92)
    return 2


if __name__ == '__main__':
    print('ios files :', write_ios())
    print('android   :', write_android())
    print('websites  :', write_sites())
