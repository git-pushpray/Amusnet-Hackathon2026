extends CanvasLayer

signal decision_ready
signal decision_ended(timed_out: bool)
## One step of destiny was pushed; the street dresses the city to match.
signal destiny_pushed(ending: StringName)

@export var decision_seconds := 8.0
@export var world_time_scale := 0.05
@export var expanded_scale := 1.2
@export var grow_seconds := 0.8
@export var crow_alpha_during_decision := 0.1
@export var face_alpha_at_rest := 0.5
@export var warning_seconds := 3.0
@export var debug_keys := true
@export var destiny_steps := 6
@export var destiny_ease_speed := 6.0
@export var takeover_seconds := 1.5

const ENDINGS: Array[StringName] = [&"apocalypse", &"ordinary", &"miracle"]

@onready var frame_root: Control = $FrameRoot
@onready var viewport_box: SubViewportContainer = $FrameRoot/Viewport
@onready var face: Sprite2D = $FrameRoot/Viewport/SubViewport/Face
@onready var hand: Sprite2D = $FrameRoot/Viewport/SubViewport/Hand
@onready var crow: Sprite2D = $FrameRoot/Viewport/SubViewport/CrowMask/Crow
@onready var digit: Sprite2D = $FrameRoot/Viewport/SubViewport/Digit
@onready var ring: Sprite2D = $FrameRoot/Viewport/SubViewport/Ring
@onready var gray: ColorRect = $TimeStopGray/Gray

var _destiny := {&"apocalypse": 0.0, &"ordinary": 0.0, &"miracle": 0.0}
var _destiny_shown := {&"apocalypse": 0.0, &"ordinary": 0.0, &"miracle": 0.0}
var _winner: StringName = &""
var _take := 0.0
var _last_completed: StringName = &""
var _deciding := false
var _can_choose := false
var _time_left := 0.0
var _grow := 0.0
var _end_remaining := 1.0
var _world_speed := 1.0
var _shake_timer := 0.0


func _ready() -> void:
	_show_time(1.0)


func is_deciding() -> bool:
	return _deciding


func is_decision_ready() -> bool:
	return _can_choose


func start_decision() -> void:
	if _deciding:
		return
	_deciding = true
	_time_left = decision_seconds
	_show_time(1.0)


func choose() -> void:
	if _can_choose:
		_end_decision(false)


func push_destiny(ending: StringName) -> void:
	add_destiny(ending, 1.0 / destiny_steps)
	Audio.sfx(StringName("destiny_" + ending))
	destiny_pushed.emit(ending)


## The ending the city is heading for; ties go to Ordinary.
func leading_destiny() -> StringName:
	var best: StringName = &"ordinary"
	for ending: StringName in [&"apocalypse", &"miracle"]:
		if _destiny[ending] > _destiny[best]:
			best = ending
	return best


func add_destiny(ending: StringName, amount: float) -> void:
	var before: float = _destiny[ending]
	_destiny[ending] = clampf(snappedf(before + amount, 0.0001), 0.0, 1.0)
	if before < 1.0 and _destiny[ending] >= 1.0:
		_last_completed = ending


func get_destiny(ending: StringName) -> float:
	return _destiny[ending]


func reset_destiny() -> void:
	for ending in ENDINGS:
		_destiny[ending] = 0.0
	_last_completed = &""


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
	_can_choose = false
	_end_remaining = clampf(_time_left / decision_seconds, 0.0, 1.0)
	viewport_box.position = Vector2.ZERO
	if timed_out:
		push_destiny(&"ordinary")
	decision_ended.emit(timed_out)


func _unhandled_input(event: InputEvent) -> void:
	if not debug_keys:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_T:
			start_decision()
		elif event.keycode == KEY_1:
			choose()


func _set_world_speed(value: float) -> void:
	(func(): Engine.time_scale = value).call_deferred()


func _show_time(remaining: float, update_digit := true) -> void:
	face.material.set_shader_parameter("remaining", remaining)
	hand.rotation = (1.0 - remaining) * TAU
	if update_digit:
		digit.frame = clampi(ceili(remaining * decision_seconds), 0, digit.hframes - 1)


func _process(delta: float) -> void:
	var real_delta := delta / maxf(Engine.time_scale, 0.0001)

	_grow = move_toward(_grow, 1.0 if _deciding else 0.0, real_delta / grow_seconds)
	var g := smoothstep(0.0, 1.0, _grow)
	frame_root.scale = Vector2.ONE * lerpf(1.0, expanded_scale, g)
	crow.modulate.a = lerpf(1.0, crow_alpha_during_decision, g)
	face.modulate.a = lerpf(face_alpha_at_rest, 1.0, g)
	var speed := lerpf(1.0, world_time_scale, g)
	if not is_equal_approx(speed, _world_speed):
		_world_speed = speed
		_set_world_speed(speed)
	digit.visible = g > 0.0
	digit.modulate.a = g
	gray.visible = g > 0.0
	gray.material.set_shader_parameter("amount", g)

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
		var crow_fill: float = _destiny_shown[ending]
		if _winner != &"":
			crow_fill = lerpf(crow_fill, 1.0 if ending == _winner else 0.0, take)
		crow.material.set_shader_parameter(param, crow_fill)
	ring.material.set_shader_parameter("winner", ENDINGS.find(_winner))
	ring.material.set_shader_parameter("winner_take", take)

	if not _deciding:
		_show_time(lerpf(1.0, _end_remaining, g), false)
		return

	if not _can_choose:
		if _grow >= 1.0:
			_can_choose = true
			decision_ready.emit()
		return

	_time_left -= real_delta
	_show_time(clampf(_time_left / decision_seconds, 0.0, 1.0))

	if _time_left <= warning_seconds:
		var bright := fmod(_time_left * 4.0, 1.0) > 0.5
		var shade := 1.0 if bright else 0.6
		digit.modulate = Color(shade, shade, shade, g)
		_shake_timer -= real_delta
		if _shake_timer <= 0.0:
			_shake_timer = 1.0 / 15.0
			viewport_box.position = Vector2(randi_range(-1, 1), randi_range(-1, 1)) * 2.0

	if _time_left <= 0.0:
		_end_decision(true)
