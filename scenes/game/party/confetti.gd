class_name Confetti
extends Node2D
## Falling paper bits, all drawn by this one node.

const COLORS: Array[Color] = [Color("ff5da2"), Color("59d0ff"), Color("ffe08a"), Color("7ee06a"), Color("ff9a3c")]
const FALL: Vector2 = Vector2(34.0, 78.0)
const SWAY: float = 14.0
## The first bits fall from at most this far above the screen.
const HEAD_START: float = 160.0
const BIT: Vector2 = Vector2(3.0, 3.0)

@export var count: int = 90
@export var area: Rect2 = Rect2(-330.0, -210.0, 660.0, 480.0)

var _bits: PackedVector2Array = PackedVector2Array()
var _speeds: PackedFloat32Array = PackedFloat32Array()
var _time: float = 0.0


func start() -> void:
	for i: int in count:
		_bits.append(Vector2(randf_range(area.position.x, area.end.x), area.position.y - randf() * HEAD_START))
		_speeds.append(randf_range(FALL.x, FALL.y))


func _process(delta: float) -> void:
	_time += delta
	for i: int in _bits.size():
		_bits[i].y += _speeds[i] * delta
		if _bits[i].y > area.end.y:
			_bits[i] = Vector2(randf_range(area.position.x, area.end.x), area.position.y)
	queue_redraw()


func _draw() -> void:
	for i: int in _bits.size():
		var sway: float = sin(_time * 2.0 + i) * SWAY
		draw_rect(Rect2((_bits[i] + Vector2(sway, 0.0)).round(), BIT), COLORS[i % COLORS.size()])
