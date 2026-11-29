extends Node
## Test helper, not registered: add it under [autoload] (an override.cfg works) while testing.
##   --capture-every=S --capture-dir=D   save the map viewport every S seconds of game time (with tools/autopilot.gd)
##   --look=X,X,... --capture-dir=D      start the game, then hold the camera on each street x and save it
##   --capture-from=S                    start saving after S seconds of game time
##   --capture-until=S                   quit after S seconds of game time
##   --look-wait=S                       seconds of play before the first look (default 6)

var every := 0.0
var dir := ""
var looks: Array[float] = []
var look_wait := 6.0
var until := 0.0
var from := 0.0
var t := 0.0
var next := 0.0
var n := 0
var _marker: Node2D
var _played_at := -1.0


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture-every="):
			every = float(arg.get_slice("=", 1))
		if arg.begins_with("--capture-dir="):
			dir = arg.get_slice("=", 1)
		if arg.begins_with("--look="):
			for x in arg.get_slice("=", 1).split(","):
				looks.append(float(x))
		if arg.begins_with("--capture-from="):
			from = float(arg.get_slice("=", 1))
		if arg.begins_with("--capture-until="):
			until = float(arg.get_slice("=", 1))
		if arg.begins_with("--look-wait="):
			look_wait = float(arg.get_slice("=", 1))
	if dir == "" or (every <= 0.0 and looks.is_empty()):
		set_process(false)
		return
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute(dir)


func _viewport() -> SubViewport:
	var scene := get_tree().current_scene
	return scene.get_node_or_null("World/MapView/Viewport") as SubViewport if scene else null


func _save(vp: SubViewport, tag: String) -> void:
	n += 1
	vp.get_texture().get_image().save_png("%s/%04d_%s.png" % [dir, n, tag])


func _process(delta: float) -> void:
	t += delta
	var vp := _viewport()
	if vp == null:
		return
	var street := vp.get_node_or_null("Street")
	if every > 0.0:
		if until > 0.0 and t > until:
			get_tree().quit()
			return
		if t >= next and t >= from:
			next = t + every
			var bx: Vector2 = ((street.biker.global_position - street.camera.get_screen_center_position()) * street.camera.zoom + Vector2(vp.size) / 2.0) if street else Vector2.ZERO
			_save(vp, "t%05.1f_bx%d_by%d_%s_%d" % [t, int(bx.x), int(bx.y), street.biker.animation if street else "", street.biker.frame if street else 0])
		return
	if street == null:
		return
	var menu = get_tree().current_scene.get_node_or_null("MainMenu")
	if _played_at < 0.0:
		if menu and menu.is_open():
			menu.play()
			_played_at = t
		return
	if t - _played_at < look_wait:
		return
	var i := int((t - _played_at - look_wait) / 0.8)
	if i >= looks.size():
		get_tree().quit()
		return
	if _marker == null:
		_marker = Node2D.new()
		street.add_child(_marker)
	_marker.position.x = looks[i]
	street.follow = _marker
	street.returning_camera = false
	if fmod(t - _played_at - look_wait, 0.8) > 0.6 and n <= i:
		_save(vp, "x%d" % int(looks[i]))
