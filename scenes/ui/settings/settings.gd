class_name SettingsMenu
extends Control
## Volume and fullscreen. Changes apply right away and are saved when the screen closes.

signal back_requested

const PERCENT: float = 100.0

@onready var _volume_slider: HSlider = %VolumeSlider
@onready var _volume_value: Label = %VolumeValue
@onready var _fullscreen_toggle: CheckButton = %FullscreenToggle
@onready var _back_button: Button = %BackButton


func _ready() -> void:
	_volume_slider.min_value = GameSettings.MIN_VOLUME
	_volume_slider.max_value = GameSettings.MAX_VOLUME
	_volume_slider.set_value_no_signal(GameState.settings.master_volume)
	_fullscreen_toggle.set_pressed_no_signal(GameState.is_fullscreen())
	_update_volume_label(_volume_slider.value)

	_volume_slider.value_changed.connect(_on_volume_changed)
	_fullscreen_toggle.toggled.connect(GameState.set_fullscreen)
	_back_button.pressed.connect(back_requested.emit)
	_volume_slider.grab_focus()


func _exit_tree() -> void:
	GameState.save_settings()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		back_requested.emit()


func _on_volume_changed(value: float) -> void:
	GameState.set_master_volume(value)
	_update_volume_label(value)


func _update_volume_label(value: float) -> void:
	_volume_value.text = "%d%%" % roundi(value * PERCENT)
