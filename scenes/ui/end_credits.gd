extends CanvasLayer

const VIEW := Vector2(480, 270)
const FONT := preload("res://art/fonts/VT323-Regular.ttf")
const TITLE := preload("res://art/ui/coding_foxes_credits.png")
const SKY_SHADER := preload("res://scenes/ui/shaders/credits_sunset.gdshader")
const ROOFTOP := preload("res://assets/city/buildings/final_rooftop/final_rooftop.png")
const CITY := "res://assets/city/parallax/"
const IDLE := &"28_idle_with_walnut_in_beak"
const FLY := &"29_flying_with_walnut"
const LOOK := &"34_final_scene_looking_around"
const TITLE_PERCH := Vector2(327, 32)
const PERCHED_SPRITE_OFFSET := Vector2(2, -19)
const ROOF_CROW_POSITION := Vector2(70, 182)
const SKY_TRANSITION_SECONDS := 7.5
const DUSK_LIFT_SECONDS := 3.0  # the street lighting fades out this fast once the sunset starts
const TAKEOFF_START := 1.55
const TAKEOFF_SECONDS := 1.38
const FLIGHT_ANIMATION_SPEED := 0.85
const SCROLL_SPEED := 39.0
const ROLL_START := 1.5
const LAND_START := 3.45
const LAND_END := 5.2
const NAME_LINE := 28.0  # between the names under one role
const ROLE_GAP := 53.0  # from a role's last name to the next role
const THANKS_GAP := 150.0  # from the last name to the thank-you
const FINAL_Y := 114.0
const ROLE_NAMES := ["UI by", "Game Design by", "Programming by", "Pixel Art & Animation by", "Music & Sound by", "Playtesting by"]
const ENDING_ART := "res://assets/city/endings/"
const FIRE_FPS := 10.0
const FIREWORK := preload("res://assets/city/fx/firework_burst_32f.png")
const FIREWORK_AT := Vector2(402, 56)  # off to the side, clear of the credits
const Reckoning := preload("res://scenes/map/reckoning.gd")
const CityLights := preload("res://scenes/map/city_lights.gd")
const STEAM := preload("res://assets/consequences/smoke_dark.png")
## The two destinies with their own city; Ordinary keeps the sunset. sky tints the sky behind the
## city, backing fills the gaps between the buildings, roof tints the foreground rooftop.
const CITIES := {
	&"apocalypse": {"sky": Color.WHITE, "backing": Color("#77294c"), "roof": Color("#cf91b4")},
	&"miracle": {"sky": Color("#8a80cc"), "backing": Color("#39345f"), "roof": Color("#ffe4c4")},
}

## Each role's names, comma-separated; every name gets its own line.
@export var contributor_names: Dictionary[String, String] = {
	"UI by": "Boris Nikolov",
	"Game Design by": "Angel Angelov",
	"Programming by": "Yasen Katevski, Boris Nikolov, Angel Angelov",
	"Pixel Art & Animation by": "Dimitar Rupchin, Boris Nikolov, Angel Angelov",
	"Music & Sound by": "Yasen Katevski",
	"Playtesting by": "Yasen Katevski, Angel Angelov, Dimitar Rupchin, Boris Nikolov",
}

@onready var map_view: SubViewportContainer = $"../World/MapView"
@onready var street = $"../World/MapView/Viewport/Street"
@onready var return_button: Button = $ReturnButton

var _shot: CanvasLayer
var _roll: Node2D
var _perched_crow: AnimatedSprite2D
var _flying_crow: AnimatedSprite2D
var _roof_crow: AnimatedSprite2D
var _elapsed := 0.0
var _thanks_y := 0.0  # where the thank-you sits in the roll, after the last name


func _ready() -> void:
	return_button.pressed.connect(_return_to_menu)
	return_button.add_theme_font_override("font", FONT)
	return_button.add_theme_font_size_override("font_size", 39)
	return_button.add_theme_color_override("font_color", Color("#ffd38a"))
	return_button.add_theme_color_override("font_outline_color", Color("#36214e"))
	return_button.add_theme_constant_override("outline_size", 5)
	for style in [&"normal", &"hover", &"pressed", &"focus"]:
		return_button.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	set_process(false)


