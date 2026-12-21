class_name GameOver
extends CanvasLayer
## Shown when Leo goes down: how far he got, and one tap to try again.

signal retry_pressed
signal menu_pressed

@export var lines: PackedStringArray = PackedStringArray()

@onready var _line: Label = %Line
@onready var _stats: Label = %Stats
@onready var _best: Label = %Best
@onready var _retry: Button = %RetryButton
@onready var _menu: Button = %MenuButton


func _ready() -> void:
	_retry.pressed.connect(retry_pressed.emit)
	_menu.pressed.connect(menu_pressed.emit)
	_retry.grab_focus()


func show_summary(summary: RunSummary, best_time: float, is_record: bool) -> void:
	if not lines.is_empty():
		_line.text = lines[randi() % lines.size()]
	_stats.text = "Time %s\nLevel %d\nPopped %d" % [RunSummary.clock(summary.time), summary.level, summary.kills]
	_best.visible = is_record or best_time > 0.0
	_best.text = "NEW RECORD!" if is_record else "Best %s" % RunSummary.clock(best_time)
