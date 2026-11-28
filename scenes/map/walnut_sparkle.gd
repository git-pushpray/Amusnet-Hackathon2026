extends Node2D

const MOTE = preload("res://art/ui/walnut_mote.png")
const INTERVAL := 7.0
const ORBIT_SECONDS := 0.92
const TRAIL_DELAY := 0.055
const ORBIT_RADIUS := Vector2(8, 6)

var _motes: Array[Sprite2D] = []
var _until_next := 0.0
var _orbit_active := false


func _ready() -> void:
	for index in 3:
		var mote := Sprite2D.new()
		mote.texture = MOTE
		mote.hframes = 4
		mote.scale = Vector2.ONE * (0.85 if index == 2 else 0.45)
		add_child(mote)
		_motes.append(mote)


func track(target: Vector2, grounded: bool, delta: float) -> void:
	_until_next = maxf(_until_next - delta, 0.0)
	if not grounded:
		_orbit_active = false
		hide()
		return
	if _until_next <= 0.0:
		_until_next = INTERVAL
		_orbit_active = true

	var age := INTERVAL - _until_next
	visible = _orbit_active and age < ORBIT_SECONDS + TRAIL_DELAY * 2
	if not visible:
		return

	position = target
	for index in _motes.size():
		var mote := _motes[index]
		var phase := (age - (2 - index) * TRAIL_DELAY) / ORBIT_SECONDS
		mote.visible = phase >= 0.0 and phase < 1.0
		if mote.visible:
			var angle := phase * TAU - PI * 0.85
			mote.position = Vector2(cos(angle), sin(angle)) * ORBIT_RADIUS
			mote.frame = int(phase * 8.0) % 4 if index == 2 else 3
			mote.modulate.a = minf(phase * 18.0, (1.0 - phase) * 14.0) * (0.36 + index * 0.32)
