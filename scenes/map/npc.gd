extends AnimatedSprite2D
## A villager who strolls the pavement between two x positions, pausing now and then.
## react() changes how they walk once a destiny chain grows.

const PAUSE_MIN := 1.5
const PAUSE_MAX := 4.0
const CELL := Vector2(48, 64)
const FEET := 59.0  # bottom row of the boots in the 64 px cell

var from_x := 0.0
var to_x := 0.0
var pace := 18.0
var heading := 1.0
var wait := 0.0
var mood: StringName = &""
var _beat := 0.0  # counts down to the next glance or hop
var _glance := 0.0  # seconds left looking over the shoulder
var held := false   # ROADMAP 1.4: stands still facing the crow while its choice ring is open
var carried: Sprite2D  # ROADMAP 1.4: the prop in hand (baguette, coffee, mitten)


## `name` picks assets/city/npc/<name>_walk.png (16 or 17 frames, one stride) and <name>_idle.png.
func setup(npc_name: String, start: float, end: float, speed: float) -> void:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("walk")
	frames.set_animation_speed("walk", 20.0)
	var walk: Texture2D = load("res://assets/city/npc/%s_walk.png" % npc_name)
	for i in int(walk.get_width() / CELL.x):
		var atlas := AtlasTexture.new()
		atlas.atlas = walk
		atlas.region = Rect2(Vector2(i * CELL.x, 0), CELL)
		frames.add_frame("walk", atlas)
	frames.add_animation("idle")
	frames.add_frame("idle", load("res://assets/city/npc/%s_idle.png" % npc_name))
	for reaction: String in REACTIONS:  # ROADMAP 8.3: whichever reaction sheets this villager has
		var path := "res://assets/city/npc/%s_%s.png" % [npc_name, reaction]
		if not ResourceLoader.exists(path):
			continue
		var sheet: Texture2D = load(path)
		frames.add_animation(reaction)
		frames.set_animation_speed(reaction, 8.0)
		frames.set_animation_loop(reaction, reaction in LOOPING)
		for i in int(sheet.get_width() / CELL.x):
			var cell := AtlasTexture.new()
			cell.atlas = sheet
			cell.region = Rect2(Vector2(i * CELL.x, 0), CELL)
			frames.add_frame(reaction, cell)
	sprite_frames = frames
	scale = Vector2.ONE * 0.65  # ~36 px adults, the scale the street props are sized against
	offset = Vector2(0, CELL.y / 2.0 - FEET)  # boots on the pavement line
	from_x = start
	to_x = end
	pace = speed
	position.x = start
	play("walk")


## Apocalypse: hurry, glance back, and every other villager turns and leaves.
## Miracle: slow down, hop now and then, and drift towards `toward_x` (the dog and balloons).
func react(ending: StringName, toward_x: float, turn_back: bool) -> void:
	mood = ending
	_beat = randf_range(0.5, 2.0)
	wait = 0.0
	play("walk")
	if ending == &"apocalypse":
		pace *= 1.8
		speed_scale = 1.6
		if turn_back:
			heading = -1.0
			from_x = from_x - 2000.0  # walks off the way they came
	else:
		pace *= 0.6
		speed_scale = 0.7
		var shift := (toward_x - (from_x + to_x) / 2.0) * 0.6
		from_x += shift
		to_x += shift


func _process(delta: float) -> void:
	if held:
		return
	if wait > 0.0:
		wait -= delta
		if wait <= 0.0:
			play("walk")
		return
	if mood != &"":
		_beat -= delta
		if _beat <= 0.0:
			_beat = randf_range(1.5, 3.0)
			_flourish()
	_glance -= delta
	position.x += heading * pace * delta
	flip_h = (heading < 0.0) != (_glance > 0.0)
	if (heading > 0.0 and position.x >= to_x) or (heading < 0.0 and position.x <= from_x):
		heading = -heading
		wait = randf_range(PAUSE_MIN, PAUSE_MAX) * (0.3 if mood == &"apocalypse" else 1.0)
		play("idle")


