class_name Hud
extends CanvasLayer
## Everything on top of the game: XP, clock, kills, boss health, short messages, pause button.
## It never asks for data; Run tells it what to show.

signal pause_pressed

const TOAST_TIME: float = 2.6
const WORD_TIME: float = 1.1
const WORD_COLORS: Array[Color] = [Color("ffe08a"), Color("ff5da2"), Color("59d0ff"), Color("7ee06a")]
const BIG_FONT: int = 33
const MEDIUM_FONT: int = 22
const SIDE_ROOM: float = 12.0

var _bosses: Array[Boss] = []
var _toast_tween: Tween
var _word_tween: Tween

@onready var _xp: ProgressBar = %XpBar
@onready var _level: Label = %Level
@onready var _clock: Label = %Clock
@onready var _kills: Label = %Kills
@onready var _boss_box: Control = %BossBox
@onready var _boss_name: Label = %BossName
@onready var _boss_bar: ProgressBar = %BossBar
@onready var _toast: Label = %Toast
@onready var _word: Label = %Word
@onready var _hurt: ColorRect = %HurtFlash
@onready var _pause: Button = %PauseButton


func _ready() -> void:
	_pause.pressed.connect(pause_pressed.emit)
	_boss_box.hide()
	_toast.hide()
	_word.hide()
	_hurt.color.a = 0.0


func show_xp(current: int, needed: int) -> void:
	_xp.max_value = needed
	_xp.value = current


func show_level(level: int) -> void:
	_level.text = "LV %d" % level


func show_time(seconds: float) -> void:
	_clock.text = RunSummary.clock(seconds)


func show_kills(kills: int) -> void:
	_kills.text = str(kills)


func show_bosses(title: String, bosses: Array[Boss]) -> void:
	_bosses = bosses
	_boss_name.text = title
	var total: float = 0.0
	for boss: Boss in bosses:
		total += boss.max_health
		boss.health_changed.connect(func(_enemy: Enemy) -> void: _update_boss_bar())
	_boss_bar.max_value = total
	_boss_bar.value = total
	_boss_box.show()


func hide_bosses() -> void:
	_bosses.clear()
	_boss_box.hide()


## A huge word plus a line that explains it.
func announce(word: String, hint: String) -> void:
	big_word(word)
	toast(hint)


## A short line near the bottom.
func toast(message: String) -> void:
	_toast.text = message
	_toast.modulate.a = 1.0
	_toast.show()
	if _toast_tween != null:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(TOAST_TIME)
	_toast_tween.tween_property(_toast, ^"modulate:a", 0.0, 0.3)
	_toast_tween.tween_callback(_toast.hide)


## A huge silly word that jumps in and disappears.
func big_word(message: String) -> void:
	_word.text = message
	_word.add_theme_font_size_override(&"font_size", fitting_size(_word, message))
	_word.add_theme_color_override(&"font_color", WORD_COLORS.pick_random())
	_word.pivot_offset = _word.size * 0.5
	_word.scale = Vector2(0.2, 0.2)
	_word.modulate.a = 1.0
	_word.show()
	if _word_tween != null:
		_word_tween.kill()
	_word_tween = create_tween()
	_word_tween.tween_property(_word, ^"scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_word_tween.tween_interval(WORD_TIME)
	_word_tween.tween_property(_word, ^"modulate:a", 0.0, 0.2)
	_word_tween.tween_callback(_word.hide)


func flash_hurt() -> void:
	var tween: Tween = create_tween()
	_hurt.color.a = 0.3
	tween.tween_property(_hurt, ^"color:a", 0.0, 0.25)


## The largest whole-number font size with which the text still fits on the screen.
static func fitting_size(label: Label, message: String) -> int:
	var room: float = label.get_viewport_rect().size.x - SIDE_ROOM
	var font: Font = label.get_theme_font(&"font")
	for size: int in [BIG_FONT, MEDIUM_FONT]:
		if font.get_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= room:
			return size
	return Effects.FONT_SIZE


func _update_boss_bar() -> void:
	var left: float = 0.0
	for boss: Boss in _bosses:
		if is_instance_valid(boss):
			left += maxf(boss.health, 0.0)
	_boss_bar.value = left
