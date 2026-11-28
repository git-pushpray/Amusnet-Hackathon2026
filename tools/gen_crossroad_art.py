"""Generates the crossroad pixel art in the palette of assets/city/ground and the side-view bus.

Run from the repo root: python tools/gen_crossroad_art.py
Writes assets/city/crossroad/{cross_road.png, bus_front.png, sewer_ledge.png}.
"""
import random
from pathlib import Path

from PIL import Image

OUT = Path("assets/city/crossroad")

INK = (43, 42, 54)
DARK = (54, 53, 69)
SLATE = (61, 74, 94)
GREY = (69, 67, 84)
ROAD = (87, 85, 104)
MID = (101, 101, 130)
LIFT = (110, 107, 133)
STEEL = (107, 127, 148)
ICE = (130, 150, 180)
PALE = (140, 136, 163)
SNOW1 = (170, 189, 213)
SNOW2 = (180, 197, 217)
SNOW3 = (200, 212, 224)
SNOW4 = (220, 229, 236)
WHITE = (243, 241, 232)
STONE = (160, 138, 120)
CREAM = (191, 168, 142)
CREAM_HI = (217, 196, 170)
WARM = (255, 231, 182)
RUST = (158, 123, 96)

# world layout, shared with street.tscn: the image's top-left sits at (ORIGIN_X, HORIZON)
ORIGIN_X = 1840
HORIZON = 150          # vanishing line
CREST = 176            # the road tops a rise here and drops away behind it; street.gd uses the same line
CURB_Y = 200           # where the cross road meets the main sidewalk (top of the sidewalk band)
BAND_END = 232         # bottom of the sidewalk band, the main road starts below
GAP = (1936, 2208)     # cross road edges on the CURB_Y line; it keeps widening towards the camera
VP_X = (GAP[0] + GAP[1]) / 2


def px(img, x, y, c, a=255):
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), c + (a,))


def cross_road():
    rnd = random.Random(7)
    w, h = 2 * (int(VP_X) - ORIGIN_X), BAND_END - HORIZON
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    half_gap = (GAP[1] - GAP[0]) / 2
    for row in range(h):
        y = HORIZON + row
        k = (y - HORIZON) / (CURB_Y - HORIZON)            # 0 at the vanishing line, 1 at the curb
        road = half_gap * k
        walk = road * 0.28 if y < CURB_Y else 0.0          # below the curb the main sidewalk tiles show
        if y < CREST:
            continue
        for col in range(w):
            x = ORIGIN_X + col + 0.5
            u = (x - VP_X) / road if road > 0 else 9.0  # -1..1 across the road
            # the brow of the rise bows down at the sides; the top rows fade into the far town
            brow = CREST + 4.0 * min(abs(u), 1.4) ** 2
            if y < brow:
                continue
            a = int(255 * min(1.0, (y - brow + 1.0) / 3.0))
            if abs(u) <= 1.0:
                c = ROAD
                n = rnd.random()
                if n < 0.12:
                    c = MID
                elif n < 0.2:
                    c = GREY
                elif n < 0.24:
                    c = DARK
                # wheel tracks: two darker ruts in each lane
                for t in (-0.72, -0.3, 0.3, 0.72):
                    if abs(u - t) < 0.035:
                        c = GREY if n < 0.7 else SLATE
                # slush along the curbs and in the middle of the lanes
                if abs(u) > 0.9 or abs(abs(u) - 0.5) < 0.05 and n < 0.35:
                    c = SNOW2 if n < 0.5 else SNOW1
                if abs(u) > 0.96:
                    c = SNOW4
                # dashed centre line, dashes stretch towards the camera
                if abs(u) < 0.025 + 0.01 * k and y < CURB_Y and int(((y - HORIZON) ** 0.5) * 2.2) % 2 == 0:
                    c = WARM if n < 0.8 else CREAM_HI
                # zebra crossing in the sidewalk band, stripes running towards the vanishing point
                if y >= CURB_Y + 4 and y <= BAND_END - 4:
                    if int((u + 1.0) * 8.5) % 2 == 0 and abs(u) < 0.92:
                        c = WHITE if n < 0.75 else SNOW3
                    elif abs(u) < 0.92:
                        c = ROAD if n < 0.8 else DARK
                # snow catches the light along the brow, then the dusk haze
                if y - brow < 2.0:
                    c = SNOW3 if n < 0.6 else PALE
                elif y - brow < 7.0 and n < 0.3:
                    c = PALE
                px(img, col, row, c, a)
            elif walk > 0 and abs(u) <= 1.0 + walk / road:
                n = rnd.random()
                c = PALE if n < 0.5 else (SNOW2 if n < 0.8 else STONE)
                if abs(u) < 1.0 + 1.5 / road:
                    c = INK  # curb shadow
                elif abs(u) < 1.0 + 3.0 / road:
                    c = SNOW4
                elif abs(u) > 1.0 + walk / road - 2.0 / road:
                    c = SNOW3
                px(img, col, row, c, a)
    return img


