extends Node
## Dead Cells-style lighting. The street is dimmed to dusk, the real light sources (lamp glass, lit
## windows, effects, hints, outlines) stay at full brightness, the lamps throw warm pools on the
## walls and snow, and lamps, bus headlights, sewer beam and glowing paint light only the side
## of a character that faces them (shaders/rim_light.gdshaderinc).

const RimLit := preload("res://scenes/map/shaders/rim_lit.gdshader")
const OUTLINE := "res://scenes/map/outline.gdshader"
const SCENERY_LAYER := 1 << 0        # the painted city: lamp pools only
const ACTOR_LAYER := 1 << 1          # characters: rim light from every light
const HEADLIGHT_LAYER := 1 << 2      # every actor but the bus, so it is not lit by its own lamps
const TREE_LIGHT_LAYER := 1 << 3
const AMBIENT := Color(0.58, 0.56, 0.72)  # dusk: everything that is not a light source
const LAMP_ART := ["street_lamp.png"]
const TOWN_ART := ["L3b_distant_town_dusk.png", "L4_midground_dusk.png",
	"06_distant_town.png", "07_midground.png"]  # background houses
const PANE := Color8(191, 168, 142)  # the midground's dull window panes, lit up at dusk
const PANE_GLOW := Color8(255, 212, 140)
const HALO := Color(1.0, 0.75, 0.45, 0.17)  # very subtle window glow
const TOWN_HALO := Color(1.0, 0.78, 0.57, 0.13)  # softer spill on the distant houses
const HALO_RADIUS := 3
const LAMP_RADIUS := 90.0
const POOL_RADIUS := 120.0
const POOL_ENERGY := 0.9
const ACCENT_RIM_RADIUS := 78.0
const ACCENT_POOL_RADIUS := 74.0
const ACCENT_ENERGY := 0.54
const MOODS := {  # destiny -> lamp colour and energy, like Dead Cells' per-level light colour
	&"ordinary": [Color("#ffb45a"), 1.2],
	&"apocalypse": [Color("#ff5a3c"), 1.3],
	&"miracle": [Color("#ffd27a"), 1.35],
}
const STREET_SHADE := Color(1.15, 1.15, 1.15)  # characters a little brighter than the dimmed street, as in Dead Cells
const SEWER_SHADE := Color(0.5, 0.5, 0.6)
const HEADLIGHT := Color(0.85, 0.9, 1.0)
const BEAM := Color("#ffe2b0")
const PAINT := Color(0.75, 0.45, 1.0)
const BACK_ROW_ART := ["08_back_row_street.png"]  # the winter map's row of houses behind the street
const GLOWING_FX := ["warm_window_reflection_24f.png"]  # lit windows reflected on the snow
const FLICKER_ART := preload("res://assets/consequences/lamp_flicker.png")
const FLICKER_LEVEL := [1.0, 0.5, 0.0, 1.0]

var street: Node2D
var lamps := {}       # lamp sprite -> [rim light, pool light]
var windows := {}     # building sprite -> its full-bright window layer
var window_halos: Dictionary[Texture2D, Texture2D] = {}
var materials: Array[ShaderMaterial] = []
var actor_material := ShaderMaterial.new()
var bright := CanvasItemMaterial.new()  # unshaded: dusk does not dim it
var glow_add := CanvasItemMaterial.new()  # unshaded and added on top, for the window halos
var dusk := CanvasModulate.new()
var rings := _rings()
var soft := _soft()
var fairy_bulbs: Texture2D
var sewer_light: PointLight2D
var paint_lights: Array[PointLight2D] = []
var mood: StringName = &"ordinary"
var _clock := 0.0


