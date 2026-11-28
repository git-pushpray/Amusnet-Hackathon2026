extends Sprite2D
## Loops a horizontal sprite strip.

@export var fps := 10.0

var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	frame = int(_time * fps) % hframes
