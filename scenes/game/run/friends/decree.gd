class_name Decree
extends Sprite2D
## A big rubber stamp that falls out of the sky. Its red print stays on the floor for a moment
## and everyone standing on it can hardly move.

const PRINT: Texture2D = preload("res://assets/sprites/decree.png")
const FALL_TIME: float = 0.38
const FALL_HEIGHT: float = 190.0
const STAMP_FOOT: float = -19.0
const LIFT_TIME: float = 0.22
const PRINT_TIME: float = 1.5
const SLOW_TICK: float = 0.25
const SLOW_SPEED: float = 0.3
const PUSH: float = 60.0

var _ctx: RunContext
var _damage: float = 0.0
var _radius: float = 0.0
var _time: float = 0.0
var _landed: bool = false
var _slow_left: float = 0.0


func setup(context: RunContext, at: Vector2, stamp_damage: float, radius: float) -> void:
	_ctx = context
	_damage = stamp_damage
	_radius = radius
	position = at
	offset.y = STAMP_FOOT - FALL_HEIGHT


func _physics_process(delta: float) -> void:
	_time += delta
	if not _landed:
		var t: float = minf(_time / FALL_TIME, 1.0)
		offset.y = STAMP_FOOT - FALL_HEIGHT * (1.0 - t * t)
		if t >= 1.0:
			_land()
		return
	if _time > LIFT_TIME and texture != PRINT:
		texture = PRINT
		offset.y = 0.0
		z_index = -1
	_slow_left -= delta
	if _slow_left <= 0.0:
		_slow_left = SLOW_TICK
		_ctx.crowd.slow_near(position, _radius, SLOW_TICK * 1.5, SLOW_SPEED)
	if _time >= PRINT_TIME:
		queue_free()


func _land() -> void:
	_landed = true
	_time = 0.0
	_ctx.crowd.hit_circle(position, _radius, _damage, PUSH)
	_ctx.effects.ring(position, _radius, Effects.DANGER)
	_ctx.camera.shake(0.22)
	_ctx.sounds.play(&"stamp")
