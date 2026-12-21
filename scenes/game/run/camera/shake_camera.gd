class_name ShakeCamera
extends Camera2D
## Follows Leo (it is his child) and shakes. The shake uses the square of "trauma",
## so small hits are subtle and big ones are strong.

@export var max_offset: float = 9.0
@export var decay: float = 1.7

var _trauma: float = 0.0


func shake(amount: float) -> void:
	_trauma = minf(_trauma + amount, 1.0)


func _process(delta: float) -> void:
	_trauma = maxf(_trauma - decay * delta, 0.0)
	var strength: float = _trauma * _trauma * max_offset
	offset = Vector2(randf_range(-strength, strength), randf_range(-strength, strength)).round()