## `destiny` is apocalypse, ordinary or miracle. Left empty (the debug panel's preview button), it is
## whichever part of the destiny ring is fullest. `fire_saved` forces the Ordinary light-up (the debug
## panel); otherwise it comes from the run's choices (reckoning.gd).
func play(destiny: StringName = &"", fire_saved := false) -> void:
	if is_instance_valid(_shot):
		return
	var main := get_parent()
	if destiny == &"":
		destiny = main.get_node("CharacterFrameHUD").leading_destiny()
	fire_saved = fire_saved or Reckoning.fire_saved(street.dominoes.picked)
	Audio.to_ending(destiny)
	for path in ["MainMenu", "CharacterFrameHUD", "ChoiceRing", "DebugPanel"]:
		var ui := main.get_node(path) as CanvasLayer
		ui.hide()
		ui.process_mode = Node.PROCESS_MODE_DISABLED

	var live_sky: Sprite2D = street.get_node("SkyLayer/L1_sky_evening1")
	var screen_to_sky := live_sky.get_global_transform_with_canvas().affine_inverse()
	var texture_size := live_sky.texture.get_size()
	var material := ShaderMaterial.new()
	material.shader = SKY_SHADER
	material.set_shader_parameter("current_sky", live_sky.texture)
	material.set_shader_parameter("current_origin", (screen_to_sky * Vector2.ZERO) / texture_size)
	material.set_shader_parameter("current_span", (screen_to_sky.basis_xform(VIEW)) / texture_size)

	_shot = CanvasLayer.new()
	_shot.name = "CreditsShot"
	_shot.layer = 1
	street.get_viewport().add_child(_shot)
	street.process_mode = Node.PROCESS_MODE_DISABLED
	# starts at the street's dusk dim and lifts as the sunset comes in; a multiply overlay, because
	# the sunset sky is unshaded and would ignore a CanvasModulate
	var dusk := ColorRect.new()
	dusk.name = "DuskLift"
	dusk.size = VIEW
	dusk.z_index = 10
	dusk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dusk.color = street.city_lights.dusk.color
	var multiply := CanvasItemMaterial.new()
	multiply.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	dusk.material = multiply
	_shot.add_child(dusk)
	var lift := create_tween().set_trans(Tween.TRANS_SINE)
	lift.tween_property(dusk, "color", Color.WHITE, DUSK_LIFT_SECONDS)
	lift.tween_callback(dusk.queue_free)

	var sky := ColorRect.new()
	sky.name = "Sky"
	sky.size = VIEW
	sky.material = material
	_shot.add_child(sky)

	var grade := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if destiny == &"ordinary":
		grade.tween_method(func(value: float): material.set_shader_parameter("progress", value), 0.0, 1.0, SKY_TRANSITION_SECONDS)
		_drift(_add_city_layer("L1b_clouds_dusk.png", Vector2(145, 10), Color("#ffa0d6"), 0, grade))
		_add_city_layer("L2_hills_dusk.png", Vector2(0, 140), Color("#e775b2"), 0, grade)
	else:
		_add_destiny_sky(destiny, grade)

	_roll = Node2D.new()
	_roll.name = "Roll"
	_roll.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_roll.position.y = VIEW.y
	_roll.z_index = 1
	_shot.add_child(_roll)
	var title := Sprite2D.new()
	title.texture = TITLE
	title.centered = false
	title.position.x = (VIEW.x - TITLE.get_width() * 1.33) * 0.5
	title.scale = Vector2.ONE * 1.33
	_roll.add_child(title)
	_perched_crow = _make_crow(_roll, "PerchedCrow")
	_perched_crow.position = TITLE_PERCH + PERCHED_SPRITE_OFFSET
	_perched_crow.flip_h = true
	_perched_crow.hide()
	var y := 96.0
	for role: String in ROLE_NAMES:
		_add_line(role, y, 23, Color("#eed3ea"))
		y += 24.0
		for person in contributor_names.get(role, "[Name]").split(","):
			_add_line(person.strip_edges(), y, 32, Color("#fff3dc"))
			y += NAME_LINE
		y += ROLE_GAP - NAME_LINE
	_thanks_y = y - ROLE_GAP + THANKS_GAP
	_add_line("Thank you for playing", _thanks_y, 32, Color("#fff3dc"))
	_add_line("Return to menu", _thanks_y + 39.0, 28, Color("#ffd38a"))

	var roof_tint := Color("#d7a0c1")
	if destiny == &"ordinary":
		var towers := _add_city_layer("L3a_far_towers_dusk.png", Vector2(0, 145), Color("#cc83c6"), 2, grade)
		towers.name = "CityForeground"
		var town := _add_city_layer("L3b_distant_town_dusk.png", Vector2(0, 166), Color("#c882b8"), 2, grade)
		var midground := _add_city_layer("L4_midground_dusk.png", Vector2(0, 203), Color("#b27aaf"), 2, grade)
		_add_skyline_backing([towers, town, midground], Color("#573759"), grade)
		if fire_saved:
			_light_up([towers, town, midground])
	else:
		# the plain layers only give the backing its outline, so smoke over the roofs gets none
		var outline: Array[Sprite2D] = []
		for layer: Array in [["L3a_far_towers", 145], ["L3b_distant_town", 166], ["L4_midground", 203]]:
			outline.append(_add_city_layer("%s_%s.png" % [layer[0], destiny], Vector2(0, layer[1]), Color.WHITE, 2, grade))
			outline[-1].hide()
		_add_skyline_backing(outline, CITIES[destiny].backing, grade)
		var art: Texture2D = load(ENDING_ART + destiny + "_city.png")
		var city := _add_sprite(art, Vector2(0, VIEW.y - art.get_height()), 2)
		city.name = "CityForeground"
		city.hframes = int(art.get_width() / VIEW.x)  # a strip of frames when something burns
		if city.hframes > 1:
			var burn := city.create_tween().set_loops()
			burn.tween_method(func(f: float): city.frame = int(f) % city.hframes, 0.0, float(city.hframes), city.hframes / FIRE_FPS)
		roof_tint = CITIES[destiny].roof
		if destiny == &"miracle":
			_twinkle(city)
	if destiny != &"apocalypse":  # Apocalypse already moves: its city burns
		_snowfall()
	var roof := Sprite2D.new()
	roof.texture = ROOFTOP
	roof.centered = false
	roof.position = Vector2(-108, 196)
	roof.z_index = 3
	_shot.add_child(roof)
	grade.tween_property(roof, "modulate", roof_tint, SKY_TRANSITION_SECONDS)

	_roof_crow = _make_crow(_shot, "RoofCrow")
	_roof_crow.position = ROOF_CROW_POSITION
	_roof_crow.z_index = 4
	_roof_crow.play(LOOK)
	_flying_crow = _make_crow(_shot, "FlyingCrow")
	_flying_crow.z_index = 1
	_flying_crow.flip_h = true
	_flying_crow.hide()
	set_process(true)


