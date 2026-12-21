class_name CheerBrain
extends EnemyBrain
## Hannah: stays behind the crowd and shouts through a megaphone, so everyone nearby runs faster.

const KEEP_DISTANCE: float = 105.0
const CHEER_RADIUS: float = 90.0
const CHEER_TIME: float = 2.6

var _cooldown: float = 2.0


func steer(enemy: Enemy, to_leo: Vector2, delta: float) -> Vector2:
	_cooldown -= delta
	if _cooldown <= 0.0:
		_cooldown = enemy.data.special_interval
		ctx.crowd.boost_near(enemy.position, CHEER_RADIUS, CHEER_TIME)
		ctx.effects.ring(enemy.center(), CHEER_RADIUS, Effects.PARTY)
		ctx.effects.text(enemy.position + Vector2(0.0, -56.0), enemy.data.line, Effects.PARTY)
		ctx.sounds.play(&"card")
	if to_leo.length() > KEEP_DISTANCE:
		return to_leo.normalized() * enemy.data.speed
	return to_leo.orthogonal().normalized() * enemy.data.speed * 0.6
