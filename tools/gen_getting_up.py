"""Builds the rider's getting-up sheet from the crash sheet, and per-frame bag tops for the walnut.

Run from the repo root: python tools/gen_getting_up.py
Writes assets/delivery_man/44_getting_up.png: 184x100 cells like 41_hit_by_walnut_crash (ground row 95,
rider on the bike at x 0..96 at the start). It continues from the crash's last frame: he lies dazed,
springs back up the way he was thrown, flips upright in a puff of snow and lands standing beside the
upright bike, on the first frame of 26_getting_on_bicycle.
Also writes assets/delivery_man/24_walking.png, him walking empty-handed (the pizza delivered): the
upper body of 28_standing_idle on the legs of 23_walking_with_pizza_box, 48x64 cells like both.
And assets/delivery_man/bag_tops.json: for each sheet the walnut can ride on during the crash,
the top of the delivery bag per frame, in cell pixels (where the walnut's base sits).
"""
import json
import math
from pathlib import Path

from PIL import Image, ImageDraw

DIR = Path("assets/delivery_man")
CW, CH = 184, 100      # crash cell
DROP = 20              # crash cells sit 20 px lower than the 96x80 bike cells (ground row 95 vs 75)
BIKE_X = 66            # in the crash's last frames the fallen bike lies left of this, the rider right
SNOW = [(150, 165, 190), (200, 212, 228), (240, 244, 248)]  # puff outline, shade, light

crash = Image.open(DIR / "41_hit_by_walnut_crash.png").convert("RGBA")
mount = Image.open(DIR / "26_getting_on_bicycle.png").convert("RGBA")


def crash_cell(i):
    return crash.crop((i * CW, 0, i * CW + CW, CH))


def split(cell, keep_rider):
    """The rider (x >= BIKE_X) or the fallen bike (x < BIKE_X) of a late crash frame."""
    out = Image.new("RGBA", (CW, CH))
    box = (BIKE_X, 0, CW, CH) if keep_rider else (0, 0, BIKE_X, CH)
    out.paste(cell.crop(box), box[:2])
    return out


def airborne_rider(i):
    """Frame 22/23: the rider flies above the tumbling bike; keep what is above it."""
    cell = crash_cell(i)
    out = Image.new("RGBA", (CW, CH))
    out.paste(cell.crop((0, 0, CW, 58)), (0, 0))
    return out


def puff(size, seed):
    """A round cloud of snow, size 0..1."""
    layer = Image.new("RGBA", (CW, CH))
    if size <= 0:
        return layer
    d = ImageDraw.Draw(layer)
    cx, cy = 46, 80
    blobs = [(0, 0, 1.0), (-14, 4, 0.7), (14, 3, 0.75), (-7, -9, 0.65), (8, -10, 0.6), (-20, 10, 0.45), (21, 9, 0.5)]
    for k, (dx, dy, r) in enumerate(blobs):
        rad = 15 * r * size
        x = cx + dx * size + ((seed * 7 + k * 3) % 3 - 1)
        y = cy + dy * size
        for colour, inset in zip(SNOW, (0, 1.5, 3.5)):
            if rad - inset > 0:
                d.ellipse((x - rad + inset, y - rad + inset, x + rad - inset, y + rad - inset), fill=colour + (255,))
    return layer


# ------------------------------------------------------------------ the sheet

frames = []
lying = crash_cell(40)
fallen_bike = split(lying, False)
standing = Image.new("RGBA", (CW, CH))
standing.paste(mount.crop((0, 0, 96, 80)), (0, DROP))

for _ in range(10):  # dazed on the snow
    frames.append(lying)
for i in (28, 27, 26, 25, 24):  # springs back up the way he was thrown
    f = fallen_bike.copy()
    f.alpha_composite(split(crash_cell(i), True))
    frames.append(f)
flyer = airborne_rider(23)
f = fallen_bike.copy()
f.alpha_composite(flyer)
frames.append(f)

# flips upright on the way down to the bike: rotate the flying rider about its middle
fx0, fy0, fx1, fy1 = flyer.getbbox()
start = ((fx0 + fx1) / 2, (fy0 + fy1) / 2)
sx0, sy0, sx1, sy1 = standing.crop((0, 0, 44, CH)).getbbox()  # the rider stands left of the bike
end = ((sx0 + sx1) / 2, (sy0 + sy1) / 2)
turns = []
for k, angle in ((1, 30), (2, 60)):
    t = k / 3
    centre = (start[0] + (end[0] - start[0]) * t, start[1] + (end[1] - start[1]) * t - 6 * math.sin(math.pi * t))
    part = flyer.crop((fx0, fy0, fx1, fy1)).rotate(angle, resample=Image.NEAREST, expand=True)
    f = fallen_bike.copy()
    f.alpha_composite(part, (round(centre[0] - part.width / 2), round(centre[1] - part.height / 2)))
    f.alpha_composite(puff(0.45 * k, k))
    frames.append(f)
    turns.append((angle, centre))

