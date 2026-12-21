class_name GaryAct
extends IntroAct
## Gary walks in and covers the whole wall with memes.

const MEMES: Texture2D = preload("res://assets/sprites/memes.png")
const MEME_COUNT: int = 6
const ROW: int = 2
const PLACE: float = -62.0
const WALK_TIME: float = 0.6
const FIRST_MEME: float = 0.95
const MEME_GAP: float = 0.32
const MEME_TIME: float = 0.18
const LAST_WORD: float = 2.45
const SPOTS: Array[Vector2] = [Vector2(12, -98), Vector2(74, -98), Vector2(12, -36), Vector2(74, -36)]
const HAND: Vector2 = Vector2(26.0, -40.0)
const TALK: Vector2 = Vector2(-34.0, -150.0)

var _gary: Sprite2D


func _perform() -> void:
	_gary = _add_actor(ROW, -half_width - OFF_STAGE)
	_walk_to(_gary, PLACE, WALK_TIME)
	_after(WALK_TIME, _say.bind("Do you know that meme?", TALK))
	var first: int = randi() % MEME_COUNT
	for i: int in SPOTS.size():
		_after(FIRST_MEME + i * MEME_GAP, _throw.bind((first + i) % MEME_COUNT, SPOTS[i]))
	_after(LAST_WORD, func() -> void:
		_say("No?! I'll send it again.", TALK)
		_hop(_gary, 12.0, 0.3)
		sound_wanted.emit(&"laugh"))


func _throw(kind: int, spot: Vector2) -> void:
	var meme: Sprite2D = _add_picture(MEMES, _gary.position + HAND, MEME_COUNT, kind)
	var tween: Tween = create_tween()
	tween.tween_property(meme, ^"position", spot, MEME_TIME)
	tween.tween_callback(func() -> void:
		meme.scale = Vector2(2.0, 2.0)
		shake_wanted.emit()
		sound_wanted.emit(&"card"))
