extends CanvasLayer

const SECONDS := 1.4
const FINAL_RADIUS := 1.25

@onready var rect: ColorRect = $Wave


func _ready() -> void:
	rect.hide()


func play(target: CanvasItem) -> void:
	var mat := rect.material as ShaderMaterial
	var anchor := _centre_of(target)
	var place := func():
		if is_instance_valid(target):
			mat.set_shader_parameter("centre", _to_screen(target, anchor) / get_viewport().get_visible_rect().size)
	place.call()
	mat.set_shader_parameter("radius", 0.0)
	rect.show()
	var wave := create_tween().set_ignore_time_scale(true)
	wave.tween_method(func(k: float):
		place.call()
		mat.set_shader_parameter("radius", k * FINAL_RADIUS)
		mat.set_shader_parameter("strength", (1.0 - k) * (1.0 - k)), 0.0, 1.0, SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	wave.tween_callback(rect.hide)


func _to_screen(source: CanvasItem, point: Vector2) -> Vector2:
	var map_viewport := source.get_viewport() as SubViewport
	var stretch := Vector2.ONE
	if map_viewport and map_viewport.size_2d_override != Vector2i.ZERO:
		stretch = Vector2(map_viewport.size) / Vector2(map_viewport.size_2d_override)
	var container := map_viewport.get_parent() as CanvasItem if map_viewport else null
	var outer := container.get_global_transform_with_canvas() if container else Transform2D.IDENTITY
	return outer * Transform2D(Vector2(stretch.x, 0), Vector2(0, stretch.y), Vector2.ZERO) * source.get_global_transform_with_canvas() * point


func _centre_of(target: CanvasItem) -> Vector2:
	if target is Sprite2D:
		return (target as Sprite2D).get_rect().get_center()
	if target is AnimatedSprite2D:
		var sprite := target as AnimatedSprite2D
		var look := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame) if sprite.sprite_frames else null
		return sprite.offset + (Vector2.ZERO if sprite.centered or look == null else look.get_size() / 2.0)
	return Vector2.ZERO