func setup(owner_street: Node2D) -> void:
	street = owner_street
	actor_material.shader = RimLit
	bright.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	glow_add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	glow_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var actors: Array[CanvasItem] = [street.crow, street.walnut, street.rider, street.biker, street.cat,
		street.bus, street.pigeon, street.get_node("Props/Dog"), street.get_node("Props/BalloonCart"),
		street.get_node("Ground/Grate")]
	actors.append_array(street.npcs)
	for actor in actors:
		add_actor(actor)
	var glass := {}  # lamp art -> [its lit glass, the glass centre]
	var flicker_glass: ImageTexture
	for node in street.find_children("*", "Sprite2D", true, false):
		var art: String = node.texture.resource_path if node.texture else ""
		var accent: bool = node.get_meta(&"accent_lamp", false)
		if not accent and art.get_file() not in LAMP_ART:
			continue
		if not art in glass:
			glass[art] = _glass(node.texture)
		var centre: Vector2 = glass[art][1]
		var rim_radius := ACCENT_RIM_RADIUS if accent else LAMP_RADIUS
		var pool_radius := ACCENT_POOL_RADIUS if accent else POOL_RADIUS
		lamps[node] = [_point(node, centre, rim_radius, rings, ACTOR_LAYER),
			_point(node, centre, pool_radius, soft, SCENERY_LAYER)]
		_overlay(node, glass[art][0])
		if not accent:
			if flicker_glass == null:
				flicker_glass = _flicker_glass(glass[art][0])
			var flicker := _overlay(node, flicker_glass, "FlickerGlass")
			flicker.hframes = FLICKER_LEVEL.size()
			flicker.hide()
			node.frame_changed.connect(_update_lamp.bind(node))
	street.bus.light_mask &= ~HEADLIGHT_LAYER
	for key in ["LampL", "LampR"]:
		var lamp := _point(street.bus.get_node(key), Vector2.ZERO, 60.0, rings, HEADLIGHT_LAYER)
		lamp.color = HEADLIGHT
		lamp.energy = 1.0
	var sewer_beam := street.get_node("Sewer/Beam") as Polygon2D
	var beam_top := (sewer_beam.polygon[0] + sewer_beam.polygon[1]) * 0.5
	sewer_light = _point(street, street.to_local(sewer_beam.to_global(beam_top)), 260.0, rings, ACTOR_LAYER)
	sewer_light.color = BEAM
	var splat: Vector2 = street.get_node("PaintSplatter").position + Vector2(0, -6)
	paint_lights = [_point(street, splat, 70.0, rings, ACTOR_LAYER), _point(street, splat, 60.0, soft, SCENERY_LAYER)]
	for glow in paint_lights:
		glow.color = PAINT
		glow.energy = 1.0
	_light_storefronts()
	_dim_street()
	set_shade(STREET_SHADE)
	set_mood(&"ordinary")


## Lets the lights reach `actor`. Sprites with the outline shader keep it; it is lit the same way.
func add_actor(actor: CanvasItem) -> void:
	var current := actor.material as ShaderMaterial
	var outlined := current != null and current.shader.resource_path == OUTLINE
	if not outlined:
		actor.material = actor_material
	if not actor.material in materials:
		materials.append(actor.material)
		actor.material.set_shader_parameter("actor_shade", STREET_SHADE)
		if outlined:
			actor.material.set_shader_parameter("ambient_undo", Vector3(1.0 / AMBIENT.r, 1.0 / AMBIENT.g, 1.0 / AMBIENT.b))
	actor.light_mask = ACTOR_LAYER | HEADLIGHT_LAYER  # off the scenery layer, or the lamp pools light it twice


## Keeps `node` and everything under it at full brightness at dusk.
func keep_bright(node: CanvasItem) -> void:
	node.material = bright
	for child in node.find_children("*", "CanvasItem", true, false):
		child.use_parent_material = true


func keep_fx_bright(sprite: Sprite2D, sheet: String) -> void:
	match sheet:
		"spark_burst", "cable_spark_end", "glow_footprint", "glow_pawprints", "glow_art_splats", "glow_skid_marks":
			keep_bright(sprite)
		"fairy_lights_blink":
			if not sprite.has_node("Bright"):
				if fairy_bulbs == null:
					fairy_bulbs = _glass(sprite.texture, true)[0]
				_strip_overlay(sprite, fairy_bulbs)


func set_mood(destiny: StringName) -> void:
	mood = destiny
	for lamp: Sprite2D in lamps:
		for glow: PointLight2D in lamps[lamp]:
			glow.color = MOODS[mood][0]
		_update_lamp(lamp)


## ROADMAP 5: a slow tint ramp tied to how many consequences each side has shown (dominoes._escalate()).
## Ease the dusk CanvasModulate and the lamp colours towards that side's MOODS entry as `count` grows to 18.
func escalate(_destiny: StringName, _count: int) -> void:
	pass


func set_shade(colour: Color) -> void:
	for m in materials:
		m.set_shader_parameter("actor_shade", colour)


