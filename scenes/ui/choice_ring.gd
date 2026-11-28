extends CanvasLayer
## The choice ring at the bottom middle: the character ring broken into three
## pieces around a butterfly. Each piece is one choice: top, right, left.
##
## ask(["Peck the bag", "Ignore it", "Follow the bike"]) shows it (1 to 3 choices)
## and starts the decision clock on the character frame. Picking a choice ends
## the decision and emits chosen(index). If the clock runs out, the ring hides
## on its own and nothing is chosen ("do nothing").
##
## Controls: arrow keys pick by direction (up = top, right, left), Enter or Space
## confirms; 1 / 2 / 3 pick and confirm at once; the mouse picks by hovering a
## piece or its text, and a click confirms.

signal chosen(index: int)  # 0 = top, 1 = right, 2 = left

## The character frame whose decision clock this ring drives.
@export var hud_path: NodePath = ^"../CharacterFrameHUD"
## How long the ring takes to fade in or out, in real seconds.
@export var fade_seconds := 0.3
## Colour of the choices that are not selected.
@export var dim := Color(0.62, 0.62, 0.62, 0.95)
@export var font_size := 20

@onready var hud = get_node(hud_path)
@onready var root: Control = $Root
@onready var pieces: Array[TextureRect] = [$Root/PieceTop, $Root/PieceRight, $Root/PieceLeft]
@onready var labels: Array[Label] = [$Root/LabelTop, $Root/LabelRight, $Root/LabelLeft]

var _count := 0
var _selected := 0
var _open := false
var _alpha := 0.0


func _ready() -> void:
	# VT323 is a pixel font: keep it crisp (no smoothing, whole-pixel positions).
	var font: FontFile = load("res://art/fonts/VT323-Regular.ttf")
	font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	font.hinting = TextServer.HINTING_NONE
	font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	font.generate_mipmaps = false
	for l in labels:
		l.add_theme_font_override("font", font)
		l.add_theme_font_size_override("font_size", font_size)
	root.visible = false
	root.modulate.a = 0.0
	hud.decision_ended.connect(_on_decision_ended)


## Show up to three choices and start the decision clock.
func ask(texts: Array) -> void:
	_count = clampi(texts.size(), 1, 3)
	for i in 3:
		var used := i < _count
		pieces[i].visible = used
		labels[i].visible = used
		if used:
			labels[i].text = texts[i]
	_selected = 0
	_open = true
	_refresh()
	hud.start_decision()


func is_open() -> bool:
	return _open


## Pick the currently selected choice.
func confirm() -> void:
	if not _open:
		return
	var pick := _selected
	_open = false
	hud.choose()
	chosen.emit(pick)


func _on_decision_ended(timed_out: bool) -> void:
	if timed_out:
		_open = false  # time ran out: nothing chosen ("do nothing")


func _select(index: int) -> void:
	if index >= 0 and index < _count and index != _selected:
		_selected = index
		_refresh()


func _refresh() -> void:
	for i in 3:
		var colour := Color.WHITE if i == _selected else dim
		pieces[i].modulate = colour
		labels[i].modulate = colour


func _process(delta: float) -> void:
	# Fade in real time, so it is not slowed down with the world.
	var real_delta := delta / maxf(Engine.time_scale, 0.0001)
	_alpha = move_toward(_alpha, 1.0 if _open else 0.0, real_delta / fade_seconds)
	root.modulate.a = _alpha
	root.visible = _alpha > 0.0


func _input(event: InputEvent) -> void:
	if not _open:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var handled := true
		match event.keycode:
			KEY_UP:
				_select(0)
			KEY_RIGHT:
				_select(1)
			KEY_LEFT:
				_select(2)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				confirm()
			KEY_1, KEY_2, KEY_3:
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


# Which choice is under a screen position: its text, or its piece of the ring.
func _choice_at(pos: Vector2) -> int:
	for i in _count:
		if labels[i].get_global_rect().has_point(pos):
			return i
	var rect := root.get_global_rect()
	var offset := pos - rect.get_center()
	if offset.length() > rect.size.x * 0.6:
		return -1
	var angle := fposmod(rad_to_deg(atan2(offset.x, -offset.y)), 360.0)  # 0 at twelve, clockwise
	var index := 0 if (angle >= 300.0 or angle < 60.0) else (1 if angle < 180.0 else 2)
	return index if index < _count else -1
