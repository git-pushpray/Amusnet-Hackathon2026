"""Rebuilds the street scene's backdrop from the PixelLab winter city map.

Reads assets/city/winter_city/level_layout.json (every building, prop and ambient animation of the
3600x432 map) and rewrites scenes/map/street.tscn:

- removes the old hand-placed ground tiles, buildings, park and props (the story's own nodes stay:
  the walnut tree, settings carving, traffic light, dog, balloon cart, balloon, grate, glow prints);
- adds the map's ground, back row, 18 buildings, props, curb props, ambient animations and
  foreground, shifted by (DX, DY) so the map's sidewalk lands on the game's GROUND line and its side
  street on the game's crossroad;
- points the parallax layers at the map's sky, hills, towers, town and midground.

Generated nodes are named "wc_*", so running it again replaces them. Run from the repo root:
    python tools/build_winter_street.py
"""
import json
import os
import re

from PIL import Image

DX, DY = -234, -148           # map pixel -> game pixel
ROOT = "assets/city/"
MAP = "assets/city/winter_city/ordinary/"
SCENE = "scenes/map/street.tscn"
SIDE_STREET = (2160, 2263)    # map x of the side street; its back-row house is cut so the bus can come over the brow

# Props that are story characters or story objects the game places itself.
SKIP_TAGS = {"sleeping_cat", "dog", "balloon_vendor", "street_performer", "street_artist", "cat_alley", "anim:fir", "bus_stop"}
SKIP_ASSETS = {"details/paint_supplies.png", "details/guitar_case_coins.png"}
# Ambient animations from the map (frame size, frames, fps); the rest are miracle-only or replaced by game art.
ANIMS = {
    "chimney_smoke": ("fx/chimney_smoke_32f.png", 40, 80, 32, 10.0),
    "fir_sway": ("anim/fir_sway_24f.png", 68, 68, 24, 10.0),
    "cafe_steam": ("fx/cafe_steam_24f.png", 16, 32, 24, 10.0),
    "bakery_vent_steam": ("fx/bakery_vent_steam_24f.png", 24, 40, 24, 10.0),
    "icicle_drip": ("fx/icicle_drip_24f.png", 8, 40, 24, 12.0),
    "sign_sway": ("anim/sign_sway_24f.png", 36, 36, 24, 10.0),
    "awning_sway": ("anim/awning_sway_24f.png", 68, 28, 24, 10.0),
    "curtains_sway": ("anim/curtains_sway_24f.png", 36, 36, 24, 8.0),
    "overhead_cables_sway": ("fx/overhead_cables_sway_24f.png", 160, 28, 24, 8.0),
    "bus_shelter_light_flicker": ("fx/bus_shelter_light_flicker_24f.png", 128, 128, 24, 12.0),
    "sewer_steam": ("fx/sewer_steam_32f.png", 48, 64, 32, 10.0),
    "frozen_puddle_ripple": ("fx/frozen_puddle_ripple_24f.png", 40, 12, 24, 10.0),
    "warm_window_reflection": ("fx/warm_window_reflection_24f.png", 32, 14, 24, 10.0),
}
GROUND_ANIMS = {"sewer_steam", "frozen_puddle_ripple", "warm_window_reflection"}
CURB_ANIMS = {"overhead_cables_sway", "bus_shelter_light_flicker"}
# Map props are drawn far too big next to the people (a bench taller than a villager). Scale each one,
# by asset name, to its real-world height at ~20 px per metre (a 1.75 m villager is ~36 px), scaled
# about its bottom centre so it keeps standing where the map put it. Unlisted props stay 1.0.
PROP_SCALE = {
    "bench_snow": 0.5, "shovel_broom": 0.5, "flower_pots": 0.4, "rosebush_burlap": 0.5,
    "trash_can": 0.45, "cardboard_boxes": 0.4, "cafe_table_chairs": 0.5, "newspaper_box": 0.45,
    "bicycle_forgotten": 0.45, "bike_rack": 0.45, "post_box": 0.5, "firewood_pile": 0.6,
    "picket_fence": 0.55, "bus_stop_sign": 0.85, "crossing_sign": 0.85, "bird_feeder": 0.5,
    "barrel_snow": 0.65, "milk_crate": 0.4, "fire_hydrant": 0.55, "parking_meter": 0.9,
    "sled": 0.5, "top_hat_coins": 0.4, "newspaper_snow": 0.5, "pigeon": 0.35,
    "planter_evergreen": 0.45, "berry_bush": 0.6, "sidewalk_tree_grate": 0.5,
}
# Props drawn with another kit asset in the same spot (bottom centre kept): the map's benches are
# angled three-quarter views; the kit's front view faces the player.
SWAP_ASSET = {"props/bench_snow.png": "props/bench_snow_front.png"}
# The curb row (the map's curb-props layer and curb animations: lamps, traffic lights, signs, poles,
# hydrant, tree grate, snowbanks, shelter, cables) stands nearer than the pavement everyone walks on,
# so it is drawn in front of everything that passes (people, rider, crow, walnut, dog and pigeons sit
# at z 0-6). The crash crow (10), sparks (12) and the near bus (9) stay in front of it.
FRONT_Z = 8
ANIM_SCALE = {"bus_shelter_light_flicker": 0.6}  # a 2.6 m shelter, not a 4 m one
# Columns cut off the left of a prop: the kit's slicing left a sliver of the neighbouring sprite there
# (a bus shelter's edge beside the utility pole, a tram front beside the fountain).
TRIM_LEFT = {"fountain_frozen": 22, "utility_pole": 22}
# Buildings drawn with another kit house (layout id -> kit name, new id), bottom centre kept. The house
# just past the crossroad is the brick house, whose door the rider delivers the pizza to.
SWAP_BUILDING = {"house_blue": ("house_brick", "house_brick_corner")}
KEEP_BUILDINGS = {"walnut_tree_sway43", "SettingsCarving"}
KEEP_PROPS = {"traffic_light", "Dog", "BalloonCart", "Balloon"}
OLD_GROUND = re.compile(r"^(road_tile|sidewalk_tile|road_e|sidewalk_e)|^CrossRoad$")