## Underground only the beam-facing tops of things show; the street shade comes back on the way up.
func sewer(dark: bool, seconds: float) -> void:
	var from := STREET_SHADE if dark else SEWER_SHADE
	create_tween().tween_method(set_shade, from, SEWER_SHADE if dark else STREET_SHADE, seconds)


func beam(on: bool, seconds: float) -> void:
	create_tween().tween_property(sewer_light, "energy", 2.5 if on else 0.0, seconds)


func _light_storefronts() -> void:
	var storefronts := street.get_node_or_null("StorefrontLights")
	if storefronts == null:
		return
	for window: Marker2D in storefronts.get_children():
		var pool := _point(window, Vector2.ZERO, window.get_meta(&"pool_radius", 155.0), soft, SCENERY_LAYER)
		pool.color = Color("#ffdaa4")
		pool.energy = 0.44
		var rim := _point(window, Vector2.ZERO, 105.0, rings, ACTOR_LAYER)
		rim.color = pool.color
		rim.energy = 0.78


func _dim_street() -> void:
	dusk.color = AMBIENT
	street.add_child(dusk)
	var tree_bulbs := street.get_node_or_null("Buildings/walnut_tree_sway43/ChristmasLights") as Sprite2D
	if tree_bulbs:
		_light_tree(tree_bulbs)
	for building in street.get_node("Buildings").get_children():
		if building is Sprite2D and building.texture and "/buildings/" in building.texture.resource_path:
			var lit: String = building.texture.resource_path.get_basename() + "_lights.png"
			if ResourceLoader.exists(lit):
				windows[building] = _overlay(building, load(lit))
				add_window_halo(windows[building])
	# the traffic lights, bus lamps and sewer beam share one additive material
	(street.get_node("Sewer/Beam").material as CanvasItemMaterial).light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	for node in [street.movement_hint, street.walnut_sparkle, street.arrow, street.get_node("WingtipFan"),
			street.get_node("Particles"), street.get_node("Buildings/SettingsCarving/HoverFill")]:
		keep_bright(node)
	for layer in street.get_children():
		if layer is Parallax2D:  # far behind, so the lamp pools must not reach it
			for sprite: CanvasItem in layer.get_children():
				sprite.light_mask = 0
				if sprite is Sprite2D and sprite.texture and sprite.texture.resource_path.get_file() in TOWN_ART:
					add_window_halo(_overlay(sprite, _town_windows(sprite.texture)), TOWN_HALO)
	for sprite in street.find_children("*", "Sprite2D", true, false):
		var art: String = sprite.texture.resource_path.get_file() if sprite.texture else ""
		if art in BACK_ROW_ART:
			add_window_halo(_overlay(sprite, _town_windows(sprite.texture)), HALO)
		elif art in ["09_ground.png", "bus_shelter_light_flicker_24f.png"]:
			# only the painted reflections and shelter glass are full bright
			_strip_overlay(sprite, _glass(sprite.texture)[0])
		elif art in GLOWING_FX:
			keep_bright(sprite)
		elif art.begins_with("13_foreground"):
			sprite.light_mask = 0  # dark silhouettes in front of the camera; the lamp pools stay off them


func _light_tree(bulbs: Sprite2D) -> void:
	var tree := bulbs.get_parent() as Sprite2D
	tree.light_mask |= TREE_LIGHT_LAYER
	var texture := _bulb_falloff(bulbs.texture)
	var pool := PointLight2D.new()
	pool.name = "TreeLight"
	pool.texture = texture
	pool.position = texture.get_size() * 0.5
	pool.range_item_cull_mask = TREE_LIGHT_LAYER
	pool.energy = 0.38
	bulbs.add_child(pool)

	var halo := _overlay(bulbs, texture, "BulbHalo")
	halo.material = glow_add
	halo.show_behind_parent = true
	halo.modulate.a = 0.10


