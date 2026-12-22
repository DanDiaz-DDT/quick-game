class_name MenuWalker
extends Sprite2D
## A pigeon or a cinnamon bun that walks across the title screen, again and again.

const FRAME_TIME: float = 0.15
const FRAMES_PER_ROW: int = 4

@export var speed: float = 26.0
@export var half_width: float = 340.0

var _time: float = 0.0
var _first_frame: int = 0


func _ready() -> void:
	_first_frame = frame
	flip_h = speed < 0.0


func _process(delta: float) -> void:
	_time += delta
	frame = _first_frame + int(_time / FRAME_TIME) % FRAMES_PER_ROW
	position.x = wrapf(position.x + speed * delta, -half_width, half_width)
