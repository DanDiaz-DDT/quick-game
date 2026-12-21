class_name Party
extends Node2D
## The ending. Everyone who fought is a friend again and stands around the cake.
## First it's dark with candles; a tap blows them out and the party starts.

signal candles_blown
signal menu_pressed

const PEOPLE: Texture2D = preload("res://assets/sprites/guests.png")
const CAKE_OUT: Texture2D = preload("res://assets/sprites/cake_out.png")
const FRAMES: int = 4
const ROWS: int = 12
const LEO_ROW: int = 0
const FEET: Vector2 = Vector2(0.0, -27.0)
const HOP_SPEED: float = 7.0
const HOP_HEIGHT: float = 5.0
## Wider than this (width / height) counts as a computer screen.
const WIDE: float = 1.2
## Part of the screen left and right of the guests, used for the texts on a wide screen.
const SIDE: float = 0.32

## Half width and half height of the circle of guests.
@export var ring: Vector2 = Vector2(82.0, 62.0)
@export var leo_place: Vector2 = Vector2(0.0, 40.0)
## Seconds before a tap counts, so the last tap of the fight doesn't blow the candles.
@export var tap_delay: float = 1.0

var _guests: Array[Sprite2D] = []
var _time: float = 0.0
var _started: bool = false

@onready var _people: Node2D = %People
@onready var _cake: Sprite2D = %Cake
@onready var _dark: CanvasModulate = %Dark
@onready var _confetti: Confetti = %Confetti
@onready var _floor: PiazzaFloor = %Floor
@onready var _prompt: Label = %Prompt
@onready var _greeting: Control = %Greeting
@onready var _panel: Control = %MessagePanel
@onready var _menu: Button = %MenuButton


func _ready() -> void:
	_floor.follow(Vector2.ZERO)
	_greeting.hide()
	_panel.hide()
	_menu.pressed.connect(menu_pressed.emit)
	get_viewport().size_changed.connect(_arrange)
	_arrange()
	for row: int in ROWS:
		if row != LEO_ROW:
			# Starts next to Leo and goes around, leaving the front free for him.
			var angle: float = PI * 0.5 + TAU * (row / float(ROWS))
			_add_guest(row, Vector2.from_angle(angle) * ring)
	_add_guest(LEO_ROW, leo_place)


func _process(delta: float) -> void:
	_time += delta
	if not _started:
		return
	for i: int in _guests.size():
		_guests[i].offset.y = FEET.y - roundf(absf(sin(_time * HOP_SPEED + i * 1.3)) * HOP_HEIGHT)


func _unhandled_input(event: InputEvent) -> void:
	if _started or _time < tap_delay or event.is_echo() or not event.is_pressed():
		return
	get_viewport().set_input_as_handled()
	_blow_candles()


func _blow_candles() -> void:
	_started = true
	_cake.texture = CAKE_OUT
	_prompt.hide()
	_confetti.start()
	_floor.disco = 0.8
	create_tween().tween_property(_dark, ^"color", Color.WHITE, 0.6)
	_greeting.show()
	_greeting.pivot_offset = _greeting.size * 0.5
	_greeting.scale = Vector2(0.3, 0.3)
	var pop: Tween = create_tween()
	pop.tween_property(_greeting, ^"scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop.tween_interval(1.2)
	pop.tween_callback(_panel.show)
	pop.tween_callback(_menu.grab_focus)
	candles_blown.emit()


## On a phone the texts are above and below the guests, on a wide screen left and right of them.
func _arrange() -> void:
	var screen: Vector2 = get_viewport_rect().size
	if screen.x < screen.y * WIDE:
		return
	_greeting.anchor_right = SIDE
	_greeting.anchor_top = 0.5
	_greeting.anchor_bottom = 0.5
	_greeting.offset_top = -_greeting.size.y * 0.5
	_greeting.offset_bottom = _greeting.size.y * 0.5
	_panel.anchor_left = 1.0 - SIDE * 0.5
	_panel.anchor_right = 1.0 - SIDE * 0.5
	_panel.anchor_top = 0.5
	_panel.anchor_bottom = 0.5
	_panel.offset_top = -_panel.size.y * 0.5
	_panel.offset_bottom = _panel.size.y * 0.5


func _add_guest(row: int, at: Vector2) -> void:
	var guest := Sprite2D.new()
	guest.texture = PEOPLE
	guest.hframes = FRAMES
	guest.vframes = ROWS
	guest.frame = row * FRAMES
	guest.offset = FEET
	guest.position = at.round()
	guest.flip_h = at.x > 0.0
	_people.add_child(guest)
	_guests.append(guest)
