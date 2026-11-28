"""Generates the balloon-chasing dog in the palette of assets/city/details (cream terrier, red scarf).

Run from the repo root: python tools/gen_dog_art.py
Writes assets/city/details/{dog_sit.png, dog_look.png, dog_run.png}: 40x32 cells, facing right,
paws on the bottom row. street.tscn shows them at 0.75 scale, a little bigger than the crow.
"""
import math
from pathlib import Path

from PIL import Image

OUT = Path("assets/city/details")
W, H = 40, 32

INK = (43, 42, 54)
LINE = (74, 53, 64)
EAR = (54, 53, 69)
EAR_HI = (74, 53, 64)
SHADE = (105, 83, 77)  # brown coat so the dog stands out against the snow
FUR = (128, 99, 79)
FUR_HI = (158, 123, 96)
MUZZLE = (217, 196, 170)
SCARF_DK = (130, 72, 63)
SCARF = (177, 78, 69)
SCARF_HI = (232, 87, 78)
FAR = (90, 69, 64)  # legs on the far side


class Cell:
    def __init__(self):
        self.px = {}

    def put(self, x, y, c):
        x, y = round(x), round(y)
        if 0 <= x < W and 0 <= y < H:
            self.px[(x, y)] = c

    def disc(self, cx, cy, rx, ry, c, lit=None, dark=None):
        for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
            for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
                d = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2
                if d <= 1.0:
                    tone = c
                    if lit and y < cy - ry * 0.35 and d < 0.75:
                        tone = lit
                    elif dark and y > cy + ry * 0.45:
                        tone = dark
                    self.put(x, y, tone)

    def line(self, x0, y0, x1, y1, c, thick=2):
        steps = int(max(abs(x1 - x0), abs(y1 - y0)) * 2) + 1
        for i in range(steps + 1):
            t = i / steps
            x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
            for dx in range(thick):
                self.put(x + dx - (thick - 1) / 2, y, c)

    def leg(self, hip, angle, length, c, knee=0.0):
        """A leg hanging from `hip`, swung by `angle` (radians, + is forwards), with a paw."""
        kx = hip[0] + math.sin(angle) * length * 0.55
        ky = hip[1] + math.cos(angle) * length * 0.55
        bend = angle + knee
        fx = kx + math.sin(bend) * length * 0.45
        fy = min(H - 1, ky + math.cos(bend) * length * 0.45)
        self.line(hip[0], hip[1], kx, ky, c)
        self.line(kx, ky, fx, fy, c)
        self.put(fx + 1, fy, c)

    def image(self):
        img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        for (x, y), c in self.px.items():
            img.putpixel((x, y), c + (255,))
        # one-pixel outline, ink below and behind, softer brown above
        for y in range(H):
            for x in range(W):
                if (x, y) in self.px:
                    continue
                near = [(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
                if any(p in self.px for p in near):
                    under = (x, y - 1) in self.px
                    img.putpixel((x, y), (INK if under else LINE) + (255,))
        return img


def head(cell, cx, cy, look_up=False, ear_flap=0):
    cell.disc(cx, cy, 4.2, 3.8, FUR, FUR_HI, SHADE)
    if look_up:  # snout points up and forwards at the balloon
        cell.disc(cx + 3.2, cy - 2.6, 2.4, 1.8, MUZZLE)
        cell.put(cx + 5, cy - 4, INK)
        cell.put(cx + 1, cy - 2, INK)
        cell.put(cx + 1, cy - 3, INK)
        cell.put(cx + 3, cy, LINE)
    else:
        cell.disc(cx + 4.0, cy + 1.0, 2.6, 1.8, MUZZLE)
        cell.put(cx + 6, cy, INK)
        cell.put(cx + 6, cy + 1, INK)
        cell.put(cx + 1, cy - 1, INK)
        cell.put(cx + 1, cy - 2, INK)
        cell.put(cx + 4, cy + 3, LINE)
    # floppy ear at the back of the head, flapping when the dog runs
    for i in range(5):
        cell.line(cx - 2 - i * 0.2, cy - 3 + i, cx - 1 - i * 0.2 - ear_flap * i * 0.25, cy - 3 + i, EAR if i > 1 else EAR_HI, 1)
    cell.line(cx - 2, cy - 4, cx, cy - 4, EAR, 1)


def scarf(cell, x, y, flutter):
    for i in range(4):
        cell.line(x - 1, y + i, x + 2, y + i, SCARF_HI if i == 0 else (SCARF if i < 3 else SCARF_DK), 1)
    # loose end trailing behind
    for i in range(5):
        tone = SCARF if i < 3 else SCARF_DK
        cell.put(x - 2 - i, y + 2 + flutter * (i % 2) + i * 0.3, tone)
        cell.put(x - 2 - i, y + 3 + flutter * (i % 2) + i * 0.3, SCARF_DK)


def tail(cell, base, wag):
    tip = (base[0] - 3 + wag, base[1] - 6)
    mid = (base[0] - 2 + wag * 0.4, base[1] - 3)
    cell.line(base[0], base[1], mid[0], mid[1], FUR)
    cell.line(mid[0], mid[1], tip[0], tip[1], FUR_HI)


def sitting(wag, look_up):
    c = Cell()
    tail(c, (13, 25), wag)
    c.leg((20, 22), 0.0, 9, FAR)                       # far front leg
    c.disc(16, 25, 6.0, 5.5, FUR, FUR_HI, SHADE)        # haunch
    c.disc(21, 20, 5.0, 6.0, FUR, FUR_HI, SHADE)        # chest
    c.disc(22, 22, 2.4, 3.2, MUZZLE)                    # pale bib
    c.line(12, 30, 18, 30, SHADE)                       # back paw tucked under
    c.leg((23, 22), 0.0, 9, FUR)                       # near front leg
    hx, hy = (25, 11) if look_up else (25, 12)
    head(c, hx, hy, look_up)
    scarf(c, 22, 15, 0)
    return c.image()


def running(phase):
    """One trot frame; `phase` 0..1 around the stride. Diagonal legs move together."""
    a = phase * math.tau
    bob = round(-abs(math.sin(a)) * 1.5) + 1
    s = math.sin(a) * 0.5
    c = Cell()
    body_y = 19 + bob
    tail(c, (9, body_y - 2), math.sin(a * 2) * 2.5)
    c.leg((12, body_y + 2), s, 11, FAR, knee=0.4)        # far back, with the near front
    c.leg((26, body_y + 2), -s, 10, FAR, knee=-0.3)      # far front, with the near back
    c.disc(18, body_y, 9.0, 4.6, FUR, FUR_HI, SHADE)
    c.disc(24, body_y + 1, 2.6, 2.6, MUZZLE)             # bib
    c.leg((11, body_y + 2), -s, 11, FUR, knee=0.4)       # near back
    c.leg((27, body_y + 2), s, 10, FUR, knee=-0.3)       # near front
    head(c, 30, body_y - 6, look_up=True, ear_flap=round(math.sin(a * 2) * 1.5))
    scarf(c, 26, body_y - 4, round(math.sin(a * 2)))
    return c.image()


def sheet(frames, name):
    img = Image.new("RGBA", (W * len(frames), H), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        img.alpha_composite(f, (i * W, 0))
    img.save(OUT / name)


if __name__ == "__main__":
    sheet([sitting(-1, False), sitting(3, False)], "dog_sit.png")
    sheet([sitting(-1, True), sitting(3, True)], "dog_look.png")
    sheet([running(i / 6) for i in range(6)], "dog_run.png")
