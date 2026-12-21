class_name SnowTrail
extends Node2D
## Deep snow behind Davide's board. Whoever walks through it gets cold and slow.

const STAY: float = 2.4
const FADE: float = 0.6
const RADIUS: float = 15.0
const TICK: float = 0.3
const SLOW_SPEED: float = 0.4
const SNOW: Color = Color("ffffff")
const SHADE: Color = Color("a8dcf5")

var _ctx: RunContext
var _damage: float = 0.0
var _spots: PackedVector2Array = PackedVector2Array()
var _time: float = 0.0
var _tick_left: float = 0.0


func setup(context: RunContext, tick_damage: float) -> void:
	_ctx = context
	_damage = tick_damage


func add_spot(at: Vector2) -> void:
	_spots.append(at.round())
	_time = 0.0
	queue_redraw()


func _physics_process(delta: float) -> void:
	_time += delta
	modulate.a = clampf((STAY - _time) / FADE, 0.0, 1.0)
	_tick_left -= delta
	if _tick_left <= 0.0:
		_tick_left = TICK
		var already_hit: Dictionary[Enemy, bool] = {}
		for spot: Vector2 in _spots:
			_ctx.crowd.slow_near(spot, RADIUS, TICK * 1.5, SLOW_SPEED)
			_ctx.crowd.hit_circle(spot, RADIUS, _damage, 0.0, already_hit)
	if _time >= STAY:
		queue_free()


func _draw() -> void:
	for i: int in _spots.size():
		draw_circle(_spots[i] + Vector2(0.0, 2.0), RADIUS * (0.75 if i % 2 == 0 else 0.6), SHADE)
	for i: int in _spots.size():
		draw_circle(_spots[i], RADIUS * (0.7 if i % 2 == 0 else 0.55), SNOW)
