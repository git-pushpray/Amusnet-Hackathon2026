extends CanvasLayer
## Test controls, top right. For testing only: delete this node from the main
## scene (or untick its visibility) when the game ships.
##
## - Start decision (T): shows the choice ring with three test choices and starts
##   the time stop and the 8 s clock.
## - Make a choice (1): picks the selected choice. In the ring itself you can also
##   use the arrow keys / Enter, 1-3, or the mouse.
## - +10% Apocalypse / Ordinary / Miracle: move an ending 10% closer.
## - Reset endings: back to 0%.
## The small white square moves in game time, so you can see the world slow down.

## The character frame to drive.
@export var hud_path: NodePath = ^"../CharacterFrameHUD"
## The choice ring to show (optional; without it, Start only starts the clock).
@export var choice_ring_path: NodePath = ^"../ChoiceRing"

const TEST_CHOICES := ["Peck the bag", "Ignore it", "Follow the bike"]

@onready var hud = get_node(hud_path)
@onready var choice_ring = get_node_or_null(choice_ring_path)
@onready var start_button: Button = $Panel/StartButton
@onready var choose_button: Button = $Panel/ChooseButton
@onready var status: Label = $Panel/Status
@onready var marker: ColorRect = $TimeMarker

var _marker_dir := 1.0
var _last_result := ""


func _ready() -> void:
	start_button.pressed.connect(_start)
	choose_button.pressed.connect(_choose)
	$Panel/Endings/Apocalypse.pressed.connect(hud.add_destiny.bind(&"apocalypse", 0.1))
	$Panel/Endings/Ordinary.pressed.connect(hud.add_destiny.bind(&"ordinary", 0.1))
	$Panel/Endings/Miracle.pressed.connect(hud.add_destiny.bind(&"miracle", 0.1))
	$Panel/Endings/Reset.pressed.connect(hud.reset_destiny)
	hud.decision_ended.connect(_on_decision_ended)
	if choice_ring:
		choice_ring.chosen.connect(_on_chosen)


func _start() -> void:
	if hud.is_deciding():
		return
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
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_T:
		_start()


func _process(delta: float) -> void:
	# Only one of the two decision buttons makes sense at a time.
	var deciding: bool = hud.is_deciding()
	start_button.disabled = deciding
	choose_button.disabled = not deciding

	var endings := "Apocalypse %d%%   Ordinary %d%%   Miracle %d%%" % [
		roundi(hud.get_destiny(&"apocalypse") * 100.0),
		roundi(hud.get_destiny(&"ordinary") * 100.0),
		roundi(hud.get_destiny(&"miracle") * 100.0)]
	var line := "Deciding... the world is slowed down." if deciding else _last_result
	status.text = endings + ("\n" + line if line != "" else "")

	# The marker uses game time, so it nearly stops during a decision.
	var viewport_width := get_viewport().get_visible_rect().size.x
	marker.position.x += 300.0 * _marker_dir * delta
	if marker.position.x > viewport_width - 40.0 or marker.position.x < 600.0:
		_marker_dir = -_marker_dir


func _on_chosen(index: int) -> void:
	_last_result = "Picked: " + TEST_CHOICES[index]
	print("Decision: ", _last_result)


func _on_decision_ended(timed_out: bool) -> void:
	if timed_out:
		_last_result = "Time ran out: counted as \"do nothing\"."
		print("Decision: ", _last_result)
