extends CanvasLayer

signal play_pressed

const WALNUT_REST_SECONDS := 5.0
const SETTINGS_ORIGIN := Vector2(85.0, 130.5)
const SETTINGS_ANGLE := 33.0
const SETTINGS_HIT_BOX := Rect2(-2.0, -2.5, 32.0, 8.5)

@export var street_path: NodePath = ^"../World/MapView/Viewport/Street"
@export var map_view_path: NodePath = ^"../World/MapView"
@export var hide_until_play: Array[NodePath] = [^"../CharacterFrameHUD", ^"../ChoiceRing", ^"../DebugPanel"]
@export var menu_zoom := 3.0
@export var menu_offset := Vector2(-18, 0)
@export var menu_camera_y := 100.0
@export var zoom_out_seconds := 2.2
@export var hit_radius := 34.0
@export var font_size := 20

@onready var street = get_node(street_path)
@onready var map_view: SubViewportContainer = get_node(map_view_path)
@onready var label: Label = $PlayLabel
@onready var settings_panel = $SettingsPanel
@onready var pause_menu = $"../PauseMenu"
@onready var settings_carving: Sprite2D = street.get_node("Buildings/SettingsCarving")
@onready var settings_hover: Sprite2D = settings_carving.get_node("HoverFill")

var _open := true
var _hover := false
var _time := 0.0
var _next_walnut_shake := 2.0
var _outline: ShaderMaterial
var _game_camera_y := 135.0
var _game_walnut_speed := 1.0
var _ending_marks: Node2D


func _ready() -> void:
	var font: FontFile = load("res://art/fonts/VT323-Regular.ttf")
	font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	font.hinting = TextServer.HINTING_NONE
	font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	font.generate_mipmaps = false
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", font_size)

	var camera: Camera2D = street.camera
	_game_camera_y = camera.position.y
	camera.zoom = Vector2.ONE * menu_zoom
	camera.offset = menu_offset
	camera.position.y = menu_camera_y
	camera.reset_smoothing.call_deferred()

	_outline = ShaderMaterial.new()
	_outline.shader = load("res://scenes/ui/shaders/white_outline.gdshader")
	street.walnut.material = _outline
	_game_walnut_speed = street.walnut.speed_scale
	street.walnut.speed_scale = _game_walnut_speed * 0.7
	street.walnut.animation_looped.connect(_on_walnut_looped)
	settings_panel.visibility_changed.connect(_update_play_label)
	pause_menu.visibility_changed.connect(_update_play_label)

	for path in hide_until_play:
		var node := get_node_or_null(path)
		if node:
			node.visible = false
			node.process_mode = Node.PROCESS_MODE_DISABLED
	_mark_endings()


## A small mark on the walnut tree's trunk for each ending reached so far: a red crack, a
## firework, a sunset. Players see there are more outcomes to find.
func _mark_endings() -> void:
	var seen := ConfigFile.new()
	if seen.load(street.ENDINGS_SEEN) != OK:
		return
	_ending_marks = Node2D.new()
	street.get_node("Buildings").add_child(_ending_marks)
	if seen.has_section_key("endings", "apocalypse"):
		var crack := Line2D.new()
		crack.points = PackedVector2Array([Vector2(59, 128), Vector2(61, 131), Vector2(58, 134), Vector2(61, 137), Vector2(59, 140)])
		crack.width = 1.0
		crack.default_color = Color(0.85, 0.12, 0.12)
		_ending_marks.add_child(crack)
	if seen.has_section_key("endings", "miracle"):
		var firework := Sprite2D.new()
		firework.texture = load("res://assets/city/fx/firework_burst_32f.png")
		firework.hframes = 32
		firework.frame = 20
		firework.scale = Vector2.ONE * 0.3
		firework.position = Vector2(68, 132)
		_ending_marks.add_child(firework)
	if seen.has_section_key("endings", "ordinary"):
		var sunset := Sprite2D.new()
		sunset.texture = load("res://assets/city/parallax/L1_sun_afternoon.png")
		sunset.region_enabled = true
		sunset.region_rect = Rect2(6, 6, 27, 14)  # top half of the sun, sinking
		sunset.scale = Vector2.ONE * 0.35
		sunset.modulate = Color(1.0, 0.6, 0.35)
		sunset.position = Vector2(77, 134)
		_ending_marks.add_child(sunset)


