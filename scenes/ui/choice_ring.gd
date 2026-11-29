extends CanvasLayer

const SIZE := 1.2  # the ring and its labels, 20% bigger than drawn

signal chosen(index: int)

@export var hud_path: NodePath = ^"../CharacterFrameHUD"
@export var fade_seconds := 0.3
@export var dim := Color(0.62, 0.62, 0.62, 0.95)
@export var font_size := 20

@onready var hud = get_node(hud_path)
@onready var root: Control = $Root
@onready var pieces: Array[TextureRect] = [$Root/PieceLeft, $Root/PieceRight]
@onready var labels: Array[Label] = [$Root/LabelLeft, $Root/LabelRight]

var _count := 0
var _selected := 0
var _open := false
var _pending := false
var _alpha := 0.0
var _leave := -1
var _showed_hint := false


func _ready() -> void:
	var font: FontFile = load("res://art/fonts/VT323-Regular.ttf")
	font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	font.hinting = TextServer.HINTING_NONE
	font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	font.generate_mipmaps = false
	for l in [labels[0], labels[1], $Root/FirstChoiceHint]:
		l.add_theme_font_override("font", font)
		l.add_theme_font_size_override("font_size", font_size)
	root.visible = false
	root.modulate.a = 0.0
	hud.decision_ready.connect(_on_decision_ready)
	hud.decision_ended.connect(_on_decision_ended)
	$Root/Butterfly.material = hud.crow.material


func ask(texts: Array, leave_index := -1) -> void:
	_leave = leave_index
	_count = clampi(texts.size(), 1, 2)
	for i in 2:
		var used := i < _count
		pieces[i].visible = used
		labels[i].visible = used
		if used:
			labels[i].text = texts[i]
	_selected = 0
	_open = hud.is_decision_ready()
	_pending = not _open
	if _open:
		_show_first_choice_hint()
	_refresh()
	hud.start_decision()
	Audio.sfx(&"ui_choice_open")


func is_open() -> bool:
	return _open


func confirm() -> void:
	if not _open:
		return
	var pick := _selected
	_open = false
	Audio.sfx(&"ui_choice_pick")
	hud.choose()
	chosen.emit(pick)


func _on_decision_ready() -> void:
	if _pending:
		_pending = false
		_open = true
		_show_first_choice_hint()


func _show_first_choice_hint() -> void:
	$Root/FirstChoiceHint.visible = not _showed_hint
	_showed_hint = true


func _on_decision_ended(_timed_out: bool) -> void:
	_open = false
	_pending = false


func _select(index: int) -> void:
	if index >= 0 and index < _count and index != _selected:
		_selected = index
		_refresh()


func _refresh() -> void:
	for i in 2:
		var colour := Color.WHITE if i == _selected else dim
		pieces[i].modulate = colour
		labels[i].modulate = colour


func _process(delta: float) -> void:
	var real_delta := delta / maxf(Engine.time_scale, 0.0001)
	_alpha = move_toward(_alpha, 1.0 if _open else 0.0, real_delta / fade_seconds)
	var eased := smoothstep(0.0, 1.0, _alpha)
	root.pivot_offset = root.size * 0.5
	root.scale = Vector2.ONE * lerpf(0.92, 1.0, eased) * SIZE
	root.modulate.a = eased
	root.visible = _alpha > 0.0


func _input(event: InputEvent) -> void:
	if not _open:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var handled := true
		# A/D and E are physical keys, like the crow's WASD and the interact action
		var key: Key = event.physical_keycode if event.physical_keycode in [KEY_A, KEY_D, KEY_E] else event.keycode
		match key:
			KEY_LEFT, KEY_A:
				_select(0)
			KEY_RIGHT, KEY_D:
				_select(1)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_E:
				confirm()
			KEY_1, KEY_2:
				var index: int = event.keycode - KEY_1
				if index < _count:
					_select(index)
					confirm()
			_:
				handled = false
		if handled:
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		_select(_choice_at(event.position))
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var index := _choice_at(event.position)
		if index >= 0:
			_select(index)
			confirm()
			get_viewport().set_input_as_handled()


func _choice_at(pos: Vector2) -> int:
	for i in _count:
		if labels[i].get_global_rect().has_point(pos):
			return i
	var rect := root.get_global_rect()
	var offset := pos - rect.get_center()
	if offset.length() > rect.size.x * 0.6:
		return -1
	var index := 0 if offset.x < 0.0 else 1
	return index if index < _count else -1
