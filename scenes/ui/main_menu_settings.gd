extends Control

signal dismissed

const SETTINGS_PATH := "user://settings.cfg"
const MOTION = preload("res://scenes/ui/modal_motion.gd")

@onready var music: HSlider = %MusicVolume
@onready var sfx: HSlider = %SFXVolume
@onready var content: Control = $Layout/Menu
@onready var shade: ColorRect = $Shade

var _config := ConfigFile.new()
var _dirty := false
var _closing := false
var _transition: Tween


func _ready() -> void:
	_config.load(SETTINGS_PATH)
	_bind_volume(music, &"Music")
	_bind_volume(sfx, &"SFX")
	%Back.pressed.connect(close_panel)
	content.resized.connect(func(): content.pivot_offset = content.size * 0.5)


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_panel()


func open_panel() -> void:
	_transition = MOTION.animate(self, content, shade, true)
	show()
	music.grab_focus()


func close_panel() -> void:
	if _closing:
		return
	_closing = true
	_transition.kill()
	_transition = MOTION.animate(self, content, shade, false)
	await _transition.finished
	_save()
	hide()
	_closing = false
	dismissed.emit()


func _bind_volume(slider: HSlider, bus: StringName) -> void:
	var saved_value := clampf(float(_config.get_value("audio", bus, 100.0)), 0.0, 100.0)
	slider.set_value_no_signal(saved_value)
	_apply_volume(saved_value, bus)
	slider.value_changed.connect(_change_volume.bind(bus))


func _change_volume(value: float, bus: StringName) -> void:
	_apply_volume(value, bus)
	_config.set_value("audio", bus, value)
	_dirty = true


func _apply_volume(value: float, bus: StringName) -> void:
	var index := AudioServer.get_bus_index(bus)
	if index >= 0:
		AudioServer.set_bus_mute(index, is_zero_approx(value))
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(value / 100.0, 0.001)))


func _save() -> void:
	if _dirty and _config.save(SETTINGS_PATH) == OK:
		_dirty = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save()
