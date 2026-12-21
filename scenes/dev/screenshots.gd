class_name Screenshots
extends Node
## Dev tool: walks through every screen and saves a picture of each.
## godot_console --path . --resolution 472x796 res://scenes/dev/screenshots.tscn -- folder=C:/some/folder name=phone

const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")

var _folder: String = "user://"
var _prefix: String = "shot"
var _main: Node


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for argument: String in OS.get_cmdline_user_args():
		var pair: PackedStringArray = argument.split("=")
		if pair[0] == "folder":
			_folder = pair[1]
		elif pair[0] == "name":
			_prefix = pair[1]
	_main = MAIN_SCENE.instantiate()
	add_child(_main)
	_walk.call_deferred()


func _walk() -> void:
	await _save("1_menu", 1.0)
	(_screen() as MainMenu).settings_requested.emit()
	await _save("2_settings", 0.3)
	(_screen() as SettingsMenu).back_requested.emit()
	(_screen() as MainMenu).secret_requested.emit()
	await _save("3_test_menu", 0.3)
	(_screen() as TestMenu).start_requested.emit(RunOptions.at(352.0, 17))
	var run: Run = _run()
	run.get_node("%Leo").invincible = true
	(run.get_node("%Pickups") as Pickups).xp_collected.emit(300)
	await _save("4_cards", 0.8)
	while (run.get_node("%LevelUpScreen") as LevelUpScreen).visible:
		(run.get_node("%LevelUpScreen/Center/Box/List").get_child(-1) as Button).pressed.emit()
		await get_tree().create_timer(0.5).timeout
	(run.get_node("%Hud") as Hud).pause_pressed.emit()
	await _save("5_pause", 0.3)
	(run.get_node("%PauseMenu") as PauseMenu).resume_pressed.emit()
	while not (run.get_node("%BossBanner") as BossBanner).visible:
		await get_tree().create_timer(0.1).timeout
	await _save("6_banner", 1.2)
	await _save("7_boss", 7.0)
	run.summary.is_test = true
	run.finished.emit(run.summary)
	await _save("8_game_over", 0.4)
	(_screen() as GameRoot).exit_requested.emit()
	(_screen() as MainMenu).secret_requested.emit()
	(_screen() as TestMenu).start_requested.emit(RunOptions.party())
	await _save("9_party_dark", 0.8)
	var tap := InputEventAction.new()
	tap.action = &"interact"
	tap.pressed = true
	await get_tree().create_timer(0.5).timeout
	Input.parse_input_event(tap)
	await _save("9_party_light", 5.0)
	get_tree().quit()


func _screen() -> Node:
	return _main.get_child(0)


func _run() -> Run:
	for child: Node in _screen().get_children():
		if child is Run:
			return child
	return null


func _save(shot_name: String, wait: float) -> void:
	await get_tree().create_timer(wait).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [_folder, _prefix, shot_name])