def read_sections(text):
    """[gd_scene] header, then one entry per [..] section with its lines."""
    sections, cur = [], None
    for line in text.splitlines():
        if line.startswith("["):
            cur = [line]
            sections.append(cur)
        elif cur is not None:
            cur.append(line)
    return sections


def attrs(header):
    return dict(re.findall(r'(\w+)="([^"]*)"', header))


def path_of(header):
    a = attrs(header)
    parent = a.get("parent")
    if parent is None:
        return ""
    return a["name"] if parent == "." else parent + "/" + a["name"]


class Scene:
    def __init__(self, text):
        self.sections = read_sections(text)
        self.new_ext = {}
        taken = [int(m) for m in re.findall(r'id="wc_(\d+)"', text)]
        self.next_id = max(taken, default=-1) + 1

    def ext(self, path, kind="Texture2D"):
        """Id of an ext_resource for res://path, adding one if needed."""
        res = "res://" + path
        for s in self.sections:
            if s[0].startswith("[ext_resource") and attrs(s[0]).get("path") == res:
                return attrs(s[0])["id"]
        if res not in self.new_ext:
            self.new_ext[res] = ("wc_%d" % self.next_id, kind)
            self.next_id += 1
        return self.new_ext[res][0]

    def nodes(self):
        return [s for s in self.sections if s[0].startswith("[node")]

    def find(self, node_path):
        for s in self.nodes():
            if path_of(s[0]) == node_path:
                return s
        raise KeyError(node_path)

    def remove(self, keep):
        """Drops every node block whose path fails keep(path), with its descendants."""
        dropped = set()
        out = []
        for s in self.sections:
            if s[0].startswith("[node"):
                p = path_of(s[0])
                parent = p.rsplit("/", 1)[0] if "/" in p else ""
                if parent in dropped or not keep(p):
                    dropped.add(p)
                    continue
            out.append(s)
        self.sections = out
        return dropped

    def insert_after(self, node_path, blocks, last_descendant=True):
        """Inserts node blocks right after node_path (after its descendants when last_descendant)."""
        idx = None
        for i, s in enumerate(self.sections):
            if s[0].startswith("[node"):
                p = path_of(s[0])
                if p == node_path or (last_descendant and idx is not None and p.startswith(node_path + "/")):
                    idx = i
        self.sections[idx + 1:idx + 1] = blocks

    def set(self, node_path, key, value):
        s = self.find(node_path)
        for i, line in enumerate(s[1:], 1):
            if line.startswith(key + " = "):
                s[i] = "%s = %s" % (key, value)
                return
        end = len(s)
        while end > 1 and s[end - 1] == "":
            end -= 1
        s.insert(end, "%s = %s" % (key, value))

    def unset(self, node_path, key):
        s = self.find(node_path)
        s[:] = [line for line in s if not line.startswith(key + " = ")]

    def text(self):
        used = set(re.findall(r'ExtResource\("([^"]+)"\)', "\n".join("\n".join(s) for s in self.sections)))
        out, ext_done = [], False
        for s in self.sections:
            if s[0].startswith("[ext_resource"):
                if attrs(s[0])["id"] not in used:
                    continue
            elif not ext_done and not s[0].startswith("[gd_scene"):
                for res, (rid, kind) in self.new_ext.items():
                    out.append(['[ext_resource type="%s" path="%s" id="%s"]' % (kind, res, rid)])
                ext_done = True
            out.append(s)
        lines = []
        for s in out:
            body = list(s)
            while body and body[-1] == "":
                body.pop()
            lines.extend(body)
            lines.append("")
        return "\n".join(lines)


