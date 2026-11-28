"""Builds pigeon_perched_idle_walnut.png: the pigeon perched with the walnut held in its beak.

It keeps to the side view of pigeon_perched_idle's first frame (that sheet's last two frames turn
the head to the camera, which looks wrong with the walnut in its beak) and makes a calm loop out of
it: the body sinks a pixel over its legs and rises again, and it blinks once per loop.
The nut is the 4x4 one pigeon_carry_walnut draws, placed just past the beak tip of each frame, as
the carry sheet places it, so it moves with the head.
Run from the repository root: python tools/gen_pigeon_perched_walnut.py
"""
from PIL import Image

DIR = "assets/consequences/"
CELL = 32
NUT = (25, 15, 29, 19)  # the nut in pigeon_carry_walnut frame 0 (x0, y0, x1, y1), right of the beak tip at (24, 15)
LEGS = 26               # rows from here down are the legs and feet, which stay put
EYE = (21, 11)          # the orange eye in the side view
LID = (73, 76, 114, 255)
# 12 frames at 6 fps (street.gd plays it at 6): (sink in pixels, blink)
LOOP = [(0, False)] * 3 + [(1, False)] * 3 + [(0, False)] * 3 + [(1, False)] * 2 + [(1, True)]

carry = Image.open(DIR + "pigeon_carry_walnut.png").convert("RGBA")
nut = carry.crop(NUT)
nut_px = nut.load()
for y in range(nut.height):  # keep only the nut's browns, not the beak pixels inside the box
    for x in range(nut.width):
        r, g, b, a = nut_px[x, y]
        if not r > b:  # the nut's browns and its plum outline; the beak's blues have b > r
            nut_px[x, y] = (0, 0, 0, 0)

side = Image.open(DIR + "pigeon_perched_idle.png").convert("RGBA").crop((0, 0, CELL, CELL))
legs = side.crop((0, LEGS, CELL, CELL))
body = side.crop((0, 0, CELL, LEGS))

out = Image.new("RGBA", (CELL * len(LOOP), CELL))
for f, (sink, blink) in enumerate(LOOP):
    cell = Image.new("RGBA", (CELL, CELL))
    cell.alpha_composite(legs, (0, LEGS))
    cell.alpha_composite(body, (0, sink))  # the body sits over the tops of its legs as it sinks
    px = cell.load()
    if blink:
        px[EYE[0], EYE[1] + sink] = LID
    # the beak tip: the head's rightmost pixel, the lowest one where several share that column
    tip = max(((x, y) for y in range(6, 13 + sink) for x in range(CELL) if px[x, y][3]), key=lambda p: (p[0], p[1]))
    cell.alpha_composite(nut, (tip[0], tip[1] - 1))  # the nut's left edge on the tip, as in the carry sheet
    out.alpha_composite(cell, (f * CELL, 0))
out.save(DIR + "pigeon_perched_idle_walnut.png")
print("wrote", DIR + "pigeon_perched_idle_walnut.png", len(LOOP), "frames")
