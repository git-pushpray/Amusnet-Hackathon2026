extends Node2D
## Plays the whole street scene: walnut on the tree, crow, sewer grate, crow flies off with it.

const GROUND := 224.0                # sidewalk line
const GRATE := Vector2(300, 233)
const BRANCH := Vector2(130, 113)    # where the walnut stem meets the branch
const PERCH := Vector2(112, 104)     # crow feet on the branch
const FEET := Vector2(-24, -42)      # crow cell offset, perched pivot
const MID := Vector2(-24, -24)       # crow cell offset, flight pivot
const LANDING := Vector2(2070, 240)  # crow feet on the road at the end of the street
const PIVOT_STEP := Vector2(0, 9)    # distance between the two pivots at crow scale 0.5
# branch movement per frame of the tree sheet, same value on x and y
const SWAY := [0, 0, -1, -1, -1, 0, 0, 1, 1, 1, 1, 0, 0, 0, -1, -1, -1, 0, 0, 1, 1, 1, 1, 0, 0]

@onready var walnut: AnimatedSprite2D = $Walnut
@onready var crow: AnimatedSprite2D = $Crow
@onready var camera: Camera2D = $Camera
@onready var tree: Sprite2D = $Buildings/walnut_tree_sway43

var pivots := {}
var beaks := {}      # crow animation -> per-frame walnut position inside the cell
var carrying := ""   # crow animation whose beak holds the walnut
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
	for key in ["27_picking_up_walnut", "29_flying_with_walnut", "34_final_scene_looking_around"]:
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
	if carrying != "" and crow.animation == carrying:
		var point: Vector2 = beaks[carrying][crow.frame]
		walnut.position = crow.position + (crow.offset + point) * crow.scale


func _process(_delta: float) -> void:
	camera.position.x = follow.position.x  # camera limits clamp both ends
	$WalnutShadow.position = Vector2(walnut.position.x, GROUND)
	$WalnutShadow.visible = carrying == "" and absf(walnut.position.y - GROUND) < 1.0 and walnut.modulate.a > 0.9
	$CrowShadow.position = Vector2(crow.position.x, GROUND)
	$CrowShadow.modulate.a = 0.35 if crow.position.x < LANDING.x - 120 else 0.0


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


func _shadow_on() -> void:
	$CrowShadow.show()
	$CrowShadow.play("fly")


## Takes off from the perch and cruises to `to` (flight pivot).
func _fly(to: Vector2, seconds: float) -> void:
	_bird("10_takeoff")
	await crow.animation_finished
	on_branch.erase(crow)
	_shadow_on()
	crow.position -= PIVOT_STEP  # same pixels, flight pivot
	crow.offset = MID
	_bird("11_normal_flying", MID)
	await _move(crow, to, seconds + 0.4, Tween.TRANS_SINE)  # one tween: no mid-air stop


func _land(feet: Vector2, animation: String = "19_landing") -> void:
	crow.position += PIVOT_STEP
	_bird(animation)
	await _move(crow, feet, 0.9, Tween.TRANS_SINE, Tween.EASE_OUT)
	if crow.is_playing():
		await crow.animation_finished
	$CrowShadow.hide()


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
	_nut("fast_rolling")
	await _move(walnut, Vector2(GRATE.x - 8, GROUND), 2.8)
	_nut("falling_through_sewer_grate")
	_move(walnut, GRATE, 0.6)
	await _until_frame(walnut, 11)
	var sink := create_tween().set_parallel()
	sink.tween_property(walnut, "position:y", GRATE.y + 4, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	sink.tween_property(walnut, "modulate:a", 0.0, 0.45)
	await sink.finished

	# 4. crow comes to look
	follow = crow
	await _fly(GRATE + Vector2(-12, -30), 1.8)
	await _land(GRATE + Vector2(-9, -3), "25_landing_on_sewer_grate")
	_bird("26_looking_into_sewer_grate")
	await crow.animation_finished
	_bird("01_perched_idle")
	await _wait(1.0)

	# 5. walnut pops back out and rolls on
	follow = walnut
	walnut.position = Vector2(GRATE.x + 2, GROUND)
	walnut.modulate.a = 1.0
	_nut("emerging_onto_street")
	_bird("30_surprised_reaction")
	await _move(walnut, Vector2(330, GROUND), 1.33)
	_nut("rolling_right")
	await _move(walnut, Vector2(372, GROUND), 2.67)
	_nut("gradually_stopping")
	await _move(walnut, Vector2(386, GROUND), 1.33, Tween.TRANS_SINE, Tween.EASE_OUT)

	# 6. crow picks it up
	follow = crow
	await _fly(Vector2(366, GROUND - 26), 1.4)
	await _land(Vector2(377, GROUND))
	_bird("27_picking_up_walnut_bare")
	await _until_frame(crow, 9)
	_nut("held_in_crow_beak")
	carrying = "27_picking_up_walnut_bare"
	await crow.animation_finished

	# 7. fly the length of the street to the road, look around
	carrying = "29_flying_with_walnut_bare"
	_nut("carried_by_flying_crow")
	crow.position -= PIVOT_STEP
	_bird(carrying, MID)
	_shadow_on()
	var cruise := create_tween().set_trans(Tween.TRANS_SINE)  # chained: no stalled frame midway
	cruise.tween_property(crow, "position", Vector2(1200, 90), 4.5).set_ease(Tween.EASE_IN)
	cruise.tween_property(crow, "position", LANDING + Vector2(-14, -22), 4.5).set_ease(Tween.EASE_OUT)
	await cruise.finished
	crow.position += PIVOT_STEP
	crow.offset = FEET
	await _move(crow, LANDING, 0.8, Tween.TRANS_SINE, Tween.EASE_OUT)
	$CrowShadow.hide()
	carrying = "34_final_scene_looking_around_bare"
	_nut("held_in_crow_beak")
	_bird(carrying)
	done = true