def bus_front():
    """Front view, 64x72: snowy roof, lit destination sign, dark windscreen, headlights, bumper."""
    w, h = 64, 72
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))

    def rect(x0, y0, x1, y1, c):
        for y in range(y0, y1):
            for x in range(x0, x1):
                px(img, x, y, c)

    rect(5, 6, 59, 66, CREAM)            # body
    rect(5, 46, 59, 64, MID)             # lower skirt
    rect(5, 44, 59, 46, CREAM_HI)
    rect(6, 6, 9, 46, CREAM_HI)          # left light edge
    rect(55, 6, 58, 46, RUST)            # right shadow edge
    rect(4, 4, 60, 8, SNOW4)             # roof snow
    rect(6, 2, 58, 4, WHITE)
    for x in range(4, 60, 3):
        px(img, x, 8, SNOW3)
        if x % 2:
            px(img, x, 9, SNOW2)
    rect(16, 10, 48, 15, INK)            # destination sign
    rect(17, 11, 47, 14, WARM)
    for x in range(19, 45, 3):
        px(img, x, 12, RUST)
    rect(9, 17, 55, 38, INK)             # windscreen
    rect(10, 18, 54, 37, SLATE)
    rect(10, 18, 54, 21, STEEL)
    for i in range(12):                  # glare
        px(img, 14 + i, 30 - i, ICE)
        px(img, 15 + i, 30 - i, STEEL)
    rect(31, 18, 33, 37, INK)            # centre pillar
    rect(12, 32, 30, 36, DARK)           # dashboard
    rect(34, 32, 52, 36, DARK)
    px(img, 20, 31, WARM)                # driver's lamp
    rect(9, 38, 55, 40, INK)
    rect(1, 18, 5, 26, INK)              # mirrors
    rect(59, 18, 63, 26, INK)
    rect(2, 19, 4, 25, STEEL)
    rect(60, 19, 62, 25, STEEL)
    for cx in (13, 50):                  # headlights
        rect(cx - 4, 47, cx + 5, 54, INK)
        rect(cx - 3, 48, cx + 4, 53, WARM)
        rect(cx - 1, 49, cx + 2, 52, WHITE)
    rect(22, 49, 42, 52, DARK)           # grille
    for x in range(23, 42, 2):
        px(img, x, 50, GREY)
    rect(3, 56, 61, 61, INK)             # bumper
    rect(4, 57, 60, 59, GREY)
    rect(7, 61, 15, 70, INK)             # tyres under the bumper
    rect(49, 61, 57, 70, INK)
    rect(15, 61, 49, 64, DARK)
    for x in range(3, 61):               # outline
        px(img, x, 1, INK)
    for y in range(2, 62):
        px(img, 3, y, INK) if y < 56 else None
        px(img, 60, y, INK) if y < 56 else None
    for x in range(5, 59, 2):            # slush splashed on the skirt
        if (x * 7) % 5 < 2:
            px(img, x, 63, SNOW2)
            px(img, x + 1, 62, SNOW1)
    return img


def sewer_ledge():
    """A wet brick ledge with a strip of dark water, seen only in the beam from the grate."""
    rnd = random.Random(3)
    w, h = 160, 40
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    for y in range(h):
        for x in range(w):
            if y < 4:
                c = SNOW1 if rnd.random() < 0.3 else STEEL      # wet top edge
            elif y < 22:
                brick = (x + (8 if (y - 4) // 6 % 2 else 0)) % 16
                c = DARK if brick == 0 or (y - 4) % 6 == 0 else (GREY if rnd.random() < 0.7 else ROAD)
            elif y < 24:
                c = INK
            else:
                n = rnd.random()
                c = SLATE if n < 0.6 else (DARK if n < 0.9 else STEEL)
                if (y - 24) % 5 == 0 and n < 0.4:
                    c = ICE                                      # ripples
            px(img, x, y, c)
    return img


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    cross_road().save(OUT / "cross_road.png")
    bus_front().save(OUT / "bus_front.png")
    sewer_ledge().save(OUT / "sewer_ledge.png")
    print("written to", OUT)
