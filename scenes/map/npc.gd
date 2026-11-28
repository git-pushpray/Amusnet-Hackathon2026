extends AnimatedSprite2D
## A villager who strolls the pavement between two x positions, pausing now and then.

const PAUSE_MIN := 1.5
const PAUSE_MAX := 4.0

var from_x := 0.0
var to_x := 0.0
var pace := 18.0
var heading := 1.0
var wait := 0.0


func setup(strip: String, start: float, end: float, speed: float) -> void:
	var texture: Texture2D = load(strip)
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("walk")
	frames.set_animation_speed("walk", 8.0)
	frames.set_animation_loop("walk", true)
	for i in int(texture.get_width() / 48.0):
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = Rect2(i * 48, 0, 48, 48)
		frames.add_frame("walk", atlas)
	sprite_frames = frames
	scale = Vector2.ONE  # native 48 px cell, crisp pixels, about 1.5x the rider's on-screen height
	offset = Vector2(0, -22)  # feet on the pavement line
	from_x = start
	to_x = end
	pace = speed
	position.x = start
	play("walk")


func _process(delta: float) -> void:
	if wait > 0.0:
		wait -= delta
		if wait <= 0.0:
			play("walk")
		return
	position.x += heading * pace * delta
	flip_h = heading < 0.0
	if (heading > 0.0 and position.x >= to_x) or (heading < 0.0 and position.x <= from_x):
		heading = -heading
		wait = randf_range(PAUSE_MIN, PAUSE_MAX)
		stop()
		frame = 0