## One light texture gives every bulb its own falloff and hue.
static func _bulb_falloff(texture: Texture2D) -> ImageTexture:
	const RADIUS := 7
	var source := _image(texture)
	var width := source.get_width()
	var height := source.get_height()
	var spill := Image.create(width, height, false, Image.FORMAT_RGBA8)
	for y in height:
		for x in width:
			var bulb := source.get_pixel(x, y)
			if bulb.a < 0.5 or bulb.v < 0.9:
				continue  # only the luminous tips, excluding the sockets
			var tint := Color.from_hsv(bulb.h, maxf(bulb.s, 0.48), 1.0)
			for py in range(maxi(0, y - RADIUS), mini(height, y + RADIUS + 1)):
				for px in range(maxi(0, x - RADIUS), mini(width, x + RADIUS + 1)):
					var falloff := maxf(1.0 - Vector2(px - x, py - y).length() / RADIUS, 0.0)
					tint.a = falloff * falloff
					if tint.a > spill.get_pixel(px, py).a:
						spill.set_pixel(px, py, tint)
	return ImageTexture.create_from_image(spill)


func _process(delta: float) -> void:
	_clock += delta
	for lamp: Sprite2D in lamps:
		_update_lamp(lamp)
	for building: Sprite2D in windows:
		windows[building].visible = not building.texture.resource_path.ends_with("_unlit.png")
	for glow in paint_lights:
		glow.enabled = street.get_node("PaintSplatter").visible


func _update_lamp(lamp: Sprite2D) -> void:
	var flickering := lamp.texture == FLICKER_ART
	var level: float = FLICKER_LEVEL[lamp.frame] if flickering else 1.0
	if not lamp.is_visible_in_tree() or lamp.modulate.v < 0.6:
		level = 0.0
	var rim: PointLight2D = lamps[lamp][0]
	var pool: PointLight2D = lamps[lamp][1]
	rim.enabled = level > 0.0
	pool.enabled = level > 0.0
	var wobble := 0.85 + 0.15 * sin(_clock * 9.0 + lamp.position.x) if mood == &"apocalypse" else 1.0
	var energy_scale := ACCENT_ENERGY if lamp.get_meta(&"accent_lamp", false) else 1.0
	rim.energy = MOODS[mood][1] * level * wobble * energy_scale
	pool.energy = POOL_ENERGY * level * energy_scale
	lamp.get_node("Bright").visible = not flickering and level > 0.0
	var glass := lamp.get_node_or_null("FlickerGlass") as Sprite2D
	if glass:
		glass.visible = flickering and level > 0.0
		if flickering:
			glass.frame = lamp.frame


func _point(parent: Node, at: Vector2, radius: float, texture: Texture2D, layer: int) -> PointLight2D:
	var glow := PointLight2D.new()
	glow.texture = texture
	glow.texture_scale = radius / 32.0
	glow.position = at
	glow.energy = 0.0
	glow.range_item_cull_mask = layer
	parent.add_child(glow)
	return glow


## A full-bright copy of `texture` over `sprite`, for its light-giving pixels.
func _overlay(sprite: Sprite2D, texture: Texture2D, layer_name := "Bright") -> Sprite2D:
	var layer := Sprite2D.new()
	layer.name = layer_name
	layer.texture = texture
	layer.centered = sprite.centered
	layer.offset = sprite.offset
	layer.flip_h = sprite.flip_h
	layer.material = bright
	sprite.add_child(layer)
	return layer


func _strip_overlay(sprite: Sprite2D, texture: Texture2D) -> void:
	var layer := _overlay(sprite, texture)
	if sprite.hframes > 1:
		layer.hframes = sprite.hframes
		layer.frame = sprite.frame
		sprite.frame_changed.connect(func(): layer.frame = sprite.frame)


## A native-resolution halo keeps even a one-pixel pane visible.
func add_window_halo(pane: Sprite2D, strength := HALO) -> void:
	if not window_halos.has(pane.texture):
		window_halos[pane.texture] = _window_halo_texture(pane.texture)
	var halo := _overlay(pane, window_halos[pane.texture], "Halo")
	if not pane.centered:
		halo.offset -= Vector2(HALO_RADIUS, HALO_RADIUS)
	halo.flip_v = pane.flip_v
	halo.show_behind_parent = true
	halo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	halo.material = glow_add
	halo.modulate = strength


