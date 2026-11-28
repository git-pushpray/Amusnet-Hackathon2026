extends Node2D
## Dresses the street as a destiny chain grows. The distant sound comes first; then, ahead of the
## crow, a trail spreads down the pavement, the street lamps change one after another, the
## background changes layer by layer from the horizon in, the rooftops are dressed, the villagers
## react and the snow changes colour. The ordinary path changes nothing.

const DESTINY := "res://assets/city/destiny/"
const PARALLAX := "res://assets/city/parallax/"
const LAMP := preload("res://assets/city/props/street_lamp.png")
const BUTTERFLY := preload("res://art/ui/choice/pixel_butterfly_centered.png")
## Background layers, far to near: [parallax node, file stem, miracle tint]. The miracle art is
## close to the dusk art, so each layer also takes a colour of its own.
const LAYERS := [
	["FarTowers", "L3a_far_towers", Color(0.85, 1.15, 1.25)], ["Hills", "L2_hills", Color(0.95, 1.2, 0.9)],
	["Town", "L3b_distant_town", Color(1.25, 1.05, 0.8)], ["Midground", "L4_midground", Color(1.2, 0.9, 1.1)],
	["Clouds", "L1b_clouds", Color(1.35, 1.0, 1.15)], ["SkyLayer", "L1_sky", Color(1.0, 0.95, 1.35)]]
const HEARD_FIRST := 0.8   # seconds the distant sound plays before anything changes on screen
const LAYER_SECONDS := 0.9 # gap between background layers
const LAMP_GAP := 0.7      # gap before the first lamp; each next one comes sooner
const LAMP_SPEEDUP := 0.78
const TRAIL_STEP := 28.0
const SNOW_SECONDS := 6.0
const ASH := Color(0.55, 0.52, 0.52)
const VIOLET_DIM := Color(0.55, 0.45, 0.8)

var street: Node2D
## The chain that grew last; the bus and the colour of sky and snow follow it.
var latest: StringName = &""
var _embers: CPUParticles2D
var _balloons: Timer


func setup(owner_street: Node2D, hud: Node) -> void:
	street = owner_street
	hud.destiny_pushed.connect(_on_pushed)


func _on_pushed(ending: StringName) -> void:
	if ending == &"ordinary":
		return
	latest = ending
	var sound := StringName("distant_" + ending)
	Audio.volume(sound, 0.35)
	Audio.sfx(sound)
	await _wait(HEARD_FIRST)
	var ahead: float = street.crow.position.x + 40.0
	_clear_other(ending, ahead)
	_trail(ending)
	_lamps(ending, ahead)
	_sky(ending)
	_roofs(ending, ahead)
	_people(ending)
	_snow(ending)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


func _sprite(file: String, parent: Node, at: Vector2, size: float, group: StringName) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(DESTINY + file)
	sprite.position = at
	sprite.scale = Vector2.ONE * size
	sprite.modulate.a = 0.0
	sprite.add_to_group(group)
	parent.add_child(sprite)
	return sprite


## The crimson crack without the snowy slab around it, so it reads as a split in what it lies on.
func _crack(parent: Node, at: Vector2, size: Vector2, group: StringName) -> Sprite2D:
	var crack := _sprite("crack_crimson.png", parent, at, 1.0, group)
	crack.region_enabled = true
	crack.region_rect = Rect2(6, 24, 52, 20)
	crack.scale = size
	return crack


func _fade_in(node: CanvasItem, delay: float, seconds := 0.4) -> void:
	var tween := node.create_tween()
	tween.tween_interval(delay)
	tween.tween_property(node, "modulate:a", 1.0, seconds)


## A new chain takes over the dressing the other one left ahead of the crow.
func _clear_other(ending: StringName, ahead: float) -> void:
	var other := &"dress_miracle" if ending == &"apocalypse" else &"dress_apocalypse"
	for node: Node2D in get_tree().get_nodes_in_group(other):
		if node.global_position.x > ahead:
			var tween := node.create_tween()
			tween.tween_property(node, "modulate:a", 0.0, 0.5)
			tween.tween_callback(node.queue_free)
	if _balloons and ending == &"apocalypse":
		_balloons.stop()


