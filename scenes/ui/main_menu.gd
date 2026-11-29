extends CanvasLayer

signal play_pressed

const WALNUT_REST_SECONDS := 5.0
const SETTINGS_ORIGIN := Vector2(85.0, 130.5)
const SETTINGS_ANGLE := 33.0
const SETTINGS_HIT_BOX := Rect2(-6.0, -5.5, 40.0, 14.5)
const HOVER_TEXT := Color("ffd389")
const SETTINGS_FILL := Color("fff2db")

@export var street_path: NodePath = ^"../World/MapView/Viewport/Street"
@export var map_view_path: NodePath = ^"../World/MapView"
@export var hide_until_play: Array[NodePath] = [^"../CharacterFrameHUD", ^"../ChoiceRing", ^"../DebugPanel"]
@export var menu_zoom := 3.0
@export var menu_offset := Vector2(-18, 0)
@export var menu_camera_y := 100.0
@export var zoom_out_seconds := 2.2 * 0.7  # 30% faster opening
@export var hit_radius := 34.0
@export var font_size := 30

@onready var street = get_node(street_path)
@onready var map_view: SubViewportContainer = get_node(map_view_path)
@onready var label: Label = $PlayLabel
@onready var settings_panel = $SettingsPanel
@onready var pause_menu = $"../PauseMenu"
@onready var settings_carving: Sprite2D = street.get_node("Buildings/SettingsCarving")
@onready var settings_hover: Sprite2D = settings_carving.get_node("HoverFill")

var _open := true
var _time := 0.0
var _next_walnut_shake := 2.0
var _outline: ShaderMaterial
var _game_camera_y := 135.0
var _game_walnut_speed := 1.0


func _ready() -> void:
	var font: FontFile = load("res://art/fonts/VT323-Regular.ttf")
	font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	font.hinting = TextServer.HINTING_NONE
	font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	font.generate_mipmaps = false
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", font_size)
	var carving_light := CanvasItemMaterial.new()
	carving_light.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	carving_light.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	settings_hover.material = carving_light

	var camera: Camera2D = street.camera
	_game_camera_y = camera.position.y
	camera.zoom = Vector2.ONE * menu_zoom
	camera.offset = menu_offset
	camera.position.y = menu_camera_y
	camera.reset_smoothing.call_deferred()

	_outline = ShaderMaterial.new()
	_outline.shader = load("res://scenes/ui/shaders/white_outline.gdshader")
	_outline.set_shader_parameter("outline_color", HOVER_TEXT)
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


func _play_at(screen_position: Vector2) -> bool:
	return label.visible and screen_position.distance_to(_walnut_screen_position()) <= hit_radius


func _open_settings() -> void:
	settings_hover.hide()
	pause_menu.open_options()


func _update_play_label() -> void:
	var modal_open: bool = settings_panel.visible or pause_menu.visible
	if modal_open:
		settings_hover.hide()
	if _open:
		label.visible = not modal_open


func _process(delta: float) -> void:
	var mouse_position := get_viewport().get_mouse_position()
	var over_settings := _settings_at(mouse_position)
	var modal_open: bool = settings_panel.visible or pause_menu.visible
	settings_hover.visible = not modal_open and (_open or over_settings)
	settings_hover.self_modulate = HOVER_TEXT if over_settings else SETTINGS_FILL
	if not _open:
		return
	_time += delta
	var walnut: AnimatedSprite2D = street.walnut
	if _time >= _next_walnut_shake and not walnut.is_playing():
		walnut.play()
	var at := _walnut_screen_position()
	label.position = (at + Vector2(-label.size.x * 0.5, hit_radius + 2.0)).round()
	var over_play := _play_at(mouse_position)
	var flash := 0.0
	if walnut.is_playing():
		var frames := walnut.sprite_frames.get_frame_count(walnut.animation)
		var progress := (walnut.frame + walnut.frame_progress) / frames
		flash = sin(progress * PI)
	_outline.set_shader_parameter("strength", lerpf(0.78 if over_play else 0.25, 1.0, flash))
	label.self_modulate = HOVER_TEXT if over_play else Color.WHITE


func _on_walnut_looped() -> void:
	if _open:
		street.rest_walnut_on_branch()
		_next_walnut_shake = _time + WALNUT_REST_SECONDS


func _unhandled_input(event: InputEvent) -> void:
	if settings_panel.visible or pause_menu.visible:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if _settings_at(event.position):
			get_viewport().set_input_as_handled()
			_open_settings()
		elif _open and _play_at(event.position):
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
	street.city_lights.add_actor(street.walnut)  # back from the menu outline to the lit material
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
