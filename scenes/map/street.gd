extends Node2D
## Walnut story along the park and street; the player flies the crow with WASD.

const GROUND := 224.0                # sidewalk line
const GRATE := Vector2(300, 233)
const BRANCH := Vector2(130, 113)    # where the walnut stem meets the branch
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
# branch movement per frame of the tree sheet, same value on x and y
const SWAY := [0, 0, -1, -1, -1, 0, 0, 1, 1, 1, 1, 0, 0, 0, -1, -1, -1, 0, 0, 1, 1, 1, 1, 0, 0]

@onready var walnut: AnimatedSprite2D = $Walnut
@onready var crow: AnimatedSprite2D = $Crow
@onready var camera: Camera2D = $Camera
@onready var tree: Sprite2D = $Buildings/walnut_tree_sway43
@onready var cat: Sprite2D = $Cat
@onready var ring = owner.get_node("ChoiceRing")    # owner is the main scene

var pivots := {}
var beaks := {}      # crow animation -> per-frame walnut position inside the cell
var holding := false # walnut is in the crow's beak
var control := false # player steers the crow
var airborne := false
var follow: Node2D
var done := false
var on_branch := {}  # node on the tree -> its resting position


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


## Runs after tweens and the tree animation, so attached sprites do not trail a frame behind.
func _attach() -> void:
	for node: Node2D in on_branch:
		node.position = on_branch[node] + Vector2.ONE * SWAY[tree.frame]
	if holding and beaks.has(String(crow.animation)):
		var point: Vector2 = beaks[String(crow.animation)][crow.frame]
		if crow.flip_h:
			point.x = 48 - point.x
		walnut.position = crow.position + (crow.offset + point) * crow.scale


func _process(delta: float) -> void:
	if control:
		_steer(delta)
	camera.position.x = follow.position.x  # camera limits clamp both ends
	$WalnutShadow.position = Vector2(walnut.position.x, GROUND)
	$WalnutShadow.visible = not holding and absf(walnut.position.y - GROUND) < 1.0 and walnut.modulate.a > 0.9
	$CrowShadow.position = Vector2(crow.position.x, GROUND)
	$CrowShadow.visible = airborne


func _steer(delta: float) -> void:
	var dir := Vector2(_axis(KEY_A, KEY_D), _axis(KEY_W, KEY_S)).normalized()
	if dir.x != 0.0:
		crow.flip_h = dir.x < 0.0
	if not airborne:
		var perched := on_branch.has(crow)
		if dir.y < 0.0 or (perched and dir != Vector2.ZERO):
			on_branch.erase(crow)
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
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()
	elif done and event.is_action_pressed("ui_accept"):
		get_tree().reload_current_scene()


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
	await get_tree().create_timer(seconds).timeout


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


## Optional interaction: wake the sleeping cat, or leave it.
func _cat_event() -> void:
	while absf(crow.position.x - cat.position.x) > CAT_REACH:
		cat.material.set_shader_parameter("active", absf(crow.position.x - cat.position.x) < CAT_REACH * 3.0)
		await get_tree().process_frame
	control = false
	cat.material.set_shader_parameter("active", true)
	ring.ask(["Leave", "Disturb"], 0)
	var timed_out: bool = await ring.hud.decision_ended
	var pick: int = 0 if timed_out else await ring.chosen
	cat.material.set_shader_parameter("active", false)
	if pick == 1:
		await _disturb_cat()
	control = true


func _disturb_cat() -> void:
	if airborne:
		crow.position += PIVOT_STEP
		airborne = false
	on_branch.erase(crow)
	crow.flip_h = false
	_bird("19_landing")
	await _move(crow, Vector2(cat.position.x - 14, GROUND), 0.5, Tween.TRANS_SINE, Tween.EASE_OUT)
	_bird("23_disturbing_cat")
	await crow.animation_finished
	cat.texture = load("res://assets/city/details/cat_walking.png")
	cat.modulate = Color(1.7, 1.1, 0.7)  # the walking sprite is grey, the sleeping cat is ginger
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
	on_branch = {walnut: BRANCH, crow: PERCH}
	_nut("shaking_on_branch")
	_bird("01_perched_idle")
	await _wait(2.0)
	_bird("06_looking_down")
	await crow.animation_finished
	await _wait(0.5)
	_bird("09_pecking_walnut_on_tree")
	await _wait(0.6)

	# 2. detach and fall
	_nut("detaching")
	await _until_frame(walnut, 8)
	on_branch.erase(walnut)
	walnut.position = BRANCH + Vector2(-1.5, 14) * walnut.scale
	_nut("falling")
	await _move(walnut, Vector2(136, GROUND - 3), 0.8, Tween.TRANS_QUAD, Tween.EASE_IN)

	# 3. bounce, roll, drop into the grate
	walnut.position.y = GROUND
	_nut("bouncing_on_pavement")
	_puff(walnut.position)
	_bird("30_surprised_reaction")
	await _move(walnut, Vector2(158, GROUND), 1.33)
	control = true
	_nut("fast_rolling")
	await _move(walnut, Vector2(GRATE.x - 8, GROUND), 2.8)
	_nut("falling_through_sewer_grate")
	_move(walnut, GRATE, 0.6)
	await _until_frame(walnut, 11)
	var sink := create_tween().set_parallel()
	sink.tween_property(walnut, "position:y", GRATE.y + 4, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	sink.tween_property(walnut, "modulate:a", 0.0, 0.45)
	await sink.finished

	# 4. wait for the crow to come and look
	while absf(crow.position.x - GRATE.x) > 50.0:
		await get_tree().process_frame

	# 5. walnut pops back out and rolls on
	walnut.position = Vector2(GRATE.x + 2, GROUND)
	walnut.modulate.a = 1.0
	_cat_event()
	_nut("emerging_onto_street")
	await _move(walnut, Vector2(330, GROUND), 1.33)
	_nut("rolling_right")
	await _move(walnut, Vector2(500, GROUND), 4.0)
	_nut("gradually_stopping")
	await _move(walnut, Vector2(514, GROUND), 1.33, Tween.TRANS_SINE, Tween.EASE_OUT)

	# 6. the crow reaches the walnut and picks it up
	while crow.position.distance_to(walnut.position) > 20.0:
		await get_tree().process_frame
	control = false
	follow = crow
	if airborne:
		crow.position += PIVOT_STEP
		airborne = false
	on_branch.erase(crow)
	crow.flip_h = false
	_bird("19_landing")
	await _move(crow, Vector2(walnut.position.x - 9, GROUND), 0.5, Tween.TRANS_SINE, Tween.EASE_OUT)
	_bird("27_picking_up_walnut_bare")
	await _until_frame(crow, 9)
	_nut("held_in_crow_beak")
	holding = true
	await crow.animation_finished
	control = true

	# 7. carry it to the road at the end of the street and look around
	while airborne or crow.position.x < LANDING.x - 120:
		await get_tree().process_frame
	control = false
	crow.flip_h = false
	_nut("held_in_crow_beak")
	_bird("34_final_scene_looking_around_bare")
	done = true