func _process(delta: float) -> void:
	_elapsed += delta
	_roll.position.y = roundf(maxf(FINAL_Y - _thanks_y, VIEW.y - maxf(_elapsed - ROLL_START, 0.0) * SCROLL_SPEED))

	if _elapsed >= TAKEOFF_START and _roof_crow.visible:
		if _roof_crow.animation != FLY:
			_roof_crow.play(FLY, FLIGHT_ANIMATION_SPEED)
		var leave := clampf((_elapsed - TAKEOFF_START) / TAKEOFF_SECONDS, 0.0, 1.0)
		_roof_crow.position = ROOF_CROW_POSITION.lerp(Vector2(520, 47), leave).round()
		if leave >= 1.0:
			_roof_crow.hide()

	var perch := _roll.position + _perched_crow.position
	if _elapsed >= LAND_START and _elapsed < LAND_END:
		if not _flying_crow.visible:
			_flying_crow.show()
			_flying_crow.play(FLY, FLIGHT_ANIMATION_SPEED)
		var approach := inverse_lerp(LAND_START, LAND_END, _elapsed)
		var remaining := (1.0 - approach) * (1.0 - approach)
		var arc := Vector2(515.0 - perch.x, -97.0) * remaining
		arc.y -= 34.0 * sin(PI * approach)
		_flying_crow.position = (perch + arc).round()
	elif _elapsed >= LAND_END and not _perched_crow.visible:
		_flying_crow.hide()
		_perched_crow.show()
		_perched_crow.play(IDLE)

	if _roll.position.y <= FINAL_Y - _thanks_y:
		set_process(false)
		_show_return_button()


