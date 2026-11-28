extends CanvasLayer

const FOCUS_TEXTURE = preload("res://art/ui/pause_focus.png")

@onready var main_menu: CanvasLayer = $"../MainMenu"
@onready var actions: VBoxContainer = $Layout/Menu/Actions
@onready var resume_button: Button = $Layout/Menu/Actions/Resume

func _ready() -> void:
	resume_button.pressed.connect(_resume)
	$Layout/Menu/Actions/Restart.pressed.connect(_reload.bind(true))
	$Layout/Menu/Actions/QuitToMenu.pressed.connect(_reload.bind(false))

	for button: Button in actions.get_children():
		var highlight := TextureRect.new()
		highlight.texture = FOCUS_TEXTURE
		highlight.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		highlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
		highlight.position = Vector2(-16, -8)
		highlight.size = Vector2(248, 80)
		highlight.hide()
		button.add_child(highlight)
		button.mouse_entered.connect(button.grab_focus)
		button.focus_entered.connect(_set_focus.bind(button, highlight, true))
		button.focus_exited.connect(_set_focus.bind(button, highlight, false))


func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel") or main_menu.is_open():
		return
	get_viewport().set_input_as_handled()
	if visible:
		_resume()
	else:
		get_tree().paused = true
		show()
		resume_button.grab_focus()


func _set_focus(button: Button, highlight: TextureRect, focused: bool) -> void:
	highlight.visible = focused
	if focused:
		button.add_theme_stylebox_override("normal", button.get_theme_stylebox("hover"))
	else:
		button.remove_theme_stylebox_override("normal")


func _resume() -> void:
	hide()
	get_tree().paused = false


func _reload(restart: bool) -> void:
	var tree := get_tree()
	var scene_ready := _finish_reload.bind(tree, restart)
	tree.scene_changed.connect(scene_ready, CONNECT_ONE_SHOT)
	var result := tree.reload_current_scene()
	if result != OK:
		tree.scene_changed.disconnect(scene_ready)
		push_error("Could not reload the current run: %s" % error_string(result))


static func _finish_reload(tree: SceneTree, restart: bool) -> void:
	Engine.time_scale = 1.0
	tree.paused = false
	if restart:
		tree.current_scene.get_node("MainMenu").play()
