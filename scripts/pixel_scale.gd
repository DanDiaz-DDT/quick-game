class_name PixelScale
extends RefCounted
## Fills any screen with square pixels. Godot's integer scaling alone leaves black bars, because it
## enlarges a fixed picture by 3x or 5x. Here the picture itself gets a bit wider or taller first.

## The smallest area that must always be visible (the size the game is designed for).
const DESIGN_SIZE: Vector2i = Vector2i(216, 312)


## Picture size in game pixels for a window of this size in screen pixels.
static func picture_size(window_size: Vector2i) -> Vector2i:
	var scale: int = mini(floori(float(window_size.x) / DESIGN_SIZE.x), floori(float(window_size.y) / DESIGN_SIZE.y))
	if scale < 1:
		return DESIGN_SIZE
	return Vector2i(floori(float(window_size.x) / scale), floori(float(window_size.y) / scale))


static func fit(window: Window) -> void:
	var wanted: Vector2i = picture_size(window.size)
	if window.content_scale_size != wanted:
		window.content_scale_size = wanted
