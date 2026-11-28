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
	sprite_frames = frames
	scale = Vector2.ONE * 0.5  # same pixel size as the crow; adults stand about twice its height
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
