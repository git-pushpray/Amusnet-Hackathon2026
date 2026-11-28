extends Node2D
## Walnut story along the park and street; the player flies the crow with WASD.

const GROUND := 224.0                # sidewalk line
const GRATE := Vector2(1420, 233)
const RIDE_SPEED := 55.0
const LEAVE_SPEED := 90.0
const STOP_X := 1180.0               # where the rider stops at the intersection
const ROAD := Vector2(1200, 236)     # where the walnut ends up on the road
const RIDE_Y := GROUND               # the rider's wheels, on the pavement
const HEAD := Vector2(-1, -30)       # walnut on the rider's head, from the wheels' ground point
const BAG := Vector2(-8.5, -22.5)    # walnut on top of the delivery bag
const BAG_AIR := BAG + Vector2(0, -3.25)  # first frame of the bag bounce, as a centre-pivot position
const BAG_FOLLOW_SECONDS := 2.5
const CROW_CAMERA_RETURN_SECONDS := 1.0
const STAND := Vector2(-10, 2)       # standing rider's feet beside the parked bike
const BAG_REACH := 36.0              # distance that opens the bag choice
const CAT_DELAY := 3.0               # seconds between the bag and the cat strolling in
const CAT_SPEED := 110.0
const GINGER := Color(1.7, 1.1, 0.7) # the walking sprite is grey, the sleeping cat is ginger
const CENTRE := Vector2(-12, -12)    # walnut cell offsets for centre and ground pivots
const BASE := Vector2(-12, -21)
const SIGHT := 200.0                 # how near the crow must be before the intersection plays out
const BUS_SPEED := 240.0
const BRANCH := Vector2(124.5, 96.0) # walnut stem on the underside of the small branch
const PERCH := Vector2(112, 104)     # crow feet on the branch
const FEET := Vector2(-24, -42)      # crow cell offset, perched pivot
const MID := Vector2(-24, -24)       # crow cell offset, flight pivot
const LANDING := Vector2(2070, 240)  # crow feet on the road at the end of the street
const PIVOT_STEP := Vector2(0, 9)    # distance between the two pivots at crow scale 0.5
const SPEED := 90.0
const CAT_REACH := 40.0              # horizontal distance that opens the cat choice
const LEFT := -308.0
const RIGHT := 2228.0
const TOP := 12.0
const WALNUT_GROUND_ANIMATIONS := [
	&"rolling_right", &"bouncing_on_pavement", &"gradually_stopping", &"being_pushed", &"fast_rolling",
]

## Per-frame wait for the story. Unlike the tree's signal it stops once a restart removes this node.
signal ticked
## The cat has nudged the resting walnut.
signal pushed
signal started

## Hold the opening (crow perched, walnut on the branch) until start() is called.
@export var wait_for_start := false

@onready var walnut: AnimatedSprite2D = $Walnut
@onready var walnut_sparkle = $WalnutSparkle
@onready var crow: AnimatedSprite2D = $Crow
@onready var camera: Camera2D = $Camera
@onready var movement_hint: Sprite2D = $MovementHint
@onready var cat: Sprite2D = $Cat
@onready var cat_spot: Vector2 = cat.position
@onready var biker: AnimatedSprite2D = $Biker
@onready var rider: AnimatedSprite2D = $Rider  # the rider on foot, beside the parked bike
@onready var bus: Sprite2D = $Bus
@onready var shatter: ColorRect = owner.get_node("Shatter/Glass")
@onready var ring = owner.get_node("ChoiceRing")    # owner is the main scene

var pivots := {}
var beaks := {}      # crow animation -> per-frame walnut position inside the cell
var holding := false # walnut is in the crow's beak
var control := false # player steers the crow
var airborne := false
var follow: Node2D
var done := false
var riding := false  # walnut travels with the rider
var nut_at := HEAD   # walnut position relative to the rider while riding
var ride_to := -150.0
var ride_speed := RIDE_SPEED
var perched := true


func _ready() -> void:
	_load_sprites()
	follow = walnut
	RenderingServer.frame_pre_draw.connect(_attach)
	_story()


