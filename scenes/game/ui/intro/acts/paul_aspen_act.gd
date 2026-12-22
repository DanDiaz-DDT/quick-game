class_name PaulAspenAct
extends IntroAct
## The best couple in Erasmus says hello in French and Swedish, then sings a duet.

const PAUL: int = 0
const ASPEN: int = 1
const HEART: int = 3
const PAUL_NOTE: int = 6
const ASPEN_NOTE: int = 7
const PLACE: float = 47.0
const RUN_TIME: float = 0.7
const HELLO_GAP: float = 0.6
const SING_AT: float = 2.0
const SING_TIME: float = 1.7
const LOVE_AT: float = 3.1
const HEAD_ROOM: float = -132.0
const BETWEEN: Vector2 = Vector2(0.0, -140.0)
const MOUTH: float = -66.0
const NOTE_GAP: float = 0.13
const NOTE_REACH: Vector2 = Vector2(60.0, 80.0)
const HEARTS: int = 9
const RISE: float = 90.0
const FLOAT_TIME: float = 1.5
## Singers bob up and down, one after the other.
const BOB: float = 3.0
const BOB_SPEED: float = 11.0

var _paul: Sprite2D
var _aspen: Sprite2D
var _singing: bool = false


func _perform() -> void:
	_paul = _add_actor(PAUL, -half_width - OFF_STAGE)
	_aspen = _add_actor(ASPEN, half_width + OFF_STAGE)
	_walk_to(_paul, -PLACE, RUN_TIME)
	_walk_to(_aspen, PLACE, RUN_TIME)
	_after(RUN_TIME, _say.bind("BONJOUR!", Vector2(-PLACE, HEAD_ROOM)))
	_after(RUN_TIME + HELLO_GAP, _say.bind("HEJ!", Vector2(PLACE, HEAD_ROOM)))
	_after(SING_AT, _sing)
	for i: int in HEARTS:
		_after(LOVE_AT + i * 0.08, _add_heart)


func _sing() -> void:
	_singing = true
	_say("LA LA LAAAAA!", BETWEEN)
	sound_wanted.emit(&"choir")
	shake_wanted.emit()
	for i: int in int(SING_TIME / NOTE_GAP):
		_after(i * NOTE_GAP, _add_note.bind(i % 2 == 0))


func _add_note(from_paul: bool) -> void:
	var from := Vector2(-PLACE if from_paul else PLACE, MOUTH)
	var note: Sprite2D = _add_picture(ITEMS, from, ITEM_FRAMES, PAUL_NOTE if from_paul else ASPEN_NOTE, 2)
	# Behind the singers, so their faces stay visible.
	move_child(note, 0)
	var goal: Vector2 = from + Vector2(randf_range(-NOTE_REACH.x, NOTE_REACH.x), -NOTE_REACH.y)
	_float_away(note, goal)


func _add_heart() -> void:
	var at: Vector2 = Vector2(randf_range(-80.0, 80.0), randf_range(-60.0, -10.0)).round()
	_float_away(_add_picture(ITEMS, at, ITEM_FRAMES, HEART, 2), at + Vector2(0.0, -RISE))


func _float_away(picture: Sprite2D, goal: Vector2) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(picture, ^"position", goal.round(), FLOAT_TIME)
	tween.tween_callback(picture.queue_free)


func _animate() -> void:
	if _singing:
		_paul.position.y = -roundf(absf(sin(_time * BOB_SPEED)) * BOB)
		_aspen.position.y = -roundf(absf(cos(_time * BOB_SPEED)) * BOB)
