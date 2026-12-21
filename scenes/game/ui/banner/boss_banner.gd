class_name BossBanner
extends CanvasLayer
## The big entrance: the game stops, the boss slides in with a huge name and a silly line.

signal finished

const SLIDE_TIME: float = 0.35
const HOLD_TIME: float = 2.1
## A tap skips the rest after this long.
const SKIP_AFTER: float = 0.8
const PORTRAIT_FRAMES: int = 4
const PORTRAIT_GAP: float = 92.0

var _tween: Tween
var _shown_for: float = 0.0

@onready var _strip: Control = %Strip
@onready var _name: Label = %Name
@onready var _joke: Label = %Joke
@onready var _portraits: Control = %Portraits


func _ready() -> void:
	hide()
	# The background catches taps, so they skip the entrance instead of moving Leo.
	(%Dim as Control).gui_input.connect(_skip_on)


func open(encounter: BossEncounter, rows: PackedInt32Array) -> void:
	_name.text = encounter.title
	_name.add_theme_font_size_override(&"font_size", Hud.fitting_size(_name, encounter.title))
	_joke.text = encounter.joke
	for old: Node in _portraits.get_children():
		old.queue_free()
	for i: int in rows.size():
		var portrait := Sprite2D.new()
		portrait.texture = preload("res://assets/sprites/bosses.png")
		portrait.hframes = PORTRAIT_FRAMES
		portrait.vframes = PORTRAIT_FRAMES
		portrait.frame = rows[i] * PORTRAIT_FRAMES
		portrait.position = Vector2((i - (rows.size() - 1) * 0.5) * PORTRAIT_GAP, 0.0)
		_portraits.add_child(portrait)
	_shown_for = 0.0
	show()
	var width: float = _strip.get_viewport_rect().size.x
	_strip.position.x = -width
	_tween = create_tween()
	_tween.tween_property(_strip, ^"position:x", 0.0, SLIDE_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(HOLD_TIME)
	_tween.tween_property(_strip, ^"position:x", width, SLIDE_TIME * 0.6)
	_tween.tween_callback(_close)


func _process(delta: float) -> void:
	_shown_for += delta


func _unhandled_input(event: InputEvent) -> void:
	_skip_on(event)


func _skip_on(event: InputEvent) -> void:
	if visible and _shown_for > SKIP_AFTER and event.is_pressed() and not event.is_echo():
		get_viewport().set_input_as_handled()
		_close()


func _close() -> void:
	if not visible:
		return
	_tween.kill()
	hide()
	finished.emit()
