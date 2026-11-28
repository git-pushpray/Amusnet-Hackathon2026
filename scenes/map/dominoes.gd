extends Node2D
## The butterfly effect. Each option of each choice sets off a fixed list of consequences. Each one
## plays out on screen in front of the crow (now, further down the street, at the crossroad, over the
## rooftops in the pigeon chase, or on the final rooftop), and only when it happens does it add one
## step to the ending it belongs to. Doing nothing (letting the clock run out) adds to Ordinary.
##
## Good and evil are fixed per option, never shown:
##   bag:  Peck = Apocalypse, Leave = Miracle
##   cat:  Wake = Apocalypse, Leave = Miracle
##   cart: Pull = Miracle,    Leave = Apocalypse
##
## Every visual here is a PLACEHOLDER built from art already in the repo. The art list in the vault
## note "Consequences and Art" says what each one should become.

const DETAILS := "res://assets/city/details/"
const DESTINY := "res://assets/city/destiny/"
const NPC := "res://assets/city/npc/"
const STEPS := 16                 # ring steps for a full destiny ring
const DO_NOTHING_STEPS := 4       # a timed-out choice: the world just goes on
const AHEAD := 170.0              # a street consequence starts when the crow is this far from its spot
const CHAIN_GAP := 0.35           # pause between one immediate consequence appearing and the next starting
const CHAIN_LIMIT := 4.0          # never let one slow consequence hold up the rest of the chain

## Choices: the label on the ring -> choice id.
const CHOICES := {"Peck": &"bag", "Wake": &"cat", "Pull": &"cart"}
## Which ending each option feeds.
const SIDE := {
	&"bag": {&"act": &"apocalypse", &"leave": &"miracle"},
	&"cat": {&"act": &"apocalypse", &"leave": &"miracle"},
	&"cart": {&"act": &"miracle", &"leave": &"apocalypse"}}

## id: [choice, option, when, street x]. `when`:
##   chain     plays the moment the choice closes, one after another in this order, each starting as the
##             one before it appears on screen (every option has at least three)
##   soon      starts with the chain but waits for its own moment (a balloon reaching a line)
##   street    when the crow comes near x
##   crossroad, chase, ending   when the run reaches that place
const LIST := {
	# bag, Peck
	&"peck_bell": [&"bag", &"act", &"chain", 0.0],
	&"peck_crumbs": [&"bag", &"act", &"chain", 0.0],
	&"peck_pigeons": [&"bag", &"act", &"chain", 0.0],
	&"peck_late_rider": [&"bag", &"act", &"crossroad", 0.0],
	&"peck_flock": [&"bag", &"act", &"chase", 0.0],
	&"peck_roof_pigeon": [&"bag", &"act", &"ending", 0.0],
	# bag, Leave
	&"bag_cheerful_bell": [&"bag", &"leave", &"chain", 0.0],
	&"bag_cat_rolls": [&"bag", &"leave", &"chain", 0.0],
	&"bag_neighbour_waves": [&"bag", &"leave", &"chain", 0.0],
	&"bag_buys_balloon": [&"bag", &"leave", &"soon", 0.0],
	&"bag_pizza_window": [&"bag", &"leave", &"street", 1300.0],
	&"bag_warm_window": [&"bag", &"leave", &"ending", 0.0],
	# cat, Wake
	&"wake_paint": [&"cat", &"act", &"chain", 0.0],
	&"wake_barking": [&"cat", &"act", &"chain", 0.0],
	&"wake_glow_trail": [&"cat", &"act", &"chain", 0.0],
	&"wake_flowerpot": [&"cat", &"act", &"chain", 0.0],
	&"wake_dog_hides": [&"cat", &"act", &"street", 1450.0],
	&"wake_bus_skid": [&"cat", &"act", &"crossroad", 0.0],
	&"wake_blackout": [&"cat", &"act", &"chase", 0.0],
	&"wake_paw_roofs": [&"cat", &"act", &"chase", 0.0],
	&"wake_glowing_cat": [&"cat", &"act", &"ending", 0.0],
	# cat, Leave
	&"cat_settles": [&"cat", &"leave", &"chain", 0.0],
	&"cat_petted_scarf": [&"cat", &"leave", &"chain", 0.0],
	&"cat_mural_start": [&"cat", &"leave", &"chain", 0.0],
	&"cat_scarf_zebra": [&"cat", &"leave", &"crossroad", 0.0],
	&"cat_mural_done": [&"cat", &"leave", &"crossroad", 0.0],
	&"cat_on_chimney": [&"cat", &"leave", &"ending", 0.0],
	# cart, Pull
	&"pull_dog_chase": [&"cart", &"act", &"chain", 0.0],
	&"pull_kids_balloons": [&"cart", &"act", &"chain", 0.0],
	&"pull_busker": [&"cart", &"act", &"chain", 0.0],
	&"pull_cart_rolls": [&"cart", &"act", &"chain", 0.0],
	&"pull_laundry": [&"cart", &"act", &"soon", 0.0],
	&"pull_bus_stops": [&"cart", &"act", &"crossroad", 0.0],
	&"pull_festival": [&"cart", &"act", &"chase", 0.0],
	&"pull_cable_balloons": [&"cart", &"act", &"chase", 0.0],
	&"pull_fireworks": [&"cart", &"act", &"ending", 0.0],
	# cart, Leave
	&"cart_dog_sulks": [&"cart", &"leave", &"chain", 0.0],
	&"cart_seller_unties": [&"cart", &"leave", &"chain", 0.0],
	&"cart_seller_walks": [&"cart", &"leave", &"chain", 0.0],
	&"cart_bus_runs_red": [&"cart", &"leave", &"crossroad", 0.0],
	&"cart_cable_short": [&"cart", &"leave", &"chase", 0.0],
	&"cart_dark_smoke": [&"cart", &"leave", &"ending", 0.0],
	# where the chains meet (added by _crossovers, never chosen directly)
	&"meet_balloon_pops": [&"", &"", &"soon", 0.0],      # Wake then Pull: no dog to chase it
	&"meet_glow_art": [&"", &"", &"chain", 0.0],         # Pull then Wake: the crowd paints with the glow
	&"meet_two_balloons": [&"", &"", &"soon", 0.0],      # Leave the bag then Pull: the rider's balloon too
}
## Consequences of a crossover: id -> ending.
const MEET_SIDE := {&"meet_balloon_pops": &"apocalypse", &"meet_glow_art": &"miracle", &"meet_two_balloons": &"miracle"}

