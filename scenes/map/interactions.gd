extends Node
## ROADMAP 2: the ten new optional interactions. Each one waits for the crow to come near its target
## (outlined), opens the choice ring on E, and plays the crow's side of the act. dominoes.chosen() then
## runs that option's consequences. Each returns at once while its switch in roadmap.gd is off.
##
## start() runs the street ones once the player has control (street._story step 3); the doorbell is
## awaited inside street._deliver_pizza(), the roof snow runs during the pigeon chase, and the valve
## is offered by mouse_sequence.gd.

const Roadmap := preload("res://scenes/map/roadmap.gd")
const Dominoes := preload("res://scenes/map/dominoes.gd")
const DETAILS := "res://assets/city/details/"
const VILLAGER_REACH := 60.0
const PROP_REACH := 48.0
# TODO place these on the art: rough spots from the roadmap's x positions.
const FEEDER_AT := Vector2(500, 196)       # 2.2 park railing near x 500 (the map's only feeder, wc_bird_feeder_1, hangs in the walnut tree at x 53)
const COIN_CASE_AT := Vector2(1226, 222)   # 2.5 beside the busker (dominoes.BUSKER_AT)
const BELL_AT := Vector2(1950, 150)        # 2.6 beside the brick house door
const JUNCTION_AT := Vector2(1905, 190)    # 2.8 on the crossroad light pole
const SNOW_LEDGE_AT := Vector2(2600, 60)   # 2.10 a roof between two pigeon perches
const GREEN_X := Vector2(690, 760)         # 1.3 the man in green's range (inside the cat's reach: see green())
const EARLY_END := 700.0                   # past this x the early chances have gone
const CORNER_END := 1900.0
const BELL_SECONDS := 8.0

var street: Node2D
var bell_at := BELL_AT  # set to the door's side once the doorbell is offered


func setup(owner_street: Node2D) -> void:
	street = owner_street


## The street interactions, each waiting on its own until its chance comes or passes.
func start() -> void:
	fur_man()
	feeder()
	girl()
	green()
	busker()
	boy()
	junction()


# ---------------------------------------------------------------- the interactions

## ROADMAP 2.1 man in fur coat, Snatch. Villager, x 40-330.
func fur_man() -> void:
	if not Roadmap.INTERACTIONS[&"fur_man"]:
		return
	var man = _villager("man_fur")
	if await _choice(man, &"fur_man", &"villager", _near(man, VILLAGER_REACH), _past(EARLY_END)) == 1:
		await _act("crow snatches the baguette", "38_snatching_item")


## ROADMAP 2.2 bird feeder, Peck. Prop on the park railing.
func feeder() -> void:
	if not Roadmap.INTERACTIONS[&"feeder"]:
		return
	var box := _prop("bird_feeder.png", FEEDER_AT)
	if await _choice(box, &"feeder", &"prop", _near(box, PROP_REACH), _past(EARLY_END)) == 1:
		await _act("crow pecks the feeder", "22_pecking_delivery_bag")


## ROADMAP 2.3 girl in winter coat, Return. Villager, x 380-640. Her red mitten drops as she passes;
## the crow picks it up, and the ring opens when it brings the mitten back to her.
func girl() -> void:
	if not Roadmap.INTERACTIONS[&"girl"]:
		return
	var her = _villager("girl_winter")
	# shortcut: the mitten tumbles at her feet and stays there; the crow carrying it back is not built yet
	street.dominoes._anim_prop("mitten_drop", Vector2(_at(her).x, street.GROUND - 6.0), 0.4, 8.0)
	if await _choice(her, &"girl", &"villager", _near(her, VILLAGER_REACH), _past(EARLY_END)) == 1:
		await _act("crow drops the mitten back", "40_dropping_item")


