extends GutTest
## Main swaps screens when a screen asks for it.

const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")

var _main: Node


func before_each() -> void:
	_main = add_child_autofree(MAIN_SCENE.instantiate())


func _screen() -> Node:
	return _main.get_child(0)


func test_starts_on_main_menu() -> void:
	assert_eq(_main.get_child_count(), 1)
	assert_true(_screen() is MainMenu)
	assert_eq(GameState.state, GameState.State.MENU)


func test_settings_and_back() -> void:
	(_screen() as MainMenu).settings_requested.emit()
	assert_true(_screen() is SettingsMenu)

	(_screen() as SettingsMenu).back_requested.emit()
	assert_true(_screen() is MainMenu)


func test_play_and_exit_to_menu() -> void:
	(_screen() as MainMenu).play_requested.emit()
	assert_true(_screen() is GameRoot)
	assert_eq(GameState.state, GameState.State.PLAYING)

	(_screen() as GameRoot).exit_requested.emit()
	assert_true(_screen() is MainMenu)
	assert_eq(GameState.state, GameState.State.MENU)
	assert_eq(_main.get_child_count(), 1)
