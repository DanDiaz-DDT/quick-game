class_name MainMenu
extends Control
## Title screen. It only emits requests; Main decides what happens next.

signal play_requested
signal leaderboard_requested
signal settings_requested
signal quit_requested
## Tapping the moon a few times opens the test menu.
signal secret_requested

const SECRET_TAPS: int = 5
const STAR_COUNT: int = 40
const STAR_COLOR: Color = Color(1.0, 0.95, 0.8, 0.7)
## Distance of the ground line from the bottom of the screen.
const GROUND: float = 62.0

var _moon_taps: int = 0

@onready var _best: Label = %Best
@onready var _play_button: Button = %PlayButton
@onready var _leaderboard_button: Button = %LeaderboardButton
@onready var _settings_button: Button = %SettingsButton
@onready var _quit_button: Button = %QuitButton
@onready var _moon: TextureButton = %Moon
@onready var _stage: Node2D = %Stage


func _ready() -> void:
	# There is nothing to quit to in a browser tab.
	_quit_button.visible = not GameState.is_web()
	_play_button.pressed.connect(play_requested.emit)
	_leaderboard_button.pressed.connect(leaderboard_requested.emit)
	_settings_button.pressed.connect(settings_requested.emit)
	_quit_button.pressed.connect(quit_requested.emit)
	_moon.pressed.connect(_on_moon_pressed)
	resized.connect(_place_stage)
	_place_stage()
	var best: float = SaveSystem.load_game().get(GameRoot.BEST_TIME_KEY, 0.0)
	_best.text = "Best %s" % RunSummary.clock(best) if best > 0.0 else ""
	(%MusicPlayer as MusicPlayer).play_track(&"menu")
	_play_button.grab_focus()


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = STAR_COUNT
	for i: int in STAR_COUNT:
		var at := Vector2(rng.randf() * size.x, rng.randf() * size.y * 0.7)
		draw_rect(Rect2(at.floor(), Vector2.ONE), STAR_COLOR)


func _place_stage() -> void:
	_stage.position = Vector2(size.x * 0.5, size.y - GROUND).round()
	queue_redraw()


func _on_moon_pressed() -> void:
	_moon_taps += 1
	if _moon_taps >= SECRET_TAPS:
		secret_requested.emit()