var street: Node2D
var hud: Node
var picked := {}            # choice -> act / leave / timeout
var fired := {}             # consequence id -> true once it has started
var shown: Array[StringName] = []  # consequences in the order they appeared on screen
var _street_queue: Array[StringName] = []
var _later := {&"crossroad": [], &"chase": [], &"ending": []}

## Read by the street.
var dog_hiding := false     # the woken cat sent the dog under the cart
var crowd := false          # the busker has a crowd
var bus_mult := 1.0         # bus speed
var bus_shake := 1.0
var bus_delay := 0.0        # seconds the bus waits behind the late rider
var bus_skids := false
var bus_stops_for_dog := false

var _grandma: Sprite2D
var _laundry_work: Tween
var _line_shirts: Array[Polygon2D] = []
var _pigeons: Array[Sprite2D] = []


func setup(owner_street: Node2D, frame_hud: Node) -> void:
	street = owner_street
	hud = frame_hud
	hud.destiny_steps = STEPS
	_always_there()


# ---------------------------------------------------------------- choosing and counting

## The street calls this when a choice closes. `outcome` is act, leave or timeout.
func chosen(label: String, outcome: StringName) -> void:
	if not CHOICES.has(label):
		return
	var choice: StringName = CHOICES[label]
	picked[choice] = outcome
	if outcome == &"timeout":
		hud.add_destiny(&"ordinary", float(DO_NOTHING_STEPS) / STEPS)
		Audio.sfx(&"destiny_ordinary")
		return
	var chain: Array[StringName] = []
	for id: StringName in LIST:
		var spec: Array = LIST[id]
		if spec[0] == choice and spec[1] == outcome and _allowed(id):
			if spec[2] == &"chain":
				chain.append(id)
			else:
				_schedule(id)
	for id in _crossovers(choice, outcome):
		if LIST[id][2] == &"chain":
			chain.insert(mini(2, chain.size()), id)
		else:
			_schedule(id)
	_play_chain(chain)


## The immediate consequences, one after another: each starts as the one before it shows on screen.
func _play_chain(chain: Array[StringName]) -> void:
	for id in chain:
		_run(id)
		var waited := 0.0
		while not shown.has(id) and waited < CHAIN_LIMIT:
			await street.ticked
			waited += get_process_delta_time()
		await _wait(CHAIN_GAP)


func _allowed(id: StringName) -> bool:
	if dog_hiding and id in [&"pull_dog_chase", &"pull_busker", &"pull_bus_stops"]:
		return false  # the dog is hiding from the cat
	if crowd and id == &"wake_glow_trail":
		return false  # the crowd turns the paint into art instead
	return true


func _crossovers(choice: StringName, outcome: StringName) -> Array[StringName]:
	var extra: Array[StringName] = []
	if choice == &"cart" and outcome == &"act" and dog_hiding:
		extra.append(&"meet_balloon_pops")
	if choice == &"cart" and outcome == &"act" and picked.get(&"bag") == &"leave":
		extra.append(&"meet_two_balloons")
	if choice == &"cat" and outcome == &"act" and crowd:
		extra.append(&"meet_glow_art")
	return extra


func _schedule(id: StringName) -> void:
	match LIST[id][2]:
		&"chain", &"soon": _run(id)
		&"street": _street_queue.append(id)
		_: _later[LIST[id][2]].append(id)


## Plays a consequence; its function calls _count(id) at the moment it shows.
func _run(id: StringName) -> void:
	if fired.has(id):
		return
	fired[id] = true
	call(StringName("_c_" + String(id)), id)


## One step towards the consequence's ending, at the moment it is on screen.
func _count(id: StringName) -> void:
	var spec: Array = LIST[id]
	var ending: StringName = MEET_SIDE[id] if MEET_SIDE.has(id) else SIDE[spec[0]][spec[1]]
	hud.push_destiny(ending)
	shown.append(id)


func _process(_delta: float) -> void:
	for id in _street_queue.duplicate():
		if street.crow.position.x > LIST[id][3] - AHEAD:
			_street_queue.erase(id)
			_run(id)


## The street calls these as the run reaches each place. Each returns once its consequences have begun.
func at_crossroad() -> void:
	for id: StringName in _later[&"crossroad"]:
		_run(id)
	if bus_delay > 0.0:
		await _wait(bus_delay)


func at_chase() -> void:
	for id in _street_queue.duplicate():  # anything the crow flew past too fast
		_street_queue.erase(id)
		_run(id)
	for id: StringName in _later[&"chase"]:
		_run(id)


func at_ending() -> void:
	for id: StringName in _later[&"ending"]:
		_run(id)


# ---------------------------------------------------------------- placeholder helpers

func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


func _prop(file: String, at: Vector2, size := 0.5, fade := 0.4, parent: Node = null) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(file)
	sprite.position = at
	sprite.scale = Vector2.ONE * size
	(parent if parent else street.get_node("Props")).add_child(sprite)
	if fade > 0.0:
		sprite.modulate.a = 0.0
		sprite.create_tween().tween_property(sprite, "modulate:a", 1.0, fade)
	return sprite


## A villager with their walk cycle; `at` is where their boots touch the ground.
func _person(npc_name: String, at: Vector2, size := 0.5) -> AnimatedSprite2D:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("walk")
	frames.set_animation_speed("walk", 10.0)
	var walk: Texture2D = load(NPC + npc_name + "_walk.png")
	for i in int(walk.get_width() / 48):
		var cell := AtlasTexture.new()
		cell.atlas = walk
		cell.region = Rect2(i * 48, 0, 48, 64)
		frames.add_frame("walk", cell)
	frames.add_animation("idle")
	frames.add_frame("idle", load(NPC + npc_name + "_idle.png"))
	var person := AnimatedSprite2D.new()
	person.sprite_frames = frames
	person.offset = Vector2(0, 32 - 59)  # boots on `at`
	person.position = at
	person.scale = Vector2.ONE * size
	person.play("idle")
	street.get_node("Props").add_child(person)
	return person


## Head and shoulders of a villager, for someone seen through a window; `sill` is the window's bottom centre.
func _bust(npc_name: String, sill: Vector2, size := 0.5) -> Sprite2D:
	var bust := Sprite2D.new()
	bust.texture = load(NPC + npc_name + "_idle.png")
	bust.region_enabled = true
	bust.region_rect = Rect2(8, 4, 32, 30)
	bust.centered = false
	bust.offset = Vector2(-16, -30)
	bust.position = sill
	bust.scale = Vector2.ONE * size
	street.get_node("Props").add_child(bust)
	return bust