for k, size in enumerate((1.0, 1.0, 0.85, 0.65, 0.4, 0.2)):  # lands by the upright bike as the puff clears
    f = standing.copy()
    f.alpha_composite(puff(size, k + 3))
    frames.append(f)
for _ in range(4):
    frames.append(standing)

sheet = Image.new("RGBA", (CW * len(frames), CH))
for i, f in enumerate(frames):
    sheet.paste(f, (i * CW, 0))
sheet.save(DIR / "44_getting_up.png")


# ------------------------------------------------------------------ bag tops

# the bag on 13_cycling_normal frame 0; its top-middle is where the walnut sits (BAG in street.gd)
TEMPLATE_BOX = (23, 28, 40, 47)
TOP_IN_TEMPLATE = (8, 2)
cycling = Image.open(DIR / "13_cycling_normal.png").convert("RGBA")
template = cycling.crop(TEMPLATE_BOX)
tw, th = template.size
tpix = template.load()
mask = [(x, y) for y in range(th) for x in range(tw) if tpix[x, y][3] > 0]


def cost(pix, w, h, ox, oy):
    total = 0
    for x, y in mask:
        px, py = ox + x, oy + y
        a = tpix[x, y]
        if 0 <= px < w and 0 <= py < h:
            b = pix[px, py]
            if b[3] == 0:
                total += 3 * 255
            else:
                total += abs(a[0] - b[0]) + abs(a[1] - b[1]) + abs(a[2] - b[2])
        else:
            total += 3 * 255
    return total


def find(cell, guess, reach):
    pix = cell.load()
    w, h = cell.size
    best = None
    step = 2 if reach > 8 else 1
    for oy in range(guess[1] - reach, guess[1] + reach + 1, step):
        for ox in range(guess[0] - reach, guess[0] + reach + 1, step):
            c = cost(pix, w, h, ox, oy)
            if best is None or c < best[0]:
                best = (c, ox, oy)
    if step == 2:
        return find(cell, (best[1], best[2]), 1)
    return best[1], best[2]


def track(image, cw, ch, start, frames_to_skip=()):
    """Top of the bag in each cell of a sheet, following it from `start` (template top-left)."""
    points = []
    guess = start
    for i in range(image.width // cw):
        cell = image.crop((i * cw, 0, i * cw + cw, ch))
        if i not in frames_to_skip:
            guess = find(cell, guess, 16)
        points.append([guess[0] + TOP_IN_TEMPLATE[0], guess[1] + TOP_IN_TEMPLATE[1]])
    return points


tops = {}
crash_start = (TEMPLATE_BOX[0], TEMPLATE_BOX[1] + DROP)
tops["41_hit_by_walnut_crash"] = track(crash, CW, CH, crash_start)
lying_top = tops["41_hit_by_walnut_crash"][-1]
getup = track(sheet, CW, CH, (lying_top[0] - TOP_IN_TEMPLATE[0], lying_top[1] - TOP_IN_TEMPLATE[1]),
              frames_to_skip=(16, 17))
# the two flipping frames: the bag top turns with the rider
air = getup[15]
for (angle, centre), i in zip(turns, (16, 17)):
    a = math.radians(-angle)  # PIL turns counter-clockwise; y points down
    dx, dy = air[0] - start[0], air[1] - start[1]
    getup[i] = [round(centre[0] + dx * math.cos(a) - dy * math.sin(a)), round(centre[1] + dx * math.sin(a) + dy * math.cos(a))]
# the standing frames: search the whole left half once, then follow
stand_top = find(standing, (14, 40), 14)
for i in range(18, len(getup)):
    getup[i] = [stand_top[0] + TOP_IN_TEMPLATE[0], stand_top[1] + TOP_IN_TEMPLATE[1]]
tops["44_getting_up"] = getup
for key in ("26_getting_on_bicycle", "19_looking_back_after_peck", "21_resuming_cycling"):
    image = Image.open(DIR / f"{key}.png").convert("RGBA")
    first = (stand_top[0], stand_top[1] - DROP) if key.startswith("26") else TEMPLATE_BOX[:2]
    tops[key] = track(image, 96, 80, first)

(DIR / "bag_tops.json").write_text(json.dumps(tops, separators=(",", ":")))
print(len(frames), "frames;", {k: (v[0], v[-1]) for k, v in tops.items()})


# ------------------------------------------------------------------ walking without the pizza box

WAIST = 36  # rows above: idle torso, arms down; rows below: the walk's legs
walk = Image.open(DIR / "23_walking_with_pizza_box.png").convert("RGBA")
idle = Image.open(DIR / "28_standing_idle.png").convert("RGBA").crop((0, 0, 48, WAIST))
empty = Image.new("RGBA", walk.size)
for i in range(walk.width // 48):
    empty.paste(idle, (i * 48, 0))
    empty.paste(walk.crop((i * 48, WAIST, i * 48 + 48, 64)), (i * 48, WAIST))
empty.save(DIR / "24_walking.png")
