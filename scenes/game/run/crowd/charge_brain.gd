class_name ChargeBrain
extends EnemyBrain
## Nick: comes close, shakes for a moment as a warning, then shoots past on his skateboard.

const START_DISTANCE: float = 110.0
const WARN_TIME: float = 0.65
const DASH_TIME: float = 0.8
const DASH_SPEED: float = 185.0
const SHAKE: float = 40.0

var _cooldown: float = 1.0
var _warn_left: float = 0.0
var _dash_left: float = 0.0
var _direction: Vector2 = Vector2.ZERO


func steer(enemy: Enemy, to_leo: Vector2, delta: float) -> Vector2:
	if _dash_left > 0.0:
		_dash_left -= delta
		return _direction * DASH_SPEED
	if _warn_left > 0.0:
		_warn_left -= delta
		if _warn_left <= 0.0:
			_direction = to_leo.normalized()
			_dash_left = DASH_TIME
			ctx.sounds.play(&"dash")
		return Vector2(randf_range(-SHAKE, SHAKE), 0.0)
	_cooldown -= delta
	if _cooldown <= 0.0 and to_leo.length() < START_DISTANCE:
		_cooldown = enemy.data.special_interval
		_warn_left = WARN_TIME
		ctx.effects.text(enemy.position + Vector2(0.0, -50.0), "!", Effects.DANGER)
	return to_leo.normalized() * enemy.data.speed