static func _window_halo_texture(pane: Texture2D) -> ImageTexture:
	var source := _image(pane)
	var pad := Vector2i(HALO_RADIUS, HALO_RADIUS)
	var size := source.get_size() + 2 * pad
	var spill := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var bounds := source.get_used_rect()
	for y in range(bounds.position.y, bounds.end.y):
		for x in range(bounds.position.x, bounds.end.x):
			var opacity := source.get_pixel(x, y).a
			if opacity == 0.0:
				continue
			var center := Vector2i(x, y) + pad
			for dy in range(-HALO_RADIUS, HALO_RADIUS + 1):
				for dx in range(-HALO_RADIUS, HALO_RADIUS + 1):
					var at := center + Vector2i(dx, dy)
					var fade := maxf(0.0, 1.0 - Vector2(dx, dy).length() / (HALO_RADIUS + 1.0))
					var alpha := opacity * fade * fade
					if alpha > spill.get_pixelv(at).a:
						spill.set_pixelv(at, Color(1.0, 1.0, 1.0, alpha))
	return ImageTexture.create_from_image(spill)


## Only the lit glass of a lamp (its bright, warm pixels) and the middle of that glass.
static func _glass(lamp: Texture2D, colored_bulbs := false) -> Array:
	var image := _image(lamp)
	var glass := Image.create(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8)
	var sum := Vector2.ZERO
	var count := 0
	for y in image.get_height():
		for x in image.get_width():
			var c := image.get_pixel(x, y)
			if _warm(c) or (colored_bulbs and c.a > 0.5 and c.v > 0.67 and c.s > 0.32):
				glass.set_pixel(x, y, c)
				sum += Vector2(x, y) + Vector2(0.5, 0.5)
				count += 1
	return [ImageTexture.create_from_image(glass), sum / maxf(count, 1.0)]


## The flicker strip uses the same glass silhouette on each frame, with a dimmer palette.
static func _flicker_glass(glass: Texture2D) -> ImageTexture:
	var mask := glass.get_image()
	var source := _image(FLICKER_ART)
	var result := Image.create(source.get_width(), source.get_height(), false, Image.FORMAT_RGBA8)
	for y in mask.get_height():
		for x in mask.get_width():
			if mask.get_pixel(x, y).a > 0.0:
				for frame in FLICKER_LEVEL.size():
					if FLICKER_LEVEL[frame] > 0.0:
						var offset := frame * mask.get_width() + x
						result.set_pixel(offset, y, source.get_pixel(offset, y))
	return ImageTexture.create_from_image(result)


## The background houses' windows: lit pixels kept, the midground's dull panes turned warm.
static func _town_windows(town: Texture2D) -> ImageTexture:
	var image := _image(town)
	var lit := Image.create(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8)
	for y in image.get_height():
		for x in image.get_width():
			var c := image.get_pixel(x, y)
			if _warm(c):
				lit.set_pixel(x, y, c)
			elif c.a > 0.5 and c.is_equal_approx(PANE) and _pane_count(image, x, y) <= 4:
				lit.set_pixel(x, y, PANE_GLOW)  # panes are tiny; the same beige in a big patch is plaster
	return ImageTexture.create_from_image(lit)


static func _pane_count(image: Image, cx: int, cy: int) -> int:
	var count := 0
	for y in range(maxi(cy - 2, 0), mini(cy + 3, image.get_height())):
		for x in range(maxi(cx - 2, 0), mini(cx + 3, image.get_width())):
			if image.get_pixel(x, y).is_equal_approx(PANE):
				count += 1
	return count


static func _warm(c: Color) -> bool:
	return c.a > 0.5 and c.get_luminance() > 0.55 and c.r - c.b > 0.2


static func _image(texture: Texture2D) -> Image:
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	return image


## Hard light rings instead of a smooth falloff, like pixel-art shading bands.
static func _rings() -> GradientTexture2D:
	var ramp := Gradient.new()
	ramp.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	ramp.offsets = PackedFloat32Array([0.0, 0.4, 0.7, 0.95])
	ramp.colors = PackedColorArray([Color(1, 1, 1), Color(0.6, 0.6, 0.6), Color(0.3, 0.3, 0.3), Color(0, 0, 0)])
	return _radial(ramp)


## Soft falloff for the pools on walls and snow.
static func _soft() -> GradientTexture2D:
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	ramp.colors = PackedColorArray([Color(1, 1, 1), Color(0.55, 0.55, 0.55), Color(0, 0, 0)])
	return _radial(ramp)


static func _radial(ramp: Gradient) -> GradientTexture2D:
	var texture := GradientTexture2D.new()
	texture.gradient = ramp
	texture.width = 64
	texture.height = 64
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	return texture
