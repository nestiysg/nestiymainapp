"""App Store featuring artwork, no text: store/featuring/header-5244x2950.png and
search-results-3840x1646.png (as My Wallet's). Sky-to-mint gradient, the Dashboard's glowing
light-green stock line with its soft fill, the grocery basket icon artwork, soft green bubbles, and
Eggi celebrating (official image, brand/eggi/png/eggi-celebrate.png in the website repo).

    python3 store/feature_art.py
"""
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
ART = ROOT / 'store' / 'eggi' / 'eggi-celebrate-full.png'
ICON = ROOT / 'assets' / 'icon' / 'app_icon_original.jpg'
OUT = ROOT / 'store' / 'featuring'

LINE = (63, 193, 115)       # the graph's light green (light theme)
LINE_END = (134, 223, 166)
FILL = (95, 211, 138)


def gradient(W, H):
    top, mid, bot = (206, 236, 252), (222, 244, 236), (238, 249, 230)
    col = Image.new('RGB', (1, H))
    px = col.load()
    for y in range(H):
        t = y / (H - 1)
        a, b, u = (top, mid, t * 2) if t < .5 else (mid, bot, (t - .5) * 2)
        px[0, y] = tuple(int(a[i] + (b[i] - a[i]) * u) for i in range(3))
    return col.resize((W, H)).convert('RGBA')


def glow_blob(W, H, cx, cy, r, color, alpha):
    a = Image.new('L', (W, H), 0)
    ImageDraw.Draw(a).ellipse((cx - r, cy - r, cx + r, cy + r), fill=alpha)
    layer = Image.new('RGBA', (W, H), color + (0,))
    layer.putalpha(a.filter(ImageFilter.GaussianBlur(r * .45)))
    return layer


def stock_curve(W, H, base, amp):
    """A month of stock going up after each shopping trip and down as it's used, like the graph."""
    pts = []
    for i in range(241):
        t = i / 240
        saw = (t * 4.3) % 1  # four shopping trips: a quick, smooth rise, then a slow fall
        level = (saw / .12) ** 2 * (3 - 2 * saw / .12) if saw < .12 else 1 - (saw - .12) / .88
        y = base - amp * (0.5 + 0.5 * level) - amp * .35 * t + amp * .06 * math.sin(t * 19)
        pts.append((W * t, y))
    return pts


def stock_line(W, H, pts, width):
    # soft green fill under the line, fading down
    fill_mask = Image.new('L', (W, H), 0)
    ImageDraw.Draw(fill_mask).polygon(pts + [(W, H), (0, H)], fill=255)
    fade = Image.new('L', (1, H))
    top = min(p[1] for p in pts)
    for y in range(H):
        fade.putpixel((0, y), int(max(0, min(1, 1 - (y - top) / (H - top))) * 95))
    fill = Image.new('RGBA', (W, H), FILL + (0,))
    from PIL import ImageChops
    fill.putalpha(ImageChops.multiply(fill_mask, fade.resize((W, H))))
    # glow, then the line, lighter toward the right (today)
    a = Image.new('L', (W, H), 0)
    ImageDraw.Draw(a).line(pts, fill=150, width=int(width * 3.4), joint='curve')
    glow = Image.new('RGBA', (W, H), LINE + (0,))
    glow.putalpha(a.filter(ImageFilter.GaussianBlur(width * 2.4)))
    line = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(line)
    for i in range(len(pts) - 1):
        t = i / (len(pts) - 1)
        c = tuple(int(LINE[k] + (LINE_END[k] - LINE[k]) * t) for k in range(3))
        d.line([pts[i], pts[i + 1]], fill=c + (240,), width=int(width))
    out = Image.alpha_composite(fill, glow)
    return Image.alpha_composite(out, line)


def ring_dot(W, H, x, y, r):
    layer = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    halo = Image.new('L', (W, H), 0)
    ImageDraw.Draw(halo).ellipse((x - r * 1.6, y - r * 1.6, x + r * 1.6, y + r * 1.6), fill=120)
    g = Image.new('RGBA', (W, H), LINE_END + (0,))
    g.putalpha(halo.filter(ImageFilter.GaussianBlur(r * .6)))
    layer = Image.alpha_composite(layer, g)
    d = ImageDraw.Draw(layer)
    d.ellipse((x - r, y - r, x + r, y + r), outline=(255, 255, 255, 235), width=max(3, int(r * .2)))
    d.ellipse((x - r * .45, y - r * .45, x + r * .45, y + r * .45), fill=LINE + (255,))
    return layer


