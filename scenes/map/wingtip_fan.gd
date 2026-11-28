extends Sprite2D

const FRAME_SECONDS := 0.04
const DOWNSWING_FRAMES := {
	&"11_normal_flying": [2, 7, 12, 16, 22],
	&"13_slow_flying": [2, 7, 12, 17],
	&"15_flying_upward": [1, 5, 10, 16],
	&"16_diving_downward": [3],
}

@onready var crow: AnimatedSprite2D = $"../Crow"

var _age := 0.0


func _ready() -> void:
	set_process(false)
	crow.frame_changed.connect(_on_crow_frame_changed)


func _on_crow_frame_changed() -> void:
	if not DOWNSWING_FRAMES.has(crow.animation) or crow.frame not in DOWNSWING_FRAMES[crow.animation]:
		return
	flip_h = crow.flip_h
	var tip := Vector2(39 if flip_h else 9, 25)
	var trailing_offset := 4.0 if flip_h else -4.0
	global_position = crow.to_global(crow.offset + tip) + Vector2(trailing_offset, 0)
	_age = 0.0
	frame = 0
	show()
	set_process(true)


func _process(delta: float) -> void:
	_age += delta
	var next_frame := int(_age / FRAME_SECONDS)
	if next_frame >= hframes:
		hide()
		set_process(false)
	else:
		frame = next_frame