func _walnut_screen_position() -> Vector2:
	var walnut: AnimatedSprite2D = street.walnut
	var centre: Vector2 = walnut.position + (walnut.offset + Vector2(12, 12)) * walnut.scale
	return _map_screen_transform() * centre


func _map_screen_transform() -> Transform2D:
	var viewport: SubViewport = street.get_viewport()
	var stretch := Vector2.ONE
	if viewport.size_2d_override != Vector2i.ZERO:
		stretch = Vector2(viewport.size) / Vector2(viewport.size_2d_override)
	var scale_transform := Transform2D(Vector2(stretch.x, 0), Vector2(0, stretch.y), Vector2.ZERO)
	return map_view.get_global_transform_with_canvas() * scale_transform * street.get_global_transform_with_canvas()


func _settings_at(screen_position: Vector2) -> bool:
	var at := _map_screen_transform().affine_inverse() * screen_position
	return SETTINGS_HIT_BOX.has_point((at - SETTINGS_ORIGIN).rotated(deg_to_rad(SETTINGS_ANGLE)))


func _open_settings() -> void:
	_hover = false
	settings_hover.hide()
	pause_menu.open_options()


func _update_play_label() -> void:
	var modal_open: bool = settings_panel.visible or pause_menu.visible
	if modal_open:
		settings_hover.hide()
	if _open:
		label.visible = not modal_open


func _process(delta: float) -> void:
	settings_hover.visible = not settings_panel.visible and _settings_at(get_viewport().get_mouse_position())
	if not _open:
		return
	_time += delta
	if _time >= _next_walnut_shake and not street.walnut.is_playing():
		street.walnut.play()
	var at := _walnut_screen_position()
	label.position = at + Vector2(-label.size.x / 2.0, hit_radius * 0.7)
	var flash := 0.35 + 0.35 * sin(_time * 5.0)
	_outline.set_shader_parameter("strength", 1.0 if _hover else flash)
	label.modulate.a = 1.0 if _hover else 0.55


func _on_walnut_looped() -> void:
	if _open:
		street.rest_walnut_on_branch()
		_next_walnut_shake = _time + WALNUT_REST_SECONDS


func _unhandled_input(event: InputEvent) -> void:
	if settings_panel.visible:
		return
	if event is InputEventMouseMotion and _open:
		_hover = event.position.distance_to(_walnut_screen_position()) <= hit_radius
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if _settings_at(event.position):
			get_viewport().set_input_as_handled()
			_open_settings()
		elif _open and event.position.distance_to(_walnut_screen_position()) <= hit_radius:
			get_viewport().set_input_as_handled()
			play()
	elif _open and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_S:
			get_viewport().set_input_as_handled()
			_open_settings()
		elif event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			get_viewport().set_input_as_handled()
			play()


func is_open() -> bool:
	return _open


func play() -> void:
	if not _open or settings_panel.visible:
		return
	_open = false
	if _ending_marks:
		_ending_marks.hide()
	street.walnut.material = null
	street.walnut.speed_scale = _game_walnut_speed
	street.rest_walnut_on_branch()
	var fade := create_tween()
	fade.tween_property(label, "modulate:a", 0.0, 0.3)
	fade.tween_callback(label.hide)
	street.start()
	var camera: Camera2D = street.camera
	var zoom := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	zoom.tween_property(camera, "zoom", Vector2.ONE, zoom_out_seconds)
	zoom.tween_property(camera, "offset", Vector2.ZERO, zoom_out_seconds)
	zoom.tween_property(camera, "position:y", _game_camera_y, zoom_out_seconds)
	await zoom.finished
	for path in hide_until_play:
		var node := get_node_or_null(path)
		if node:
			node.visible = true
			node.process_mode = Node.PROCESS_MODE_INHERIT
	play_pressed.emit()
