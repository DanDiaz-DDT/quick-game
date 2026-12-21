class_name Meme
extends Sprite2D
## A meme flying in an arc. Where it lands everyone stops to look at it, and then it explodes.

const FLIGHT_TIME: float = 0.5
const ARC_HEIGHT: float = 44.0
const LOOK_TIME: float = 1.0
## Enemies are told to stand still again after this long, so newcomers look too.
const LOOK_TICK: float = 0.2
const PUSH: float = 150.0
## It wobbles more and more until it explodes.
const WOBBLE_SPEED: float = 38.0
const WOBBLE: float = 2.0
const LAUGHS: Array[String] = ["HAHAHA", "LOL", "I'M DEAD", "SO TRUE", "XD", "SEND IT TO ME"]
const PINK: Color = Color("ff5da2")
const SCREEN: Color = Color("59d0ff")

var _ctx: RunContext
var _from: Vector2
var _to: Vector2
var _damage: float = 0.0
var _radius: float = 0.0
var _time: float = 0.0
var _landed: bool = false
var _look_left: float = 0.0


func setup(context: RunContext, from: Vector2, to: Vector2, meme_damage: float, radius: float) -> void:
	_ctx = context
	_from = from
	_to = to
	_damage = meme_damage
	_radius = radius
	position = from
	frame = randi() % hframes


func _physics_process(delta: float) -> void:
	_time += delta
	if _landed:
		_show_off(delta)
		return
	var t: float = minf(_time / FLIGHT_TIME, 1.0)
	position = _from.lerp(_to, t) + Vector2(0.0, -sin(t * PI) * ARC_HEIGHT)
	if t >= 1.0:
		_landed = true
		_time = 0.0
		_ctx.effects.ring(_to, _radius, SCREEN)


func _show_off(delta: float) -> void:
	_look_left -= delta
	if _look_left <= 0.0:
		_look_left = LOOK_TICK
		_ctx.crowd.slow_near(_to, _radius, LOOK_TICK * 1.5, 0.0)
	position.x = roundf(_to.x + sin(_time * WOBBLE_SPEED) * WOBBLE * _time / LOOK_TIME)
	if _time >= LOOK_TIME:
		_explode()


func _explode() -> void:
	_ctx.crowd.hit_circle(_to, _radius, _damage, PUSH)
	_ctx.effects.flash(_to, _radius)
	_ctx.effects.ring(_to, _radius, PINK)
	_ctx.effects.puff(_to, PINK)
	_ctx.effects.text(_to + Vector2(0.0, -20.0), LAUGHS.pick_random(), Effects.PARTY)
	_ctx.sounds.play(&"laugh")
	queue_free()
