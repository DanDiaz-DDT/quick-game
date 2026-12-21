class_name FilippoAct
extends IntroAct
## Filippo dribbles in and scores from far away.

const BALL: Texture2D = preload("res://assets/sprites/ball_big.png")
const HOOP: Texture2D = preload("res://assets/sprites/hoop.png")
const ROW: int = 1
const PLACE: float = -44.0
const HOOP_PLACE: Vector2 = Vector2(76.0, -56.0)
const RIM: Vector2 = Vector2(63.0, -92.0)
const RUN_TIME: float = 1.0
const THROW_TIME: float = 0.65
const THROW_HEIGHT: float = 52.0
const BOUNCE_TIME: float = 0.33
const HAND: Vector2 = Vector2(32.0, -46.0)
const THROW_FROM: float = -96.0
const BALL_REST: float = -13.0
const LAST_BOUNCE: float = 26.0
const TALK: Vector2 = Vector2(PLACE, -136.0)

var _filippo: Sprite2D
var _ball: Sprite2D
var _dribbling: bool = true
var _beat: int = 0


func _perform() -> void:
	_add_picture(HOOP, HOOP_PLACE)
	_filippo = _add_actor(ROW, -half_width - OFF_STAGE)
	_ball = _add_picture(BALL, Vector2.ZERO)
	_walk_to(_filippo, PLACE, RUN_TIME)
	_after(RUN_TIME + BOUNCE_TIME, _throw)


func _animate() -> void:
	if not _dribbling:
		return
	var up: float = absf(cos(_time / BOUNCE_TIME * PI))
	_ball.position = Vector2(_filippo.position.x + HAND.x, lerpf(BALL_REST, HAND.y, up)).round()
	var beat: int = int(_time / BOUNCE_TIME + 0.5)
	if beat != _beat:
		_beat = beat
		sound_wanted.emit(&"bounce")


func _throw() -> void:
	_dribbling = false
	_hop(_filippo, 14.0, 0.4)
	var from := Vector2(PLACE + HAND.x, THROW_FROM)
	var tween: Tween = create_tween()
	tween.tween_method(func(t: float) -> void:
		_ball.position = (from.lerp(RIM, t) - Vector2(0.0, sin(t * PI) * THROW_HEIGHT)).round(), 0.0, 1.0, THROW_TIME)
	tween.tween_callback(_celebrate)
	tween.tween_property(_ball, ^"position:y", BALL_REST, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(sound_wanted.emit.bind(&"bounce"))
	tween.tween_property(_ball, ^"position:y", BALL_REST - LAST_BOUNCE, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(_ball, ^"position:y", BALL_REST, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _celebrate() -> void:
	_say("SWISH!", TALK)
	_hop(_filippo, 20.0, 0.4)
	shake_wanted.emit()
	sound_wanted.emit(&"power")
