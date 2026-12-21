class_name GameRoot
extends Node
## The game between "Play" and the title screen: a run, then the party or the game-over screen.

signal exit_requested

const BEST_TIME_KEY: String = "best_time"
const WINS_KEY: String = "wins"

@export var run_scene: PackedScene
@export var game_over_scene: PackedScene
@export var party_scene: PackedScene

var _screen: Node

@onready var _music: MusicPlayer = %MusicPlayer


func start(options: RunOptions) -> void:
	if options.party_only:
		_show_party()
	else:
		_start_run(options)


func _exit_tree() -> void:
	get_tree().paused = false


func _start_run(options: RunOptions) -> void:
	var run: Run = _swap_to(run_scene)
	run.finished.connect(_on_run_finished)
	run.menu_requested.connect(exit_requested.emit)
	run.music_wanted.connect(_music.play_track)
	run.start(options)


func _on_run_finished(summary: RunSummary) -> void:
	var record: Dictionary = SaveSystem.load_game()
	var old_best: float = record.get(BEST_TIME_KEY, 0.0)
	var is_record: bool = not summary.is_test and summary.time > old_best
	if is_record:
		record[BEST_TIME_KEY] = summary.time
	if summary.won and not summary.is_test:
		var wins: int = record.get(WINS_KEY, 0)
		record[WINS_KEY] = wins + 1
	if not summary.is_test:
		SaveSystem.save_game(record)
	if summary.won:
		_show_party()
	else:
		_show_game_over(summary, maxf(old_best, 0.0), is_record)


func _show_game_over(summary: RunSummary, best_time: float, is_record: bool) -> void:
	_music.fade_out()
	var screen: GameOver = _swap_to(game_over_scene)
	screen.show_summary(summary, best_time, is_record)
	screen.retry_pressed.connect(func() -> void: _start_run(RunOptions.new()))
	screen.menu_pressed.connect(exit_requested.emit)


func _show_party() -> void:
	_music.fade_out()
	var party: Party = _swap_to(party_scene)
	party.candles_blown.connect(func() -> void: _music.play_track(&"party"))
	party.menu_pressed.connect(exit_requested.emit)


func _swap_to(scene: PackedScene) -> Node:
	if is_instance_valid(_screen):
		remove_child(_screen)
		_screen.queue_free()
	_screen = scene.instantiate()
	add_child(_screen)
	return _screen