## A glance over the shoulder, or a little hop.
func _flourish() -> void:
	if mood == &"apocalypse":
		_glance = 0.3
	else:
		var tween := create_tween()
		tween.tween_property(self, "offset:y", offset.y - 6.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(self, "offset:y", offset.y, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


# ---------------------------------------------------------------- ROADMAP 1.4: villager interactions

## Gives the villager the flashing white outline the cat and bag use. Pass it to
## city_lights.add_actor() afterwards, which keeps an outline material and lights it.
func use_outline() -> void:
	var lit := ShaderMaterial.new()
	lit.shader = load("res://scenes/map/outline.gdshader")
	lit.set_shader_parameter("width", 1.0 / scale.x)
	material = lit


## Turns the outline on or off, like the cat's `active` flag.
func outline(on: bool) -> void:
	if material is ShaderMaterial:
		material.set_shader_parameter("active", on)


## Stops walking and faces the crow while the choice ring is open.
func hold(crow_x: float) -> void:
	held = true
	flip_h = crow_x < position.x
	play("idle")


func release() -> void:
	held = false
	play("idle" if wait > 0.0 else "walk")  # a pause that was cut short by the ring carries on


## ROADMAP 8.3 reaction sheets, assets/city/npc/<npc>_<reaction>.png, 48x64 cells.
const REACTIONS := ["shake_fist", "share_bread", "wave", "cry", "startled", "sip_coffee", "throw",
	"pack_snowball", "laugh"]
const LOOPING := ["shake_fist", "wave", "cry", "sip_coffee", "laugh"]


## Stops, faces `toward_x`, plays one of its reaction sheets for `seconds`, then walks on.
## Returns false (and does nothing) if this villager has no such sheet.
func perform(reaction: String, toward_x: float, seconds := 2.0) -> bool:
	if not sprite_frames.has_animation(reaction):
		return false
	held = true
	flip_h = toward_x < position.x
	play(reaction)
	await get_tree().create_timer(seconds, false).timeout
	release()
	return true


## Code-driven reactions until the 8.3 sheets exist (<npc>_startled, _wave and so on).
func hop() -> void:
	var tween := create_tween()
	tween.tween_property(self, "offset:y", offset.y - 8.0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "offset:y", offset.y, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tween.finished


func flip() -> void:
	flip_h = not flip_h


func shake() -> void:
	if await perform("shake_fist", position.x + heading, 1.5):
		return
	var x := position.x
	var tween := create_tween()
	for i in 4:
		tween.tween_property(self, "position:x", x + (2.0 if i % 2 == 0 else -2.0), 0.05)
	tween.tween_property(self, "position:x", x, 0.05)
	await tween.finished


## Turns and hurries off the street in direction `dir` (-1 left, 1 right).
func run_off(dir: float) -> void:
	held = false
	heading = signf(dir)
	pace *= 2.5
	speed_scale = 1.8
	if heading < 0.0:
		from_x = from_x - 3000.0
	else:
		to_x = to_x + 3000.0
	play("walk")


func wave() -> void:
	if not await perform("wave", position.x + heading, 2.0):
		await hop()


## Holds a prop sprite (assets/city/details/baguette.png, coffee_cup.png, mitten_red.png) in hand.
func carry(texture: Texture2D) -> void:
	if carried:
		carried.queue_free()
	carried = Sprite2D.new()
	carried.texture = texture
	carried.scale = Vector2.ONE * 0.4 / scale.x
	carried.position = Vector2(10, offset.y + 2.0)  # at hand height in the 48x64 cell
	add_child(carried)


## Hands the carried prop to the crow: returns it, reparented by the caller, or null.
func take_prop() -> Sprite2D:
	var prop := carried
	carried = null
	return prop