func _add_city_layer(file: String, at: Vector2, tint: Color, depth: int, grade: Tween) -> Sprite2D:
	var layer := Sprite2D.new()
	layer.texture = load(CITY + file)
	layer.centered = false
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	layer.position = at
	if at.x == 0.0:
		layer.position.x = floorf((VIEW.x - layer.texture.get_width()) * 0.5)
	layer.z_index = depth
	_shot.add_child(layer)
	grade.tween_property(layer, "modulate", tint, SKY_TRANSITION_SECONDS)
	return layer


## Ordinary after the fire: the town's windows come on block by block, closing in on the house the
## firefighters saved. It stutters on last, under a thin plume of steam.
const LIGHT_UP_START := 4.0
const LIGHT_UP_SECONDS := 7.0  # from the first block to the saved house
const ROOF_STEP := 3  # a roofline jump this tall starts a new building
const MIN_BLOCK := 10  # px; narrower buildings light with their neighbour
const BLOCK_WASH := Color(0.32, 0.18, 0.05)  # added warm light on a lit building
const SAVED_X := 312.0  # the saved house, in the midground skyline


func _light_up(layers: Array[Sprite2D]) -> void:
	var midground := layers[-1]
	var steam := _add_sprite(STEAM, Vector2.ZERO, midground.z_index)
	steam.hframes = 32
	steam.position = Vector2(SAVED_X - STEAM.get_width() / 32.0 * 0.5, _roof_y(midground, SAVED_X) - STEAM.get_height() + 6)
	steam.modulate = Color(1.5, 1.5, 1.6, 0.0)  # pale steam, not the fire's dark smoke
	_shot.move_child(steam, midground.get_index())  # the roof hides the plume's foot
	var drift := steam.create_tween().set_loops()
	drift.tween_property(steam, "frame", 31, 3.2).from(0)
	steam.create_tween().tween_property(steam, "modulate:a", 0.5, 3.0).set_delay(1.0)

	var reach := maxf(SAVED_X, VIEW.x - SAVED_X)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	for layer in layers:
		var body := CityLights._image(layer.texture)
		var lit := CityLights._town_windows(layer.texture)
		var panes := lit.get_image()
		for span: Vector2i in _blocks(body):
			var rect := Rect2i(span.x, 0, span.y, body.get_height())
			var block := Node2D.new()
			block.position = layer.position + Vector2(span.x, 0)
			block.z_index = layer.z_index
			block.modulate.a = 0.0
			_shot.add_child(block)
			_shot.move_child(block, layer.get_index() + 1)
			# the building itself warms, as if lit from its windows and the street below
			var wash := _region_sprite(layer.texture, rect, block)
			wash.material = add
			wash.modulate = BLOCK_WASH
			if not panes.get_region(rect).is_invisible():
				_region_sprite(lit, rect, block)
				# panes are 1-2 px, so a soft warm glow spills round them (city_lights.gd's halo)
				var halo_image := panes.get_region(rect)
				halo_image.resize(maxi(rect.size.x / 4, 1), maxi(rect.size.y / 4, 1), Image.INTERPOLATE_CUBIC)
				var halo := Sprite2D.new()
				halo.texture = ImageTexture.create_from_image(halo_image)
				halo.centered = false
				halo.scale = Vector2(rect.size) / Vector2(halo_image.get_size())
				halo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				halo.material = add
				halo.modulate = CityLights.TOWN_HALO
				block.add_child(halo)
			var on := block.create_tween()
			if layer == midground and SAVED_X >= block.position.x and SAVED_X < block.position.x + span.y:
				on.tween_interval(LIGHT_UP_START + LIGHT_UP_SECONDS + 0.9)
				for a in [1.0, 0.0, 1.0, 0.25, 1.0]:  # the saved house's power stutters back
					on.tween_property(block, "modulate:a", a, 0.04)
					on.tween_interval(0.12 if a < 1.0 else 0.22)
			else:
				var centre := block.position.x + span.y * 0.5
				on.tween_interval(LIGHT_UP_START + LIGHT_UP_SECONDS * (1.0 - absf(centre - SAVED_X) / reach))
				on.tween_property(block, "modulate:a", 1.0, 0.25)


