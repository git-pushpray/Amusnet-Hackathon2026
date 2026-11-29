extends CanvasLayer

@export var hud_path: NodePath = ^"../CharacterFrameHUD"
@export var choice_ring_path: NodePath = ^"../ChoiceRing"

const TEST_CHOICES := ["Follow the bike", "Peck the bag"]
# ROADMAP 10: buttons to set any choice (dominoes.chosen(label, outcome, id) with the ids in
# dominoes.LABELS), jump to each moment (at_crossroad, at_sewer, at_chase, at_ending) and play each
# premature ending (street._end_obstacle, _end_zap, _end_anomaly, _end_tangle, _end_cat_ambush,
# _end_snowball, _lose_walnut).

@onready var hud = get_node(hud_path)
@onready var choice_ring = get_node_or_null(choice_ring_path)
@onready var start_button: Button = $Panel/StartButton
@onready var choose_button: Button = $Panel/ChooseButton
@onready var status: Label = $Panel/Status
@onready var marker: ColorRect = $TimeMarker

var _marker_dir := 1.0
var _last_result := ""
var _testing := false


func _ready() -> void:
	start_button.pressed.connect(_start)
	choose_button.pressed.connect(_choose)
	$Panel/Endings/Apocalypse.pressed.connect(hud.add_destiny.bind(&"apocalypse", 0.1))
	$Panel/Endings/Ordinary.pressed.connect(hud.add_destiny.bind(&"ordinary", 0.1))
	$Panel/Endings/Miracle.pressed.connect(hud.add_destiny.bind(&"miracle", 0.1))
	$Panel/Endings/Reset.pressed.connect(hud.reset_destiny)
	$Panel/PreviewCredits.pressed.connect($"../EndCredits".play)
	$Panel/PreviewFireSaved.pressed.connect($"../EndCredits".play.bind(&"ordinary", true))
	hud.decision_ended.connect(_on_decision_ended)
	if choice_ring:
		choice_ring.chosen.connect(_on_chosen)


func _toggle() -> void:
	$Panel.visible = not $Panel.visible
	marker.visible = $Panel.visible


func _start() -> void:
	if hud.is_deciding():
		return
	_testing = true
	if choice_ring:
		choice_ring.ask(TEST_CHOICES)
	else:
		hud.start_decision()


func _choose() -> void:
	if choice_ring and choice_ring.is_open():
		choice_ring.confirm()
	else:
		hud.choose()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode == KEY_F1:
		_toggle()
	elif event.keycode == KEY_T and $Panel.visible:
		_start()


func _process(delta: float) -> void:
	var deciding: bool = hud.is_deciding()
	start_button.disabled = deciding
	choose_button.disabled = not hud.is_decision_ready()
	$Panel/PreviewCredits.disabled = deciding

	var endings := "Apocalypse %d%%   Ordinary %d%%   Miracle %d%%" % [
		roundi(hud.get_destiny(&"apocalypse") * 100.0),
		roundi(hud.get_destiny(&"ordinary") * 100.0),
		roundi(hud.get_destiny(&"miracle") * 100.0)]
	var line := "Deciding... the world is slowed down." if deciding else _last_result
	status.text = endings + ("\n" + line if line != "" else "")

	var viewport_width := get_viewport().get_visible_rect().size.x
	marker.position.x += 300.0 * _marker_dir * delta
	if marker.position.x > viewport_width - 40.0 or marker.position.x < 600.0:
		_marker_dir = -_marker_dir


func _on_chosen(index: int) -> void:
	if not _testing:
		return
	_testing = false
	_last_result = "Picked: " + TEST_CHOICES[index]
	print("Decision: ", _last_result)


func _on_decision_ended(timed_out: bool) -> void:
	if not _testing:
		return
	if timed_out or not choice_ring:
		_testing = false
	if timed_out:
		_last_result = "Time ran out: counted as \"do nothing\"."
		print("Decision: ", _last_result)
