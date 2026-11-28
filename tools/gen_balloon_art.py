"""Generates the single red balloon the crow tugs off the cart, in the colours of balloons_bunch.png.

Run from the repo root: python tools/gen_balloon_art.py
Writes assets/city/destiny/balloon_single.png (16x40): balloon on top, knot, string hanging below.
street.tscn shows it at half scale; the sprite is centred, so the balloon sits above the node.
"""
import math
from pathlib import Path

from PIL import Image

OUT = Path("assets/city/destiny/balloon_single.png")
W, H = 16, 40

INK = (122, 38, 69)
DARK = (168, 50, 74)
RED = (217, 71, 91)
SHINE = (242, 140, 177)
GLINT = (255, 236, 240)
STRING = (160, 138, 120)


def draw():
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    cx, cy, rx, ry = 7.5, 8.5, 6.2, 7.6
    body = set()
    for y in range(H):
        for x in range(W):
            # egg shape: a little narrower towards the knot
            k = ry * (1.0 + 0.08 * (y - cy) / ry)
            if ((x - cx) / (rx * (1.0 - 0.12 * max(0.0, (y - cy) / ry)))) ** 2 + ((y - cy) / k) ** 2 <= 1.0:
                body.add((x, y))
    for x, y in body:
        lx, ly = (x - cx) / rx, (y - cy) / ry
        light = -0.6 * lx - 0.8 * ly  # lit from the upper left
        c = SHINE if light > 0.75 else RED if light > -0.35 else DARK
        img.putpixel((x, y), c + (255,))
    for x, y in body:
        if any((x + dx, y + dy) not in body for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            img.putpixel((x, y), INK + (255,))
    for p in ((4, 4), (5, 4), (4, 5)):
        img.putpixel(p, GLINT + (255,))
    bottom = max(y for _, y in body)
    knot = round(cx)
    img.putpixel((knot, bottom + 1), DARK + (255,))
    for x in (knot - 1, knot, knot + 1):
        img.putpixel((x, bottom + 2), INK + (255,))
    for y in range(bottom + 3, H):
        x = knot + round(math.sin((y - bottom) * 0.45) * 1.2)
        img.putpixel((x, y), STRING + (255,))
    return img


if __name__ == "__main__":
    draw().save(OUT)
