#!/usr/bin/env python3
"""Generate the flat window themes in MobAtlas/Art/Themes/<id>/.

Each theme gets Panel.tga (dialogs), Book.tga (the 880x660 two-pane atlas),
Button.tga and ButtonDown.tga. Run from the repository root with Pillow installed:
    python3 generate_themes.py
"""
from pathlib import Path
import random
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent / 'MobAtlas' / 'Art' / 'Themes'
# top colour, bottom colour, pane tint, accent, alpha
THEMES = {
    'clean':    ((22, 24, 29), (11, 12, 15), (255, 255, 255), (219, 176, 87), 232),
    'midnight': ((30, 27, 58), (12, 11, 28), (190, 180, 255), (168, 153, 255), 238),
    'forge':    ((34, 30, 28), (15, 13, 12), (255, 170, 110), (255, 133, 51), 240),
    'grove':    ((24, 36, 26), (10, 17, 12), (190, 235, 160), (158, 214, 107), 238),
    'frost':    ((22, 35, 48), (9, 15, 22), (170, 220, 255), (122, 204, 255), 238),
}


def gradient(w, h, top, bottom, alpha, grain=4, seed=7):
    rnd = random.Random(seed)
    im = Image.new('RGBA', (w, h))
    px = im.load()
    cx, cy = w / 2, h / 2
    for y in range(h):
        t = y / max(1, h - 1)
        base = [top[i] + (bottom[i] - top[i]) * t for i in range(3)]
        for x in range(w):
            dx, dy = (x - cx) / cx, (y - cy) / cy
            vignette = 1 - 0.18 * min(1, (dx * dx + dy * dy) / 2)
            n = rnd.uniform(-grain, grain)
            px[x, y] = tuple(max(0, min(255, int(c * vignette + n))) for c in base) + (alpha,)
    return im


def panel(theme):
    top, bottom, _, _, alpha = theme
    return gradient(256, 256, top, bottom, alpha)


def book(theme):
    top, bottom, tint, _, alpha = theme
    w, h = 880, 660
    im = gradient(w, h, bottom, bottom, min(255, alpha + 10), grain=3)
    overlay = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    for x in (12, 452):
        pane = gradient(416, 640, top, bottom, 255, grain=3, seed=x)
        im.paste(pane, (x, 10))
        draw.rectangle([x, 10, x + 415, 12 + 40], fill=tint + (10,))
    im = Image.alpha_composite(im, overlay)
    return im.resize((512, 512), Image.LANCZOS)


def button(theme, pressed=False):
    top, bottom, tint, accent, _ = theme
    w, h = 256, 64
    lift = 0 if pressed else 14
    a = tuple(min(255, c + lift + 10) for c in top)
    b = tuple(min(255, c + lift // 2) for c in bottom)
    if pressed:
        a, b = b, a
    im = gradient(w, h, a, b, 255, grain=2)
    draw = ImageDraw.Draw(im)
    border = tuple(int(c * 0.55) for c in accent) + (255,)
    draw.rectangle([0, 0, w - 1, h - 1], outline=(0, 0, 0, 255), width=2)
    draw.rectangle([2, 2, w - 3, h - 3], outline=border, width=2)
    if not pressed:
        draw.line([4, 4, w - 5, 4], fill=tint + (40,), width=2)
    return im


def save(im, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    im.save(path, compression=None)


def main():
    for name, theme in THEMES.items():
        folder = ROOT / name
        save(panel(theme), folder / 'Panel.tga')
        save(book(theme), folder / 'Book.tga')
        save(button(theme), folder / 'Button.tga')
        save(button(theme, True), folder / 'ButtonDown.tga')
        print('generated', name)


if __name__ == '__main__':
    main()
