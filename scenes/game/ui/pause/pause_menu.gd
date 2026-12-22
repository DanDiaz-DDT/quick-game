class_name PauseMenu
extends CanvasLayer
## Resume, sound on/off, or back to the title screen. Runs while the game is paused.

signal resume_pressed
signal menu_pressed

@onready var _resume: Button = %ResumeButton
@onready var _sound: Button = %SoundButton
@onready var _menu: Button = %MenuButton


func _ready() -> void:
	hide()
	_resume.pressed.connect(resume_pressed.emit)
	_menu.pressed.connect(menu_pressed.emit)
	_sound.pressed.connect(_toggle_sound)


## With [param to_party] the last button leads to the party instead of the title screen.
func open(to_party: bool = false) -> void:
	_menu.text = "Go to the party" if to_party else "Quit to title"
	_show_sound()
	show()
	_resume.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		resume_pressed.emit()


func _toggle_sound() -> void:
	var is_on: bool = GameState.settings.master_volume > 0.0
	GameState.set_master_volume(0.0 if is_on else GameSettings.new().master_volume)
	GameState.save_settings()
	_show_sound()


func _show_sound() -> void:
	_sound.text = "Sound: on" if GameState.settings.master_volume > 0.0 else "Sound: off"
