extends GutTest
## The new screens fit the smallest picture and work without internet.

const SAVE: String = "user://test_score_screens.json"
const NAME_ENTRY: PackedScene = preload("res://scenes/ui/name_entry/name_entry.tscn")
const LEADERBOARD: PackedScene = preload("res://scenes/ui/leaderboard/leaderboard_screen.tscn")
const GAME_OVER: PackedScene = preload("res://scenes/game/ui/game_over/game_over.tscn")
const VICTORY: PackedScene = preload("res://scenes/game/ui/victory/victory_screen.tscn")
const MENU: PackedScene = preload("res://scenes/ui/main_menu/main_menu.tscn")
const GAME_ROOT: PackedScene = preload("res://scenes/game/game_root.tscn")

var _view: SubViewport


func before_each() -> void:
	SaveSystem.delete_save(SAVE)
	_view = SubViewport.new()
	_view.size = PixelScale.DESIGN_SIZE
	add_child_autofree(_view)


func after_all() -> void:
	SaveSystem.delete_save(SAVE)


func _offline(scene: PackedScene) -> Node:
	var screen: Node = scene.instantiate()
	var client: LeaderboardClient = screen.get_node("Client")
	client.service_url = ""
	client.save_path = SAVE
	return screen


func _assert_fits(control: Control) -> void:
	var screen := Rect2(Vector2.ZERO, PixelScale.DESIGN_SIZE)
	assert_true(screen.encloses(control.get_global_rect()), "%s: %s" % [control.get_path(), control.get_global_rect()])


func _long_board() -> ScoreBoard:
	var rows: Array[Dictionary] = []
	for i: int in 50:
		rows.append({"rank": i + 1, "name": "WWWWWWWWWW", "time": 3599.0 - i, "level": 120, "kills": 123456, "me": i == 40})
	return ScoreBoard.from_data({"total": 50, "rows": rows})


func test_everything_fits_the_smallest_screen() -> void:
	var entry: NameEntry = _offline(NAME_ENTRY)
	_view.add_child(entry)
	var board: LeaderboardScreen = _offline(LEADERBOARD)
	_view.add_child(board)
	await wait_process_frames(3)
	board.show_board(_long_board())
	var over: GameOver = GAME_OVER.instantiate()
	_view.add_child(over)
	over.show_summary(RunSummary.new(), 10.0, true)
	over.show_rank("You are number 12 of 50\n0:41 behind WWWWWWWWWW")
	var victory: VictoryScreen = VICTORY.instantiate()
	_view.add_child(victory)
	victory.open(RunSummary.new())
	var menu: MainMenu = MENU.instantiate()
	_view.add_child(menu)
	(menu.get_node("%Best") as Label).text = "Best 9:59"
	await wait_process_frames(4)
	for control: Control in [entry.get_node("Center/Items"), board.get_node("%Items"), over.get_node("Center/Panel"), victory.get_node("Center/Panel"), menu.get_node("Center/Items")]:
		_assert_fits(control)
	assert_lte(board._rows.size.x, board._scroll.size.x)


func test_the_list_scrolls_to_the_player() -> void:
	var board: LeaderboardScreen = _offline(LEADERBOARD)
	_view.add_child(board)
	await wait_process_frames(3)
	board.show_board(_long_board())
	await wait_process_frames(4)
	assert_gt(board._scroll.scroll_vertical, 100)


func test_typing_a_name_with_buttons() -> void:
	var entry: NameEntry = _offline(NAME_ENTRY)
	_view.add_child(entry)
	assert_true(entry._ok.disabled)
	for text: String in ["L", "E", "X", "<-", "O"]:
		for key: Button in entry._keys.get_children():
			if key.text == text:
				key.pressed.emit()
	watch_signals(entry)
	entry._ok.pressed.emit()
	await wait_for_signal(entry.closed, 1.0)
	assert_signal_emitted(entry, "closed")
	assert_eq(ScoreProfile.load_from(SAVE).nickname, "LEO")


func test_a_refused_name_can_be_corrected() -> void:
	var entry: NameEntry = _offline(NAME_ENTRY)
	_view.add_child(entry)
	watch_signals(entry)
	entry._type("X")
	entry._set_busy(true)
	entry._client.failed.emit(LeaderboardClient.BAD_NAME)
	assert_signal_not_emitted(entry, "closed")
	assert_false(entry._ok.disabled)


func test_a_real_win_is_saved_once_and_leads_to_the_party() -> void:
	var root: GameRoot = _offline(GAME_ROOT)
	_view.add_child(root)
	var summary := RunSummary.new()
	summary.time = 560.0
	summary.won = true
	root._on_daniel_beaten(summary)
	summary.time = 700.0
	root._on_run_finished(summary)
	var record: Dictionary = SaveSystem.load_game(SAVE)
	assert_eq([record[GameRoot.WINS_KEY], record[GameRoot.BEST_TIME_KEY]], [1.0, 700.0])
	assert_eq(ScoreProfile.load_from(SAVE).time, 700.0)
	assert_true(root._screen is Party)


func test_losing_the_first_run_asks_for_a_name_before_game_over() -> void:
	var root: GameRoot = _offline(GAME_ROOT)
	_view.add_child(root)
	var summary := RunSummary.new()
	summary.time = 80.0
	root._on_run_finished(summary)
	assert_true(root._screen is NameEntry)
	(root._screen as NameEntry).closed.emit()
	assert_true(root._screen is GameOver)