func _load_sprites() -> void:
	var w := SpriteFrames.new()
	for s in _json("res://assets/walnut/manifest.json").sheets:
		var path := "res://assets/walnut/" + String(s.image).get_file()
		_add(w, s.name, path, Vector2i(24, 24), s.fps, s.loop)
		pivots[s.name] = s.pivot
	walnut.sprite_frames = w
	$Particles.sprite_frames = w

	var c := SpriteFrames.new()
	var anims: Dictionary = _json("res://assets/crow/manifest.json").animations
	for key in anims:
		var a: Dictionary = anims[key]
		_add(c, key, "res://assets/crow/%s.png" % key, Vector2i(48, 48), a.fps, a.playback == "loop")
	for key in ["27_picking_up_walnut", "28_idle_with_walnut_in_beak", "29_flying_with_walnut", "34_final_scene_looking_around"]:
		var a: Dictionary = anims[key]
		var bare: String = key + "_bare"
		_add(c, bare, "res://assets/crow/%s__crow_only.png" % key, Vector2i(48, 48), a.fps, a.playback == "loop")
		var sheet: Image = load("res://assets/crow/%s__walnut_only.png" % key).get_image()
		var points: Array[Vector2] = []
		var last := Vector2(42, 28)
		for i in sheet.get_width() / 48:
			var used := sheet.get_region(Rect2i(i * 48, 0, 48, 48)).get_used_rect()
			if used.has_area():
				last = Vector2(used.get_center())
			points.append(last)
		beaks[bare] = points
	crow.sprite_frames = c

	var shadow := SpriteFrames.new()
	_add(shadow, "fly", "res://assets/crow/37_flying_shadow_8f.png", Vector2i(48, 16), 16, true)
	$CrowShadow.sprite_frames = shadow

	var bike := SpriteFrames.new()
	var foot := SpriteFrames.new()
	var sheets := _json("res://assets/delivery_man/manifest.json")
	for key in sheets:
		var a: Dictionary = sheets[key]
		if a.frame_w == 96:
			_add(bike, key, "res://assets/delivery_man/%s.png" % key, Vector2i(96, 80), 18, a.loop)
		else:  # on foot, played once each time
			_add(foot, key, "res://assets/delivery_man/%s.png" % key, Vector2i(48, 64), 18, false)
	_add(bike, "bike_parked", "res://assets/delivery_man/bike_parked.png", Vector2i(96, 80), 1, false)
	biker.sprite_frames = bike
	rider.sprite_frames = foot


func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func _add(frames: SpriteFrames, key: String, path: String, cell: Vector2i, fps: float, loop: bool) -> void:
	var texture: Texture2D = load(path)
	assert(texture != null, "missing sheet: " + path)
	frames.add_animation(key)
	frames.set_animation_speed(key, fps)
	frames.set_animation_loop(key, loop)
	for i in texture.get_width() / cell.x:
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = Rect2(i * cell.x, 0, cell.x, cell.y)
		frames.add_frame(key, atlas)


## Runs after tweens so the walnut stays in the beak or on the bicycle.
func _attach() -> void:
	if holding and beaks.has(String(crow.animation)):
		var point: Vector2 = beaks[String(crow.animation)][crow.frame]
		if crow.flip_h:
			point.x = 48 - point.x
		walnut.position = crow.position + (crow.offset + point) * crow.scale
	if riding:
		walnut.position = biker.position + nut_at


func _process(delta: float) -> void:
	if control:
		_steer(delta)
	biker.position.x = move_toward(biker.position.x, ride_to, ride_speed * delta)
	camera.position.x = follow.position.x  # camera limits clamp both ends
	$WalnutShadow.position = Vector2(walnut.position.x, GROUND)
	$WalnutShadow.visible = not holding and absf(walnut.position.y - GROUND) < 1.0 and walnut.modulate.a > 0.9
	var grounded := not holding and not riding and walnut.visible and walnut.modulate.a > 0.9
	var centre := walnut.position + (walnut.offset + Vector2(12, 12)) * walnut.scale
	walnut_sparkle.track(centre, grounded and walnut.animation in WALNUT_GROUND_ANIMATIONS, delta)
	$CrowShadow.position = Vector2(crow.position.x, GROUND)
	$CrowShadow.visible = airborne
	ticked.emit()


