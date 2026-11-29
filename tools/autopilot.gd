extends Node
## Test driver: plays real runs of the game by pressing keys (WASD, E, Space) and picking ring options
## (random, or a fixed --plan=apocalypse|miracle|saved), then logs each run's choices, links and ending.
## It is not registered: add `Autopilot="*res://tools/autopilot.gd"` under [autoload] in project.godot
## while testing, then run headless (about 4 s of real time per run):
##   Godot --headless --fixed-fps 60 --path . -- --autopilot=8 [--plan=miracle] [--from=3]
## Without --autopilot it does nothing, so a forgotten autoload line cannot affect play.

const ACT := 1
const LEAVE := 0
const RUN_LIMIT := 420.0      # seconds of game time before a run counts as stuck
const DETOUR_REACH := 260.0
const DETOUR_GIVE_UP := 12.0
const IDS := [&"bag", &"fur_man", &"feeder", &"girl", &"cat", &"green", &"cart", &"busker", &"boy",
	&"junction", &"doorbell", &"hydrant", &"roof_snow"]
const PROP_FILES := {&"hydrant": "fire_hydrant.png", &"feeder": "bird_feeder.png", &"busker": "guitar_case_coins.png",
	&"doorbell": "brass_bell.png", &"junction": "junction_box.png", &"roof_snow": "snow_clump.png"}
const VILLAGERS := {&"fur_man": "man_fur", &"girl": "girl_winter", &"green": "man_green", &"boy": "boy_winter"}

var runs_total := 0
var run := 0
var rng := RandomNumberGenerator.new()
var results: Array[String] = []
var forced := ""  # --plan=apocalypse or miracle: a fixed intent instead of random picks
const PLANS := {
	"apocalypse": {&"bag": &"act", &"fur_man": &"act", &"feeder": &"act", &"girl": &"leave", &"cat": &"act",
		&"green": &"act", &"cart": &"leave", &"busker": &"skip", &"boy": &"leave", &"junction": &"act",
		&"doorbell": &"leave", &"hydrant": &"act", &"roof_snow": &"leave"},
	"miracle": {&"bag": &"leave", &"fur_man": &"leave", &"feeder": &"leave", &"girl": &"act", &"cat": &"leave",
		&"green": &"leave", &"cart": &"act", &"busker": &"leave", &"boy": &"act", &"junction": &"leave",
		&"doorbell": &"act", &"hydrant": &"leave", &"roof_snow": &"act"},
	# the cat's fire is lit, the firefighters win, and nothing else carries the glow: Ordinary, fire saved
	"saved": {&"bag": &"leave", &"fur_man": &"leave", &"feeder": &"leave", &"girl": &"act", &"cat": &"act",
		&"green": &"leave", &"cart": &"leave", &"busker": &"leave", &"boy": &"leave", &"junction": &"leave",
		&"doorbell": &"leave", &"hydrant": &"leave", &"roof_snow": &"leave"},
}

var scene: Node
var street
var plan := {}          # id -> act / leave / timeout / skip
var handled := {}       # id -> true once its ring has closed (or we gave up)
var pressed_for: StringName = &""  # the target the last E went to
var detour: StringName = &""
var detour_time := 0.0
var t := 0.0
var started := false
var finished := false
var keys := {}
var release_e := false
var last_hazard := ""
var log_lines: Array[String] = []
var _was_control := false


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--autopilot="):
			runs_total = int(arg.get_slice("=", 1))
		if arg.begins_with("--plan="):
			forced = arg.get_slice("=", 1)
		if arg.begins_with("--from="):  # replay from this run's seed
			run = int(arg.get_slice("=", 1)) - 1
			runs_total += run
	if runs_total == 0:
		set_process(false)
		return
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	if release_e:
		Input.action_release(&"interact")
		release_e = false
	if get_tree().current_scene != scene:
		_new_scene()
		return
	if street == null:
		return
	t += delta
	if not started:
		var menu = scene.get_node("MainMenu")
		if menu.is_open():
			menu.play()
			started = true
		return
	if finished:
		return
	if street.process_mode == Node.PROCESS_MODE_DISABLED:  # the end credits took over: a full run
		_finish("ENDING " + String(street.ring.hud.leading_destiny()).to_upper())
		return
	if t > RUN_LIMIT:
		_finish("STUCK at crow %s walnut %s sunk %s riding %s" % [street.crow.position.round(), street.walnut.position.round(), street.sunk, street.riding])
		return
	if street.in_intro:
		_key(KEY_SPACE, true)
		return
	_key(KEY_SPACE, false)
	_track_endings()
	if street.control != _was_control:
		_was_control = street.control
		print("    t%.1f control %s crow anim %s walnut anim %s ring %s" % [t, street.control, street.crow.animation, street.walnut.animation, street.ring.hud.is_deciding()])
	if street.ring.hud.is_deciding():
		_steer(Vector2.ZERO, true)
		_decide()
		return
	_drive(delta)