## ROADMAP 2.4 man in green, Startle. Villager; only his x 690-760 stretch counts. The cat (x 800, reach
## 120) covers all of it, and the cat wins while it is outlined, so he is offered once the cat choice is made.
func green() -> void:
	if not Roadmap.INTERACTIONS[&"green"]:
		return
	var man = _villager("man_green")
	var near := func() -> bool:
		var x: float = street._crow_centre().x
		return x >= GREEN_X.x and x <= GREEN_X.y and absf(x - _at(man).x) < VILLAGER_REACH
	if await _choice(man, &"green", &"villager", near, _past(GREEN_X.y + 200.0)) == 1:
		await _act("crow swoops past him", "38_snatching_item")


## ROADMAP 2.5 busker coin case, Steal. Offered only while the busker has a crowd (ROADMAP 1.2).
func busker() -> void:
	if not Roadmap.INTERACTIONS[&"busker"]:
		return
	var passed := _past(COIN_CASE_AT.x + 200.0)
	while not street.dominoes.crowd:
		if passed.call():
			return  # never offered: not a timeout
		await street.ticked
	var case := _prop("guitar_case_coins.png", COIN_CASE_AT)
	var gone := func() -> bool: return passed.call() or not street.dominoes.crowd
	if await _choice(case, &"busker", &"prop", _near(case, PROP_REACH), gone) == 1:
		await _act("crow snatches a coin", "38_snatching_item")


## ROADMAP 2.6 brick house doorbell, Ring. Only on the Leave-bag route: street._deliver_pizza() awaits
## this while the rider stands at the door. While it is on, the door waits for this choice instead of
## opening when the crow comes within PIZZA_SIGHT. The chance lasts BELL_SECONDS from when the rider
## reaches the door, so the run never waits long on the bell. (It used to end at x SEWER - 60, which a
## crow following the walnut has passed before the rider even reaches the door: the bell never came up.)
func doorbell() -> void:
	if not Roadmap.INTERACTIONS[&"doorbell"]:
		return
	var house: Node2D = street.get_node("Buildings/wc_house_brick_corner")
	bell_at = street.to_local(house.to_global(street.DOOR + Vector2(30, 10)))  # beside the door frame
	var bell := _prop("brass_bell.png", bell_at)
	if await _choice(bell, &"doorbell", &"prop", _near(bell, PROP_REACH), _for(BELL_SECONDS)) == 1:
		await _act("crow rings the bell", "22_pecking_delivery_bag")


## ROADMAP 2.7 boy in winter coat, Drop. Villager, x 1330-1500, snow on a ledge above him.
## Either option arms the snowball hazard (4.8): street.add_hazard(..., street._end_snowball).
func boy() -> void:
	if not Roadmap.INTERACTIONS[&"boy"]:
		return
	var him = _villager("boy_winter")
	if await _choice(him, &"boy", &"villager", _near(him, VILLAGER_REACH), _past(CORNER_END)) == 1:
		await _act("crow pushes the snow off the ledge", "42_pushing_snow")


## ROADMAP 2.8 junction box, Peck. Prop on the crossroad light pole. Peck arms the live cable (4.4).
func junction() -> void:
	if not Roadmap.INTERACTIONS[&"junction"]:
		return
	var box := _prop("junction_box.png", JUNCTION_AT)
	var gone := func() -> bool: return street.dominoes.reached.has(&"crossroad")  # the bus is coming
	if await _choice(box, &"junction", &"prop", _near(box, PROP_REACH), gone) == 1:
		await _act("crow pecks the box", "22_pecking_delivery_bag")


## ROADMAP 2.10 roof snow ledge, Knock. Mid pigeon chase; the pigeon only flies on when the crow
## comes close, so it waits on its perch while the ring is open.
func roof_snow() -> void:
	if not Roadmap.INTERACTIONS[&"roof_snow"]:
		return
	var ledge := _prop("snow_clump.png", SNOW_LEDGE_AT)
	if await _choice(ledge, &"roof_snow", &"prop", _near(ledge, PROP_REACH), _past(SNOW_LEDGE_AT.x + 200.0)) == 1:
		await _act("crow knocks the snow loose", "42_pushing_snow")


# ---------------------------------------------------------------- shared