func _steer(delta: float) -> void:
	var dir := Vector2(_axis(KEY_A, KEY_D), _axis(KEY_W, KEY_S)).normalized()
	if dir.x != 0.0:
		crow.flip_h = dir.x < 0.0
	if not airborne:
		if dir.y < 0.0 or (perched and dir != Vector2.ZERO):
			if perched and movement_hint.visible:
				var fade := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				fade.tween_property(movement_hint, "modulate:a", 0.0, 0.5)
				fade.tween_callback(movement_hint.hide)
			perched = false
			crow.position -= PIVOT_STEP  # same pixels, flight pivot
			airborne = true
			follow = crow
			$CrowShadow.play("fly")
		else:
			if not perched:
				crow.position.x = clampf(crow.position.x + dir.x * SPEED * 0.5 * delta, LEFT, RIGHT)
			if holding:
				_pose("28_idle_with_walnut_in_beak_bare", FEET, "held_in_crow_beak")
			else:
				_pose("20_walking" if dir.x != 0.0 and not perched else "01_perched_idle", FEET)
			return
	var lowest := GROUND - PIVOT_STEP.y
	crow.position = (crow.position + dir * SPEED * delta).clamp(Vector2(LEFT, TOP), Vector2(RIGHT, lowest))
	if dir.y >= 0.0 and crow.position.y >= lowest:
		crow.position += PIVOT_STEP
		airborne = false
	elif holding:
		_pose("29_flying_with_walnut_bare", MID, "carried_by_flying_crow")
	elif dir.y != 0.0:
		_pose("15_flying_upward" if dir.y < 0.0 else "16_diving_downward", MID)
	else:
		_pose("11_normal_flying" if dir.x != 0.0 else "13_slow_flying", MID)


func _axis(negative: Key, positive: Key) -> float:
	return float(Input.is_physical_key_pressed(positive)) - float(Input.is_physical_key_pressed(negative))


## Switches animations only on change, so held keys do not restart them.
func _pose(key: String, offset: Vector2, nut: String = "") -> void:
	crow.offset = offset
	if crow.animation != key:
		crow.play(key)
	if nut != "" and walnut.animation != nut:
		_nut(nut)


func _unhandled_input(event: InputEvent) -> void:
	if done and event.is_action_pressed("ui_accept"):
		get_tree().reload_current_scene()


func start() -> void:
	started.emit()


func rest_walnut_on_branch() -> void:
	walnut.pause()
	walnut.set_frame_and_progress(0, 0.0)


func _nut(key: String) -> void:
	var pivot: String = "ground" if key == "picked_up_by_crow" else pivots[key]
	if pivot.ends_with("ground"):
		walnut.offset = Vector2(-12, -21)
	elif pivot == "stem-top":
		walnut.offset = Vector2(-12, 0)
	else:
		walnut.offset = Vector2(-12, -12)
	walnut.play(key)


func _bird(key: String, offset: Vector2 = FEET) -> void:
	crow.offset = offset
	crow.play(key)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


func _until_frame(sprite: AnimatedSprite2D, frame: int) -> void:
	while sprite.frame < frame:
		await sprite.frame_changed


func _move(node: Node2D, to: Vector2, seconds: float, trans := Tween.TRANS_LINEAR, easing := Tween.EASE_IN_OUT) -> void:
	var tween := create_tween()
	tween.tween_property(node, "position", to, seconds).set_trans(trans).set_ease(easing)
	await tween.finished


func _puff(at: Vector2) -> void:
	$Particles.position = at
	$Particles.show()
	$Particles.play("impact_particles")
	await $Particles.animation_finished
	$Particles.hide()


## Freezes the crow, outlines the target and returns 0 (leave, or time ran out) or 1.
func _offer(target: CanvasItem, label: String) -> int:
	control = false
	target.material.set_shader_parameter("active", true)
	ring.ask(["Leave", label], 0)
	var timed_out: bool = await ring.hud.decision_ended
	var pick: int = 0 if timed_out else await ring.chosen
	target.material.set_shader_parameter("active", false)
	return pick


## Rides to the intersection. True when the crow pecks the bag on the way.
## The bag can be pecked only before the cat's spot; once it is decided or missed, the cat comes.
func _bag_event() -> bool:
	var open := true
	while biker.position.x < ride_to:
		if open and biker.position.x > cat_spot.x - 60.0:
			open = false
			biker.material.set_shader_parameter("active", false)
			_cat_arrives(false)
		elif open:
			var distance := _crow_centre().distance_to(biker.position + BAG)
			var outlined := distance < BAG_REACH * 3.0
			biker.material.set_shader_parameter("active", outlined)
			if distance < BAG_REACH or (outlined and Input.is_action_just_pressed("interact")):
				open = false
				if await _offer(biker, "Peck") == 1:
					return true
				control = true
				_cat_arrives(false)
		await ticked
	biker.material.set_shader_parameter("active", false)
	return false