## Walks (or trots) a character to `to` at `speed` px/s, playing its walk cycle if it has one.
func _walk(node: Node2D, to: Vector2, speed := 30.0) -> void:
	if node is AnimatedSprite2D:
		node.flip_h = to.x < node.position.x
		if node.sprite_frames.has_animation("walk"):
			node.play("walk")
		elif node.sprite_frames.has_animation("run"):
			node.play("run")
	elif node is Sprite2D:
		node.flip_h = to.x < node.position.x
	var tween := node.create_tween()
	tween.tween_property(node, "position", to, maxf(node.position.distance_to(to) / speed, 0.05))
	await tween.finished
	if node is AnimatedSprite2D and node.sprite_frames.has_animation("idle"):
		node.play("idle")


## A jump along an arc: feet leave `from`, land on `to`.
func _leap(node: Node2D, to: Vector2, height: float, seconds: float) -> void:
	var from := node.position
	if node is Sprite2D or node is AnimatedSprite2D:
		node.flip_h = to.x < from.x
	var arc := node.create_tween()
	arc.tween_method(func(k: float): node.position = from.lerp(to, k) + Vector2(0, -height * 4.0 * k * (1.0 - k)), 0.0, 1.0, seconds)
	await arc.finished


## Falls straight down under gravity from where it is to `floor_y`.
func _drop(node: Node2D, floor_y: float, drift := 0.0) -> void:
	var fall := node.create_tween().set_parallel()
	var seconds := sqrt(maxf(floor_y - node.position.y, 1.0) / 300.0)  # g of about 600 px/s^2
	fall.tween_property(node, "position:y", floor_y, seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_property(node, "position:x", node.position.x + drift, seconds)
	fall.tween_property(node, "rotation", drift * 0.15, seconds)
	await fall.finished


func _hop(node: Node2D, height := 4.0, times := 1) -> void:
	var base := node.position.y
	var tween := node.create_tween()
	for i in times:
		tween.tween_property(node, "position:y", base - height, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(node, "position:y", base, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tween.finished


func _sparks(at: Vector2, colour := Color(1.0, 0.75, 0.3), amount := 24) -> void:
	var burst := CPUParticles2D.new()
	burst.position = at
	burst.one_shot = true
	burst.amount = amount
	burst.lifetime = 0.9
	burst.explosiveness = 0.9
	burst.spread = 180.0
	burst.gravity = Vector2(0, 160)
	burst.initial_velocity_min = 30.0
	burst.initial_velocity_max = 80.0
	burst.scale_amount_min = 1.0
	burst.scale_amount_max = 1.5
	burst.color = colour
	burst.z_index = 12
	street.add_child(burst)
	burst.emitting = true
	await _wait(1.2)
	burst.queue_free()


## True when the hanging string of the half-size balloon (head above its position, string below) passes `point`.
func _string_touches(balloon: Sprite2D, point: Vector2) -> bool:
	return absf(balloon.position.x - point.x) < 4.0 and point.y > balloon.position.y - 2.0 and point.y < balloon.position.y + 10.0


## A placeholder balloon string from `a` to `b`.
func _string(a: Vector2, b: Vector2, parent: Node) -> Line2D:
	var line := Line2D.new()
	line.points = PackedVector2Array([a, b])
	line.width = 0.5
	line.default_color = Color(0.85, 0.85, 0.8)
	parent.add_child(line)
	return line


func _building(node_name: String) -> Sprite2D:
	return street.get_node("Buildings/" + node_name)


## World y of the top of a building's roof (first solid pixel) at world x.
func _roof_y(building: Sprite2D, world_x: float) -> float:
	var image := building.texture.get_image()
	var x := clampi(int(world_x - building.position.x), 0, image.get_width() - 1)
	for y in image.get_height():
		if image.get_pixel(x, y).a > 0.8:
			return building.position.y + y
	return building.position.y


## "_lights" fades the building's extra window-glow layer in on top; "_unlit" swaps to its dark-window art.
## (The _lights files hold only the glow, not a whole building.)
func _relight(building: Sprite2D, variant: String) -> void:
	var path: String = building.get_meta(&"art", building.texture.resource_path)
	if path == "":
		return  # a building whose sign was cut out at runtime keeps its art
	building.set_meta(&"art", path)
	var stem := path.get_basename()
	var glow := building.get_node_or_null("Glow") as Sprite2D
	if variant == "_lights":
		if glow:
			return
		glow = Sprite2D.new()
		glow.name = "Glow"
		glow.texture = load(stem + "_lights.png")
		glow.centered = false
		glow.material = street.city_lights.bright  # windows stay bright at dusk
		glow.modulate.a = 0.0
		building.add_child(glow)
		glow.create_tween().tween_property(glow, "modulate:a", 1.0, 0.6)
	else:
		if glow:
			glow.queue_free()
		var dark: Texture2D = load(stem + "_unlit.png")
		if dark:
			building.texture = dark


func _east_buildings() -> Array[Sprite2D]:
	var list: Array[Sprite2D] = []
	for node in street.get_node("Buildings").get_children():
		if node is Sprite2D and node.position.x > 2200.0 and "/buildings/" in node.texture.resource_path:
			list.append(node)
	return list


func _lamps(from_x: float) -> Array[Sprite2D]:
	var lamps: Array[Sprite2D] = []
	for node in street.get_node("Props").get_children():
		if node is Sprite2D and node.texture and node.texture.resource_path.ends_with("street_lamp.png") and node.position.x > from_x:
			lamps.append(node)
	lamps.sort_custom(func(a: Sprite2D, b: Sprite2D): return a.position.x < b.position.x)
	return lamps


func _camera_left() -> float:
	return street.camera.get_screen_center_position().x - 250.0


# ---------------------------------------------------------------- people and things that are always there

## Fire escape on the tall brick block: the floor of each landing (world y) and its left and right ends.
const ESCAPE_X := Vector2(1045, 1070)
const LANDINGS: Array[float] = [182.0, 148.0, 114.0, 78.0]
const POT_AT := Vector2(1073, 106)       # a flowerpot standing on the third landing's railing
## Grandma leans out of the blue-grey house's top-right window; her washing line runs across the gap.
const WINDOW_SILL := Vector2(1486, 115)
const LINE_FROM := Vector2(1498, 109)  # low enough that the escaping balloon's string crosses it
const LINE_TO := Vector2(1546, 107)
const SELLER_AT := Vector2(1694, 210)
const ALLEY_MURAL := Vector2(1752, 102)  # plain brick above the alley door
const ALLEY_CRATES := Vector2(1776, 144) # top of the crate stack the artist stands on

var _pot: Sprite2D
var _seller: AnimatedSprite2D
var _rider_balloon: Sprite2D


func _always_there() -> void:
	_pot = _prop(DETAILS + "flowerpot_dry.png", POT_AT, 0.4, 0.0)
	_seller = _person("man_green", SELLER_AT, 0.5)
	_seller.flip_h = true  # facing his cart
	_laundry_idle()


## She is always at her window, pegging shirts out on her line, unless a balloon takes one.
func _laundry_idle() -> void:
	_grandma = _bust("woman_red_cloak", WINDOW_SILL, 0.5)
	var line := _string(LINE_FROM, LINE_TO, street.get_node("Props"))
	line.width = 0.6
	for i in 3:
		var shirt := Polygon2D.new()  # PLACEHOLDER shirt, pegged at its shoulders
		shirt.polygon = PackedVector2Array([Vector2(-3, 0), Vector2(3, 0), Vector2(4, 2), Vector2(2, 2), Vector2(2, 7), Vector2(-2, 7), Vector2(-2, 2), Vector2(-4, 2)])
		shirt.color = [Color(0.85, 0.3, 0.3), Color(0.4, 0.6, 0.9), Color(0.95, 0.9, 0.7)][i]
		shirt.position = LINE_FROM.lerp(LINE_TO, 0.25 + i * 0.25) + Vector2(0, 1)
		street.get_node("Props").add_child(shirt)
		_line_shirts.append(shirt)
	var work := _grandma.create_tween().set_loops()  # leaning out to the line and back in
	work.tween_property(_grandma, "position:x", WINDOW_SILL.x + 3, 0.6).set_trans(Tween.TRANS_SINE)
	work.tween_property(_grandma, "position:x", WINDOW_SILL.x, 0.6).set_trans(Tween.TRANS_SINE)
	work.tween_interval(1.4)
	_laundry_work = work


# ---------------------------------------------------------------- bag, Peck (Apocalypse)

func _c_peck_bell(id: StringName) -> void:
	Audio.sfx(&"ui_choice_open")  # PLACEHOLDER bicycle bell
	_hop(street.biker, 2.0)
	_count(id)
	await _hop(street.cat, 2.0)  # half woken: she lifts her head and settles again


## The jolt slides the pizza box off the bag; it lands open on the pavement by the bike.
func _c_peck_crumbs(id: StringName) -> void:
	_box = _prop(DETAILS + "pizza_box.png", street.biker.position + street.BAG + Vector2(-4, 0), 0.4, 0.0)
	await _leap(_box, Vector2(street.biker.position.x - 22.0, street.GROUND - 5.0), 10.0, 0.45)
	street._puff(_box.position + Vector2(0, 4))
	_count(id)


var _box: Sprite2D


## Pigeons swoop down to the spilled pizza at once; one of them will come back for the walnut.
func _c_peck_pigeons(id: StringName) -> void:
	var at: Vector2 = _box.position if is_instance_valid(_box) else Vector2(street.biker.position.x - 22.0, street.GROUND - 5.0)
	for i in 3:
		var bird := _prop(DETAILS + "pigeon.png", Vector2(at.x - 70.0 - i * 24.0, at.y - 90.0 + i * 10.0), 0.5, 0.0)
		_glide_and_peck(bird, Vector2(at.x - 14.0 + i * 11.0, street.GROUND - 6.0), 0.8 + i * 0.2)
		_pigeons.append(bird)
	await _wait(0.8)
	_count(id)


func _glide_and_peck(bird: Sprite2D, land: Vector2, seconds: float) -> void:
	var glide := bird.create_tween()
	glide.tween_property(bird, "position", land, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await glide.finished
	var peck := bird.create_tween().set_loops()
	peck.tween_property(bird, "rotation", 0.35, 0.1)
	peck.tween_property(bird, "rotation", 0.0, 0.1)
	peck.tween_interval(randf_range(0.3, 0.9))
	bird.set_meta(&"peck", peck)


## Late after the jolts, the rider pedals flat out across the junction on amber; the bus has to wait for him.
func _c_peck_late_rider(id: StringName) -> void:
	bus_delay = 2.2
	var late := AnimatedSprite2D.new()
	late.sprite_frames = street.biker.sprite_frames
	late.scale = street.biker.scale
	late.offset = street.biker.offset
	late.centered = street.biker.centered
	late.z_index = 4
	late.position = Vector2(_camera_left() - 40.0, street.GROUND)
	late.play("14_cycling_quickly")
	street.add_child(late)
	_count(id)
	var ride := late.create_tween()
	ride.tween_property(late, "position:x", street.SEWER.x + 300.0, (street.SEWER.x + 340.0 - late.position.x) / 150.0)
	await _wait(0.6)
	Audio.sfx(&"bus_horn")
	await ride.finished
	late.queue_free()


## The crumb flock comes up over the roofs behind the thief and settles on the ridges.
func _c_peck_flock(id: StringName) -> void:
	for bird in _pigeons:
		bird.queue_free()  # they left the crumbs long ago, far behind
	_pigeons.clear()
	var roofs := _east_buildings()
	for i in mini(3, roofs.size()):
		var house := roofs[i]
		var x := house.position.x + 20.0 + i * 14.0
		var bird := _prop(DETAILS + "pigeon.png", Vector2(_camera_left() - 20.0, 60.0 + i * 10.0), 0.5, 0.0)
		_glide_and_peck(bird, Vector2(x, _roof_y(house, x) - 5.0), 2.0 + i * 0.4)
		_pigeons.append(bird)
	_count(id)


func _c_peck_roof_pigeon(id: StringName) -> void:
	var house := _building("house_cream_e")
	var x: float = street.PIGEON_PERCHES[-1].x + 18.0
	var bird := _prop(DETAILS + "pigeon.png", Vector2(x + 120.0, 0.0), 0.5, 0.0)
	_glide_and_peck(bird, Vector2(x, _roof_y(house, x) - 5.0), 1.6)
	_count(id)


# ---------------------------------------------------------------- bag, Leave (Miracle)

## Left in peace, the rider rings a cheerful double ding and sits up straighter.
func _c_bag_cheerful_bell(id: StringName) -> void:
	Audio.sfx(&"ui_choice_pick")  # PLACEHOLDER friendly bell
	_count(id)
	await _hop(street.biker, 2.0, 2)


## The sleeping cat stretches, rolls onto her back in the sun and sleeps on, undisturbed.
func _c_bag_cat_rolls(id: StringName) -> void:
	var cat: Sprite2D = street.cat
	var roll := cat.create_tween()
	roll.tween_property(cat, "scale:x", cat.scale.x * 1.2, 0.25)
	roll.tween_callback(func(): cat.flip_h = not cat.flip_h)
	roll.tween_property(cat, "scale:x", cat.scale.x, 0.25)
	_count(id)
	await roll.finished


## A neighbour coming the other way waves at the rider, and he waves back.
func _c_bag_neighbour_waves(id: StringName) -> void:
	var neighbour := _person("woman_blue", Vector2(street.biker.position.x + 80.0, street.GROUND), 0.5)
	await _walk(neighbour, Vector2(street.biker.position.x + 45.0, street.GROUND), 60.0)
	_count(id)
	_hop(street.biker, 2.0)
	await _hop(neighbour, 3.0, 2)  # PLACEHOLDER wave
	await _walk(neighbour, Vector2(_camera_left() - 40.0, street.GROUND), 30.0)
	neighbour.queue_free()


## The pizza arrives on time: the pizzeria's upstairs lights come on and a kid waves from the window.
func _c_bag_pizza_window(id: StringName) -> void:
	_relight(_building("pizza53"), "_lights")
	var kid := _bust("girl_winter", Vector2(1340, 132), 0.45)
	_count(id)
	var wave := kid.create_tween().set_loops(6)
	wave.tween_property(kid, "rotation", 0.12, 0.15)
	wave.tween_property(kid, "rotation", -0.12, 0.15)


## As the rider passes the cart, the seller hands him a balloon; he ties it to the bag.
func _c_bag_buys_balloon(id: StringName) -> void:
	var cart: Sprite2D = street.get_node("Props/BalloonCart")
	while street.biker.position.x < cart.position.x - 6.0:
		await street.ticked
	_hop(_seller, 2.0)
	# biker space: the bag sits at BAG / scale; the balloon floats 22 px above it on a string
	var bag_local: Vector2 = street.BAG / street.biker.scale.x
	var top := bag_local + Vector2(0, -36)
	_rider_balloon = _prop(DESTINY + "balloon_single.png", top, 0.4 / street.biker.scale.x, 0.2, street.biker)
	_rider_balloon.modulate = Color(0.6, 0.8, 1.0, 0.0)
	_rider_balloon.create_tween().tween_property(_rider_balloon, "modulate:a", 1.0, 0.2)
	_string(bag_local, top + Vector2(0, 14), street.biker)
	_count(id)


func _c_bag_warm_window(id: StringName) -> void:
	_relight(_building("house_cream_e"), "_lights")
	_count(id)


# ---------------------------------------------------------------- cat, Wake (Apocalypse)

func _c_wake_paint(id: StringName) -> void:
	while not street.get_node("PaintSplatter").visible:
		await street.ticked
	_count(id)


func _c_wake_barking(id: StringName) -> void:
	for i in 3:  # PLACEHOLDER: one bark sound, louder each time, moving down the street ahead
		Audio.volume(&"dog_bark", 0.3 + i * 0.3)
		Audio.sfx(&"dog_bark")
		if i == 0:
			_count(id)
		await _wait(0.7)
	Audio.volume(&"dog_bark", 1.0)


## A villager walks through the spilled paint and leaves glowing prints all the way to the crossroad.
func _c_wake_glow_trail(id: StringName) -> void:
	var walker := _person("man_green", Vector2(784, street.GROUND), 0.5)
	await _walk(walker, Vector2(812, street.GROUND), 60.0)
	walker.modulate = Color(1.15, 0.9, 1.3)  # paint on his boots
	_count(id)
	walker.play("walk")
	walker.flip_h = false
	var x := 812.0
	var left := true
	while x < street.CURB_X - 30.0:
		var step := x + 11.0
		var move := walker.create_tween()
		move.tween_property(walker, "position:x", step, 11.0 / 34.0)
		await move.finished
		x = step
		var print_ := _prop(DESTINY + "footprints_glow.png", Vector2(x - 4.0, street.GROUND + (1.0 if left else -1.0)), 0.18, 0.0, street.get_node("Ground"))
		print_.region_enabled = true
		print_.region_rect = Rect2(4, 26, 14, 12)
		print_.modulate.a = clampf(1.0 - (x - 812.0) / 1400.0, 0.35, 1.0)  # the paint wears off
		left = not left
	walker.queue_free()


## The paint-pawed cat bolts to the fire escape, climbs it flight by flight and swats the pot off the
## third landing. It falls straight down onto the pavement, a hazard for a low crow.
func _c_wake_flowerpot(id: StringName) -> void:
	var cat: Sprite2D = street.cat
	var waited := 0.0
	while cat.visible and waited < 3.5:  # the street finishes the cat's dash away from the paint first
		await street.ticked
		waited += get_process_delta_time()
	cat.show()
	cat.modulate = Color(1.3, 0.9, 1.4)  # PLACEHOLDER glowing paws
	cat.texture = load(DETAILS + "cat_walking.png")
	cat.position = Vector2(ESCAPE_X.x - 2.0, street.GROUND - 8.0)  # where its dash ended
	await _leap(cat, Vector2(ESCAPE_X.x, 205.0 - 8.0), 10.0, 0.3)      # onto the stone base
	await _leap(cat, Vector2(ESCAPE_X.x, LANDINGS[0] - 8.0), 12.0, 0.3)  # up to the first landing
	_count(id)  # the paint-pawed cat is up the fire escape
	for floor_i in 2:  # up two flights of stairs, along each landing
		await _walk(cat, Vector2(ESCAPE_X.y, LANDINGS[floor_i + 1] - 8.0), 70.0)
		if floor_i == 0:
			await _walk(cat, Vector2(ESCAPE_X.x, LANDINGS[1] - 8.0), 90.0)
	await _wait(0.3)
	var swat := cat.create_tween()  # a paw at the pot
	swat.tween_property(cat, "rotation", 0.25, 0.1)
	swat.tween_property(cat, "rotation", 0.0, 0.15)
	await swat.finished
	await _drop(_pot, street.GROUND - 5.0, 3.0)
	Audio.sfx(&"glass_shatter")  # PLACEHOLDER smash
	street._puff(_pot.position + Vector2(0, 4))
	_pot.rotation = PI / 2  # lies broken on its side
	if absf(street._crow_centre().x - _pot.position.x) < 14.0 and street._crow_centre().y > street.GROUND - 30.0:
		street.stun()
	await _walk(cat, Vector2(ESCAPE_X.x, LANDINGS[3] - 8.0), 45.0)  # on up to the roof
	await _leap(cat, Vector2(ESCAPE_X.x + 10.0, 40.0 - 8.0), 16.0, 0.4)
	await _walk(cat, Vector2(1140, 40.0 - 8.0), 70.0)
	cat.hide()


## The cat's dash past the cart sends the dog to cower behind it.
func _c_wake_dog_hides(id: StringName) -> void:
	dog_hiding = true
	var dog: AnimatedSprite2D = street.get_node("Props/Dog")
	var cart: Sprite2D = street.get_node("Props/BalloonCart")
	dog.get_parent().move_child(dog, cart.get_index())  # drawn behind the cart
	await _walk(dog, Vector2(cart.position.x + 16.0, 204.0), 90.0)
	dog.flip_h = true
	dog.play("sit")
	dog.modulate = Color(0.7, 0.7, 0.75)  # in the cart's shadow
	_count(id)


func _c_wake_bus_skid(id: StringName) -> void:
	bus_skids = true
	bus_mult = 1.15
	bus_shake = 2.0
	_count(id)  # the skid and the snapped line play in the street's bus pass


## The cut power line takes the street lights down one by one, then the windows, and the sky reddens.
func _c_wake_blackout(id: StringName) -> void:
	for lamp in _lamps(2200.0):
		_sparks(lamp.position + Vector2(32, 8), Color(0.9, 0.6, 1.0), 10)
		lamp.modulate = Color(0.35, 0.35, 0.45)
		await _wait(0.35)
	for building in _east_buildings():
		_relight(building, "_unlit")
		await _wait(0.15)
	var sky: Node = street.get_node("SkyLayer").get_child(0)
	sky.create_tween().tween_property(sky, "modulate", Color(1.3, 0.6, 0.55), 3.0)
	street.city_lights.set_mood(&"apocalypse")  # the lamps still lit burn red and flicker
	_count(id)


## The cat's glowing prints run along the ridges, the way it fled across the roofs.
func _c_wake_paw_roofs(id: StringName) -> void:
	for house in _east_buildings():
		for k in 3:
			var x := house.position.x + 24.0 + k * 22.0
			var paws := _prop(DETAILS + "pawprints_cat.png", Vector2(x, _roof_y(house, x) + 1.0), 0.3, 0.6)
			paws.modulate = Color(1.2, 0.6, 1.5, 0.0)
			paws.create_tween().tween_property(paws, "modulate:a", 0.9, 0.6)
	_count(id)


func _c_wake_glowing_cat(id: StringName) -> void:
	var house := _building("bakery_e")
	var x := house.position.x + 40.0
	var cat := _prop(DETAILS + "cat_walking.png", Vector2(x, _roof_y(house, x) - 7.0), 0.5)
	cat.modulate = Color(1.3, 0.8, 1.5, 0.0)
	cat.create_tween().tween_property(cat, "modulate:a", 1.0, 0.6)
	_count(id)


# ---------------------------------------------------------------- cat, Leave (Miracle)

## Left alone, the cat stretches, curls up tighter and purrs on in her warm spot.
func _c_cat_settles(id: StringName) -> void:
	var cat: Sprite2D = street.cat
	var stretch := cat.create_tween()
	stretch.tween_property(cat, "scale", cat.scale * Vector2(1.15, 0.9), 0.3)
	stretch.tween_property(cat, "scale", cat.scale, 0.3)
	_count(id)
	await stretch.finished


func _c_cat_petted_scarf(id: StringName) -> void:
	var passer := _person("woman_blue", Vector2(street.cat.position.x - 50.0, street.GROUND), 0.5)
	await _walk(passer, Vector2(street.cat.position.x - 12.0, street.GROUND), 55.0)
	_count(id)  # she crouches to pet the cat
	var crouch := passer.create_tween()  # PLACEHOLDER crouch and pet
	crouch.tween_property(passer, "scale:y", 0.38, 0.2)
	crouch.tween_interval(0.5)
	crouch.tween_property(passer, "scale:y", 0.5, 0.25)
	await crouch.finished
	var scarf := _prop(DETAILS + "scarf_snow.png", passer.position + Vector2(4, -22), 0.35, 0.0)
	await _drop(scarf, street.GROUND - 3.0, 6.0)
	await _walk(passer, Vector2(_camera_left() - 40.0, street.GROUND), 25.0)
	passer.queue_free()
	_dropped_scarf = scarf


var _dropped_scarf: Sprite2D


## The artist comes back for the paint cans and carries them off down the street to the alley wall.
func _c_cat_mural_start(id: StringName) -> void:
	var artist := _person("man_fur", Vector2(street.get_node("PaintCans").position.x - 60.0, street.GROUND), 0.5)
	await _walk(artist, Vector2(street.get_node("PaintCans").position.x - 10.0, street.GROUND), 65.0)
	await _hop(artist, 2.0)  # picks up the cans
	street.get_node("PaintCans").hide()
	_count(id)
	await _walk(artist, Vector2(ALLEY_CRATES.x + 20.0, street.GROUND), 40.0)
	await _leap(artist, Vector2(ALLEY_CRATES.x, ALLEY_CRATES.y), 24.0, 0.5)  # up onto the crate stack
	var brush := artist.create_tween().set_loops()  # PLACEHOLDER painting
	brush.tween_property(artist, "rotation", -0.12, 0.3)
	brush.tween_property(artist, "rotation", 0.06, 0.3)
	var mural := _prop(DESTINY + "paint_splatter_glow.png", ALLEY_MURAL, 0.5, 6.0, street.get_node("Buildings"))
	mural.modulate = Color(1.0, 0.85, 0.7, 0.0)
	_mural = mural


var _mural: Sprite2D


func _c_cat_scarf_zebra(id: StringName) -> void:
	var from := Vector2(_camera_left() - 10.0, street.GROUND - 3.0)
	if is_instance_valid(_dropped_scarf):
		_dropped_scarf.queue_free()  # the wind has taken it down the street
	var scarf := _prop(DETAILS + "scarf_snow.png", from, 0.35, 0.0)
	var blow := scarf.create_tween().set_parallel()
	blow.tween_property(scarf, "position", Vector2(street.LANE_X - 30.0, street.GROUND + 8.0), 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	blow.tween_property(scarf, "rotation", TAU * 2.0, 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await blow.finished
	_count(id)


## By the crossroad the alley mural is finished: a crow holding a walnut.
func _c_cat_mural_done(id: StringName) -> void:
	if not is_instance_valid(_mural):
		_mural = _prop(DESTINY + "paint_splatter_glow.png", ALLEY_MURAL, 0.5, 0.0, street.get_node("Buildings"))
	_mural.modulate = Color(1.0, 0.85, 0.7, 1.0)
	var crow := _prop(DETAILS + "crow_perched.png", ALLEY_MURAL + Vector2(-2, -4), 0.6, 1.0, street.get_node("Buildings"))
	crow.modulate = Color(0.75, 0.45, 0.95, 0.0)  # painted, not a real crow
	crow.create_tween().tween_property(crow, "modulate:a", 1.0, 1.0)
	_prop(DETAILS + "walnut.png", ALLEY_MURAL + Vector2(6, -2), 0.35, 1.0, street.get_node("Buildings"))
	_count(id)


func _c_cat_on_chimney(id: StringName) -> void:
	var house := _building("house_cream_e")
	var x := house.position.x + 20.0  # the left chimney
	_prop(DETAILS + "cat_sleeping.png", Vector2(x, _roof_y(house, x) - 5.0), 0.5)
	_count(id)


# ---------------------------------------------------------------- cart, Pull (Miracle)

## The dog chases the balloon, and the seller runs after his dog.
func _c_pull_dog_chase(id: StringName) -> void:
	var dog: AnimatedSprite2D = street.get_node("Props/Dog")
	while dog.animation != &"run":
		await street.ticked
	_count(id)
	_laundry_work.kill()
	await _walk(_seller, Vector2(_camera_left() - 60.0, street.GROUND), 70.0)
	_seller.hide()


## The escaping balloon's string catches a shirt off grandma's line and carries it away; she reaches after it.
func _c_pull_laundry(id: StringName) -> void:
	var balloon: Sprite2D = street.get_node("Props/Balloon")
	while not balloon.visible:
		await street.ticked
	var shirt := _line_shirts[1]
	while balloon.visible and not _string_touches(balloon, shirt.position):
		await street.ticked
	if not balloon.visible:
		return
	_laundry_work.kill()
	if not dog_hiding:
		_count(id)  # with the dog hiding the balloon pops here instead; that is meet_balloon_pops
	var reach := _grandma.create_tween()  # PLACEHOLDER: shocked, then leaning out after it
	reach.tween_property(_grandma, "position:y", WINDOW_SILL.y - 3.0, 0.1)
	reach.tween_property(_grandma, "position", WINDOW_SILL + Vector2(4, 0), 0.3)
	reach.tween_property(_grandma, "rotation", 0.2, 0.3)
	while balloon.visible and not dog_hiding:
		shirt.position = balloon.position + Vector2(0, 9)  # hanging from the bottom of the string
		shirt.rotation = balloon.rotation
		await street.ticked
	if dog_hiding:
		return  # the balloon pops on the line instead (meet_balloon_pops)
	shirt.hide()


## Two kids run up to the abandoned cart and let the rest of the balloons go.
func _c_pull_kids_balloons(id: StringName) -> void:
	var cart: Sprite2D = street.get_node("Props/BalloonCart")
	var bunch := cart.position + Vector2(22, -6)  # the balloons tied on the cart
	var kids: Array[AnimatedSprite2D] = []
	for i in 2:
		var kid := _person(["boy_winter", "girl_winter"][i], Vector2(cart.position.x - 80.0 - i * 20.0, street.GROUND), 0.35)
		kids.append(kid)
		_walk(kid, Vector2(cart.position.x + 4.0 + i * 20.0, street.GROUND), 90.0)
	await _wait(0.9)
	for kid in kids:
		_hop(kid, 5.0, 2)
	_count(id)
	for i in 3:
		var balloon := _prop(DESTINY + "balloon_single.png", bunch + Vector2(-6 + i * 6, 0), 0.4, 0.0)
		balloon.modulate = Color.from_hsv(randf(), 0.45, 1.0)
		var rise := balloon.create_tween()
		rise.tween_interval(0.3 + i * 0.4)
		rise.tween_property(balloon, "position", balloon.position + Vector2(randf_range(-50, 30), -260), 7.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		rise.tween_callback(balloon.queue_free)


## A busker walks up, opens his case and plays; people stop to watch.
func _c_pull_busker(id: StringName) -> void:
	crowd = true
	var spot := Vector2(1770, street.GROUND)
	var busker := _person("man_fur", spot + Vector2(50, 0), 0.5)
	await _walk(busker, spot, 70.0)
	busker.flip_h = true
	_prop(DETAILS + "guitar_case_coins.png", spot + Vector2(-12, -4), 0.4)
	var strum := busker.create_tween().set_loops()  # PLACEHOLDER playing
	strum.tween_property(busker, "rotation", 0.05, 0.25)
	strum.tween_property(busker, "rotation", -0.05, 0.25)
	_count(id)
	for i in 2:
		var watcher := _person(["woman_blue", "boy_winter"][i], spot + Vector2(-110 - i * 20, 0), 0.5 if i == 0 else 0.35)
		_walk(watcher, spot + Vector2(-46 + i * 16, 0), 50.0)


## Nobody minding it, the cart creeps down the slight slope to the kerb.
func _c_pull_cart_rolls(id: StringName) -> void:
	var cart: Sprite2D = street.get_node("Props/BalloonCart")
	var roll := cart.create_tween()
	roll.tween_property(cart, "position:x", street.CURB_X - 60.0, 5.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_count(id)


func _c_pull_bus_stops(id: StringName) -> void:
	bus_stops_for_dog = true
	_count(id)


## The party spreads up the street: windows light up, bunting and lights go up between the chimneys.
func _c_pull_festival(id: StringName) -> void:
	for building in _east_buildings():
		_relight(building, "_lights")
		await _wait(0.15)
	var files := ["bunting_string.png", "fairy_lights.png", "festive_tree_small.png"]
	var houses := _east_buildings()
	for i in houses.size():
		var house := houses[i]
		var x := house.position.x + house.texture.get_width() * 0.5
		var deco := _prop(DESTINY + files[i % 3], Vector2(x, _roof_y(house, x) - 8.0), 0.4, 0.8)
		deco.offset.y = -4.0
		await _wait(0.25)
	var sky: Node = street.get_node("SkyLayer").get_child(0)
	sky.create_tween().tween_property(sky, "modulate", Color(1.05, 0.98, 1.12), 3.0)
	street.city_lights.set_mood(&"miracle")
	_count(id)


## Balloons let go by the crowd snag on the cable between the last two roofs.
func _c_pull_cable_balloons(id: StringName) -> void:
	var a_house := _building("bookshop_e")
	var b_house := _building("house_cream_e")
	var a := Vector2(a_house.position.x + 80.0, _roof_y(a_house, a_house.position.x + 80.0) + 4.0)
	var b := Vector2(b_house.position.x + 14.0, _roof_y(b_house, b_house.position.x + 14.0) + 4.0)
	var cable := _string(a, b, street.get_node("Props"))  # PLACEHOLDER cable
	cable.width = 0.8
	cable.default_color = Color(0.15, 0.15, 0.2)
	for i in 4:
		var knot := a.lerp(b, (i + 0.5) / 4.0)
		var balloon := _prop(DESTINY + "balloon_single.png", knot + Vector2(0, 160), 0.35, 0.0)
		balloon.modulate = Color.from_hsv(i / 4.0, 0.5, 1.0)
		var rise := balloon.create_tween()  # drifts up from the street until its string catches
		rise.tween_interval(i * 0.5)
		rise.tween_property(balloon, "position", knot + Vector2(0, -12), 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_count(id)


func _c_pull_fireworks(id: StringName) -> void:
	for i in 3:
		var burst := Sprite2D.new()
		burst.texture = load("res://assets/city/fx/firework_burst_32f.png")
		burst.hframes = 32
		burst.position = Vector2(2560 + i * 70, 40 + i * 10)
		street.add_child(burst)
		var play := burst.create_tween()
		play.tween_interval(i * 0.4)
		play.tween_property(burst, "frame", 31, 1.6)
		play.tween_callback(burst.queue_free)
	_count(id)


# ---------------------------------------------------------------- cart, Leave (Apocalypse)

## Nobody plays with it: the balloon dog lies down with its head on its paws.
func _c_cart_dog_sulks(id: StringName) -> void:
	var dog: AnimatedSprite2D = street.get_node("Props/Dog")
	dog.play("sit")
	var flop := dog.create_tween()
	flop.tween_property(dog, "scale:y", dog.scale.y * 0.8, 0.3)
	_count(id)
	await flop.finished


## No sale: the seller sighs and unties the whole bunch from his cart.
func _c_cart_seller_unties(id: StringName) -> void:
	_seller.flip_h = false
	await _hop(_seller, 2.0)
	_seller_bunch = _prop(DESTINY + "balloons_bunch.png", Vector2(10, -86), 0.8, 0.2, _seller)
	_seller_bunch.show_behind_parent = true
	_count(id)


## He trudges off to the crossing with it, to sell to the drivers waiting at the light.
func _c_cart_seller_walks(id: StringName) -> void:
	if not is_instance_valid(_seller_bunch):
		_seller_bunch = _prop(DESTINY + "balloons_bunch.png", Vector2(10, -86), 0.8, 0.2, _seller)
		_seller_bunch.show_behind_parent = true
	_seller.play("walk")
	_count(id)
	await _walk(_seller, Vector2(street.CURB_X + 8.0, street.GROUND), 28.0)
	_seller.flip_h = true


var _seller_bunch: Sprite2D


## The seller's unsold bunch slips from his hand at the crossing, drifts over the roofs and shorts the cable.
func _c_cart_cable_short(id: StringName) -> void:
	if is_instance_valid(_seller_bunch):
		_seller_bunch.hide()
	var a_house := _building("bookshop_e")
	var at := Vector2(a_house.position.x + 70.0, _roof_y(a_house, a_house.position.x + 70.0) - 6.0)
	var bunch := _prop(DESTINY + "balloons_bunch.png", Vector2(_camera_left() - 20.0, 120.0), 0.4, 0.0)
	var drift := bunch.create_tween()
	drift.tween_property(bunch, "position", at, 3.0).set_trans(Tween.TRANS_SINE)
	await drift.finished
	_sparks(at)
	Audio.sfx(&"glass_shatter")  # PLACEHOLDER pop and short
	bunch.queue_free()
	for lamp in _lamps(2300.0):
		var flicker := lamp.create_tween().set_loops(6)
		flicker.tween_property(lamp, "modulate", Color(0.4, 0.4, 0.5), 0.06)
		flicker.tween_property(lamp, "modulate", Color.WHITE, 0.1)
	_count(id)


func _c_cart_bus_runs_red(id: StringName) -> void:
	bus_mult = maxf(bus_mult, 1.4)
	bus_shake = maxf(bus_shake, 2.0)
	_count(id)


func _c_cart_dark_smoke(id: StringName) -> void:
	var house := _building("house_cream_e")
	var x := house.position.x + 20.0
	var smoke := Sprite2D.new()
	smoke.texture = load("res://assets/city/fx/chimney_smoke_32f.png")
	smoke.hframes = 32
	smoke.centered = false
	smoke.offset = Vector2(-16, -78)  # the plume rises from its bottom emitter
	smoke.modulate = Color(0.25, 0.22, 0.25)
	smoke.position = Vector2(x, _roof_y(house, x))
	street.get_node("Buildings").add_child(smoke)
	var loop := smoke.create_tween().set_loops()
	loop.tween_property(smoke, "frame", 31, 3.2).from(0)
	_count(id)


# ---------------------------------------------------------------- where the chains meet

## With no dog to chase it, the balloon drifts into grandma's washing line and pops on a peg; the shirt it
## caught drops to the street.
func _c_meet_balloon_pops(id: StringName) -> void:
	var balloon: Sprite2D = street.get_node("Props/Balloon")
	while not balloon.visible:
		await street.ticked
	while balloon.visible and not _string_touches(balloon, _line_shirts[1].position):
		await street.ticked
	if not balloon.visible:
		return
	_sparks(balloon.position, Color(1, 0.3, 0.3), 14)
	Audio.sfx(&"crash_boing")  # PLACEHOLDER pop
	balloon.hide()
	var shirt := _line_shirts[1]
	_drop(shirt, street.GROUND - 3.0, -4.0)
	_count(id)


## The busker's crowd dips their hands in the glowing paint the cat tracked past and paints the alley wall.
func _c_meet_glow_art(id: StringName) -> void:
	for i in 4:
		var at := ALLEY_MURAL + Vector2(-22 + i * 15, 46 + (i % 2) * 10)  # hand height above the crates and door
		var splash := _prop(DESTINY + "paint_splatter_glow.png", at, 0.3, 0.6, street.get_node("Buildings"))
		splash.modulate = Color(Color.from_hsv(i / 4.0, 0.5, 1.2), 0.0)
		splash.create_tween().tween_property(splash, "modulate:a", 1.0, 0.6)
		await _wait(0.4)
	_count(id)


## The balloon the rider tied to his bag slips free when the crow pulls the cart's, and both drift off.
func _c_meet_two_balloons(id: StringName) -> void:
	while not is_instance_valid(_rider_balloon):
		await street.ticked
	var at := _rider_balloon.global_position
	_rider_balloon.hide()
	var second := _prop(DESTINY + "balloon_single.png", at, 0.4, 0.0)
	second.modulate = Color(0.6, 0.8, 1.0)
	var rise := second.create_tween()
	rise.tween_property(second, "position", at + Vector2(-220, -200), 7.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_count(id)
