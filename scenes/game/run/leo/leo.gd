class_name Leo
extends CharacterBody2D
## The birthday boy. Walks with thumb, keys or stick, and loses health when touched.

signal health_changed(current: float, maximum: float)
signal hurt(amount: float)
signal died

const FRAMES: int = 4
const FRAME_TIME: float = 0.12
const BLINK_TIME: float = 0.08
## How fast he changes colour while nothing can hurt him.
const RAINBOW_SPEED: float = 1.6
const RAINBOW_SATURATION: float = 0.5
const BAR_SIZE: Vector2 = Vector2(26.0, 3.0)
const BAR_POSITION: Vector2 = Vector2(-13.0, 4.0)
const BAR_BACK: Color = Color("1d1230")
const BAR_FULL: Color = Color("ff5d7a")

## Seconds he can't be hurt again after a hit.
@export var safe_time: float = 0.5
## Body size for enemy contact.
@export var radius: float = 6.0

var stats: RunStats
var health: float = 1.0
var invincible: bool = false

## Every hit is multiplied by this. Grows during the run.
var danger: float = 1.0

var _safe_left: float = 0.0
var _shield_left: float = 0.0
var _anim: float = 0.0
var _is_dead: bool = false

@onready var _sprite: Sprite2D = $Sprite


func setup(run_stats: RunStats) -> void:
	stats = run_stats
	health = stats.max_health
	health_changed.emit(health, stats.max_health)


## Middle of the body; where shots and enemies hit.
func center() -> Vector2:
	return position + Vector2(0.0, -14.0)


func take_damage(amount: float) -> void:
	if _is_dead or invincible or _safe_left > 0.0 or _shield_left > 0.0:
		return
	var taken: float = maxf(amount * danger - stats.armor, 1.0)
	health = maxf(health - taken, 0.0)
	_safe_left = safe_time
	health_changed.emit(health, stats.max_health)
	hurt.emit(taken)
	queue_redraw()
	if health <= 0.0:
		_is_dead = true
		died.emit()


## Nothing can hurt him for a while. He glows in all colours meanwhile.
func protect(seconds: float) -> void:
	_shield_left = maxf(_shield_left, seconds)


func heal(amount: float) -> void:
	if _is_dead:
		return
	health = minf(health + amount, stats.max_health)
	health_changed.emit(health, stats.max_health)
	queue_redraw()


func _physics_process(delta: float) -> void:
	velocity = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down") * stats.move_speed
	move_and_slide()
	if stats.regeneration > 0.0 and health < stats.max_health:
		heal(stats.regeneration * delta)
	_safe_left = maxf(_safe_left - delta, 0.0)
	_shield_left = maxf(_shield_left - delta, 0.0)
	_animate(delta)


func _animate(delta: float) -> void:
	_sprite.visible = _safe_left <= 0.0 or fmod(_safe_left, BLINK_TIME * 2.0) < BLINK_TIME
	_sprite.modulate = Color.from_hsv(fmod(_shield_left * RAINBOW_SPEED, 1.0), RAINBOW_SATURATION, 1.5) if _shield_left > 0.0 else Color.WHITE
	if velocity.length_squared() < 1.0:
		_anim = 0.0
	else:
		_anim = fmod(_anim + delta / FRAME_TIME, float(FRAMES))
		if absf(velocity.x) > 1.0:
			_sprite.flip_h = velocity.x < 0.0
	_sprite.frame = int(_anim)


func _draw() -> void:
	if stats == null or health >= stats.max_health:
		return
	draw_rect(Rect2(BAR_POSITION - Vector2.ONE, BAR_SIZE + Vector2.ONE * 2.0), BAR_BACK)
	draw_rect(Rect2(BAR_POSITION, Vector2(roundf(BAR_SIZE.x * health / stats.max_health), BAR_SIZE.y)), BAR_FULL)
