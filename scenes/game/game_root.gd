class_name GameRoot
extends Node
## The game between "Play" and the title screen: a run, then the party or the game-over screen, and
## the leaderboard. Every real run is saved before anything else happens.

signal exit_requested

const BEST_TIME_KEY: String = "best_time"
const WINS_KEY: String = "wins"

@export var run_scene: PackedScene
@export var game_over_scene: PackedScene
@export var party_scene: PackedScene
@export var leaderboard_scene: PackedScene
@export var name_entry_scene: PackedScene

var _screen: Node

@onready var _music: MusicPlayer = %MusicPlayer
@onready var _client: LeaderboardClient = %Client


func _ready() -> void:
	_client.board_received.connect(func(board: ScoreBoard) -> void: _show_rank(board.comparison()))
	_client.failed.connect(_on_sync_failed)


func start(options: RunOptions) -> void:
	if options.party_only:
		_show_party(false)
	else:
		_start_run(options)


func _exit_tree() -> void:
	get_tree().paused = false


func _start_run(options: RunOptions) -> void:
	var run: Run = _swap_to(run_scene)
	run.daniel_beaten.connect(_on_daniel_beaten)
	run.finished.connect(_on_run_finished)
	run.menu_requested.connect(exit_requested.emit)
	run.music_wanted.connect(_music.play_track)
	run.start(options)


## Saved right away: the player may go on for a long time, or close the game.
func _on_daniel_beaten(summary: RunSummary) -> void:
	if summary.is_test:
		return
	var record: Dictionary = SaveSystem.load_game(_client.save_path)
	var wins: int = record.get(WINS_KEY, 0)
	record[WINS_KEY] = wins + 1
	SaveSystem.save_game(record, _client.save_path)
	_save_run(summary)


func _on_run_finished(summary: RunSummary) -> void:
	var old_best: float = SaveSystem.load_game(_client.save_path).get(BEST_TIME_KEY, 0.0)
	var is_record: bool = not summary.is_test and summary.time > old_best
	if not summary.is_test:
		_save_run(summary)
	if summary.won:
		_show_party(not summary.is_test)
	elif not summary.is_test and _profile().should_ask_name():
		_ask_name(_show_game_over.bind(summary, old_best, is_record))
	else:
		_show_game_over(summary, old_best, is_record)


func _save_run(summary: RunSummary) -> void:
	var record: Dictionary = SaveSystem.load_game(_client.save_path)
	var old_best: float = record.get(BEST_TIME_KEY, 0.0)
	record[BEST_TIME_KEY] = maxf(old_best, summary.time)
	SaveSystem.save_game(record, _client.save_path)
	_profile().add_run(summary)


func _profile() -> ScoreProfile:
	return ScoreProfile.load_from(_client.save_path)


func _show_game_over(summary: RunSummary, best_time: float, is_record: bool) -> void:
	_music.fade_out()
	var screen: GameOver = _swap_to(game_over_scene)
	screen.show_summary(summary, best_time, is_record)
	screen.retry_pressed.connect(func() -> void: _start_run(RunOptions.new()))
	screen.leaderboard_pressed.connect(_show_leaderboard.bind(_show_game_over.bind(summary, best_time, is_record)))
	screen.menu_pressed.connect(exit_requested.emit)
	if not summary.is_test and _profile().nickname != "":
		_client.sync()


func _show_rank(text: String) -> void:
	if _screen is GameOver:
		(_screen as GameOver).show_rank(text)


func _on_sync_failed(reason: StringName) -> void:
	if reason == LeaderboardClient.BAD_NAME:
		_show_rank("Nonna doesn't like your name.\nPick another one!")


## After a real run the party leads to the leaderboard.
func _show_party(with_leaderboard: bool) -> void:
	_music.fade_out()
	var party: Party = _swap_to(party_scene)
	party.candles_blown.connect(func() -> void: _music.play_track(&"party"))
	if not with_leaderboard:
		party.menu_pressed.connect(exit_requested.emit)
		return
	if _profile().nickname != "":
		_client.sync()
	party.menu_pressed.connect(func() -> void:
		if _profile().should_ask_name():
			_ask_name(_show_leaderboard.bind(exit_requested.emit))
		else:
			_show_leaderboard(exit_requested.emit))


func _ask_name(next: Callable) -> void:
	_music.fade_out()
	var entry: NameEntry = _swap_to(name_entry_scene)
	entry.closed.connect(next)


func _show_leaderboard(next: Callable) -> void:
	var leaderboard: LeaderboardScreen = _swap_to(leaderboard_scene)
	leaderboard.back_requested.connect(next)


func _swap_to(scene: PackedScene) -> Node:
	if is_instance_valid(_screen):
		remove_child(_screen)
		_screen.queue_free()
	_screen = scene.instantiate()
	add_child(_screen)
	return _screen
