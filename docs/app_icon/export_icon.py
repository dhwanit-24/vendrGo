"""Render one concept's SVGs with headless Edge and write every launcher icon size.

python export_icon.py <svg_dir> <concept> <project_root>
Writes Android legacy + adaptive-foreground PNGs and the iOS AppIcon set under <project_root>.
"""
import json
import pathlib
import subprocess
import sys
import tempfile

from PIL import Image, ImageDraw

EDGE = r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
svg_dir, concept, root = pathlib.Path(sys.argv[1]), sys.argv[2], pathlib.Path(sys.argv[3])
RES = root / 'android/app/src/main/res'
IOS = root / 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
DENSITIES = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}


def render(svg):
    out = pathlib.Path(tempfile.mkdtemp()) / 'r.png'
    subprocess.run([EDGE, '--headless=new', '--disable-gpu', '--no-first-run', '--hide-scrollbars',
                    f'--user-data-dir={svg_dir / "edge-profile"}', '--force-device-scale-factor=1',
                    '--default-background-color=00000000', '--window-size=1024,1024',
                    f'--screenshot={out}', svg.as_uri()], check=True, capture_output=True)
    im = Image.open(out).convert('RGBA')
    assert im.size == (1024, 1024), im.size
    return im


def shrink(im, px):
    # resample in premultiplied alpha so transparent edges don't pick up dark fringes
    return im.convert('RGBa').resize((px, px), Image.LANCZOS).convert('RGBA')


full = render(svg_dir / f'{concept}_full.svg')
fg = render(svg_dir / f'{concept}_foreground.svg')
mono = render(svg_dir / 'mono_foreground.svg')  # Android 13+ themed icon layer

# Android 8+: adaptive icon (foreground PNG + background colour); older Android: rounded-square PNG.
mask = Image.new('L', (4096, 4096), 0)
ImageDraw.Draw(mask).rounded_rectangle((170, 170, 3925, 3925), radius=860, fill=255)
legacy = full.copy()
legacy.putalpha(mask.resize((1024, 1024), Image.LANCZOS))
for name, k in DENSITIES.items():
    d = RES / f'mipmap-{name}'
    d.mkdir(parents=True, exist_ok=True)
    shrink(legacy, round(48 * k)).save(d / 'vendrgo_logo.png', optimize=True)
    shrink(fg, round(108 * k)).save(d / 'vendrgo_logo_foreground.png', optimize=True)
    shrink(mono, round(108 * k)).save(d / 'vendrgo_logo_monochrome.png', optimize=True)

# iOS: every size listed in Contents.json, opaque (App Store rejects alpha).
contents = json.loads((pathlib.Path(sys.argv[4]) if len(sys.argv) > 4 else IOS / 'Contents.json').read_text())
IOS.mkdir(parents=True, exist_ok=True)
for img in contents['images']:
    px = round(float(img['size'].split('x')[0]) * int(img['scale'].rstrip('x')))
    shrink(full, px).convert('RGB').save(IOS / img['filename'], optimize=True)
print('wrote', concept, 'into', root)
