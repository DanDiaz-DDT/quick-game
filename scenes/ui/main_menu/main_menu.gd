class_name MainMenu
extends Control
## Title screen. It only emits requests; Main decides what happens next.

signal play_requested
signal settings_requested
signal quit_requested

@onready var _title: Label = %Title
@onready var _play_button: Button = %PlayButton
@onready var _settings_button: Button = %SettingsButton
@onready var _quit_button: Button = %QuitButton


func _ready() -> void:
	_title.text = ProjectSettings.get_setting("application/config/name", "")
	# There is nothing to quit to in a browser tab.
	_quit_button.visible = not GameState.is_web()
	_play_button.pressed.connect(play_requested.emit)
	_settings_button.pressed.connect(settings_requested.emit)
	_quit_button.pressed.connect(quit_requested.emit)
	_play_button.grab_focus()
