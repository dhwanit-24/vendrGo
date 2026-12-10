"""VendrGo app icon: the logo's pin + food cart mark, redrawn as clean SVG.

python make_icon.py <out_dir>  -> <concept>_full.svg for each concept + preview.html
"""
import math
import pathlib
import sys

OUT = pathlib.Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)

GREEN = '#0F3A26'   # "Vendr" green in the logo
ORANGE = '#E9741D'  # "Go" orange in the logo
CONCEPTS = {
    # ring = pin, arrow, speed lines; line = cart outlines; orange/light = cart fills
    'classic': dict(bg='#FFF8EA', ring=GREEN, line=GREEN, orange=ORANGE, light='#FFFFFF'),
    'green': dict(bg=GREEN, ring='#FFF1D6', line='#FFF1D6', orange='#F07D24', light=GREEN),
    'orange': dict(bg='#FF6B35', ring='#FFFFFF', line='#FFFFFF', orange='#FFFFFF', light='#FF6B35'),
    # Android 13+ themed icon: one colour, light parts cut out (the phone tints it).
    'mono': dict(bg=None, ring='#FFFFFF', line='#FFFFFF', orange='#FFFFFF', light='none'),
}

R, SW = 232, 54     # pin ring radius (stroke centre) and stroke width, on a 1024 canvas
CX, CY = 552, 466   # ring centre (the splash screen draws the mark with these same numbers)
# Optical centring: the thin speed lines widen the mark's outline box but carry little
# weight, so box-centring left the pin looking pushed right. This shift puts the mark's
# visual weight in the middle, a touch above true centre where eyes expect "centred".
OPTICAL_SHIFT = (-28, 7)


def p(x, y):
    return f'{x:.1f} {y:.1f}'


def cart(c, cx, cy):
    s = 3.35  # px per cart unit; the cart is drawn in a ~100-unit box
    L, O, W = c['line'], c['orange'], c['light']
    sw = 4.6
    out = []
    tl, tr, bl, br, yt, yb, n = 19, 81, 11, 89, 0, 27, 5
    sr = (br - bl) / n / 2
    for i in range(n):
        xt0, xt1 = tl + (tr - tl) * i / n, tl + (tr - tl) * (i + 1) / n
        xb0, xb1 = bl + (br - bl) * i / n, bl + (br - bl) * (i + 1) / n
        col = O if i % 2 == 0 else W
        out.append(f'<path d="M{p(xt0, yt)} L{p(xt1, yt)} L{p(xb1, yb)} A{sr:.2f} {sr:.2f} 0 0 1 {p(xb0, yb)} Z" fill="{col}"/>')
    scallops = ''.join(f' A{sr:.2f} {sr:.2f} 0 0 1 {p(bl + (br - bl) * i / n, yb)}' for i in range(n - 1, -1, -1))
    out.append(f'<path d="M{p(br, yb)} L{p(tr, yt)} L{p(tl, yt)} L{p(bl, yb)} M{p(br, yb)}{scallops}" fill="none" '
               f'stroke="{L}" stroke-width="{sw}" stroke-linejoin="round" stroke-linecap="round"/>')
    out.append(f'<path d="M22 {yb + sr - 1} V57 M78 {yb + sr - 1} V57" stroke="{L}" stroke-width="4.2"/>')  # poles
    out.append(f'<path d="M4 57 H92" stroke="{L}" stroke-width="5" stroke-linecap="round"/>')  # counter ledge
    out.append(f'<rect x="60" y="46" width="17" height="11" rx="1.5" fill="{L}"/>'
               f'<rect x="65.5" y="42.5" width="6" height="4.5" rx="1" fill="{L}"/>')  # pot
    out.append(f'<rect x="14" y="59" width="74" height="23" rx="3" fill="{O}" stroke="{L}" stroke-width="{sw}"/>')  # body
    out.append(f'<circle cx="31" cy="84" r="9.5" fill="{W}" stroke="{L}" stroke-width="{sw}"/>'
               f'<circle cx="71" cy="84" r="9.5" fill="{W}" stroke="{L}" stroke-width="{sw}"/>')  # wheels
    ox, oy = cx - 49 * s, cy - 45 * s
    return f'<g transform="translate({ox:.1f} {oy:.1f}) scale({s})">{"".join(out)}</g>'


