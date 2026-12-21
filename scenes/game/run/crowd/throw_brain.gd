class_name ThrowBrain
extends EnemyBrain
## Krathing: keeps a distance and throws exam papers.

const KEEP_DISTANCE: float = 92.0
const SLACK: float = 14.0
const THROW_SPEED: float = 82.0
const THROW_LIFE: float = 2.6
const HAND: Vector2 = Vector2(0.0, -20.0)

var _cooldown: float = 1.5


func steer(enemy: Enemy, to_leo: Vector2, delta: float) -> Vector2:
	var distance: float = to_leo.length()
	_cooldown -= delta
	if _cooldown <= 0.0 and distance < KEEP_DISTANCE * 1.7:
		_cooldown = enemy.data.special_interval
		var from: Vector2 = enemy.position + HAND
		var aim: Vector2 = (ctx.leo.center() - from).normalized() * THROW_SPEED
		ctx.enemy_shots.fire(from, aim, enemy.data.throw_damage, enemy.data.throw_item, THROW_LIFE)
		ctx.sounds.play(&"shot")
	if distance > KEEP_DISTANCE + SLACK:
		return to_leo.normalized() * enemy.data.speed
	if distance < KEEP_DISTANCE - SLACK:
		return -to_leo.normalized() * enemy.data.speed
	return to_leo.orthogonal().normalized() * enemy.data.speed * 0.5