## 1. Glowing violet footprints from the spilled paint, or confetti where the dog chased the balloon.
func _trail(ending: StringName) -> void:
	var ground: Node2D = street.get_node("Ground")
	var end_x: float = street.CURB_X - 16.0
	if ending == &"apocalypse":
		_lay("footprints_glow.png", ground, street.get_node("PaintCans").position.x + 24.0, end_x, 0.0, &"dress_apocalypse")
	else:
		var dog_x: float = street.get_node("Props/Dog").position.x
		_lay("confetti_snow.png", ground, dog_x, dog_x - 320.0, -14.0, &"dress_miracle")
		_lay("confetti_snow.png", ground, dog_x + TRAIL_STEP, end_x, -14.0, &"dress_miracle")


## Lays decals on the pavement from `from_x` to `to_x`, one after another.
func _lay(file: String, parent: Node, from_x: float, to_x: float, lift: float, group: StringName) -> void:
	var step := TRAIL_STEP * signf(to_x - from_x)
	var count := int(absf(to_x - from_x) / TRAIL_STEP)
	for i in count + 1:
		var decal := _sprite(file, parent, Vector2(from_x + step * i, street.GROUND), 0.5, group)
		decal.offset.y = lift
		_fade_in(decal, i * 0.09, 0.3)


## 2. The lamps ahead bend into flickering violet lamps one after another, faster each time,
## or red lanterns and fairy lights light up from lamp to lamp.
func _lamps(ending: StringName, ahead: float) -> void:
	var lamps: Array[Sprite2D] = []
	for node in street.get_node("Props").get_children():
		if node is Sprite2D and node.texture in [LAMP, load(DESTINY + "lamp_bent_violet.png")] and node.position.x + 32.0 > ahead:
			lamps.append(node)
	lamps.sort_custom(func(a: Sprite2D, b: Sprite2D): return a.position.x < b.position.x)
	var gap := LAMP_GAP
	for lamp in lamps:
		await _wait(gap)
		gap *= LAMP_SPEEDUP
		if ending == &"apocalypse":
			_bend(lamp)
		else:
			_light_up(lamp)


