class_name BossPointers
extends Control
## Big arrows at the edge of the screen that show the way to every boss who is out of sight.

const COLOR: Color = Color("ff3b4e")
const OUTLINE: Color = Color("1d1230")
const NAME_COLOR: Color = Color("ffe08a")
## Points to the right; drawn around its middle.
const ARROW: PackedVector2Array = [Vector2(14, 0), Vector2(-1, -13), Vector2(-1, -5), Vector2(-13, -5), Vector2(-13, 5), Vector2(-1, 5), Vector2(-1, 13)]
const ARROW_REACH: float = 15.0
const PULSE_SPEED: float = 7.0
const PULSE_SIZE: float = 2.5
const FONT_SIZE: int = 11
## Space between two arrows that would cover each other.
const SPACING: float = 38.0
## Room for the health bar at the top, and a little on the other sides.
const TOP: float = 82.0
const SIDE: float = 18.0
const BOTTOM: float = 32.0
## A boss counts as visible when his middle is at least this far inside the screen.
const INSIDE: float = 4.0

var _crowd: Crowd
var _map: Control
var _time: float = 0.0
var _was_empty: bool = true


func setup(crowd: Crowd, map: Control) -> void:
	_crowd = crowd
	_map = map


func _process(delta: float) -> void:
	_time += delta
	var is_empty: bool = _crowd == null or hidden_bosses().is_empty()
	if not is_empty or not _was_empty:
		queue_redraw()
	_was_empty = is_empty


func hidden_bosses() -> Array[Enemy]:
	var seen: Rect2 = get_viewport_rect().grow(-INSIDE)
	return _crowd.bosses().filter(func(boss: Enemy) -> bool: return not seen.has_point(_on_screen(boss)))


## Where the arrow goes for something at [param target] (in screen pixels, outside the screen).
func arrow_place(target: Vector2) -> Vector2:
	var area: Vector2 = get_viewport_rect().size
	var place: Vector2 = target.clamp(Vector2(SIDE, TOP), area - Vector2(SIDE, BOTTOM))
	# Not on top of the minimap.
	var map_area: Rect2 = _map.get_global_rect().grow(ARROW_REACH)
	if map_area.has_point(place):
		if target.y < 0.0:
			place.x = map_area.position.x
		else:
			place.y = map_area.end.y
	return place


func _on_screen(boss: Enemy) -> Vector2:
	return get_viewport().get_canvas_transform() * boss.center()


func _draw() -> void:
	if _crowd == null:
		return
	var used: Array[Vector2] = []
	for boss: Enemy in hidden_bosses():
		var target: Vector2 = _on_screen(boss)
		var place: Vector2 = arrow_place(target)
		var is_beside: bool = target.x < 0.0 or target.x > size.x
		for other: Vector2 in used:
			if place.distance_to(other) < SPACING:
				place = other + (Vector2.DOWN if is_beside else Vector2.LEFT) * SPACING
		used.append(place)
		_draw_arrow(place, target, boss.data.display_name)


func _draw_arrow(place: Vector2, target: Vector2, boss_name: String) -> void:
	var direction: Vector2 = (target - place).normalized()
	var middle: Vector2 = (place + direction * sin(_time * PULSE_SPEED) * PULSE_SIZE).round()
	var shape: PackedVector2Array = Transform2D(direction.angle(), middle) * ARROW
	for shift: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT, Vector2(1, 2)]:
		draw_colored_polygon(Transform2D(0.0, shift) * shape, OUTLINE)
	draw_colored_polygon(shape, COLOR)
	var font: Font = get_theme_default_font()
	var width: float = font.get_string_size(boss_name, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
	var under: float = -ARROW_REACH - 3.0 if direction.y > 0.7 else ARROW_REACH + 11.0
	var at := Vector2(clampf(place.x - width * 0.5, 3.0, size.x - width - 3.0), place.y + under).round()
	draw_string(font, at + Vector2.ONE, boss_name, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, OUTLINE)
	draw_string(font, at, boss_name, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, NAME_COLOR)
