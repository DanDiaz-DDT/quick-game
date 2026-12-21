class_name Football
extends Sprite2D
## Flies to its target, hits it and picks the next one.

const SPEED: float = 210.0
const SPIN: float = 14.0
const HIT_DISTANCE: float = 10.0
const PUSH: float = 90.0
const NEXT_RANGE: float = 110.0
const CANDIDATES: int = 6
const MAX_LIFE: float = 6.0

var _ctx: RunContext
var _target: Enemy
var _damage: float = 0.0
var _bounces: int = 0
var _life: float = MAX_LIFE


func setup(context: RunContext, target: Enemy, ball_damage: float, bounce_count: int) -> void:
	_ctx = context
	_target = target
	_damage = ball_damage
	_bounces = bounce_count


func _physics_process(delta: float) -> void:
	_life -= delta
	if _life <= 0.0:
		queue_free()
		return
	if not is_instance_valid(_target) or not _target.alive:
		_find_next(null)
		return
	var goal: Vector2 = _target.center()
	position = position.move_toward(goal, SPEED * delta)
	rotation += SPIN * delta
	if position.distance_squared_to(goal) < HIT_DISTANCE * HIT_DISTANCE:
		var struck: Enemy = _target
		_ctx.crowd.hit(struck, _damage, (goal - _ctx.leo.center()).normalized() * PUSH)
		_ctx.sounds.play(&"hit")
		_bounces -= 1
		_find_next(struck)


func _find_next(struck: Enemy) -> void:
	_target = null
	if _bounces > 0:
		for enemy: Enemy in _ctx.crowd.nearest(position, CANDIDATES, NEXT_RANGE):
			if enemy != struck:
				_target = enemy
				return
		# Only one enemy around (a boss): bounce on it again from a small distance.
		if struck != null and struck.alive:
			position += Vector2.from_angle(randf() * TAU) * HIT_DISTANCE * 3.0
			_target = struck
			return
	queue_free()
