class_name PiazzaFloor
extends Sprite2D
## An endless stone floor: one repeating picture that jumps along with Leo in whole tiles,
## so you never see it move. Late in the run it slowly turns into a disco floor.

const TILE: Vector2 = Vector2(112.0, 128.0)
const COVER: Vector2 = Vector2(1344.0, 1024.0)
const HUE_SPEED: float = 0.07
const DISCO_SATURATION: float = 0.55
const FADE: float = 0.8

## 0 = normal stone, 1 = full disco.
var disco: float = 0.0

var _shown_disco: float = 0.0
var _hue: float = 0.0


func _ready() -> void:
	region_enabled = true
	region_rect = Rect2(Vector2.ZERO, COVER)


func follow(point: Vector2) -> void:
	position = point.snapped(TILE)


func _process(delta: float) -> void:
	_shown_disco = move_toward(_shown_disco, disco, FADE * delta)
	_hue = fmod(_hue + HUE_SPEED * delta, 1.0)
	modulate = Color.WHITE.lerp(Color.from_hsv(_hue, DISCO_SATURATION, 1.25), _shown_disco)
