"""Builds the street NPC walk strips from the Winter Villagers sprite pack, recoloured per character.

Run from the repo root: python -I tools/gen_npc_art.py "<path to extracted 'Winter Villagers' folder>"
Writes assets/city/npc/<key>.png: six 48x48 east-facing Walk frames in one row. street.gd flips them for west.
Each character's clothing pixels are found by hue and saturation, then given a new hue so no two NPCs match.
"""
import colorsys
import sys
from pathlib import Path

from PIL import Image

OUT = Path("assets/city/npc")
FRAMES = 6

# key: (source folder, clothing test (hue 0-360, saturation, value), new hue, minimum saturation)
NPCS = {
    "fur_teal": ("Villager Man - Fur Coat", lambda h, s, v: 15 <= h <= 36 and 0.3 <= s and v < 0.6, 185, 0.45),
    "girl_pink": ("Villager Girl - Winter Coat", None, None, None),  # keeps the pink coat
    "green_mustard": ("Villager Man - Green Wool Coat", lambda h, s, v: 80 <= h <= 140 and s >= 0.2, 46, 0.6),
    "blue_brick": ("Villager Woman - Blue Coat", lambda h, s, v: 195 <= h <= 230 and s >= 0.3, 8, 0.55),
    "boy_lime": ("Villager Boy - Winter Coat", lambda h, s, v: (h <= 24 or h >= 350) and s >= 0.7, 95, 0.6),
    "cloak_purple": ("Villager Woman - Red Cloak", lambda h, s, v: (h >= 340 or h <= 8) and s >= 0.45, 275, 0.5),
}


def recolour(img: Image.Image, test, hue: float, min_sat: float) -> Image.Image:
    out = img.copy()
    px = out.load()
    for y in range(out.height):
        for x in range(out.width):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            if test(h * 360, s, v):
                nr, ng, nb = colorsys.hsv_to_rgb(hue / 360, max(s, min_sat), v)
                px[x, y] = (round(nr * 255), round(ng * 255), round(nb * 255), a)
    return out


def main(src: Path) -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for key, (folder, test, hue, min_sat) in NPCS.items():
        frames = []
        for i in range(FRAMES):
            img = Image.open(src / folder / "Idle/animations/Walk/east" / f"frame_{i:03d}.png").convert("RGBA")
            frames.append(img if test is None else recolour(img, test, hue, min_sat))
        strip = Image.new("RGBA", (48 * FRAMES, 48))
        for i, f in enumerate(frames):
            strip.paste(f, (48 * i, 0))
        strip.save(OUT / f"{key}.png")
        print("wrote", OUT / f"{key}.png")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
