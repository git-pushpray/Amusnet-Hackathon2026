"""The rider's bag, frame by frame: where its top is and which pixels are its inside, for the walnut and
pizza box shown in it; plus his empty-handed walk.

Run from the repo root: python tools/gen_getting_up.py  (a few minutes)
For every rider sheet the walnut can ride in (the bike sheets, the consequence bike sheets and the crash
sheets) it writes:
- assets/delivery_man/bag_masks/<sheet>.png, the same size as the sheet: white on the bag's inside (its red
  panel within the stitching), clear elsewhere, never on his body. The game paints it dark and shows the
  walnut and the pizza box in it.
- an entry in assets/delivery_man/bag_tops.json: per frame [top x, top y, x0, y0, x1, y1, back], the bag's
  top-middle and its inside's bounds in cell pixels, and back = 1 when the bag's back wall (against him) is
  its right side, -1 when its left. x0 is -1 when the frame shows no inside.
The bag is found by matching it, as seen from each side and from the front, near where it was in the frame
before; its inside by filling its red panel, fenced by the white stitching that runs just inside its edge.
Also writes assets/delivery_man/pizza_box_leaning.png and walnut_in_bag.png, drawn inside the bag at the
rider's scale, and assets/delivery_man/24_walking.png, him walking empty-handed (the pizza delivered): the
upper body of 28_standing_idle on the legs of 23_walking_with_pizza_box, 48x64 cells like both.
"""
import json
from pathlib import Path

from PIL import Image, ImageOps

DIR = Path("assets/delivery_man")
DROP = 20         # 184x100 crash cells sit 20 px lower than the 96x80 bike cells (ground row 95 vs 75)
MISS = 100        # mean colour distance above which a match is a guess (the bag is hidden behind him)
CONSEQUENCE_BIKES = ("rider_ring_bell", "rider_pizza_box_falls", "rider_buy_balloon", "rider_pedal_hard", "rider_cycling_with_balloon")


def load(name):
    return Image.open(DIR / f"{name}.png").convert("RGBA")


# ------------------------------------------------------------------ the bag's top

# the bag on 13_cycling_normal frame 0, side on; and on 44_getting_up_after_crash frame 20, three-quarter
side = load("13_cycling_normal").crop((23, 28, 40, 47))
front = load("44_getting_up_after_crash").crop((20 * 184 + 100, 46, 20 * 184 + 111, 65))
TEMPLATES = []
for image, top in ((side, (8, 2)), (ImageOps.mirror(side), (side.width - 9, 2)),
                   (front, (5, 1)), (ImageOps.mirror(front), (front.width - 6, 1))):
    p = image.load()
    TEMPLATES.append(([(x, y, p[x, y][:3]) for y in range(image.height) for x in range(image.width) if p[x, y][3]], top))


def cost(px, w, h, mask, ox, oy):
    total = 0
    for x, y, a in mask:
        X, Y = ox + x, oy + y
        if 0 <= X < w and 0 <= Y < h and px[X, Y][3]:
            b = px[X, Y]
            total += abs(a[0] - b[0]) + abs(a[1] - b[1]) + abs(a[2] - b[2])
        else:
            total += 300
    return total / len(mask)


def find(cell, near, reach):
    """(cost, top x, top y) of the best bag match whose top is within `reach` of `near`."""
    px = cell.load()
    w, h = cell.size
    best = None
    for mask, top in TEMPLATES:
        for ty in range(near[1] - reach, near[1] + reach + 1):
            for tx in range(near[0] - reach, near[0] + reach + 1):
                c = cost(px, w, h, mask, tx - top[0], ty - top[1])
                if best is None or c < best[0]:
                    best = (c, tx, ty)
    return best


