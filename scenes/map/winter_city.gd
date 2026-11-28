extends Node2D
## The whole winter city map, in its ordinary and miracle versions (art and stacking notes in
## assets/city/winter_city/LAYERS.txt). Arrow keys or A/D pan along the street; 1 and 2 cross-fade
## to the ordinary or the miracle city. Run it alone with
## godot --path . res://scenes/map/winter_city.tscn -- miracle

const DIR := "res://assets/city/winter_city/%s/%s.png"
const DESTINIES: Array[StringName] = [&"ordinary", &"miracle"]
const WORLD := Vector2(3600, 432)
const VIEW := Vector2(480, 270)
const PAN_SPEED := 180.0
const FADE_SECONDS := 1.2
## Far to near: [file, scroll factor, position, tile width (0 = drawn once)]. The ground goes under
## the back row, which stands on the back street drawn in it.
const LAYERS := [
	["01_sky", Vector2(0, 1), Vector2.ZERO, 0],
	["02_sun", Vector2(0.02, 0.5), Vector2(330, 196), 0],  # ordinary only
	["03_clouds", Vector2(0.05, 0.05), Vector2(0, -98), 256],
	["04_hills", Vector2(0.15, 0.15), Vector2(0, 70), 1280],
	["05_far_towers", Vector2(0.25, 0.25), Vector2(0, 134), 1024],
	["06_distant_town", Vector2(0.35, 0.35), Vector2(0, 125), 1024],
	["07_midground", Vector2(0.55, 0.55), Vector2(0, 168), 512],
	["09_ground", Vector2.ONE, Vector2.ZERO, 0],
	["08_back_row", Vector2.ONE, Vector2.ZERO, 0],
	["10_buildings", Vector2.ONE, Vector2.ZERO, 0],
	["11_props", Vector2.ONE, Vector2.ZERO, 0],
	["12_curb_props", Vector2.ONE, Vector2.ZERO, 0],
	["13_foreground_silhouettes", Vector2(1.25, 1), Vector2.ZERO, 0],
]

var destiny: StringName = &"ordinary"
var camera := Camera2D.new()
var _sprites := {}  # destiny -> its Sprite2Ds, one per layer it has


func _ready() -> void:
	for d in DESTINIES:
		_sprites[d] = []
	for layer in LAYERS:
		var parallax := Parallax2D.new()
		parallax.scroll_scale = layer[1]
		if layer[3] > 0:
			parallax.repeat_size = Vector2(layer[3], 0)
			parallax.repeat_times = 3
		if layer[0] == "03_clouds":
			parallax.autoscroll = Vector2(-3, 0)
		add_child(parallax)
		for d in DESTINIES:
			var path: String = DIR % [d, layer[0]]
			if not ResourceLoader.exists(path):
				continue
			var sprite := Sprite2D.new()
			sprite.texture = load(path)
			sprite.centered = false
			sprite.position = layer[2]
			parallax.add_child(sprite)
			_sprites[d].append(sprite)
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(WORLD.x)
	camera.limit_bottom = int(WORLD.y)
	camera.position = Vector2(VIEW.x / 2.0, WORLD.y - VIEW.y / 2.0)  # the street fills the bottom of the view
	add_child(camera)
	var start: StringName = &"miracle" if "miracle" in OS.get_cmdline_user_args() else &"ordinary"
	show_destiny(start, 0.0)


## Fades the city over to `to` ("ordinary" or "miracle").
func show_destiny(to: StringName, seconds := FADE_SECONDS) -> void:
	assert(to in DESTINIES, "the winter city map has no %s version" % to)
	destiny = to
	for d in DESTINIES:
		for sprite: Sprite2D in _sprites[d]:
			var alpha := 1.0 if d == to else 0.0
			if seconds <= 0.0:
				sprite.modulate.a = alpha
			else:
				sprite.create_tween().tween_property(sprite, "modulate:a", alpha, seconds)


func _process(delta: float) -> void:
	var steer := Input.get_axis(&"ui_left", &"ui_right")
	if Input.is_key_pressed(KEY_A):
		steer -= 1.0
	if Input.is_key_pressed(KEY_D):
		steer += 1.0
	camera.position.x = clampf(camera.position.x + clampf(steer, -1.0, 1.0) * PAN_SPEED * delta,
		VIEW.x / 2.0, WORLD.x - VIEW.x / 2.0)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1:
				show_destiny(&"ordinary")
			KEY_2:
				show_destiny(&"miracle")
