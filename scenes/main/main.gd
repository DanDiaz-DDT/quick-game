extends Node
## Root scene. Owns the current screen and swaps it when a screen asks (signals up, calls down).

@export var main_menu_scene: PackedScene
@export var settings_scene: PackedScene
@export var game_root_scene: PackedScene
@export var test_menu_scene: PackedScene
@export var leaderboard_scene: PackedScene

var _current_screen: Node


func _ready() -> void:
	# Checked every frame, also while paused: `size_changed` stays silent when the window grows or
	# shrinks but the picture inside keeps its size.
	get_tree().process_frame.connect(_fit_picture)
	_fit_picture()
	_show_main_menu()


func _fit_picture() -> void:
	PixelScale.fit(get_window())


func _show_main_menu() -> void:
	var menu := _swap_to(main_menu_scene) as MainMenu
	menu.play_requested.connect(func() -> void: _show_game(RunOptions.new()))
	menu.secret_requested.connect(_show_test_menu)
	menu.leaderboard_requested.connect(_show_leaderboard)
	menu.settings_requested.connect(_show_settings)
	menu.quit_requested.connect(_quit)
	GameState.set_state(GameState.State.MENU)


func _show_settings() -> void:
	var settings_menu := _swap_to(settings_scene) as SettingsMenu
	settings_menu.back_requested.connect(_show_main_menu)


func _show_leaderboard() -> void:
	var leaderboard := _swap_to(leaderboard_scene) as LeaderboardScreen
	leaderboard.back_requested.connect(_show_main_menu)


func _show_test_menu() -> void:
	var test_menu := _swap_to(test_menu_scene) as TestMenu
	test_menu.start_requested.connect(_show_game)
	test_menu.back_requested.connect(_show_main_menu)


func _show_game(options: RunOptions) -> void:
	var game := _swap_to(game_root_scene) as GameRoot
	game.exit_requested.connect(_show_main_menu)
	GameState.set_state(GameState.State.PLAYING)
	game.start(options)


func _quit() -> void:
	get_tree().quit()


func _swap_to(scene: PackedScene) -> Node:
	if is_instance_valid(_current_screen):
		remove_child(_current_screen)
		_current_screen.queue_free()
	_current_screen = scene.instantiate()
	add_child(_current_screen)
	return _current_screen
