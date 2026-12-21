class_name MatiAct
extends IntroAct
## Mati appears on a balcony and gives a very important speech to the tortellini.

const BALCONY: Texture2D = preload("res://assets/sprites/balcony.png")
const FLAG: Texture2D = preload("res://assets/sprites/flag.png")
const ROW: int = 0
const GUARD: int = 21
const GUARDS: int = 5
const GUARD_GAP: float = 34.0
const FLAG_PLACE: Vector2 = Vector2(86.0, -60.0)
const FLAG_TIME: float = 0.25
const BALCONY_PLACE: Vector2 = Vector2(0.0, -26.0)
const HIDDEN_Y: float = 110.0
const STANDING_Y: float = -18.0
const MARCH_SPEED: float = 12.0
const MARCH_HEIGHT: float = 6.0
const HEAD_ROOM: float = -156.0

var _guards: Array[Sprite2D] = []
var _flags: Array[Sprite2D] = []
var _mati: Sprite2D


func _perform() -> void:
	for side: float in [-1.0, 1.0]:
		_flags.append(_add_picture(FLAG, FLAG_PLACE * Vector2(side, 1.0), 2))
	_mati = _add_actor(ROW, 0.0)
	_mati.position.y = HIDDEN_Y
	_add_picture(BALCONY, BALCONY_PLACE)
	for i: int in GUARDS:
		var guard: Sprite2D = _add_picture(ITEMS, Vector2(-half_width - OFF_STAGE - i * GUARD_GAP, 0.0), ITEM_FRAMES, GUARD, 2)
		create_tween().tween_property(guard, ^"position:x", ((GUARDS - 1) * 0.5 - i) * GUARD_GAP, 0.9)
		_guards.append(guard)
	sound_wanted.emit(&"whistle")
	_after(0.4, func() -> void:
		create_tween().tween_property(_mati, ^"position:y", STANDING_Y, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	_after(0.85, _order.bind("CITIZENS!"))
	_after(1.8, _order.bind("NO CREAM IN CARBONARA!"))


func _order(words: String) -> void:
	_say(words, Vector2(0.0, HEAD_ROOM))
	_hop(_mati, 6.0, 0.2)
	shake_wanted.emit()
	sound_wanted.emit(&"stamp")


func _animate() -> void:
	for i: int in _guards.size():
		_guards[i].position.y = -MARCH_HEIGHT - roundf(absf(sin(_time * MARCH_SPEED + i * 0.4)) * MARCH_HEIGHT)
	for flag: Sprite2D in _flags:
		flag.frame = int(_time / FLAG_TIME) % 2