# ---------------------------------------------------------------- runs

func _new_scene() -> void:
	if started and not finished:
		_finish("PREMATURE " + (last_hazard if last_hazard != "" else "(bus or lost walnut)"))
	scene = get_tree().current_scene
	street = scene.get_node_or_null("World/MapView/Viewport/Street") if scene else null
	if street == null:
		return
	if run >= runs_total:
		_summary()
		return
	run += 1
	rng.seed = 1000 + run
	plan = {}
	for id in IDS:
		var roll := rng.randf()
		plan[id] = &"act" if roll < 0.45 else (&"leave" if roll < 0.8 else (&"timeout" if roll < 0.9 else &"skip"))
	if forced != "":
		plan = PLANS[forced].duplicate()
	handled = {}
	detour = &""
	t = 0.0
	started = false
	finished = false
	last_hazard = ""
	log_lines = []
	for k in keys.keys():
		_key(k, false)
	print("AUTOPILOT run %d plan %s" % [run, plan])


func _finish(how: String) -> void:
	finished = true
	for k in keys.keys():
		_key(k, false)
	var d = street.dominoes
	var links: Dictionary = d.Reckoning.reckon(d.picked, d.dog_hiding)
	var lines := ["RUN %d: %s  (%.0fs)" % [run, how, t]]
	for c in d.picked:
		lines.append("    %-9s %s" % [c, d.picked[c]])
	for w in links[&"why"]:
		lines.append("      - " + w)
	lines.append("    links: apocalypse %d/4  miracle %.1f/4   clips shown %d   ring A %.2f O %.2f M %.2f" % [
		links[&"apocalypse"], links[&"miracle"], d.shown.size(), street.ring.hud.get_destiny(&"apocalypse"),
		street.ring.hud.get_destiny(&"ordinary"), street.ring.hud.get_destiny(&"miracle")])
	var text := "\n".join(lines)
	print(text)
	results.append(text)
	if how.begins_with("ENDING") or how.begins_with("STUCK"):
		get_tree().reload_current_scene.call_deferred()


func _summary() -> void:
	print("\n================ AUTOPILOT SUMMARY ================")
	for r in results:
		print(r)
	get_tree().quit()


func _track_endings() -> void:
	if street._hit and last_hazard == "":
		last_hazard = "hazard"
		for h in street.hazards:
			var area: Rect2 = h.rect if h.has("rect") else (street._world_rect(h.node) if is_instance_valid(h.get("node")) else Rect2())
			if (not h.has("alive") or is_instance_valid(h.alive)) and h.active.call() and area.has_point(street._crow_centre()):
				last_hazard = String(h.hit.get_method())


# ---------------------------------------------------------------- choosing

func _decide() -> void:
	var ring = street.ring
	if not ring.is_open():
		return
	var choice: StringName = pressed_for
	print("    ring open: labels %s / %s, autopilot thinks %s, crow %s" % [ring.labels[0].text, ring.labels[1].text, choice, street._crow_centre().round()])
	var want: StringName = plan.get(choice, &"act")
	if choice == &"bag" and street.dominoes.picked.has(&"bag"):
		want = &"act"
	if want == &"timeout" or want == &"skip":
		return  # let the clock run out
	ring._select(ACT if want == &"act" else LEAVE)
	ring.confirm()
	handled[choice] = true
	if detour == choice:
		detour = &""


