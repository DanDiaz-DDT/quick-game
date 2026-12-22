class_name Screenshots
extends Node
## Dev tool: walks through every screen and saves a picture of each.
## godot_console --path . --resolution 472x796 res://scenes/dev/screenshots.tscn -- folder=C:/some/folder name=phone
## With only=intros it saves a few moments of every introduction instead, with only=scores the screens
## around the leaderboard and endless mode.

const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
## Seconds after the start of an introduction.
const INTRO_MOMENTS: Array[float] = [0.7, 1.6, 2.5, 3.2, 4.3]

var _folder: String = "user://"
var _prefix: String = "shot"
var _only: String = ""
var _main: Node


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for argument: String in OS.get_cmdline_user_args():
		var pair: PackedStringArray = argument.split("=")
		if pair[0] == "folder":
			_folder = pair[1]
		elif pair[0] == "name":
			_prefix = pair[1]
		elif pair[0] == "only":
			_only = pair[1]
	_main = MAIN_SCENE.instantiate()
	# This tool runs during a pause; the game itself must not.
	_main.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_main)
	if _only == "intros":
		_walk_intros.call_deferred()
	elif _only == "scores":
		_walk_scores.call_deferred()
	else:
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
	while not (run.get_node("%IntroScreen") as IntroScreen).visible:
		await get_tree().create_timer(0.1).timeout
	await _save("6_intro", 2.6)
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


func _walk_scores() -> void:
	(_screen() as MainMenu).leaderboard_requested.emit()
	var board: LeaderboardScreen = _screen()
	board._client.board_received.disconnect(board.show_board)
	board._client.failed.disconnect(board._on_failed)
	board.show_board(_sample_board())
	await _save("s1_leaderboard", 0.3)
	board._open_name_entry()
	var entry: NameEntry = board.get_child(-1)
	for letter: String in "LEO":
		entry._type(letter)
	await _save("s2_name", 0.3)
	board.back_requested.emit()
	(_screen() as MainMenu).secret_requested.emit()
	await _save("s3_test_menu", 0.3)
	(_screen() as TestMenu).start_requested.emit(RunOptions.after_daniel(570.0, 41))
	var run: Run = _run()
	run.get_node("%Leo").invincible = true
	(run.get_node("%Pickups") as Pickups).set_physics_process(false)
	await _save("s4_endless", 6.0)
	var director: Director = run.get_node("%Director")
	for fight: int in 4:
		director._endless_fights = [0, 1, 4, 6][fight]
		director.time = director._next_endless_time
		await get_tree().create_timer(1.5).timeout
		var side: float = 200.0
		for boss: Enemy in (run.get_node("%Crowd") as Crowd).bosses():
			boss.position = run.get_node("%Leo").position + Vector2(side, -side * 1.6)
			side = -side * 1.4
		await _save("s5_bosses_%d" % fight, 0.3)
		for boss: Enemy in (run.get_node("%Crowd") as Crowd).bosses():
			boss.health = 0.0
			(boss as Boss)._damage_room = 10.0
			(run.get_node("%Crowd") as Crowd).hit(boss, 1.0)
		await get_tree().create_timer(0.3).timeout
	run._on_won()
	await _save("s6_victory", 3.4)
	run._victory.more_pressed.emit()
	run._victory.hide()
	run._open_pause()
	await _save("s7_pause", 0.3)
	run.summary.won = false
	run._pause_menu.hide()
	run._finish()
	var over: GameOver = (_screen() as GameRoot)._screen
	over.show_rank(_sample_board().comparison())
	await _save("s8_game_over", 0.3)
	get_tree().quit()


## Invented players, only for the pictures.
func _sample_board() -> ScoreBoard:
	var rows: Array[Dictionary] = []
	for player: Array in [["GARY", 1204.0, 58, 34718], ["MATI", 1033.5, 54, 28035], ["LEO", 871.0, 50, 21749], ["FILIPPO", 702.0, 44, 15068], ["DAVIDE", 583.0, 41, 12880], ["NICK", 565.0, 38, 10415], ["PIGEON FAN", 361.0, 28, 5442], ["NONNA", 122.0, 13, 1027]]:
		rows.append({"rank": rows.size() + 1, "name": player[0], "time": player[1], "level": player[2], "kills": player[3], "me": player[0] == "LEO"})
	return ScoreBoard.from_data({"total": rows.size(), "rows": rows})


func _walk_intros() -> void:
	(_screen() as MainMenu).secret_requested.emit()
	(_screen() as TestMenu).start_requested.emit(RunOptions.at(100.0, 5))
	await get_tree().create_timer(0.5).timeout
	var run: Run = _run()
	var intros: IntroScreen = run.get_node("%IntroScreen")
	get_tree().paused = true
	for card: CardData in run.cards:
		if card.friend != null:
			intros.add_friend(card.friend)
	for encounter: BossEncounter in (run.get_node("%Director") as Director).encounters:
		intros.add_boss(encounter)
	intros.finished.disconnect(run._on_intro_finished)
	var number: int = 0
	while intros.has_next():
		number += 1
		intros.play_next()
		var before: float = 0.0
		for i: int in INTRO_MOMENTS.size():
			await _save("intro_%d_%d" % [number, i], INTRO_MOMENTS[i] - before)
			before = INTRO_MOMENTS[i]
		if intros.visible:
			intros.close()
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
