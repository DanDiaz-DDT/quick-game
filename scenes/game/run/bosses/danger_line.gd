class_name DangerLine
extends Node2D
## Red strip that shows where a charge will go.

const COLOR: Color = Color(1.0, 0.36, 0.36, 0.28)
const EDGE: Color = Color(1.0, 0.36, 0.36, 0.8)

var _along: Vector2 = Vector2.ZERO
var _half_width: float = 10.0
var _time: float = 1.0
var _left: float = 1.0


func setup(along: Vector2, half_width: float, seconds: float) -> void:
	_along = along
	_half_width = half_width
	_time = seconds
	_left = seconds


func _physics_process(delta: float) -> void:
	_left -= delta
	queue_redraw()
	if _left <= 0.0:
		queue_free()


func _draw() -> void:
	var side: Vector2 = _along.normalized().orthogonal() * _half_width
	var filled: Vector2 = _along * (1.0 - _left / _time)
	draw_colored_polygon(PackedVector2Array([side, side + _along, -side + _along, -side]), COLOR)
	if filled.length_squared() > 1.0:
		draw_colored_polygon(PackedVector2Array([side, side + filled, -side + filled, -side]), COLOR)
	draw_line(side, side + _along, EDGE, 1.0)
	draw_line(-side, -side + _along, EDGE, 1.0)
