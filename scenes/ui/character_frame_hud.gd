extends CanvasLayer
## The character frame in the top-left corner, with a clock behind the crow.
##
## At rest the clock sits dim and still behind the crow. When a decision starts:
## the frame grows, the world slows almost to a stop, the crow fades so the clock
## shows through, the hand sweeps once while the passed time darkens, and a number
## counts down inside the ring. In the last few seconds the number flashes and the
## frame shakes. Call choose() when the player picks an option. If time runs out,
## the decision ends on its own; for now that counts as "do nothing".
##
## Destiny: the ring is three loading bars, one per ending. Apocalypse (red) sits
## top right, Ordinary (Vice City sunset) at the bottom and Miracle (gold) top left.
## Each grows from its centre as its ending gets closer. The crow takes a mix of
## the three colours, weighted by how far each ending has got. Call
## push_destiny(&"miracle") once per decision that leads toward an ending.
## When an ending reaches 100%, its colour spreads around and swallows the whole
## ring (and the crow) over takeover_seconds.
##
## Every part is its own sprite, exported from Art/Clock/Decision Clock.aseprite.

signal decision_ended(timed_out: bool)

@export var decision_seconds := 8.0
## How fast the world runs during a decision (1 = normal speed).
@export var world_time_scale := 0.05
## Frame size during a decision, as a multiple of its normal size.
@export var expanded_scale := 1.2  # owner's pick; art pixels become 2-3 screen px, edges stay sharp
## How long the frame takes to grow or shrink, in real seconds. The world eases
## into slow motion over the same time, and the number fades in with it.
@export var grow_seconds := 0.8
## How visible the crow stays while the clock runs (0 = invisible, 1 = solid).
@export var crow_alpha_during_decision := 0.1
## How visible the clock face is when no decision is running.
@export var face_alpha_at_rest := 0.5
## The last stretch, in seconds, where the number flashes and the frame shakes.
@export var warning_seconds := 3.0
## Test keys: T starts a decision, 1 makes a choice.
@export var debug_keys := true
## Decisions in a run. One decision toward an ending fills 1/destiny_steps of its
## section, so a run where every decision goes one way fills that section fully.
@export var destiny_steps := 6
## How quickly the ring and crow glide to a new destiny value. Each change eases
## out: about 0.5 s to settle at 6, slower with lower numbers.
@export var destiny_ease_speed := 6.0
## How long a finished ending (100%) takes to spread over the whole ring, in seconds.
@export var takeover_seconds := 1.5

const ENDINGS: Array[StringName] = [&"apocalypse", &"ordinary", &"miracle"]

@onready var frame_root: Control = $FrameRoot
@onready var viewport_box: SubViewportContainer = $FrameRoot/Viewport
@onready var face: Sprite2D = $FrameRoot/Viewport/SubViewport/Face
@onready var hand: Sprite2D = $FrameRoot/Viewport/SubViewport/Hand
@onready var crow: Sprite2D = $FrameRoot/Viewport/SubViewport/CrowMask/Crow
@onready var digit: Sprite2D = $FrameRoot/Viewport/SubViewport/Digit
@onready var ring: Sprite2D = $FrameRoot/Viewport/SubViewport/Ring
# Greys out the world (everything under the frame's layer) during a time stop.
@onready var gray: ColorRect = $TimeStopGray/Gray

# How close each ending is, 0 to 1. _destiny_shown trails it so changes animate.
var _destiny := {&"apocalypse": 0.0, &"ordinary": 0.0, &"miracle": 0.0}
var _destiny_shown := {&"apocalypse": 0.0, &"ordinary": 0.0, &"miracle": 0.0}
# The ending taking over the whole ring, how far it has spread (0-1), and the
# ending that most recently reached 100% (it wins if more than one is full).
var _winner: StringName = &""
var _take := 0.0
var _last_completed: StringName = &""
var _deciding := false
var _time_left := 0.0
# 0 = resting in the corner, 1 = fully grown into the clock.
var _grow := 0.0
# Time left (as a share) when the last decision ended; the hand eases back from here.
var _end_remaining := 1.0
# The world speed last sent to Engine.time_scale.
var _world_speed := 1.0
var _shake_timer := 0.0


func _ready() -> void:
	_show_time(1.0)


func is_deciding() -> bool:
	return _deciding


func start_decision() -> void:
	if _deciding:
		return
	_deciding = true
	_time_left = decision_seconds
	_show_time(1.0)
	# The world slows and the number fades in gradually, in _process.


## Call this when the player picks an option.
func choose() -> void:
	_end_decision(false)


## One decision toward an ending: &"apocalypse", &"ordinary" or &"miracle".
func push_destiny(ending: StringName) -> void:
	add_destiny(ending, 1.0 / destiny_steps)


## Move an ending closer (or further, with a negative amount). 0.1 = 10%.
func add_destiny(ending: StringName, amount: float) -> void:
	var before: float = _destiny[ending]
	# Round to 4 decimals: ten steps of 0.1 add up to 0.9999999 in floating
	# point, and that would never count as a finished ending.
	_destiny[ending] = clampf(snappedf(before + amount, 0.0001), 0.0, 1.0)
	if before < 1.0 and _destiny[ending] >= 1.0:
		_last_completed = ending


## How close an ending is, 0 to 1.
func get_destiny(ending: StringName) -> float:
	return _destiny[ending]


## Back to no ending at all, e.g. when the game resets.
func reset_destiny() -> void:
	for ending in ENDINGS:
		_destiny[ending] = 0.0
	_last_completed = &""


