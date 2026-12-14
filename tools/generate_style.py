#!/usr/bin/env python3
"""Generate MobAtlas's window style in MobAtlas/Art/Style/.

Dark slate glass with a warm gold accent, matching the clean look used by Quiet Blue.
Panel.tga (dialogs), Book.tga (the 880x660 two-pane atlas), Button.tga, ButtonDown.tga.
Run from the repository root with Pillow installed:  python3 tools/generate_style.py
"""
from pathlib import Path
import random
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent / 'MobAtlas' / 'Art' / 'Style'
TOP, BOTTOM = (31, 50, 74), (12, 19, 31)
GOLD = (236, 186, 90)
TEAL = (70, 190, 225)


def gradient(w, h, top, bottom, alpha, grain=3, seed=7, glow=None):
    rnd = random.Random(seed)
    im = Image.new('RGBA', (w, h))
    px = im.load()
    cx, cy = w / 2, h * 0.35
    for y in range(h):
        t = y / max(1, h - 1)
        base = [top[i] + (bottom[i] - top[i]) * t for i in range(3)]
        for x in range(w):
            dx, dy = (x - cx) / (w / 2), (y - cy) / h
            d2 = dx * dx + dy * dy
            vignette = 1 - 0.22 * min(1, d2)
            col = [c * vignette for c in base]
            if glow:  # soft coloured light from the top
                k = max(0, 1 - y / (h * 0.45)) ** 2 * 0.20
                col = [col[i] + (glow[i] - col[i]) * k for i in range(3)]
            n = rnd.uniform(-grain, grain)
            px[x, y] = tuple(max(0, min(255, int(c + n))) for c in col) + (alpha,)
    return im


def panel():
    return gradient(256, 256, TOP, BOTTOM, 244, glow=TEAL)


def book():
    w, h = 880, 660
    im = gradient(w, h, BOTTOM, (10, 12, 18), 250, grain=2)
    for x in (12, 452):
        pane = gradient(416, 640, TOP, BOTTOM, 255, grain=3, seed=x, glow=TEAL)
        d = ImageDraw.Draw(pane)
        d.line([0, 0, 415, 0], fill=GOLD + (150,), width=2)
        im.paste(pane, (x, 10))
    return im.resize((512, 512), Image.LANCZOS)


def button(pressed=False):
    w, h = 256, 64
    a, b = (66, 92, 128), (36, 54, 80)
    if pressed:
        a, b = (24, 34, 52), (44, 64, 92)
    im = gradient(w, h, a, b, 255, grain=1)
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, w - 1, h - 1], outline=(0, 0, 0, 255), width=2)
    d.rectangle([2, 2, w - 3, h - 3], outline=tuple(int(c * (0.75 if pressed else 0.6)) for c in GOLD) + (255,), width=2)
    if not pressed:
        d.line([4, 5, w - 5, 5], fill=(255, 255, 255, 34), width=2)
    return im


def main():
    ROOT.mkdir(parents=True, exist_ok=True)
    for name, im in (('Panel', panel()), ('Book', book()), ('Button', button()), ('ButtonDown', button(True))):
        im.save(ROOT / f'{name}.tga', compression=None)
        print('generated', name)


if __name__ == '__main__':
    main()
