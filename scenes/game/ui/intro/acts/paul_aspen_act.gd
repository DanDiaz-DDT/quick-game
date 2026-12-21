class_name PaulAspenAct
extends IntroAct
## The strongest couple in Erasmus lifts something that is much too heavy. Together.

const BARBELL: Texture2D = preload("res://assets/sprites/barbell.png")
const PAUL: int = 0
const ASPEN: int = 1
const HEART: int = 3
const PLACE: float = 47.0
const RUN_TIME: float = 0.7
const LIFT_AT: float = 1.45
const LIFT_TIME: float = 0.9
const DOWN: float = -20.0
const UP: float = -120.0
const HEAD_ROOM: float = -132.0
const BETWEEN: Vector2 = Vector2(0.0, -70.0)
const HEARTS: int = 9
const HEART_RISE: float = 90.0
const HEART_TIME: float = 1.5
const TREMBLE: float = 1.5

var _paul: Sprite2D
var _aspen: Sprite2D
var _barbell: Sprite2D
var _lifting: bool = false


func _perform() -> void:
	_paul = _add_actor(PAUL, -half_width - OFF_STAGE)
	_aspen = _add_actor(ASPEN, half_width + OFF_STAGE)
	_aspen.flip_h = true
	_barbell = _add_picture(BARBELL, Vector2(0.0, DOWN))
	_walk_to(_paul, -PLACE, RUN_TIME)
	_walk_to(_aspen, PLACE, RUN_TIME)
	_after(RUN_TIME + 0.05, _say.bind("Together?", Vector2(-PLACE, HEAD_ROOM)))
	_after(RUN_TIME + 0.4, _say.bind("TOGETHER!", Vector2(PLACE, HEAD_ROOM)))
	_after(LIFT_AT, _lift)


func _lift() -> void:
	_lifting = true
	_say("NNNGGHHH!", BETWEEN)
	sound_wanted.emit(&"dash")
	var tween: Tween = create_tween()
	tween.tween_property(_barbell, ^"position:y", UP, LIFT_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_callback(_triumph)


func _triumph() -> void:
	_lifting = false
	_tremble(0.0)
	_say("EASY!", BETWEEN)
	_hop(_paul, 8.0, 0.3)
	_hop(_aspen, 8.0, 0.3)
	shake_wanted.emit()
	sound_wanted.emit(&"boom")
	for i: int in HEARTS:
		_after(i * 0.08, _add_heart)


func _add_heart() -> void:
	var at: Vector2 = Vector2(randf_range(-80.0, 80.0), randf_range(-60.0, -10.0)).round()
	var heart: Sprite2D = _add_picture(ITEMS, at, ITEM_FRAMES, HEART, 2)
	var tween: Tween = create_tween()
	tween.tween_property(heart, ^"position:y", at.y - HEART_RISE, HEART_TIME)
	tween.tween_callback(heart.queue_free)


func _animate() -> void:
	if _lifting:
		_tremble(TREMBLE)


func _tremble(size: float) -> void:
	_barbell.position.x = roundf(randf_range(-size, size))
	_paul.position.x = -PLACE + roundf(randf_range(-size, size))
	_aspen.position.x = PLACE + roundf(randf_range(-size, size))