def node(name, parent, props):
    block = ['[node name="%s" type="%s" parent="%s"]' % (name, props.pop("type", "Sprite2D"), parent)]
    block += ["%s = %s" % (k, v) for k, v in props.items()]
    block.append("")
    return block


def v2(x, y):
    def num(n):
        n = round(n, 2)
        return int(n) if n == int(n) else n
    return "Vector2(%s, %s)" % (num(x), num(y))


def solve(img, ref, x0, y0, radius=3):
    """Top-left near (x0, y0) where img best matches the exported map layer."""
    a = img.load()
    opaque = [(x, y) for y in range(img.height) for x in range(img.width) if a[x, y][3] == 255]
    step = max(1, len(opaque) // 400)
    sample = opaque[::step]
    r = ref.load()
    best, best_xy = -1, (x0, y0)
    for dy in range(-radius, radius + 1):
        for dx in range(-radius, radius + 1):
            hits = 0
            for x, y in sample:
                X, Y = x0 + dx + x, y0 + dy + y
                if 0 <= X < ref.width and 0 <= Y < ref.height and r[X, Y] == a[x, y]:
                    hits += 1
            if hits > best:
                best, best_xy = hits, (x0 + dx, y0 + dy)
    return best_xy, best / max(1, len(sample))


def swap_buildings(layout):
    """Applies SWAP_BUILDING, moving each swapped house's chimney smoke to the new house's chimneys."""
    def smokes(b):
        w = ANIMS["chimney_smoke"][1]  # smoke frames are placed by their top-left; match on their middle
        return [a for a in layout["anims"] if a["anim"] == "chimney_smoke" and b["x"] <= a["x"] + w / 2 <= b["x"] + b["w"] and a["y"] < b["y"]]
    for b in layout["buildings"]:
        if b["id"] not in SWAP_BUILDING:
            continue
        name, new_id = SWAP_BUILDING[b["id"]]
        ref = next(o for o in layout["buildings"] if o["name"] == name and o["id"] not in SWAP_BUILDING)
        for a in smokes(b):
            layout["anims"].remove(a)
        x, y = round(b["x"] + (b["w"] - ref["w"]) / 2), b["y"] + b["h"] - ref["h"]
        for a in smokes(ref):
            layout["anims"].append(dict(a, x=a["x"] - ref["x"] + x, y=a["y"] - ref["y"] + y))
        b.update(id=new_id, name=name, x=x, y=y, w=ref["w"], h=ref["h"], wall=[w - ref["x"] + x for w in ref["wall"]])


def main():
    layout = json.load(open("assets/city/winter_city/level_layout.json"))
    swap_buildings(layout)
    scene = Scene(open(SCENE, encoding="utf-8").read())

    # 1. clear the old backdrop and anything this tool made before
    def keep(p):
        name = p.rsplit("/", 1)[-1]
        if name.startswith("wc_") or p == "Park":
            return False
        if p.startswith("Ground/") and p.count("/") == 1 and OLD_GROUND.search(name):
            return False
        if p.startswith("Buildings/") and p.count("/") == 1 and name not in KEEP_BUILDINGS:
            return False
        if p.startswith("Props/") and p.count("/") == 1 and name not in KEEP_PROPS:
            return False
        return True
    scene.remove(keep)

    # 2. the back row with the side street opened up
    back = Image.open(MAP + "08_back_row.png").convert("RGBA")
    px = back.load()
    for x in range(*SIDE_STREET):
        for y in range(back.height):
            px[x, y] = (0, 0, 0, 0)
    back_path = MAP + "08_back_row_street.png"
    back.save(back_path)

    ground_blocks = [
        node("wc_ground", "Ground", {"position": v2(DX, DY), "texture": 'ExtResource("%s")' % scene.ext(MAP + "09_ground.png"), "centered": "false"}),
    ]
    building_blocks, prop_blocks, curb_blocks = [], [], []

    def anim_block(name, parent, kind, x, y, flip=False, z=0):
        file, w, h, frames, fps = ANIMS[kind]
        s = ANIM_SCALE.get(kind, 1.0)
        if s != 1.0:
            bb = Image.open(ROOT + file).convert("RGBA").crop((0, 0, w, h)).getbbox()
            x, y = x + (bb[0] + bb[2]) / 2 * (1 - s), y + bb[3] * (1 - s)  # keep frame 0's bottom centre in place
        props = {"position": v2(x + DX, y + DY), "texture": 'ExtResource("%s")' % scene.ext(ROOT + file), "centered": "false",
                 "hframes": str(frames), "script": 'ExtResource("strip")', "fps": str(fps)}
        if s != 1.0:
            props["scale"] = v2(s, s)
        if z:
            props["z_index"] = str(z)
        if flip:
            props["flip_h"] = "true"
        return node(name, parent, props)

    counts = {}

    def uid(base):
        counts[base] = counts.get(base, 0) + 1
        return "wc_%s_%d" % (base, counts[base])

    for a in layout["anims"]:
        kind = a["anim"]
        if kind not in ANIMS or "ordinary" not in a["dest"]:
            continue
        if kind in GROUND_ANIMS:
            ground_blocks.append(anim_block(uid(kind), "Ground", kind, a["x"], a["y"]))
    ground_blocks.append(node("wc_back_row", "Ground", {"position": v2(DX, DY), "texture": 'ExtResource("%s")' % scene.ext(back_path), "centered": "false"}))

    # 3. buildings, in the map's draw order, named by their layout id
    for b in layout["buildings"]:
        tex = ROOT + "buildings/%s/%s.png" % (b["name"], b["name"])
        building_blocks.append(node("wc_" + b["id"], "Buildings", {"position": v2(b["x"] + DX, b["y"] + DY), "texture": 'ExtResource("%s")' % scene.ext(tex), "centered": "false"}))
    for a in layout["anims"]:
        kind = a["anim"]
        if kind in ANIMS and "ordinary" in a["dest"] and kind not in GROUND_ANIMS | CURB_ANIMS and kind != "fir_sway":
            building_blocks.append(anim_block(uid(kind), "Buildings", kind, a["x"], a["y"], a.get("flip", False)))

    # 4. props, placed where they sit in the exported layers
    refs = {"L5": Image.open(MAP + "11_props.png").convert("RGBA"), "L5f": Image.open(MAP + "12_curb_props.png").convert("RGBA")}
    report = []
    for p in layout["props"]:
        if p["layer"] not in refs or "ordinary" not in p["dest"] or p["tag"] in SKIP_TAGS or p["asset"] in SKIP_ASSETS:
            continue
        if p["tag"] == "traffic_light" and not p.get("flip"):
            continue  # the near corner's light is the story's own traffic_light node
        img = Image.open(ROOT + p["asset"]).convert("RGBA")
        if p.get("flip"):
            img = img.transpose(Image.FLIP_LEFT_RIGHT)
        bottom = img.getbbox()[3]
        (x, y), score = solve(img, refs[p["layer"]], p["x"] - img.width // 2, p["y"] - bottom)
        if score < 0.6:  # tall props (poles, the fountain) are anchored a little differently; search wider
            (x, y), score = solve(img, refs[p["layer"]], p["x"] - img.width // 2, p["y"] - bottom, radius=16)
        base =os.path.splitext(os.path.basename(p["asset"]))[0]
        s = PROP_SCALE.get(base, 1.0)
        asset = SWAP_ASSET.get(p["asset"], p["asset"])
        bb = img.getbbox()
        foot = (x + (bb[0] + bb[2]) / 2, y + bb[3])  # bottom centre where the map drew it
        if asset != p["asset"]:
            img = Image.open(ROOT + asset).convert("RGBA")
            if p.get("flip"):
                img = img.transpose(Image.FLIP_LEFT_RIGHT)
            bb = img.getbbox()
        x, y = foot[0] - (bb[0] + bb[2]) / 2 * s, foot[1] - bb[3] * s  # keep the bottom centre in place
        trim = TRIM_LEFT.get(base, 0)
        if trim and p.get("flip"):
            raise ValueError("TRIM_LEFT does not handle flipped props: " + base)
        props = {"position": v2(x + trim + DX, y + DY), "texture": 'ExtResource("%s")' % scene.ext(ROOT + asset), "centered": "false"}
        if trim:
            props["region_enabled"] = "true"
            props["region_rect"] = "Rect2(%d, 0, %d, %d)" % (trim, img.width - trim, img.height)
        if s != 1.0:
            props["scale"] = v2(s, s)
        if p["layer"] == "L5f":
            props["z_index"] = str(FRONT_Z)
        if p.get("flip"):
            props["flip_h"] = "true"
        block = node(uid(base), "Props", props)
        (curb_blocks if p["layer"] == "L5f" else prop_blocks).append(block)
        report.append((score, base, x, y))
    for a in layout["anims"]:
        if a["anim"] == "fir_sway" and "ordinary" in a["dest"]:
            prop_blocks.append(anim_block(uid("fir_sway"), "Props", "fir_sway", a["x"], a["y"]))
        if a["anim"] in CURB_ANIMS and "ordinary" in a["dest"]:
            curb_blocks.append(anim_block(uid(a["anim"]), "Props", a["anim"], a["x"], a["y"], z=FRONT_Z))

    scene.insert_after("Ground", ground_blocks, last_descendant=False)
    scene.insert_after("Buildings/SettingsCarving", building_blocks)
    scene.insert_after("Props", prop_blocks + curb_blocks, last_descendant=False)

    # 5. foreground silhouettes over everything, before the camera
    scene.insert_after("Particles", [node("wc_foreground", ".", {"position": v2(DX, DY), "texture": 'ExtResource("%s")' % scene.ext(MAP + "13_foreground_silhouettes.png"), "centered": "false"})])

    # 6. the bus comes down the side street between the buildings: draw it before them
    bus = [s for s in scene.sections if s[0].startswith("[node") and (path_of(s[0]) == "Bus" or path_of(s[0]).startswith("Bus/"))]
    scene.sections = [s for s in scene.sections if s not in bus]
    last_ground = max(i for i, s in enumerate(scene.sections) if s[0].startswith("[node") and (path_of(s[0]) == "Ground" or path_of(s[0]).startswith("Ground/")))
    scene.sections[last_ground + 1:last_ground + 1] = bus
    scene.set("Bus", "texture", 'ExtResource("%s")' % scene.ext("assets/consequences/bus_brake.png"))

    # 7. parallax: the map's sky and layers, bottoms where the map's LAYERS readme puts them
    for parent, child, file, bottom, scroll in [
        ("SkyLayer", "L1_sky_evening1", "01_sky.png", None, None),
        ("Clouds", "L1b_clouds_dusk2", "03_clouds.png", 120 + 80, 0.05),  # lower than the map's 120 so they show in the game's view
        ("Hills", "L2_hills_dusk3", "04_hills.png", 304, 0.15),
        ("FarTowers", "L3a_far_towers_dusk4", "05_far_towers.png", 312, 0.25),
        ("Town", "L3b_distant_town_dusk5", "06_distant_town.png", 326, 0.35),
        ("Midground", "L4_midground_dusk6", "07_midground.png", 352, 0.55),
    ]:
        img = Image.open(MAP + file)
        path = parent + "/" + child
        scene.set(path, "texture", 'ExtResource("%s")' % scene.ext(MAP + file))
        scene.set(path, "position", v2(0, DY if bottom is None else bottom - img.height + DY))
        if scroll is not None:
            scene.set(parent, "scroll_scale", "Vector2(%s, 1)" % scroll)
            scene.set(parent, "repeat_size", "Vector2(%d, 0)" % img.width)
            scene.set(parent, "repeat_times", str(max(3, 3 + 960 // img.width)))

    # 8. story nodes onto the new street
    grate = next(p for p in layout["props"] if p["tag"] == "sewer_grate_walnut")
    g_img = Image.open(ROOT + grate["asset"])
    g_top = (grate["x"] - g_img.width // 2, grate["y"] - g_img.getbbox()[3])
    grate_centre = (g_top[0] + g_img.width / 2 + DX, g_top[1] + g_img.height / 2 + DY)
    scene.set("Ground/Grate", "position", v2(*grate_centre))
    scene.set("Ground/Grate", "scale", "Vector2(1, 1)")
    light = next(p for p in layout["props"] if p["tag"] == "traffic_light" and not p.get("flip"))
    l_img = Image.open(ROOT + light["asset"]).convert("RGBA")
    (lx, ly), _ = solve(l_img, refs["L5f"], light["x"] - l_img.width // 2, light["y"] - l_img.getbbox()[3])
    scene.set("Props/traffic_light", "position", v2(lx + DX, ly + DY))
    scene.set("Props/traffic_light", "z_index", str(FRONT_Z))  # the near corner's light is on the curb row too
    # the balloon cart is the brief's cart_roll (frame 0 until it rolls), parked at the alley mouth
    scene.set("Props/BalloonCart", "texture", 'ExtResource("%s")' % scene.ext("assets/consequences/cart_roll.png"))
    scene.set("Props/BalloonCart", "hframes", "4")
    scene.set("Props/BalloonCart", "scale", "Vector2(1, 1)")
    scene.set("Props/BalloonCart", "position", v2(1026, 160))
    scene.set("Props/Dog", "position", v2(938, 210))
    scene.set("Ground/GlowPrints", "position", v2(1890, 218))
    # the sewer under the map's grate (the ledge, beam and dark were laid out round x 2240)
    gx = grate_centre[0]
    scene.set("Sewer/Dark", "offset_left", str(gx - 540))
    scene.set("Sewer/Dark", "offset_right", str(gx + 560))
    scene.set("Sewer/Dark", "offset_top", "284.0")
    scene.set("Sewer/Ledge", "position", v2(gx - 80, 478))
    scene.set("Sewer/Beam", "polygon", "PackedVector2Array(%s, 284, %s, 284, %s, 490, %s, 490)" % (gx - 5, gx + 5, gx + 36, gx - 36))
    scene.set("Camera", "limit_left", str(DX))
    scene.set("Camera", "limit_right", str(layout["world"][0] + DX))

    open(SCENE, "w", encoding="utf-8", newline="\n").write(scene.text())
    weak = sorted(r for r in report if r[0] < 0.6)
    print("buildings %d, props %d, weak matches %s" % (len(building_blocks), len(prop_blocks) + len(curb_blocks), [(round(s, 2), n) for s, n, _, _ in weak]))
    print("grate centre", grate_centre, "traffic light", (lx + DX, ly + DY))


if __name__ == "__main__":
    main()
