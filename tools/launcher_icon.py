#!/usr/bin/env python3
"""Zipper Time's launcher icons and store covers: a zipper half open, orange where it is open.

As a module, this is the renderer garmin-graphics-generator draws the icons with (make icons):
the command writes resources-icon-<size>/, the fallback in resources/drawables/, the mapping in
monkey.jungle and docs/graphics.md's table. As a script, it does what that command does not:

  tools/launcher_icon.py cover     write the store covers, store/<edition>/graphics/
  tools/launcher_icon.py check     check every icon's and cover's pixels against this drawing

The drawing is the face's own zipper (design/DESIGN.md sections 2 and 5.2) with 11 squares: the
first five stand open, the sixth half open, the last five closed. Every edge is on a whole
pixel at every size, so nothing is resampled. Premium's cover is the same with a gold star.

Needs Pillow.
"""
import glob
import math
import os
import sys

from PIL import Image, ImageDraw

BLACK, ORANGE, GREY = (0, 0, 0), (0xFF, 0x92, 0x00), (0x7F, 0x7F, 0x7F)
ROWS = 11
SLIDER = 6      # as at second 6: the rows before SLIDER - 1 open, that one half open, lit to SLIDER
# Premium's mark on the store cover, the family's star, as fractions of the edge (Matrix Time,
# Heartrate Time): its radius, its inset from the corner, its inner radius, and the black disc
# behind it. Bottom right here, beside the closed half, where it covers no square.
STAR, STAR_RADIUS, STAR_INSET, STAR_INNER, STAR_DISC = (0xFF, 0xC4, 0x2E), 0.19, 0.04, 0.45, 1.12

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FALLBACK = os.path.join(ROOT, 'resources/drawables/launcher_icon.png')
# 500 x 500 is what the store asks for, at most 300 KB.
COVERS = {os.path.join(ROOT, 'store/lite/graphics/ZipperTimeCover.png'): False,
          os.path.join(ROOT, 'store/premium/graphics/ZipperTimePremiumCover.png'): True}
COVER_SIZE = 500
COVER_LIMIT = 300 * 1000


def render(size, star=False):
    """The icon, size pixels square."""
    image = Image.new('RGB', (size, size), BLACK)
    draw = ImageDraw.Draw(image)
    side = size // (ROWS + 1)
    top = (size - ROWS * side) // 2
    centre = size // 2
    for i in range(ROWS):
        out = side if i < SLIDER - 1 else side // 2 if i == SLIDER - 1 else 0
        x = centre - side - out if i % 2 == 0 else centre + out
        y = top + i * side
        draw.rectangle((x, y, x + side - 1, y + side - 1), fill=ORANGE if i <= SLIDER else GREY)
    if star:
        # Drawn at 8 times its size and averaged down by whole blocks, for its slanted edges.
        big = image.resize((size * 8, size * 8), Image.NEAREST)
        draw = ImageDraw.Draw(big)
        r = size * 8 * STAR_RADIUS
        cx, cy = size * 8 * (1 - STAR_INSET) - r, size * 8 * (1 - STAR_INSET) - r
        draw.ellipse((cx - r * STAR_DISC, cy - r * STAR_DISC, cx + r * STAR_DISC, cy + r * STAR_DISC), fill=BLACK)
        draw.polygon([(cx + (r if k % 2 == 0 else r * STAR_INNER) * math.sin(k * math.pi / 5),
                       cy - (r if k % 2 == 0 else r * STAR_INNER) * math.cos(k * math.pi / 5)) for k in range(10)], fill=STAR)
        image = big.reduce(8)
    return image


def check():
    fail = []

    def ok(cond, msg):
        print(f"  {'OK  ' if cond else 'FAIL'}  {msg}")
        if not cond:
            fail.append(msg)

    def same(path, star=False):
        if not os.path.exists(path):
            return False
        with Image.open(path) as image:
            return image.size[0] == image.size[1] and image.convert('RGB').tobytes() == render(image.size[0], star).tobytes()

    icons = sorted(glob.glob(os.path.join(ROOT, 'resources-icon-*', 'drawables', 'launcher_icon.png')))
    ok(icons, "resources-icon-*/ must hold icons")
    for path in icons + [FALLBACK]:
        ok(same(path), f"{os.path.relpath(path, ROOT)} must be what the renderer draws; else run make icons")
    for path, star in COVERS.items():
        ok(same(path, star) and os.path.getsize(path) < COVER_LIMIT and Image.open(path).size == (COVER_SIZE, COVER_SIZE),
           f"{os.path.relpath(path, ROOT)} must be what the renderer draws, {COVER_SIZE} px, under {COVER_LIMIT // 1000} KB")
    print(f"\n{'ALL CONSISTENT' if not fail else f'{len(fail)} PROBLEM(S)'}\n")
    return 1 if fail else 0


if __name__ == '__main__':
    if sys.argv[1:] == ['cover']:
        for path, star in COVERS.items():
            os.makedirs(os.path.dirname(path), exist_ok=True)
            render(COVER_SIZE, star).save(path, optimize=True)
            print(f"Wrote {os.path.relpath(path, ROOT)}.")
    elif sys.argv[1:] == ['check']:
        sys.exit(check())
    else:
        sys.exit(__doc__)
