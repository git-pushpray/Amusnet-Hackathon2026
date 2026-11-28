extends CanvasLayer

const FOCUS_TEXTURE = preload("res://art/ui/pause_focus.png")
const MOTION = preload("res://scenes/ui/modal_motion.gd")

@onready var main_menu: CanvasLayer = $"../MainMenu"
@onready var settings_panel = $"../MainMenu/SettingsPanel"
@onready var actions: VBoxContainer = $Layout/Menu/Actions
@onready var resume_button: Button = $Layout/Menu/Actions/Resume
@onready var options_button: Button = $Layout/Menu/Actions/Options
@onready var restart_button: Button = $Layout/Menu/Actions/Restart
@onready var quit_to_menu_button: Button = $Layout/Menu/Actions/QuitToMenu
@onready var quit_game_button: Button = $Layout/Menu/Actions/QuitGame
@onready var title: Label = $Layout/Menu/Title
@onready var content: Control = $Layout/Menu
@onready var shade: ColorRect = $Shade

var _closing := false
var _return_to_pause := false
var _transition: Tween

func _ready() -> void:
	resume_button.pressed.connect(_resume)
	options_button.pressed.connect(open_options)
	restart_button.pressed.connect(_reload.bind(true))
	quit_to_menu_button.pressed.connect(_reload.bind(false))
	quit_game_button.pressed.connect(_quit_game)
	settings_panel.dismissed.connect(_options_dismissed)
	content.resized.connect(func(): content.pivot_offset = content.size * 0.5)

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
	if not event.is_action_pressed("ui_cancel") or settings_panel.visible:
		return
	get_viewport().set_input_as_handled()
	if visible:
		_resume()
	else:
		_show_pause(resume_button)


func _show_pause(focus: Button) -> void:
	var at_title: bool = main_menu.is_open()
	title.visible = not at_title
	resume_button.text = "Back" if at_title else "Resume"
	restart_button.visible = not at_title
	quit_to_menu_button.visible = not at_title
	options_button.focus_neighbor_bottom = ^"../QuitGame" if at_title else ^"../Restart"
	quit_game_button.focus_neighbor_top = ^"../Options" if at_title else ^"../QuitToMenu"
	get_tree().paused = true
	_transition = MOTION.animate(self, content, shade, true)
	show()
	focus.grab_focus()


func open_options() -> void:
	if _closing or settings_panel.visible:
		return
	_return_to_pause = visible
	if _return_to_pause:
		_transition.kill()
		hide()
	if not main_menu.is_open():
		get_tree().paused = true
	settings_panel.open_panel()


func _options_dismissed() -> void:
	if _return_to_pause:
		_return_to_pause = false
		_show_pause(options_button)
	elif not main_menu.is_open():
		get_tree().paused = false


func _quit_game() -> void:
	if await _fade_out():
		get_tree().quit()


func _set_focus(button: Button, highlight: TextureRect, focused: bool) -> void:
	highlight.visible = focused
	if focused:
		button.add_theme_stylebox_override("normal", button.get_theme_stylebox("hover"))
	else:
		button.remove_theme_stylebox_override("normal")


func _resume() -> void:
	if await _fade_out():
		get_tree().paused = false


func _fade_out() -> bool:
	if _closing:
		return false
	_closing = true
	_transition.kill()
	_transition = MOTION.animate(self, content, shade, false)
	await _transition.finished
	hide()
	_closing = false
	return true


func _reload(restart: bool) -> void:
	if not await _fade_out():
		return
	var tree := get_tree()
	var scene_ready := _finish_reload.bind(tree, restart)
	tree.scene_changed.connect(scene_ready, CONNECT_ONE_SHOT)
	var result := tree.reload_current_scene()
	if result != OK:
		tree.scene_changed.disconnect(scene_ready)
		tree.paused = false
		push_error("Could not reload the current run: %s" % error_string(result))


static func _finish_reload(tree: SceneTree, restart: bool) -> void:
	Engine.time_scale = 1.0
	tree.paused = false
	if restart:
		tree.current_scene.get_node("MainMenu").play()