func _region_sprite(texture: Texture2D, rect: Rect2i, parent: Node) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.region_enabled = true
	sprite.region_rect = rect
	parent.add_child(sprite)
	return sprite


## A skyline layer split into buildings: [x, width] spans, cut where the roofline steps by a few
## pixels. Slivers join the span before them.
func _blocks(image: Image) -> Array[Vector2i]:
	var tops := PackedInt32Array()
	for x in image.get_width():
		var top := image.get_height()
		for y in image.get_height():
			if image.get_pixel(x, y).a >= 0.9:
				top = y
				break
		tops.append(top)
	var spans: Array[Vector2i] = [Vector2i(0, 1)]
	for x in range(1, tops.size()):
		if absi(tops[x] - tops[x - 1]) >= ROOF_STEP and spans[-1].y >= MIN_BLOCK:
			spans.append(Vector2i(x, 1))
		else:
			spans[-1].y += 1
	return spans


## The top of the first solid pixel in a skyline layer's column at screen x.
func _roof_y(layer: Sprite2D, x: float) -> float:
	var image := layer.texture.get_image()
	if image.is_compressed():
		image.decompress()
	var column := clampi(int(x - layer.position.x), 0, image.get_width() - 1)
	for y in image.get_height():
		if image.get_pixel(column, y).a >= 0.9:
			return layer.position.y + y
	return layer.position.y


## Clouds sway slowly side to side, so the sky is never a still picture.
func _drift(clouds: Sprite2D) -> void:
	var sway := clouds.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	sway.tween_property(clouds, "position:x", clouds.position.x + 24.0, 12.0)
	sway.tween_property(clouds, "position:x", clouds.position.x, 12.0)


## Ordinary and Miracle: snow keeps falling over the city. The distant sheet falls behind the credits,
## the nearer one in front of the skyline.
const SNOW_SHEETS := [["snowfall_distant_32f.png", 0, 0.6], ["snowfall_mid_32f.png", 2, 0.8]]


func _snowfall() -> void:
	for sheet: Array in SNOW_SHEETS:
		var texture: Texture2D = load("res://assets/city/fx/" + sheet[0])
		var tile := texture.get_height()  # square frames
		var flakes: Array[Sprite2D] = []
		for x in range(0, int(VIEW.x), tile):
			for y in range(0, int(VIEW.y), tile):
				var sprite := _add_sprite(texture, Vector2(x, y), sheet[1])
				sprite.hframes = 32
				sprite.modulate.a = sheet[2]
				flakes.append(sprite)
		var step := func(f: float) -> void:
			for sprite in flakes:
				if is_instance_valid(sprite):
					sprite.frame = int(f) % 32
		create_tween().set_loops().tween_method(step, 0.0, 32.0, 3.2)