func _peck_bag() -> void:
	ride_to = biker.position.x
	control = false
	if not airborne:
		crow.position -= PIVOT_STEP
		airborne = true
		$CrowShadow.play("fly")
	perched = false
	follow = walnut
	crow.flip_h = false
	_bird("11_normal_flying", MID)
	await _move(crow, biker.position + BAG + Vector2(-11, 0), 0.35, Tween.TRANS_SINE, Tween.EASE_OUT)
	_bird("22_pecking_delivery_bag", MID)
	biker.play("17_braking_suddenly_RAW")
	_bump(2.0)
	await crow.animation_finished
	_bird("13_slow_flying", MID)
	_move(crow, Vector2(crow.position.x - 6, GROUND - PIVOT_STEP.y), 0.3, Tween.TRANS_SINE, Tween.EASE_OUT)
	riding = false
	_rider_wonders()
	await _hop(Vector2(biker.position.x + 26, ROAD.y), 10.0, 0.5)
	control = true
	_nut("bouncing_on_pavement")
	_puff(walnut.position)


## The rider stops, climbs off, looks around for whatever happened, climbs back on and rides away.
func _rider_wonders() -> void:
	if biker.is_playing() and not biker.sprite_frames.get_animation_loop(biker.animation):
		await biker.animation_finished
	biker.play("22_getting_off_bicycle")
	await biker.animation_finished
	biker.play("bike_parked")
	rider.position = biker.position + STAND
	rider.show()
	for i in 2:
		rider.play("37_confused")
		await rider.animation_finished
	rider.hide()
	biker.play("26_getting_on_bicycle")
	await biker.animation_finished
	biker.play("21_resuming_cycling")
	await biker.animation_finished
	biker.play("13_cycling_normal")
	ride_speed = LEAVE_SPEED
	ride_to = RIGHT + 200.0  # past the camera limit


## A small dip of the rider, for a knock on the helmet or the bag.
func _bump(pixels: float) -> void:
	var dip := create_tween()
	dip.tween_property(biker, "offset:y", -75.0 + pixels, 0.05)
	dip.tween_property(biker, "offset:y", -75.0, 0.2).set_trans(Tween.TRANS_SINE)


## Throws the walnut along an arc, spinning, and leaves it at the ground point `to`.
func _hop(to: Vector2, height: float, seconds: float) -> void:
	var from := walnut.position + (walnut.offset - CENTRE) * walnut.scale  # same pixels, centre pivot
	var end := to + (BASE - CENTRE) * walnut.scale
	_nut("spinning_midair")
	var arc := create_tween()
	arc.tween_method(func(k: float): walnut.position = from.lerp(end, k) + Vector2(0, -height * 4.0 * k * (1.0 - k)), 0.0, 1.0, seconds)
	await arc.finished
	walnut.position = to


## A few seconds after the bag, the cat strolls in along the gutter, nudges the resting walnut
## if asked to, and curls up on the curb at its spot.
func _cat_arrives(push: bool) -> void:
	await _wait(CAT_DELAY)
	var walk_y := ROAD.y - 8.0  # paws in the gutter, half of the 32 px sprite at half scale
	cat.texture = load("res://assets/city/details/cat_walking.png")
	cat.modulate = GINGER
	cat.position = Vector2(cat_spot.x - 240.0, walk_y)
	cat.show()
	if push:
		var reach := walnut_rest() - 12.0
		await _stroll(reach, walk_y)
		while walnut.animation != "gradually_stopping" or walnut.is_playing():
			await ticked
		await _wait(0.5)  # a sniff
		var paw := create_tween()
		paw.tween_property(cat, "position:x", reach + 4.0, 0.08)
		paw.tween_property(cat, "position:x", reach, 0.2)
		pushed.emit()
		await paw.finished
		await _wait(0.4)
	await _stroll(cat_spot.x, walk_y)
	await _move(cat, cat_spot, 0.25, Tween.TRANS_QUAD, Tween.EASE_OUT)  # hop onto the curb
	cat.texture = load("res://assets/city/details/cat_sleeping.png")
	cat.modulate = Color.WHITE
	_cat_event()


func _stroll(x: float, y: float) -> void:
	var steps := create_tween().set_loops()
	steps.tween_property(cat, "offset:y", -1.0, 0.15)
	steps.tween_property(cat, "offset:y", 0.0, 0.15)
	await _move(cat, Vector2(x, y), absf(x - cat.position.x) / CAT_SPEED)
	steps.kill()
	cat.offset.y = 0.0


## Where the walnut comes to rest after the peck, just short of the cat's spot.
func walnut_rest() -> float:
	return cat_spot.x - 14.0


