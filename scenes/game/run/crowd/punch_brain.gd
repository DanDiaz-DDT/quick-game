class_name PunchBrain
extends EnemyBrain
## Nick: walks up to Leo, pulls his fist back as a warning, then punches. Step away in time and
## he only hits the air.

const FIST: Texture2D = preload("res://assets/sprites/fist.png")
const START_DISTANCE: float = 34.0
## He doesn't walk closer than this: only the punch hurts.
const STOP_DISTANCE: float = 22.0
const REACH: float = 38.0
const WARN_TIME: float = 0.45
const PUNCH_TIME: float = 0.3
const LUNGE_TIME: float = 0.1
const LUNGE_SPEED: float = 130.0
const SHAKE: float = 30.0
const SHOULDER: Vector2 = Vector2(9.0, -17.0)
const ARM_BACK: float = -5.0
const ARM_OUT: float = 13.0
const RING_SIZE: float = 14.0

var _cooldown: float = 0.4
var _warn_left: float = 0.0
var _punch_left: float = 0.0
var _direction: Vector2 = Vector2.ZERO
## Belongs to the enemy, which frees it when he goes down.
var _fist: Sprite2D


func steer(enemy: Enemy, to_leo: Vector2, delta: float) -> Vector2:
	if _punch_left > 0.0:
		_punch_left -= delta
		if _punch_left <= 0.0:
			_fist.visible = false
		return _direction * LUNGE_SPEED if _punch_left > PUNCH_TIME - LUNGE_TIME else Vector2.ZERO
	if _warn_left > 0.0:
		_warn_left -= delta
		_show_fist(enemy, to_leo, ARM_BACK)
		if _warn_left <= 0.0:
			_punch(enemy, to_leo)
		return Vector2(randf_range(-SHAKE, SHAKE), 0.0)
	_cooldown -= delta
	if _cooldown <= 0.0 and to_leo.length() < START_DISTANCE:
		_cooldown = enemy.data.special_interval
		_warn_left = WARN_TIME
		ctx.effects.text(enemy.position + Vector2(0.0, -50.0), "!", Effects.DANGER)
	if to_leo.length() < STOP_DISTANCE:
		return Vector2.ZERO
	return to_leo.normalized() * enemy.data.speed


func _punch(enemy: Enemy, to_leo: Vector2) -> void:
	_punch_left = PUNCH_TIME
	_direction = to_leo.normalized()
	_show_fist(enemy, to_leo, ARM_OUT)
	if to_leo.length() < REACH:
		ctx.crowd.hurt_leo(enemy.data.punch_damage)
		ctx.effects.ring(ctx.leo.center(), RING_SIZE, Effects.DANGER)
		ctx.sounds.play(&"stamp")
	else:
		ctx.sounds.play(&"dash")


func _show_fist(enemy: Enemy, to_leo: Vector2, arm: float) -> void:
	if _fist == null:
		_fist = Sprite2D.new()
		_fist.texture = FIST
		enemy.add_child(_fist)
	var side: float = -1.0 if to_leo.x < 0.0 else 1.0
	_fist.visible = true
	_fist.flip_h = side < 0.0
	_fist.position = Vector2((SHOULDER.x + arm) * side, SHOULDER.y)