## Miracle: the city's warm windows and string lights twinkle. Its brightest warm pixels split into
## two random sets that glow in turn.
func _twinkle(city: Sprite2D) -> void:
	var image := CityLights._image(city.texture)
	var sets := [Image.create(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8),
		Image.create(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8)]
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for y in image.get_height():
		for x in image.get_width():
			var c := image.get_pixel(x, y)
			if c.a > 0.9 and c.r > 0.75 and c.r > c.b + 0.25:  # warm and bright: a lit pane or a bulb
				sets[rng.randi() % 2].set_pixel(x, y, c)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	for i in sets.size():
		var glow := _add_sprite(ImageTexture.create_from_image(sets[i]), city.position, city.z_index)
		glow.material = add
		glow.modulate.a = 0.0
		var pulse := glow.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		pulse.tween_interval(0.7 * i)
		pulse.tween_property(glow, "modulate:a", 0.6, 0.7)
		pulse.tween_property(glow, "modulate:a", 0.0, 0.7)
		pulse.tween_interval(0.7 * (1 - i))


func _add_sprite(texture: Texture2D, at: Vector2, depth: int) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = at
	sprite.z_index = depth
	_shot.add_child(sprite)
	return sprite


## Apocalypse and Miracle: their sky fades in over the street's. Miracle also gets a fireworks show.
func _add_destiny_sky(destiny: StringName, grade: Tween) -> void:
	var sky := _add_sprite(load(CITY + "L1_sky_%s.png" % destiny), Vector2(0, -60), 0)
	var tint: Color = CITIES[destiny].sky
	sky.modulate = Color(tint, 0.0)
	grade.tween_property(sky, "modulate:a", 1.0, SKY_TRANSITION_SECONDS)
	_drift(_add_city_layer("L1b_clouds_%s.png" % destiny, Vector2(145, 10), tint, 0, grade))
	_add_city_layer("L2_hills_%s.png" % destiny, Vector2(0, 140), tint, 0, grade)
	if destiny != &"miracle":
		return
	for i in FIREWORK_SPOTS.size():
		_launcher(i)


## Miracle: a fireworks show over the city. Each launch point fires shells one after another (the
## sheets draw the rocket rising, then the burst), in turn with the others, so the sky is never empty
## for long. Shells vary in colour, sheet, size and where exactly they go up; the near ones are bigger.
const FIREWORK_COOL := preload("res://assets/city/fx/firework_burst_cool_32f.png")
const FIREWORK_SPOTS: Array[Vector2] = [FIREWORK_AT, Vector2(62, 52), Vector2(446, 104), Vector2(30, 112),
	Vector2(356, 30), Vector2(118, 26), Vector2(240, 18), Vector2(300, 78)]
const FIREWORK_TINTS: Array[Color] = [Color.WHITE, Color("#ffd27a"), Color("#ff8fb8"), Color("#9fe0ff"),
	Color("#b8ff9a"), Color("#d6a8ff")]