## True once `seconds` of game time have passed from now.
func _for(seconds: float) -> Callable:
	var until: float = street.dominoes._clock + seconds
	return func() -> bool: return street.dominoes._clock > until


var _in_reach := {}  # target -> {"kind", "distance", "target"} for each new target the crow is near


## Outlines `target` while `near` is true and it is the one an E press would go to, and opens the
## ring on E. Returns 1 (act), 0 (leave or the clock ran out), or -1 if `gone` says the chance passed
## first. A villager stands still facing the crow while the ring is open (ROADMAP 1.4).
## ROADMAP 1.3: an outlined bag, cat or cart always wins; among the new targets street.pick_target()
## does (nearest, ties to the villager). `kind` is &"villager" or &"prop".
func _choice(target: CanvasItem, id: StringName, kind: StringName, near: Callable, gone: Callable) -> int:
	while not gone.call():
		if near.call():
			_in_reach[target] = {"kind": kind, "distance": street._crow_centre().distance_to(_at(target)), "target": target}
		else:
			_in_reach.erase(target)
		var mine: bool = _in_reach.has(target) and not _story_target_outlined() and not street.ring.hud.is_deciding() 			and street.pick_target(_in_reach.values()).get("target") == target
		target.material.set_shader_parameter("active", mine)
		if street._interact_pressed(mine):
			if target.has_method(&"hold"):
				target.hold(street.crow.position.x)
			var pick: int = await street._offer(target, Dominoes.LABELS[id], id)
			_in_reach.erase(target)
			if target.has_method(&"release"):
				target.release()
			street.control = true
			return pick
		await street.ticked
	_in_reach.erase(target)
	target.material.set_shader_parameter("active", false)
	return -1


## The bag, the cat or the balloon cart is outlined: the story's own choices come first.
func _story_target_outlined() -> bool:
	for node: CanvasItem in [street.biker, street.cat, street.get_node("Props/BalloonCart")]:
		if node.material is ShaderMaterial and node.material.get_shader_parameter("active"):
			return true
	return false


## Where `target` is in the street's pixels (the crow's coordinates), wherever it sits in the tree.
func _at(target: Node2D) -> Vector2:
	return street.to_local(target.global_position)


func _near(target: Node2D, reach: float) -> Callable:
	return func() -> bool: return street._crow_centre().distance_to(_at(target)) < reach


func _past(x: float) -> Callable:
	return func() -> bool: return street.crow.position.x > x


## What the crow does on Act: plays crow sheet `key` where it is, then hands control back. With no
## sheet yet it prints once and shows a blue template card instead.
func _act(text: String, key := "") -> void:
	if key == "" or not street.crow.sprite_frames.has_animation(key):
		print("ROADMAP todo: ", text)
		street.dominoes.template_card(text, &"crow", street.crow.position.x)
		return
	street.control = false
	street._bird(key, street.MID if street.airborne else street.FEET)
	# the story may take the crow over mid-act (it pecks the walnut on): then it owns control, and a
	# late control = true here would free the crow in the middle of its next scripted move
	while street.crow.animation == key and street.crow.is_playing():
		await street.ticked
	if street.crow.animation == key:
		street.control = true


## The villager walking that strip (street.NPCS), outlined and lit.
func _villager(strip: String) -> Node2D:
	for i in street.NPCS.size():
		if street.NPCS[i][0] == strip:
			var npc = street.npcs[i]
			npc.use_outline()
			street.city_lights.add_actor(npc)
			return npc
	push_error("ROADMAP: no villager " + strip)
	return null


## A static detail from assets/city/details with the outline material, standing on `at`.
func _prop(file: String, at: Vector2) -> Sprite2D:
	var prop := Sprite2D.new()
	prop.texture = load(DETAILS + file)
	prop.position = at
	prop.scale = Vector2.ONE * 0.5
	var lit := ShaderMaterial.new()
	lit.shader = load("res://scenes/map/outline.gdshader")
	prop.material = lit
	street.get_node("Props").add_child(prop)
	street.city_lights.add_actor(prop)
	return prop
