"""Draws the home screen icons (iPhone / web app) from the same flame as the Android icon."""
import math, pathlib
from PIL import Image, ImageDraw, ImageFilter

out = pathlib.Path(__file__).resolve().parents[2] / 'icons'
out.mkdir(exist_ok=True)
S = 1024            # drawing size; shrunk at the end for smooth edges
V0, V = 20, 68      # part of the 108-unit Android viewbox that fills the icon

def P(x, y): return ((x - V0) / V * S, (y - V0 + 2) / V * S)

def bez(p0, p1, p2, p3, n=40):
    return [tuple((1-t)**3*a + 3*(1-t)**2*t*b + 3*(1-t)*t*t*c + t**3*d for a, b, c, d in zip(p0, p1, p2, p3))
            for t in (i / n for i in range(1, n + 1))]

def flame(top, c1, c2, right, r):
    """Teardrop: curve from the tip to the right side, half circle underneath, curve back to the tip."""
    cx, cy = (top[0], right[1])
    left = (2 * cx - right[0], right[1])
    pts = [top] + bez(top, c1, c2, right)
    pts += [(cx + r * math.cos(a), cy + r * math.sin(a)) for a in (math.pi * i / 40 for i in range(1, 40))]
    pts += bez(left, (2*cx - c2[0], c2[1]), (2*cx - c1[0], c1[1]), top)
    return [P(*p) for p in pts]

def icon(bg, name):
    im = Image.new('RGB', (S, S), bg)
    glow = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    g = ImageDraw.Draw(glow)
    (x0, y0), (x1, y1) = P(54 - 30, 58 - 30), P(54 + 30, 58 + 30)
    g.ellipse([x0, y0, x1, y1], fill=(255, 138, 92, 90))
    im.paste(glow.filter(ImageFilter.GaussianBlur(S / 25)), (0, 0), glow.filter(ImageFilter.GaussianBlur(S / 25)))
    d = ImageDraw.Draw(im)
    d.polygon(flame((54, 24), (60, 34), (74, 44), (72, 60), 18), fill='#FF6A4D')
    d.polygon(flame((54, 38), (58, 45), (66, 52), (65, 62), 11), fill='#FFCF6E')
    d.polygon(flame((54, 50), (56, 54), (60, 58), (59.5, 64), 5.5), fill='#FFE9B0')
    for ex in (50.5, 57.5):
        (a, b), (c, e) = P(ex - 1.9, 62 - 2.8), P(ex + 1.9, 62 + 2.8)
        d.ellipse([a, b, c, e], fill='#3A1220')
    for size in (180, 192, 512, 1024):
        im.resize((size, size), Image.LANCZOS).save(out / f'{name}-{size}.png', optimize=True)

icon('#24153A', 'icon')
icon('#6B1420', 'admin')
# The iPhone app's icons (Xcode asset catalog) are the 1024 px ones
ios = out.parent / 'ios/Emberwick/Assets.xcassets'
for name, folder in (('icon', 'AppIcon'), ('admin', 'AdminIcon')):
    d = ios / f'{folder}.appiconset'
    d.mkdir(parents=True, exist_ok=True)
    (out / f'{name}-1024.png').replace(d / 'icon-1024.png')
    (d / 'Contents.json').write_text('{"images":[{"filename":"icon-1024.png","idiom":"universal","platform":"ios","size":"1024x1024"}],"info":{"author":"xcode","version":1}}\n')
(ios / 'Contents.json').write_text('{"info":{"author":"xcode","version":1}}\n')
print('Icons written to', out)