def bubble(s, color):
    im = Image.new('RGBA', (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse((0, 0, s - 1, s - 1), fill=color + (150,))
    d.ellipse((s * .22, s * .16, s * .5, s * .38), fill=(255, 255, 255, 150))
    return im


def shadow_of(im, blur, alpha=70):
    a = im.split()[-1].point(lambda v: v * alpha // 255)
    sh = Image.new('RGBA', im.size, (30, 80, 60, 0))
    sh.putalpha(a)
    pad = blur * 3
    big = Image.new('RGBA', (im.width + pad * 2, im.height + pad * 2), (0, 0, 0, 0))
    big.alpha_composite(sh, (pad, pad))
    return big.filter(ImageFilter.GaussianBlur(blur)), pad


def icon_tile(path):
    # the artwork is a light rounded tile on black: keep only the tile
    src = Image.open(path).convert('RGB')
    m = src.convert('L').point(lambda v: 255 if v > 30 else 0).filter(ImageFilter.MinFilter(9))
    box = m.getbbox()
    out = src.crop(box).convert('RGBA')
    out.putalpha(m.crop(box).filter(ImageFilter.GaussianBlur(1.5)))
    return out


def place(canvas, im, cx, cy, blur):
    sh, pad = shadow_of(im, blur)
    canvas.alpha_composite(sh, (int(cx - im.width / 2 - pad), int(cy - im.height / 2 - pad + blur * .8)))
    canvas.alpha_composite(im, (int(cx - im.width / 2), int(cy - im.height / 2)))


def render(W, H, name, out=None):
    c = gradient(W, H)
    u = H  # unit: canvas height
    c = Image.alpha_composite(c, glow_blob(W, H, int(W * .56), int(H * .45), int(u * .42), (255, 244, 226), 200))
    c = Image.alpha_composite(c, glow_blob(W, H, int(W * .38), int(H * .5), int(u * .30), (200, 240, 215), 130))
    # the Dashboard's stock line along the bottom, today's point ringed near the right
    pts = stock_curve(W, H, H * .99, u * .17)
    c = Image.alpha_composite(c, stock_line(W, H, pts, max(6, int(u * .008))))
    tx, ty = pts[int(len(pts) * .86)]
    c = Image.alpha_composite(c, ring_dot(W, H, tx, ty, int(u * .016)))
    # the basket icon artwork (the app's icon), tilted, left of centre
    icon_s = int(u * .42)
    icon = icon_tile(ICON).resize((icon_s, icon_s), Image.LANCZOS).rotate(-8, resample=Image.BICUBIC, expand=True)
    place(c, icon, W * .5 - u * .42, H * .47, int(u * .025))
    # soft green bubbles
    for fx, fy, fs, col in [(-.06, .16, .07, (120, 214, 150)), (-.74, .26, .055, (150, 226, 175)),
                            (.76, .30, .06, (120, 214, 150)), (-.10, .80, .045, (170, 232, 190))]:
        place(c, bubble(int(u * fs), col), W * .5 + fx * u, H * fy, int(u * .008))
    # Eggi celebrating (official image), right of centre
    n_s = int(min(u * .62, 1254 * 1.25))
    eggi = Image.open(ART).convert('RGBA').resize((n_s, n_s), Image.LANCZOS)
    place(c, eggi, W * .5 + u * .30, H * .46, int(u * .02))
    out = out or OUT
    out.mkdir(parents=True, exist_ok=True)
    c.convert('RGB').save(out / f'{name}.png', optimize=True)
    print(name, W, H)


render(5244, 2950, 'header-5244x2950')
render(3840, 1646, 'search-results-3840x1646')
# Google Play: the feature graphic, and the 512 px store icon (the launcher icon's artwork)
PLAY = ROOT / 'store' / 'play'
render(1024, 500, 'feature-graphic-1024x500', PLAY)
Image.open(ROOT / 'assets' / 'icon' / 'app_icon.png').convert('RGB').resize((512, 512), Image.LANCZOS).save(
    PLAY / 'app-icon-512.png', optimize=True)
print('app-icon-512', 512, 512)
