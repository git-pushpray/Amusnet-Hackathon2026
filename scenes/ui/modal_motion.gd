extends RefCounted

const REST_SCALE := Vector2(0.94, 0.94)


static func animate(host: Node, content: Control, shade: ColorRect, opening: bool) -> Tween:
	if opening:
		content.scale = REST_SCALE
		content.modulate.a = 0.0
		shade.modulate.a = 0.0

	var duration := 0.24 if opening else 0.18
	var opacity := 1.0 if opening else 0.0
	var motion := host.create_tween().set_parallel()
	motion.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_ignore_time_scale(true)
	motion.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT if opening else Tween.EASE_IN)
	motion.tween_property(content, "modulate:a", opacity, duration)
	motion.tween_property(shade, "modulate:a", opacity, duration)
	motion.tween_property(content, "scale", Vector2.ONE if opening else REST_SCALE, duration)
	return motion
