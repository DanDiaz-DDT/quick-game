class_name SpatialGrid
extends RefCounted
## Sorts positions into square cells, so "who is near here?" only looks at a few cells
## instead of at every enemy. Rebuilt every physics tick; linked lists in two packed arrays,
## so rebuilding allocates nothing.

const CELL: float = 24.0
const SIDE: int = 48
const NONE: int = -1

var _heads: PackedInt32Array = PackedInt32Array()
var _next: PackedInt32Array = PackedInt32Array()
var _origin: Vector2 = Vector2.ZERO


func _init() -> void:
	_heads.resize(SIDE * SIDE)
	_heads.fill(NONE)


func rebuild(positions: PackedVector2Array, center: Vector2) -> void:
	_origin = center - Vector2.ONE * CELL * SIDE * 0.5
	_heads.fill(NONE)
	_next.resize(positions.size())
	for i: int in positions.size():
		var cell: int = _cell_of(positions[i])
		_next[i] = _heads[cell]
		_heads[cell] = i


## Numbers of all positions in the cells touched by the circle. Check the exact distance yourself.
func near(center: Vector2, radius: float) -> PackedInt32Array:
	var found := PackedInt32Array()
	var from: Vector2i = _coords(center - Vector2(radius, radius))
	var to: Vector2i = _coords(center + Vector2(radius, radius))
	for y: int in range(from.y, to.y + 1):
		for x: int in range(from.x, to.x + 1):
			var i: int = _heads[y * SIDE + x]
			while i != NONE:
				found.append(i)
				i = _next[i]
	return found


func _cell_of(point: Vector2) -> int:
	var c: Vector2i = _coords(point)
	return c.y * SIDE + c.x


## Points outside the grid land in the border cells, so nobody is ever lost.
func _coords(point: Vector2) -> Vector2i:
	var local: Vector2 = (point - _origin) / CELL
	return Vector2i(clampi(int(local.x), 0, SIDE - 1), clampi(int(local.y), 0, SIDE - 1))
