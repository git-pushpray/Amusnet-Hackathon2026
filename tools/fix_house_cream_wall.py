"""Puts back the cream plaster wall that was keyed out of house_cream.png and house_cream_unlit.png.

The wall's cream was cut out with the background when the building was cut from the map, so the
back row and sky showed through it in game. This copies each missing pixel from the PixelLab map's
building layer (10_buildings.png, which matches the sprite pixel for pixel) wherever the hole lies
inside the house's own outline in that row, so nothing of the neighbouring buildings comes along.
Run from the repository root: python tools/fix_house_cream_wall.py
"""
import json

from PIL import Image

DIR = "assets/city/buildings/house_cream/"
layout = json.load(open("assets/city/winter_city/level_layout.json"))
spot = next(b for b in layout["buildings"] if b["id"] == "house_cream")
layer = Image.open("assets/city/winter_city/ordinary/10_buildings.png").convert("RGBA")

for name in ("house_cream", "house_cream_unlit"):
    sprite = Image.open(DIR + name + ".png").convert("RGBA")
    w, h = sprite.size
    src = layer.crop((spot["x"], spot["y"], spot["x"] + w, spot["y"] + h)).load()
    px = sprite.load()
    filled = 0
    for y in range(h):
        solid = [x for x in range(w) if px[x, y][3]]
        if not solid:
            continue
        for x in range(solid[0] + 1, solid[-1]):
            if px[x, y][3] == 0 and src[x, y][3] == 255:
                px[x, y] = src[x, y]
                filled += 1
    sprite.save(DIR + name + ".png")
    print(name, "filled", filled, "pixels")
