class_name Enemy
extends Sprite2D
## One enemy. It has no _process of its own: Crowd calls tick() on all of them in one loop,
## which is much cheaper than hundreds of separate callbacks on a phone.

signal health_changed(enemy: Enemy)

const FRAMES: int = 4
const FRAME_TIME: float = 0.15
const FLASH_TIME: float = 0.08
## Time without a flash after a flash, so a boss under constant fire doesn't stay white.
const FLASH_REST: float = 0.2
const FLASH_COLOR: Color = Color(5.0, 5.0, 5.0)
const BOOST_COLOR: Color = Color(1.35, 1.0, 0.8)
const BOOST_SPEED: float = 1.6
const SLOW_COLOR: Color = Color(0.7, 0.88, 1.3)
const KNOCKBACK_FADE: float = 7.0

var data: EnemyData
var health: float = 1.0
var max_health: float = 1.0
var alive: bool = false
var is_boss: bool = false
## Decides where special enemies walk. Null = straight at Leo.
var brain: EnemyBrain
## True while it can't hurt Leo by touching him (a boss falling from the sky).
var harmless: bool = false
## Push away from neighbours, filled in by Crowd.
var separation: Vector2 = Vector2.ZERO

var _knockback: Vector2 = Vector2.ZERO
var _boost_left: float = 0.0
var _slow_left: float = 0.0
var _slow_speed: float = 1.0
var _flash_left: float = 0.0
var _anim: float = 0.0


func setup(enemy_data: EnemyData, health_scale: float = 1.0) -> void:
	data = enemy_data
	max_health = data.max_health * health_scale
	health = max_health
	texture = data.sheet
	hframes = FRAMES
	vframes = data.sheet_rows
	var cell_height: float = data.sheet.get_height() / float(data.sheet_rows)
	offset = Vector2(0.0, cell_height * 0.5 - data.foot_line)
	scale = Vector2.ONE * data.sprite_scale
	alive = true
	visible = true
	separation = Vector2.ZERO
	modulate = Color.WHITE
	_knockback = Vector2.ZERO
	_boost_left = 0.0
	_slow_left = 0.0
	_flash_left = -FLASH_REST
	_anim = randf() * FRAMES


## Middle of the body; what guitars aim at.
func center() -> Vector2:
	return position + Vector2(0.0, -data.radius)


func tick(delta: float, leo_position: Vector2) -> void:
	var to_leo: Vector2 = leo_position - position
	var walk: Vector2 = _walk_velocity(to_leo, delta)
	if _boost_left > 0.0:
		_boost_left -= delta
		walk *= BOOST_SPEED
	if _slow_left > 0.0:
		_slow_left -= delta
		walk *= _slow_speed
	position += (walk + separation + _knockback) * delta
	_knockback = _knockback.lerp(Vector2.ZERO, minf(KNOCKBACK_FADE * delta, 1.0))
	_animate(delta, to_leo)


func take_damage(amount: float, push: Vector2) -> void:
	health -= amount
	_knockback += push * (1.0 - data.heaviness)
	if _flash_left <= -FLASH_REST:
		_flash_left = FLASH_TIME
	health_changed.emit(self)


func boost(seconds: float) -> void:
	_boost_left = maxf(_boost_left, seconds)


## Walks at [param speed_share] of its speed for a while; 0 = stands still. Bosses don't care.
func slow(seconds: float, speed_share: float) -> void:
	if is_boss:
		return
	_slow_left = maxf(_slow_left, seconds)
	_slow_speed = speed_share


func _walk_velocity(to_leo: Vector2, delta: float) -> Vector2:
	if brain != null:
		return brain.steer(self, to_leo, delta)
	return to_leo.normalized() * data.speed


func _animate(delta: float, to_leo: Vector2) -> void:
	_anim = fmod(_anim + delta / FRAME_TIME, float(FRAMES))
	frame = data.row * FRAMES + int(_anim)
	flip_h = to_leo.x < 0.0
	_flash_left = maxf(_flash_left - delta, -FLASH_REST)
	if _flash_left > 0.0:
		modulate = FLASH_COLOR
	elif _slow_left > 0.0:
		modulate = SLOW_COLOR
	else:
		modulate = BOOST_COLOR if _boost_left > 0.0 else Color.WHITE