# ---------------------------------------------------------------- flying

func _drive(delta: float) -> void:
	if not street.control:
		_steer(Vector2.ZERO, true)
		return
	# mark rings that closed by timeout
	var d = street.dominoes
	for id in d.picked:
		handled[id] = true
	var target := _story_target()
	var story := true
	if detour != &"":
		detour_time += delta
		var spot = _spot(detour)
		if spot == null or handled.has(detour) or detour_time > DETOUR_GIVE_UP:
			if spot != null:  # gave up on a reachable target; an unavailable one is tried again later
				handled[detour] = true
			detour = &""
		else:
			target = spot
			story = false
	var critical := _story_critical()
	var cart_waits: bool = _cart_open() and not street.riding  # the pecked route waits at the cart: time to go back
	if detour == &"" and (not critical or cart_waits):
		var best := &""
		var best_d := DETOUR_REACH * (2.0 if cart_waits else 1.0)
		for id in IDS:
			if handled.has(id) or plan[id] == &"skip" or id == &"bag" or id == &"cart":
				continue
			if critical and id != &"cat":
				continue
			var spot = _spot(id)
			if spot == null:
				continue
			var dist: float = absf(spot.x - street.crow.position.x)
			if dist < (maxf(best_d, 420.0) if id == &"hydrant" else best_d):  # the hydrant is a way back from the grate
				best_d = dist
				best = id
		if best != &"":
			detour = best
			detour_time = 0.0
			target = _spot(best)
			story = false
	_steer(target - street._crow_centre(), false)
	_maybe_press(story)
	if int(t / 5.0) != int((t - delta) / 5.0):
		print("  t%.0f cat %s/%s crow %s target %s detour %s biker %s control %s air %s keys %s" % [t, street.cat.position.round(), street.cat.material.get_shader_parameter("active"), street._crow_centre().round(), target.round(), detour, street.biker.position.round(), street.control, street.airborne, keys])


## The story's own next spot: the bag, the walnut, out of the bus's way, the grate, the pigeon.
func _story_target() -> Vector2:
	var s = street
	var ground: float = s.GROUND - 8.0
	if s.pigeon and s.pigeon.visible and s.pigeon_carry:
		return s.pigeon.position + Vector2(-20, -10)
	if s.bus.visible:
		return Vector2(minf(s.crow.position.x, s.LANE_X - 110.0), 90.0)
	if s.sunk and plan[&"hydrant"] != &"skip" and not handled.has(&"hydrant") and _spot(&"hydrant") != null:
		return _spot(&"hydrant")  # the hydrant before the grate: once down the grate its chance is gone
	if s.sunk:
		return Vector2(s.SEWER.x, ground)
	if s.riding:
		if _wants_bag():
			return s._bag_spot()
		return Vector2(s.biker.position.x - 40.0, 120.0)
	if s.walnut.position.x > s.CURB_X - 2.0 and not s.sunk:
		return Vector2(s.CURB_X - 60.0, 120.0)  # walnut in the road: wait for the bus to pass
	if _cart_open():
		if _cat_first():
			return Vector2(s.cat.position.x - 30.0, s.GROUND - 30.0)
		return _spot(&"cart")
	return Vector2(s.walnut.position.x - 6.0, ground)


## The pecked route waits at the cart for ever, so a planned cat comes first (it wakes before the balloon).
func _cat_first() -> bool:
	return not street.riding and plan[&"cat"] != &"skip" and not handled.has(&"cat") and t < RUN_LIMIT - 60.0


func _story_critical() -> bool:
	var s = street
	return s.bus.visible or (s.riding and _wants_bag()) or _cart_open() \
		or (s.pigeon and s.pigeon.visible and s.pigeon_carry and plan[&"roof_snow"] == &"skip")


func _wants_bag() -> bool:
	var picked: Dictionary = street.dominoes.picked
	if picked.has(&"bag"):
		return picked[&"bag"] == &"act"  # keep pecking until it drops
	return plan[&"bag"] != &"skip" and not handled.has(&"bag")


