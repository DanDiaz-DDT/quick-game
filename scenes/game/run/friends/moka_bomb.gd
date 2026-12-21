class_name MokaBomb
extends Sprite2D
## A coffee pot flying in an arc. Explodes where it lands and leaves a hot puddle.

const FLIGHT_TIME: float = 0.6
const ARC_HEIGHT: float = 40.0
const SPIN: float = 9.0
const PUSH: float = 110.0
const PUDDLE_TIME: float = 2.2
const PUDDLE_TICK: float = 0.5
const PUDDLE_DAMAGE_SHARE: float = 0.25
const PUDDLE_SQUASH: float = 0.6
const COFFEE: Color = Color(0.42, 0.25, 0.14, 0.75)
const FOAM: Color = Color(0.85, 0.65, 0.42, 0.8)
const STEAM: Color = Color("fff0d0")

var _ctx: RunContext
var _from: Vector2
var _to: Vector2
var _damage: float = 0.0
var _radius: float = 0.0
var _time: float = 0.0
var _landed: bool = false
var _tick_left: float = PUDDLE_TICK


func setup(context: RunContext, from: Vector2, to: Vector2, bomb_damage: float, radius: float) -> void:
	_ctx = context
	_from = from
	_to = to
	_damage = bomb_damage
	_radius = radius
	position = from


func _physics_process(delta: float) -> void:
	_time += delta
	if _landed:
		_puddle(delta)
		return
	var t: float = minf(_time / FLIGHT_TIME, 1.0)
	position = _from.lerp(_to, t) + Vector2(0.0, -sin(t * PI) * ARC_HEIGHT)
	rotation += SPIN * delta
	if t >= 1.0:
		_explode()


func _explode() -> void:
	_landed = true
	_time = 0.0
	rotation = 0.0
	texture = null
	z_index = -1
	_ctx.crowd.hit_circle(_to, _radius, _damage, PUSH)
	_ctx.effects.ring(_to, _radius, FOAM)
	_ctx.effects.puff(_to, STEAM)
	_ctx.sounds.play(&"boom")
	queue_redraw()


func _puddle(delta: float) -> void:
	_tick_left -= delta
	if _tick_left <= 0.0:
		_tick_left = PUDDLE_TICK
		_ctx.crowd.hit_circle(_to, _radius, _damage * PUDDLE_DAMAGE_SHARE, 0.0)
	if _time >= PUDDLE_TIME:
		queue_free()


func _draw() -> void:
	if _landed:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, PUDDLE_SQUASH))
		draw_circle(Vector2.ZERO, _radius, COFFEE)
		draw_arc(Vector2.ZERO, _radius, 0.0, TAU, 32, FOAM, 2.0)