def track(sheet, cw, ch, start, reach):
    """Bag top per frame, following it from `start`; guesses are filled in from the frames around them."""
    found = []
    near = start
    for i in range(sheet.width // cw):
        c, x, y = find(sheet.crop((i * cw, 0, i * cw + cw, ch)), near, reach)
        found.append((c, x, y))
        near = (x, y)
    good = [i for i, f in enumerate(found) if f[0] <= MISS] or list(range(len(found)))
    points = []
    for i, (c, x, y) in enumerate(found):
        if c > MISS:
            before = max((g for g in good if g < i), default=None)
            after = min((g for g in good if g > i), default=None)
            a, b = found[before if before is not None else after], found[after if after is not None else before]
            k = 0.5 if before is None or after is None else (i - before) / (after - before)
            x, y = round(a[1] + (b[1] - a[1]) * k), round(a[2] + (b[2] - a[2]) * k)
        points.append([x, y])
    return points


# ------------------------------------------------------------------ the bag's inside

def is_stitch(p):
    return p[3] > 128 and min(p[:3]) > 200 and max(p[:3]) - min(p[:3]) < 60


def is_panel(p):
    """The bag's red panel: not its dark edge or strap, not stitching or the scarf."""
    r, g, b, a = p
    if a < 128 or 0.299 * r + 0.587 * g + 0.114 * b < 52 or min(r, g, b) > 200 or (min(r, g, b) > 170 and r - b < 70):
        return False
    return r > g + 45 and r > b + 45


def inside(cell, top):
    """The bag's inside below `top`: its red panel within the box its stitching spans."""
    w, h = cell.size
    px = cell.load()
    sx, sy = top[0], top[1] + 4
    stitches = [(x, y) for y in range(max(0, sy - 6), min(h, sy + 26))
                for x in range(max(0, sx - 16), min(w, sx + 17)) if is_stitch(px[x, y])]
    if len(stitches) < 3:
        return set()
    x0, x1 = min(p[0] for p in stitches) - 1, max(p[0] for p in stitches) + 1
    y0, y1 = min(p[1] for p in stitches) - 1, max(p[1] for p in stitches) + 1
    seed = next(((sx + dx, sy + dy) for dy in range(6) for dx in (0, -1, 1, -2, 2)
                 if x0 <= sx + dx <= x1 and y0 <= sy + dy <= y1 and 0 <= sx + dx < w and 0 <= sy + dy < h
                 and is_panel(px[sx + dx, sy + dy])), None)
    if seed is None:
        return set()
    seen = {seed}
    stack = [seed]
    while stack:
        x, y = stack.pop()
        for n in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if n not in seen and x0 <= n[0] <= x1 and y0 <= n[1] <= y1 and 0 <= n[0] < w and 0 <= n[1] < h and is_panel(px[n]):
                seen.add(n)
                stack.append(n)
    return seen if len(seen) >= 12 else set()


def back_side(cell, region):
    """1 when his body is against the inside's right side, -1 when its left: count his pixels beside it."""
    px = cell.load()
    w = cell.size[0]
    rows = {}
    for x, y in region:
        lo, hi = rows.get(y, (x, x))
        rows[y] = (min(lo, x), max(hi, x))
    left = right = 0
    for y, (lo, hi) in rows.items():
        right += sum(px[x, y][3] > 128 and not is_stitch(px[x, y]) for x in range(hi + 2, min(w, hi + 6)))
        left += sum(px[x, y][3] > 128 and not is_stitch(px[x, y]) for x in range(max(0, lo - 5), lo - 1))
    return 1 if right >= left else -1


def masks(name, sheet, cw, ch, tops):
    """The sheet's mask image and per-frame data; a frame whose inside is not found borrows the frame before's."""
    mask = Image.new("RGBA", sheet.size)
    data = []
    last = None
    for i, top in enumerate(tops):
        cell = sheet.crop((i * cw, 0, i * cw + cw, ch))
        region = inside(cell, top)
        if not region and last:  # the frame before's, moved with the bag, kept to the panel
            ltop, lregion = last
            dx, dy = top[0] - ltop[0], top[1] - ltop[1]
            px = cell.load()
            region = {(x + dx, y + dy) for x, y in lregion
                      if 0 <= x + dx < cw and 0 <= y + dy < ch and is_panel(px[x + dx, y + dy])}
        if region:
            last = (top, region)
            for x, y in region:
                mask.putpixel((i * cw + x, y), (255, 255, 255, 255))
            xs, ys = [p[0] for p in region], [p[1] for p in region]
            data.append([top[0], top[1], min(xs), min(ys), max(xs), max(ys), back_side(cell, region)])
        else:
            data.append([top[0], top[1], -1, -1, -1, -1, 1])
    (DIR / "bag_masks").mkdir(exist_ok=True)
    mask.save(DIR / "bag_masks" / f"{name}.png")
    return data


bag = {}
near = (31, 30 + DROP)  # BAG in street.gd, on the crash sheet's first frame
for name in ("41_hit_by_walnut_crash", "44_getting_up_after_crash", "45_lifting_bike_back_up"):
    sheet = load(name)
    tops = track(sheet, 184, 100, near, 18)
    bag[name] = masks(name, sheet, 184, 100, tops)
    near = tuple(tops[-1])
manifest = json.loads((DIR / "manifest.json").read_text())
bikes = [(k, DIR / f"{k}.png") for k, a in manifest.items() if a["frame_w"] == 96]
bikes += [(k, Path("assets/consequences") / f"{k}.png") for k in CONSEQUENCE_BIKES]
for name, path in bikes:
    sheet = Image.open(path).convert("RGBA")
    first = find(sheet.crop((0, 0, 96, 80)), (31, 30), 14)  # each bike sheet starts near the riding pose
    tops = track(sheet, 96, 80, (first[1], first[2]), 8)
    bag[name] = masks(name, sheet, 96, 80, tops)
(DIR / "bag_tops.json").write_text(json.dumps(bag, separators=(",", ":")))
print({k: sum(f[2] >= 0 for f in v) * 100 // len(v) for k, v in bag.items()}, "% of frames with an inside")


# ------------------------------------------------------------------ walking without the pizza box

WAIST = 36  # rows above: idle torso, arms down; rows below: the walk's legs
walk = load("23_walking_with_pizza_box")
idle = load("28_standing_idle").crop((0, 0, 48, WAIST))
empty = Image.new("RGBA", walk.size)
for i in range(walk.width // 48):
    empty.paste(idle, (i * 48, 0))
    empty.paste(walk.crop((i * 48, WAIST, i * 48 + 48, 64)), (i * 48, WAIST))
empty.save(DIR / "24_walking.png")


# ------------------------------------------------------------------ what is drawn inside the bag

def leaning_box(w=8, h=14):
    """The pizza box on end, leaning back against the bag's back wall (its right side here; the game mirrors
    it): red with yellow stripes and a dark edge, foot towards the middle of the bag's floor."""
    edge, red, stripe = (84, 18, 24, 255), (176, 34, 44, 255), (232, 182, 64, 255)
    img = Image.new("RGBA", (w, h))
    for y in range(h):
        cx = round(w - 3 - (w - 5) * y / (h - 1))  # top against the wall, foot further out
        for x in range(cx - 2, cx + 3):
            if not 0 <= x < w:
                continue
            outer = x in (cx - 2, cx + 2) or y in (0, h - 1)
            img.putpixel((x, y), edge if outer else stripe if (x + y) % 4 == 0 else red)
    return img


leaning_box().save(DIR / "pizza_box_leaning.png")
# the walnut sitting on the bag, at its size beside the rider (0.25 against his 0.78)
nut = Image.open("assets/walnut/08_sitting_on_delivery_bag.png").convert("RGBA")
nut = nut.crop(nut.getbbox())
nut.resize((round(nut.width * 0.25 / 0.78) + 1, round(nut.height * 0.25 / 0.78) + 1), Image.BOX).save(DIR / "walnut_in_bag.png")