## The walnut lies on the road while a bus passes. False when the crow is hit.
func _bus_pass() -> bool:
	while absf(crow.position.x - ROAD.x) > SIGHT:
		await ticked
	var used := Rect2(bus.texture.get_image().get_used_rect())
	var body := Rect2((used.position - bus.texture.get_size() / 2.0) * bus.scale, used.size * bus.scale)
	bus.position = Vector2(ROAD.x + 360.0, ROAD.y + 6.0 - body.end.y)
	bus.show()
	while bus.position.x > ROAD.x - 420.0:
		bus.position.x -= BUS_SPEED * get_process_delta_time()
		if Rect2(bus.position + body.position, body.size).grow(-3.0).has_point(_crow_centre()):
			await _crash()
			return false
		await ticked
	bus.hide()
	return true


func _crow_centre() -> Vector2:
	return crow.position - (Vector2.ZERO if airborne else PIVOT_STEP)


## Premature ending: the crow flies at the camera, the screen shatters, the run restarts.
func _crash() -> void:
	control = false
	crow.z_index = 10
	crow.flip_h = false
	_bird("31_cartoon_collision_reaction", MID)
	var tween := create_tween().set_parallel()
	tween.tween_property(crow, "position", camera.get_screen_center_position(), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(crow, "scale", Vector2.ONE * 5.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tween.finished
	shatter.get_parent().show()
	var glass := create_tween()
	glass.tween_method(func(v: float): shatter.material.set_shader_parameter("progress", v), 0.0, 1.0, 1.2)
	await glass.finished
	get_tree().reload_current_scene()


## Optional interaction: wake the sleeping cat, or leave it.
func _cat_event() -> void:
	while true:
		var distance := absf(crow.position.x - cat.position.x)
		var outlined := distance < CAT_REACH * 3.0
		if distance <= CAT_REACH or (outlined and Input.is_action_just_pressed("interact")):
			break
		cat.material.set_shader_parameter("active", outlined)
		await ticked
	if await _offer(cat, "Disturb") == 1:
		await _disturb_cat()
	control = true


func _disturb_cat() -> void:
	if airborne:
		crow.position += PIVOT_STEP
		airborne = false
	perched = false
	crow.flip_h = false
	_bird("19_landing")
	await _move(crow, Vector2(cat.position.x - 14, GROUND), 0.5, Tween.TRANS_SINE, Tween.EASE_OUT)
	_bird("23_disturbing_cat")
	await crow.animation_finished
	cat.texture = load("res://assets/city/details/cat_walking.png")
	cat.modulate = GINGER
	cat.position.y -= 0.5
	await _move(cat, Vector2($PaintCans.position.x, cat.position.y), 0.35)
	$PaintCans.rotation = PI / 2
	$PaintCans.position.y += 2
	$PaintSplatter.show()
	_puff($PaintCans.position)
	ring.hud.push_destiny(&"apocalypse")  # only once the consequence is on screen
	await _move(cat, Vector2(cat.position.x + 260, cat.position.y), 1.4)
	cat.hide()


func _story() -> void:
	# 1. on the tree
	walnut.position = BRANCH
	crow.position = PERCH
	_nut("shaking_on_branch")
	rest_walnut_on_branch()
	_bird("01_perched_idle")
	if wait_for_start:
		await started
		await _wait(0.6)
	else:
		await _wait(2.0)
	_bird("06_looking_down")
	await crow.animation_finished
	await _wait(0.5)
	_bird("09_pecking_walnut_on_tree")
	walnut.animation_looped.connect(rest_walnut_on_branch, CONNECT_ONE_SHOT)
	walnut.play()
	await _wait(0.6)

	# 2. the rider arrives and the walnut drops onto their head
	var fall := 0.8
	var detach: float = 8.0 / walnut.sprite_frames.get_animation_speed("detaching")
	var meet := BRANCH.x - HEAD.x
	biker.position = Vector2(meet - 280.0, RIDE_Y)
	biker.play("13_cycling_normal")
	ride_to = meet
	while biker.position.x < meet - RIDE_SPEED * (detach + fall):
		await ticked
	_nut("detaching")
	await _until_frame(walnut, 8)
	walnut.position = BRANCH + Vector2(-1.5, 14) * walnut.scale
	_nut("falling")
	await _move(walnut, Vector2(BRANCH.x, RIDE_Y + HEAD.y), fall, Tween.TRANS_QUAD, Tween.EASE_IN)

	# 3. a knock on the helmet, a spinning hop back onto the bag, and away
	ride_to = STOP_X
	nut_at = HEAD
	riding = true
	_bump(2.0)
	_bird("30_surprised_reaction")
	_nut("spinning_midair")
	var arc := create_tween()
	arc.tween_method(func(k: float): nut_at = HEAD.lerp(BAG_AIR, k) + Vector2(0, -8.0 * 4.0 * k * (1.0 - k)), 0.0, 1.0, 0.45)
	await arc.finished
	nut_at = BAG
	_nut("bounce_on_delivery_bag")
	_bump(1.0)
	await walnut.animation_finished
	_nut("wobbling_on_bicycle")
	await _wait(BAG_FOLLOW_SECONDS)
	follow = crow
	await _wait(CROW_CAMERA_RETURN_SECONDS)
	movement_hint.show()
	control = true

	# 4. peck the bag: the walnut rolls to a stop and the cat nudges it on.
	#    Or leave it: the rider stops at the intersection and the walnut flies off the bag.
	if await _bag_event():
		await _peck_bag()
		_cat_arrives(true)
		await _move(walnut, walnut.position + Vector2(20, 0), 1.33)  # while it bounces
		var slow := maxf(walnut_rest() - 14.0, walnut.position.x)
		_nut("rolling_right")
		await _move(walnut, Vector2(slow, ROAD.y), (slow - walnut.position.x) / 60.0)
		_nut("gradually_stopping")
		await _move(walnut, Vector2(walnut_rest(), ROAD.y), 1.33, Tween.TRANS_SINE, Tween.EASE_OUT)
		await pushed
		_nut("being_pushed")
		await _move(walnut, walnut.position + Vector2(6, 0), 0.9, Tween.TRANS_QUAD, Tween.EASE_IN)
		_nut("rolling_right")
		await _move(walnut, ROAD, (ROAD.x - walnut.position.x) / 70.0)
	else:
		biker.play("16_stopping_at_intersection")
		await biker.animation_finished
		biker.play("27_stationary_on_bicycle")
		while absf(crow.position.x - biker.position.x) > SIGHT:
			await ticked
		riding = false
		_bump(2.0)
		await _hop(ROAD, 12.0, 0.55)
		_nut("bouncing_on_pavement")
		_puff(walnut.position)
		_rider_wonders()
		await walnut.animation_finished

	# 5. the bus, then on to the grate
	_nut("gradually_stopping")
	if not await _bus_pass():
		return
	_nut("fast_rolling")
	await _move(walnut, Vector2(GRATE.x - 8, GROUND), 3.5)
	_nut("falling_through_sewer_grate")
	_move(walnut, GRATE, 0.6)
	await _until_frame(walnut, 11)
	var sink := create_tween().set_parallel()
	sink.tween_property(walnut, "position:y", GRATE.y + 4, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	sink.tween_property(walnut, "modulate:a", 0.0, 0.45)
	await sink.finished

	# 6. wait for the crow to come and look
	while absf(crow.position.x - GRATE.x) > 50.0:
		await ticked

	# 7. walnut pops back out and rolls on
	walnut.position = Vector2(GRATE.x + 2, GROUND)
	walnut.modulate.a = 1.0
	_nut("emerging_onto_street")
	await _move(walnut, Vector2(GRATE.x + 30, GROUND), 1.33)
	_nut("rolling_right")
	await _move(walnut, Vector2(GRATE.x + 200, GROUND), 4.0)
	_nut("gradually_stopping")
	await _move(walnut, Vector2(GRATE.x + 214, GROUND), 1.33, Tween.TRANS_SINE, Tween.EASE_OUT)

	# 8. the crow reaches the walnut and picks it up
	while crow.position.distance_to(walnut.position) > 20.0:
		await ticked
	control = false
	follow = crow
	if airborne:
		crow.position += PIVOT_STEP
		airborne = false
	perched = false
	crow.flip_h = false
	_bird("19_landing")
	await _move(crow, Vector2(walnut.position.x - 9, GROUND), 0.5, Tween.TRANS_SINE, Tween.EASE_OUT)
	_bird("27_picking_up_walnut_bare")
	await _until_frame(crow, 9)
	_nut("held_in_crow_beak")
	holding = true
	await crow.animation_finished
	control = true

	# 9. carry it to the road at the end of the street and look around
	while airborne or crow.position.x < LANDING.x - 120:
		await ticked
	control = false
	crow.flip_h = false
	_nut("held_in_crow_beak")
	_bird("34_final_scene_looking_around_bare")
	done = true