def mark(c):
    r, cx, cy = R, CX, CY
    d = 1.42 * r                      # ring centre to pin tip
    tx, ty = cx, cy + d
    a_end = math.radians(40)          # ring opens at about half past four
    sx, sy = cx + r * math.cos(a_end), cy + r * math.sin(a_end)
    phi = math.pi / 2 + math.acos(r / d)  # where the left side leaves the circle (tangent to the tip)
    px, py = cx + r * math.cos(phi), cy + r * math.sin(phi)
    th = math.radians(-38)            # the "go" arrow climbs up-right out of the tip
    dx, dy = math.cos(th), math.sin(th)
    nx, ny = -dy, dx
    la, lh, hw = 0.9 * r, 0.44 * r, 0.28 * r
    ax, ay = tx + la * dx, ty + la * dy
    bx, by = ax - lh * dx, ay - lh * dy
    ex, ey = bx + 0.12 * r * dx, by + 0.12 * r * dy
    col = c['ring']
    parts = []
    for yo, xl, t in ((0.50, -1.58, 0.15), (0.78, -1.30, 0.135), (1.05, -1.00, 0.12)):
        y = cy + yo * r
        xr = cx - math.sqrt(r * r - (y - cy) ** 2) if y <= py else px + (tx - px) * (y - py) / (ty - py)
        h = t * r / 2
        parts.append(f'<path d="M{p(cx + xl * r, y)} L{p(xr, y - h)} L{p(xr, y + h)} Z" fill="{col}" '
                     f'stroke="{col}" stroke-width="3" stroke-linejoin="round"/>')
    parts.append(f'<path d="M{p(sx, sy)} A{r} {r} 0 1 0 {p(px, py)} L{p(tx, ty)} L{p(ex, ey)}" fill="none" '
                 f'stroke="{col}" stroke-width="{SW}" stroke-linecap="round" stroke-linejoin="round"/>')
    parts.append(f'<path d="M{p(ax, ay)} L{p(bx + hw * nx, by + hw * ny)} L{p(bx - hw * nx, by - hw * ny)} Z" '
                 f'fill="{col}" stroke="{col}" stroke-width="14" stroke-linejoin="round"/>')
    parts.append(cart(c, cx, cy))
    return ''.join(parts)


def svg(body, bg=None, size=1024, k=1.06):
    dx, dy = OPTICAL_SHIFT
    body = f'<g transform="translate(512 512) scale({k}) translate({dx - 512} {dy - 512})">{body}</g>'
    rect = f'<rect width="1024" height="1024" fill="{bg}"/>' if bg else ''
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" viewBox="0 0 1024 1024">'
            f'{rect}{body}</svg>')


for name, c in CONCEPTS.items():
    (OUT / f'{name}_full.svg').write_text(svg(mark(c), c['bg']), encoding='utf-8')
    # Android adaptive foreground: same mark, smaller, so it stays inside the 66/108 safe circle.
    (OUT / f'{name}_foreground.svg').write_text(svg(mark(c), k=0.78), encoding='utf-8')

# Self-check sheet: each concept as squircle, circle and small, on light and dark wallpaper.
cells = []
for wall in ('#E9E4DC', '#1D2430'):
    row = []
    for name in CONCEPTS:
        row.append(f'''<div style="display:flex;align-items:center;gap:28px">
  <img src="{name}_full.svg" style="width:200px;height:200px;border-radius:23%">
  <img src="{name}_full.svg" style="width:120px;height:120px;border-radius:50%">
  <img src="{name}_full.svg" style="width:56px;height:56px;border-radius:24%">
</div>''')
    cells.append(f'<div style="background:{wall};padding:28px;display:flex;gap:56px">{"".join(row)}</div>')
(OUT / 'preview.html').write_text('<body style="margin:0">' + ''.join(cells) + '</body>', encoding='utf-8')
print('ok')