# An ending at 100% takes over the whole ring: once its own section is full,
# its colour spreads both ways around until it closes the circle. If the
# winner changes (or is reset), the old one shrinks back first.
func _update_takeover(real_delta: float) -> void:
	var target := _takeover_target()
	var step := real_delta / takeover_seconds
	if target != _winner:
		_take = move_toward(_take, 0.0, step * 2.0)
		if _take <= 0.0:
			_winner = target
	elif _winner != &"" and _destiny_shown[_winner] >= 0.999:
		_take = move_toward(_take, 1.0, step)


func _takeover_target() -> StringName:
	if _last_completed != &"" and _destiny[_last_completed] >= 1.0:
		return _last_completed
	for ending in ENDINGS:
		if _destiny[ending] >= 1.0:
			return ending
	return &""


func _end_decision(timed_out: bool) -> void:
	if not _deciding:
		return
	_deciding = false
	_end_remaining = clampf(_time_left / decision_seconds, 0.0, 1.0)
	viewport_box.position = Vector2.ZERO
	# The world speeds back up, the number fades out and the hand eases back to
	# twelve while the frame shrinks, all in _process.
	decision_ended.emit(timed_out)


func _unhandled_input(event: InputEvent) -> void:
	if not debug_keys:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_T:
			start_decision()
		elif event.keycode == KEY_1:
			choose()


# Change the world's speed at the end of the frame, not in the middle of it.
# Each frame's delta is worked out from the speed at the start of the frame;
# changing it halfway would make _process below misjudge that frame's real
# length (by up to 20 times).
func _set_world_speed(value: float) -> void:
	(func(): Engine.time_scale = value).call_deferred()


# Point the hand, darken the passed time, and (unless told not to) pick the number.
func _show_time(remaining: float, update_digit := true) -> void:
	face.material.set_shader_parameter("remaining", remaining)
	hand.rotation = (1.0 - remaining) * TAU
	if update_digit:
		digit.frame = clampi(ceili(remaining * decision_seconds), 0, digit.hframes - 1)


func _process(delta: float) -> void:
	# delta is slowed down by Engine.time_scale. Undo that so the clock,
	# the growing and the fading all run in real time.
	var real_delta := delta / maxf(Engine.time_scale, 0.0001)

	# Smooth growth: ease in and out between rest (0) and fully grown (1).
	_grow = move_toward(_grow, 1.0 if _deciding else 0.0, real_delta / grow_seconds)
	var g := smoothstep(0.0, 1.0, _grow)
	frame_root.scale = Vector2.ONE * lerpf(1.0, expanded_scale, g)
	crow.modulate.a = lerpf(1.0, crow_alpha_during_decision, g)
	face.modulate.a = lerpf(face_alpha_at_rest, 1.0, g)
	# Ease the world into slow motion as the frame grows, and back out as it shrinks.
	var speed := lerpf(1.0, world_time_scale, g)
	if not is_equal_approx(speed, _world_speed):
		_world_speed = speed
		_set_world_speed(speed)
	# The number fades in and out with the frame instead of popping.
	digit.visible = g > 0.0
	digit.modulate.a = g
	# The rest of the screen greys out a little while time is stopped.
	gray.visible = g > 0.0
	gray.material.set_shader_parameter("amount", g)

	# Ease the ring sections and the crow's colour toward the current destiny.
	# Easing out (rather than a fixed speed) makes a small +10% step glide just
	# as smoothly as a big one.
	var ease_step := 1.0 - exp(-real_delta * destiny_ease_speed)
	for ending in ENDINGS:
		var shown: float = lerpf(_destiny_shown[ending], _destiny[ending], ease_step)
		if absf(shown - _destiny[ending]) < 0.002:
			shown = _destiny[ending]
		_destiny_shown[ending] = shown
	_update_takeover(real_delta)

	var take := smoothstep(0.0, 1.0, _take)
	for ending in ENDINGS:
		var param := "fill_" + String(ending)
		ring.material.set_shader_parameter(param, _destiny_shown[ending])
		# During a takeover the crow turns fully to the winner's colour too.
		var crow_fill: float = _destiny_shown[ending]
		if _winner != &"":
			crow_fill = lerpf(crow_fill, 1.0 if ending == _winner else 0.0, take)
		crow.material.set_shader_parameter(param, crow_fill)
	ring.material.set_shader_parameter("winner", ENDINGS.find(_winner))
	ring.material.set_shader_parameter("winner_take", take)

	if not _deciding:
		# While shrinking, the hand and the dark wedge ease back to twelve
		# (the number keeps its last value as it fades out).
		_show_time(lerpf(1.0, _end_remaining, g), false)
		return

	_time_left -= real_delta
	_show_time(clampf(_time_left / decision_seconds, 0.0, 1.0))

	if _time_left <= warning_seconds:
		# Flash the number four times a second.
		var bright := fmod(_time_left * 4.0, 1.0) > 0.5
		var shade := 1.0 if bright else 0.6
		digit.modulate = Color(shade, shade, shade, g)
		# Shake by one art pixel (2 px in the box) about 15 times a second.
		_shake_timer -= real_delta
		if _shake_timer <= 0.0:
			_shake_timer = 1.0 / 15.0
			viewport_box.position = Vector2(randi_range(-1, 1), randi_range(-1, 1)) * 2.0

	if _time_left <= 0.0:
		_end_decision(true)  # Running out of time counts as "do nothing" for now.