func _bend(lamp: Sprite2D) -> void:
	if lamp.offset.y == 0.0:  # shear around the foot, not the top-left corner
		lamp.position.y += 64.0
		lamp.offset.y = -64.0
	var tween := lamp.create_tween()
	tween.tween_property(lamp, "skew", -0.4, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(func(): lamp.texture = load(DESTINY + "lamp_bent_violet.png"))
	tween.tween_property(lamp, "skew", 0.0, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_flicker.bind(lamp))


func _flicker(lamp: Sprite2D) -> void:
	var tween := lamp.create_tween().set_loops()
	tween.tween_property(lamp, "modulate", VIOLET_DIM, 0.05)
	tween.tween_property(lamp, "modulate", Color.WHITE, 0.05)
	tween.tween_interval(randf_range(0.3, 1.2))
	lamp.set_meta(&"flicker", tween)


func _light_up(lamp: Sprite2D) -> void:
	if lamp.has_meta(&"flicker"):
		(lamp.get_meta(&"flicker") as Tween).kill()
		lamp.remove_meta(&"flicker")
		lamp.modulate = Color.WHITE
		lamp.texture = LAMP
	var top := lamp.position + Vector2(0, lamp.offset.y)  # top-left of the lamp cell, bent or not
	var lantern := _sprite("lantern_red.png", street.get_node("Props"), top + Vector2(44, 24), 0.3, &"dress_miracle")
	lantern.scale = Vector2.ZERO
	var pop := lantern.create_tween().set_parallel()
	pop.tween_property(lantern, "modulate:a", 1.0, 0.2)
	pop.tween_property(lantern, "scale", Vector2.ONE * 0.3, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var lights := _sprite("fairy_lights.png", street.get_node("Props"), top + Vector2(60, 49), 0.5, &"dress_miracle")
	_fade_in(lights, 0.15)


## 3. The background changes one layer at a time, from the horizon in.
func _sky(ending: StringName) -> void:
	for layer in LAYERS:
		var sprite: Sprite2D = street.get_node(layer[0]).get_child(0)
		var next: Texture2D = load("%s%s_%s.png" % [PARALLAX, layer[1], ending])
		var tint: Color = layer[2] if ending == &"miracle" else Color.WHITE
		var cover := sprite.duplicate() as Sprite2D  # fades in over the old one, then replaces it
		cover.texture = next
		cover.modulate = Color(tint, 0.0)
		sprite.add_sibling(cover)
		var tween := cover.create_tween()
		tween.tween_property(cover, "modulate:a", 1.0, LAYER_SECONDS * 1.4)
		tween.tween_callback(func():
			sprite.texture = next
			sprite.modulate = tint
			cover.queue_free())
		await _wait(LAYER_SECONDS)


## 4. Rooftops ahead: cracks, floating debris, eerie windows and a rift in the sky; or bunting,
## fairy lights, a small festive tree and balloons rising past.
func _roofs(ending: StringName, ahead: float) -> void:
	var group := StringName("dress_" + ending)
	var parent: Node2D = street.get_node("Buildings")
	var buildings: Array[Sprite2D] = []
	for node in parent.get_children():
		if node is Sprite2D and node.texture and "/buildings/" in node.texture.resource_path and node.position.x > ahead - 60.0:
			buildings.append(node)
	buildings.sort_custom(func(a: Sprite2D, b: Sprite2D): return a.position.x < b.position.x)
	if ending == &"apocalypse":
		_fade_in(_sprite("rift_crimson.png", parent, Vector2(ahead + 260.0, 30.0), 0.8, group), 0.5, 2.0)
	else:
		_start_balloons()
	for i in buildings.size():
		var house := buildings[i]
		var image := house.texture.get_image()
		var used := image.get_used_rect()
		var roof := house.position + Vector2(used.get_center().x, _roofline(image, used.get_center().x))
		var delay := i * 0.3
		if ending == &"apocalypse":
			_fade_in(_crack(parent, roof + Vector2(0, 10), Vector2.ONE * 0.4, group), delay)
			_fade_in(_sprite("window_eerie.png", parent, roof + Vector2(randf_range(-12, 12), used.size.y * 0.4), 0.25, group), delay + 0.15)
			if i % 2 == 0:
				var debris := _sprite("debris_floating.png", parent, Vector2(roof.x + 8.0, maxf(roof.y - 18.0, 24.0)), 0.35, group)
				_fade_in(debris, delay)
				var bob := debris.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
				bob.tween_property(debris, "position:y", debris.position.y - 4.0, 1.2)
				bob.tween_property(debris, "position:y", debris.position.y, 1.2)
		else:
			var file: String = ["bunting_string.png", "fairy_lights.png", "festive_tree_small.png"][i % 3]
			_fade_in(_sprite(file, parent, roof + Vector2(0, -9), 0.45, group), delay)  # feet on the roof


## First solid pixel down the column `x`: the roof, under any faint glow or snow above it.
func _roofline(image: Image, x: int) -> float:
	for y in image.get_height():
		if image.get_pixel(x, y).a > 0.8:
			return y
	return 0.0


## Balloons keep rising past the rooftops for the rest of the run.
func _start_balloons() -> void:
	if _balloons:
		_balloons.start()
		return
	_balloons = Timer.new()
	_balloons.wait_time = 1.6
	_balloons.timeout.connect(_release_balloon)
	add_child(_balloons)
	_balloons.start()


func _release_balloon() -> void:
	var camera: Camera2D = street.camera
	var x := camera.get_screen_center_position().x + randf_range(-220.0, 220.0)
	var balloon := Sprite2D.new()
	balloon.texture = load(DESTINY + ("balloons_bunch.png" if randf() < 0.25 else "balloon_single.png"))
	balloon.scale = Vector2.ONE * 0.4
	balloon.modulate = Color.from_hsv(randf(), 0.45, 1.0)
	balloon.position = Vector2(x, 290.0)
	balloon.add_to_group(&"dress_miracle")
	street.get_node("Buildings").add_child(balloon)
	var rise := balloon.create_tween().set_parallel()
	rise.tween_property(balloon, "position:y", -60.0, randf_range(7.0, 10.0))
	rise.tween_method(func(t: float): balloon.rotation = sin(t * 3.0) * 0.15, 0.0, 10.0, 10.0)
	rise.chain().tween_callback(balloon.queue_free)


## 7. Villagers hurry and glance back, some turning home; or slow down, hop and drift to the dog.
func _people(ending: StringName) -> void:
	var dog_x: float = street.get_node("Props/Dog").position.x
	for i in street.npcs.size():
		street.npcs[i].react(ending, dog_x, i % 2 == 0)


## 8. The snow slowly turns to grey ash with a few red embers, or picks up soft confetti colours.
func _snow(ending: StringName) -> void:
	var snow: Node2D = street.get_node("Snow")
	for flake in snow.get_children():
		if flake is Sprite2D:
			var tint := ASH if ending == &"apocalypse" else Color.from_hsv(randf(), 0.35, 1.0)
			flake.create_tween().tween_property(flake, "modulate", tint, SNOW_SECONDS)
	if ending == &"apocalypse" and not _embers:
		_embers = _make_embers()
		snow.add_child(_embers)
	if _embers:
		_embers.emitting = ending == &"apocalypse"


func _make_embers() -> CPUParticles2D:
	var dot := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	dot.fill(Color.WHITE)
	var embers := CPUParticles2D.new()
	embers.texture = ImageTexture.create_from_image(dot)
	embers.amount = 14
	embers.lifetime = 9.0
	embers.preprocess = 4.0
	embers.position = Vector2(240, -8)
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.emission_rect_extents = Vector2(260, 4)
	embers.direction = Vector2(0.2, 1)
	embers.spread = 25.0
	embers.gravity = Vector2(0, 6)
	embers.initial_velocity_min = 12.0
	embers.initial_velocity_max = 24.0
	var fade := Gradient.new()
	fade.set_color(0, Color(1.0, 0.45, 0.2))
	fade.set_color(1, Color(0.8, 0.1, 0.1, 0.0))
	embers.color_ramp = fade
	embers.scale_amount_min = 0.5
	embers.scale_amount_max = 1.0
	return embers


## 5. Before the bus comes: a red crack splits the crossroad, or balloons drift over the crossing.
func dress_crossing(lane_at: Callable) -> void:
	if latest == &"apocalypse":
		var crack := _crack(street.get_node("Ground"), lane_at.call(196.0), Vector2(0.0, 0.8), &"dress_apocalypse")
		crack.modulate.a = 1.0
		crack.create_tween().tween_property(crack, "scale:x", 2.2, 0.5).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	elif latest == &"miracle":
		for i in 4:
			var balloon := _sprite("balloon_single.png", street.get_node("Props"), lane_at.call(200.0) + Vector2(-90 + i * 50, 30), 0.4, &"dress_miracle")
			balloon.modulate = Color.from_hsv(randf(), 0.45, 1.0)
			var drift := balloon.create_tween().set_parallel()
			drift.tween_property(balloon, "modulate:a", 1.0, 0.5)
			drift.tween_property(balloon, "position", balloon.position + Vector2(randf_range(-30, 30), -200), randf_range(6.0, 9.0)).set_delay(i * 0.4)


## 6. A tiny butterfly flutters from the chosen thing towards where its consequence will appear.
func butterfly(from: Vector2, ending: StringName) -> void:
	var to: Vector2 = street.get_node("Ground/CrossRoad").position + Vector2(200, 30)
	for node in street.get_node("Props").get_children():
		if node is Sprite2D and node.texture == LAMP and node.position.x > from.x + 40.0:
			to = node.position + Vector2(40, 10)  # the first lamp the chain will reach
			break
	var fly := Sprite2D.new()
	fly.texture = BUTTERFLY
	fly.scale = Vector2.ONE * 0.25
	fly.z_index = 6
	fly.position = from
	fly.modulate = Color(1.4, 0.9, 1.3) if ending == &"miracle" else Color(1.2, 0.8, 1.5)
	street.add_child(fly)
	var seconds := clampf(from.distance_to(to) / 70.0, 1.5, 4.0)
	var flap := fly.create_tween().set_loops()
	flap.tween_property(fly, "scale:x", 0.06, 0.09)
	flap.tween_property(fly, "scale:x", 0.25, 0.09)
	var path := fly.create_tween()
	path.tween_method(func(k: float): fly.position = from.lerp(to, k) + Vector2(0, sin(k * TAU * 3.0) * 8.0 - 30.0 * sin(k * PI)), 0.0, 1.0, seconds)
	path.tween_property(fly, "modulate:a", 0.0, 0.4)
	path.tween_callback(fly.queue_free)
