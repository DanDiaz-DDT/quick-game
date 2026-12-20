extends Node
## Global state: which top-level mode the game is in, and the player's settings.
## Keep this small. Game-specific state belongs in the game's own scenes and Resources.

signal state_changed(new_state: State)
signal settings_changed(settings: GameSettings)

enum State { MENU, PLAYING, PAUSED }

const MASTER_BUS: StringName = &"Master"

var state: State = State.MENU
var settings: GameSettings = GameSettings.new()


func _ready() -> void:
	settings = SaveSystem.load_settings()
	_apply_volume()
	# Browsers only allow fullscreen after a click, so the web build always starts windowed.
	if is_web():
		settings.fullscreen = false
	else:
		_apply_window_mode()


func set_state(new_state: State) -> void:
	if new_state == state:
		return
	state = new_state
	state_changed.emit(state)


func set_master_volume(value: float) -> void:
	settings.master_volume = clampf(value, GameSettings.MIN_VOLUME, GameSettings.MAX_VOLUME)
	_apply_volume()
	settings_changed.emit(settings)


func set_fullscreen(enabled: bool) -> void:
	settings.fullscreen = enabled
	_apply_window_mode()
	settings_changed.emit(settings)


func is_fullscreen() -> bool:
	var mode: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


func save_settings() -> void:
	SaveSystem.save_settings(settings)


func is_web() -> bool:
	return OS.has_feature("web")


func _apply_volume() -> void:
	var bus: int = AudioServer.get_bus_index(MASTER_BUS)
	AudioServer.set_bus_volume_db(bus, linear_to_db(settings.master_volume))
	AudioServer.set_bus_mute(bus, is_zero_approx(settings.master_volume))


func _apply_window_mode() -> void:
	var mode: DisplayServer.WindowMode = DisplayServer.WINDOW_MODE_WINDOWED
	if settings.fullscreen:
		mode = DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(mode)