func _launcher(index: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7919 * (index + 1)
	await get_tree().create_timer(0.6 + index * 0.55, false).timeout
	while is_instance_valid(_shot):
		_shell(FIREWORK_SPOTS[index] + Vector2(rng.randf_range(-14, 14), rng.randf_range(-8, 8)), rng)
		if rng.randf() < 0.3:  # now and then a quick second shell beside the first
			await get_tree().create_timer(0.25, false).timeout
			if not is_instance_valid(_shot):
				return
			_shell(FIREWORK_SPOTS[index] + Vector2(rng.randf_range(-24, 24), rng.randf_range(-12, 6)), rng)
		await get_tree().create_timer(rng.randf_range(1.6, 3.4), false).timeout


func _shell(at: Vector2, rng: RandomNumberGenerator) -> void:
	var burst := _add_sprite(FIREWORK if rng.randf() < 0.55 else FIREWORK_COOL, at.round(), 0)
	burst.hframes = 32
	burst.centered = true
	var size_roll := rng.randf()
	burst.scale = Vector2.ONE * (1.0 if size_roll < 0.25 else (3.0 if size_roll > 0.9 else 2.0))  # whole pixels only
	burst.flip_h = rng.randf() < 0.5
	var tint: Color = FIREWORK_TINTS[rng.randi() % FIREWORK_TINTS.size()]
	burst.modulate = tint
	var seconds := rng.randf_range(1.4, 1.9)
	var play := burst.create_tween()
	play.tween_property(burst, "frame", 31, seconds).from(0)
	play.tween_callback(burst.queue_free)
	# a soft flash of its colour lights the sky as it bursts (the sheet's rocket rises for the first third)
	var flash := _add_sprite(_flash_texture(), at.round(), 0)
	flash.centered = true
	flash.scale = burst.scale * 1.3
	flash.modulate = Color(tint, 0.0)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	flash.material = add
	var light := flash.create_tween()
	light.tween_interval(seconds * 0.34)
	light.tween_property(flash, "modulate:a", 0.75, 0.08)
	light.tween_property(flash, "modulate:a", 0.0, seconds * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	light.tween_callback(flash.queue_free)
	if burst.scale.x > 1.0 or rng.randf() < 0.35:  # the big ones and some others are heard, not every shell
		Audio.sfx(&"firework_pop")


var _flash: GradientTexture2D


func _flash_texture() -> GradientTexture2D:
	if _flash == null:
		_flash = GradientTexture2D.new()
		_flash.fill = GradientTexture2D.FILL_RADIAL
		_flash.fill_from = Vector2(0.5, 0.5)
		_flash.fill_to = Vector2(1.0, 0.5)
		_flash.width = 48
		_flash.height = 48
		var ramp := Gradient.new()
		ramp.colors = PackedColorArray([Color(1, 1, 1, 0.55), Color(1, 1, 1, 0.0)])
		_flash.gradient = ramp
	return _flash


func _add_skyline_backing(layers: Array[Sprite2D], dusk_color: Color, grade: Tween) -> void:
	var tops := PackedInt32Array()
	tops.resize(int(VIEW.x))
	tops.fill(int(VIEW.y) - 1)
	for sprite in layers:
		var image := sprite.texture.get_image()
		for x in tops.size():
			var source_x := x - int(sprite.position.x)
			if source_x < 0 or source_x >= image.get_width():
				continue
			for y in mini(image.get_height(), tops[x] - int(sprite.position.y)):
				if image.get_pixel(source_x, y).a >= 0.9:
					tops[x] = int(sprite.position.y) + y
					break

	var outline := PackedVector2Array([Vector2(0, VIEW.y), Vector2(0, tops[0])])
	for x in range(1, tops.size()):
		if tops[x] != tops[x - 1]:
			outline.append(Vector2(x, tops[x - 1]))
			outline.append(Vector2(x, tops[x]))
	outline.append(Vector2(VIEW.x, tops[-1]))
	outline.append(VIEW)
	var backing := Polygon2D.new()
	backing.polygon = outline
	backing.color = Color("#625570")
	backing.z_index = layers[0].z_index
	_shot.add_child(backing)
	_shot.move_child(backing, layers[0].get_index())
	grade.tween_property(backing, "color", dusk_color, SKY_TRANSITION_SECONDS)


func _make_crow(parent: Node, crow_name: String) -> AnimatedSprite2D:
	var animated := AnimatedSprite2D.new()
	animated.name = crow_name
	animated.sprite_frames = street.crow.sprite_frames
	animated.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	parent.add_child(animated)
	return animated


func _add_line(text: String, y: float, size: int, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size = Vector2(VIEW.x, size + 4)
	label.position.y = y - label.size.y * 0.5
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color("#36214e"))
	label.add_theme_constant_override("outline_size", 3)
	_roll.add_child(label)


func _show_return_button() -> void:
	var at := Vector2(VIEW.x * 0.5, FINAL_Y + 39.0)
	var map_scale := map_view.size / VIEW
	var screen_at := map_view.get_global_transform() * (at * map_scale)
	return_button.add_theme_font_size_override("font_size", roundi(28 * map_scale.y * map_view.scale.y))
	return_button.position = screen_at - return_button.size * 0.5
	_roll.get_child(-1).hide()
	return_button.show()
	return_button.grab_focus()


func _return_to_menu() -> void:
	get_tree().reload_current_scene()
