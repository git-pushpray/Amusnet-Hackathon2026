extends CanvasLayer

signal play_pressed

const WALNUT_REST_SECONDS := 6.0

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

var _open := true
var _hover := false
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

	for path in hide_until_play:
		var node := get_node_or_null(path)
		if node:
			node.visible = false
			node.process_mode = Node.PROCESS_MODE_DISABLED


func _walnut_screen_position() -> Vector2:
	var walnut: AnimatedSprite2D = street.walnut
	var centre: Vector2 = walnut.position + (walnut.offset + Vector2(12, 12)) * walnut.scale
	var in_viewport: Vector2 = street.get_global_transform_with_canvas() * centre
	var viewport: SubViewport = street.get_viewport()
	var stretch := Vector2.ONE
	if viewport.size_2d_override != Vector2i.ZERO:
		stretch = Vector2(viewport.size) / Vector2(viewport.size_2d_override)
	return map_view.get_global_transform_with_canvas() * (in_viewport * stretch)


func _process(delta: float) -> void:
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


func _input(event: InputEvent) -> void:
	if not _open:
		return
	if event is InputEventMouseMotion:
		_hover = event.position.distance_to(_walnut_screen_position()) <= hit_radius
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if event.position.distance_to(_walnut_screen_position()) <= hit_radius:
			get_viewport().set_input_as_handled()
			play()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		get_viewport().set_input_as_handled()
		play()


func is_open() -> bool:
	return _open


func play() -> void:
	if not _open:
		return
	_open = false
	street.walnut.material = null
	street.walnut.speed_scale = _game_walnut_speed
	street.rest_walnut_on_branch()
	var fade := create_tween()
	fade.tween_property(label, "modulate:a", 0.0, 0.3)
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
	visible = false