## The balloon cart is waiting for its E (the pecked route stops there) or still offers its balloon.
func _cart_open() -> bool:
	var cart: Sprite2D = street.get_node("Props/BalloonCart")
	if handled.has(&"cart") or street.dominoes.picked.has(&"cart"):
		return false
	var waiting: bool = street.walnut.animation == &"gradually_stopping" and absf(street.walnut.position.x - street.CART_STOP) < 6.0
	return waiting or (plan[&"cart"] != &"skip" and street.riding and not street.light_started and absf(cart.position.x - street.crow.position.x) < 400.0)


## Presses E when the target the crow is going for is outlined.
func _maybe_press(story: bool) -> void:
	var id: StringName = detour
	if story:
		if street.riding and _wants_bag():
			id = &"bag"
		elif _cart_open() and not _cat_first():
			id = &"cart"
		elif _cart_open():
			id = &"cat"
		else:
			return
	var node = _node(id)
	# the bag's outline hides while the rider plays a one-shot sheet, but E still pecks it in reach
	var bag_in_reach: bool = id == &"bag" and street._crow_centre().distance_to(street.biker.position + street.BAG) < street.BAG_REACH
	if node == null or not (node.material is ShaderMaterial) or not (node.material.get_shader_parameter("active") or bag_in_reach):
		return
	if street.ring.hud.is_deciding() or Engine.get_process_frames() == street._ring_closed_frame + 1:
		return
	pressed_for = id
	Input.action_press(&"interact")
	release_e = true


func _node(id: StringName) -> CanvasItem:
	match id:
		&"bag": return street.biker
		&"cat": return street.cat
		&"cart": return street.get_node("Props/BalloonCart")
	if VILLAGERS.has(id):
		for i in street.NPCS.size():
			if street.NPCS[i][0] == VILLAGERS[id]:
				return street.npcs[i]
	if PROP_FILES.has(id):
		for p in street.get_node("Props").get_children():
			if p is Sprite2D and p.texture and p.texture.resource_path.ends_with(PROP_FILES[id]) and p.material is ShaderMaterial:
				return p
	return null


## Where to fly to reach a target's outline, or null while it cannot be offered.
func _spot(id: StringName) -> Variant:
	var node = _node(id)
	if node == null or not node.visible:
		return null
	var at: Vector2 = street.to_local(node.global_position)
	match id:
		&"cat":
			if street.cat_alert and street.walnut.position.x < street.walnut_rest():
				return null
			return Vector2(at.x - 30.0, street.GROUND - 30.0)
		&"cart":
			var cart: Sprite2D = node
			return cart.position + cart.get_rect().size * 0.5
		&"green":
			return Vector2(clampf(at.x, 700.0, 750.0), at.y - 20.0)
		&"hydrant":
			if street.fire_chain.state != &"hosed" or street.fire_chain.hydrant_closed:
				return null  # offered only while the firefighters hose the fire
			return at + Vector2(0, -14)
	if VILLAGERS.has(id):
		return at + Vector2(0, -20)
	return at


func _steer(dir: Vector2, stop: bool) -> void:
	var go := Vector2.ZERO if stop or dir.length() < 3.0 else dir
	# keep clear of live hazards: climb when the next steps would enter one
	if go != Vector2.ZERO and street.airborne:
		var ahead: Vector2 = street._crow_centre() + go.normalized() * 14.0
		for h in street.hazards:
			if (h.has("alive") and not is_instance_valid(h.alive)) or not h.active.call():
				continue
			var area: Rect2
			if h.has("rect"):
				area = h.rect
			elif is_instance_valid(h.get("node")):
				area = street._world_rect(h.node)
			else:
				continue
			if area.grow(10.0).has_point(ahead):
				go = Vector2(0, -10)
				break
	if not street.airborne and go.y > -24.0:
		go.y = 0.0  # on the ground, walk to near targets rather than lifting off
	_key(KEY_D, go.x > 2.0)
	_key(KEY_A, go.x < -2.0)
	_key(KEY_S, go.y > 2.0)
	_key(KEY_W, go.y < -2.0)


func _key(code: Key, down: bool) -> void:
	if keys.get(code, false) == down:
		return
	keys[code] = down
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = down
	Input.parse_input_event(e)
