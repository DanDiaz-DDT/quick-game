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
## Half the width of a guest, and the space between guests, texts and the screen edge.
const GUEST_HALF: float = 22.0
const GAP: float = 6.0
## From the middle of the screen up to the hair of the top guest.
const GUESTS_TOP: float = 116.0
## Space the greeting needs above the guests when it is on two lines.
const GREETING_SPACE: float = 68.0
## Space between the words when the greeting is on one line.
const WORD_SPACE: int = 8
## The texts only go beside the guests when there is this much room on each side.
const COLUMN_MIN: float = 150.0
const COLUMN_MAX: float = 204.0

## Half width and half height of the circle of guests.
@export var ring: Vector2 = Vector2(82.0, 62.0)
@export var leo_place: Vector2 = Vector2(0.0, 40.0)
## Seconds before a tap counts, so the last tap of the fight doesn't blow the candles.
@export var tap_delay: float = 1.0

var _guests: Array[Sprite2D] = []
var _time: float = 0.0
var _started: bool = false
## Where the scene puts the texts: above and below the guests, for phones.
var _phone_places: Dictionary[Control, PackedFloat32Array] = {}

@onready var _people: Node2D = %People
@onready var _cake: Sprite2D = %Cake
@onready var _dark: CanvasModulate = %Dark
@onready var _confetti: Confetti = %Confetti
@onready var _floor: PiazzaFloor = %Floor
@onready var _prompt: Label = %Prompt
@onready var _greeting: BoxContainer = %Greeting
@onready var _panel: Control = %MessagePanel
@onready var _menu: Button = %MenuButton


func _ready() -> void:
	_floor.follow(Vector2.ZERO)
	for text: Control in [_greeting, _panel]:
		_phone_places[text] = _place_of(text)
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
	var middle: float = get_viewport_rect().size.x * 0.5
	var room: float = middle - ring.x - GUEST_HALF - GAP * 2.0
	# One line on a short screen, or the name would cover the faces.
	var one_line: bool = room < COLUMN_MIN and get_viewport_rect().size.y * 0.5 - GUESTS_TOP < GREETING_SPACE
	_greeting.vertical = not one_line
	_greeting.add_theme_constant_override(&"separation", WORD_SPACE if one_line else 0)
	if room < COLUMN_MIN:
		for text: Control in _phone_places:
			_put(text, _phone_places[text])
			text.grow_vertical = Control.GROW_DIRECTION_BEGIN if text == _panel else Control.GROW_DIRECTION_END
		if one_line:
			_greeting.offset_top = 0.0
			_greeting.offset_bottom = 0.0
		return
	var width: float = minf(room, COLUMN_MAX)
	var near: float = ring.x + GUEST_HALF + GAP
	_put(_greeting, PackedFloat32Array([0.5, 0.5, 0.5, 0.5, -near - width, 0.0, -near, 0.0]))
	_put(_panel, PackedFloat32Array([0.5, 0.5, 0.5, 0.5, near, 0.0, near + width, 0.0]))
	for text: Control in _phone_places:
		text.grow_vertical = Control.GROW_DIRECTION_BOTH


## Four anchors, then four offsets: left, top, right, bottom.
func _place_of(text: Control) -> PackedFloat32Array:
	var place := PackedFloat32Array()
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		place.append(text.get_anchor(side))
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		place.append(text.get_offset(side))
	return place


func _put(text: Control, place: PackedFloat32Array) -> void:
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		text.set_anchor(side, place[side], true, false)
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		text.set_offset(side, place[side + 4])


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
