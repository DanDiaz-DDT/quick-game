class_name DangerCircle
extends Node2D
## A red circle on the ground that fills up like a clock and then explodes.

const FILL: Color = Color(1.0, 0.36, 0.36, 0.25)
const PIE: Color = Color(1.0, 0.36, 0.36, 0.4)
const EDGE: Color = Color(1.0, 0.36, 0.36, 0.9)
const BOOM: Color = Color("ffe08a")
const SQUASH: float = 0.7
const POINTS: int = 28

var _ctx: RunContext
var _radius: float = 20.0
var _time: float = 1.0
var _left: float = 1.0
var _damage: float = 0.0


func setup(context: RunContext, radius: float, seconds: float, circle_damage: float) -> void:
	_ctx = context
	_radius = radius
	_time = seconds
	_left = seconds
	_damage = circle_damage


func _physics_process(delta: float) -> void:
	_left -= delta
	queue_redraw()
	if _left > 0.0:
		return
	var away: Vector2 = _ctx.leo.position - position
	away.y /= SQUASH
	if away.length() < _radius:
		_ctx.leo.take_damage(_damage)
	_ctx.effects.ring(position, _radius, BOOM)
	_ctx.effects.puff(position, BOOM)
	_ctx.sounds.play(&"boom")
	queue_free()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, SQUASH))
	draw_circle(Vector2.ZERO, _radius, FILL)
	var pie := PackedVector2Array([Vector2.ZERO])
	# Never quite a full turn: a closed pie has the same point twice and can't be drawn.
	var angle: float = TAU * clampf(1.0 - _left / _time, 0.0, 0.97)
	for i: int in POINTS + 1:
		pie.append(Vector2.from_angle(-PI * 0.5 + angle * i / POINTS) * _radius)
	if angle > 0.1:
		draw_colored_polygon(pie, PIE)
	draw_arc(Vector2.ZERO, _radius, 0.0, TAU, POINTS, EDGE, 2.0)
