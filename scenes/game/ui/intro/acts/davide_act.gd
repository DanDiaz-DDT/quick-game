class_name DavideAct
extends IntroAct
## Davide comes down the mountain. In Bologna. On a snowboard.

const BOARD: Texture2D = preload("res://assets/sprites/snowboard_big.png")
const ROW: int = 3
const BOARD_PLACE: Vector2 = Vector2(0.0, -2.0)
const RIDE_TIME: float = 0.75
const SLOPE: float = 84.0
const JUMP_HEIGHT: float = 34.0
const JUMP_TIME: float = 0.7
## Turning around is flipping the picture: left, right, left, right.
const TURNS: int = 6
const TALK: Vector2 = Vector2(0.0, -140.0)
const FLAKES: int = 46
const FLAKE_SPEED: float = 46.0
const FLAKE_DRIFT: float = 10.0
const FLAKE_SIZE: Vector2 = Vector2(2.0, 2.0)
const SKY: float = 170.0
const SPRAY: int = 26
const SPRAY_TIME: float = 0.7
const SPRAY_GRAVITY: float = 260.0
const SPRAY_SIZE: Vector2 = Vector2(4.0, 4.0)
const SNOW: Color = Color("ffffff")
const MOUNTAIN: Color = Color("9cc4e8")
## Middle, height and half width of each mountain.
const PEAKS: Array[Vector3] = [Vector3(-70, 110, 90), Vector3(62, 84, 70), Vector3(0, 60, 80)]
## The upper part of a mountain is white.
const SNOW_LINE: float = 0.3

var _davide: Sprite2D
var _spray_at: Vector2 = Vector2.ZERO
var _spray_since: float = -SPRAY_TIME
var _spray: PackedVector2Array = PackedVector2Array()
var _flakes: PackedVector2Array = PackedVector2Array()


func _perform() -> void:
	for i: int in FLAKES:
		_flakes.append(Vector2(randf_range(-half_width, half_width), randf_range(0.0, SKY)))
	_davide = _add_actor(ROW, -half_width - OFF_STAGE)
	_davide.position.y = -SLOPE
	var board := Sprite2D.new()
	board.texture = BOARD
	board.position = BOARD_PLACE
	_davide.add_child(board)
	sound_wanted.emit(&"snow")
	var ride: Tween = create_tween().set_parallel()
	ride.tween_property(_davide, ^"position:x", 0.0, RIDE_TIME)
	ride.tween_property(_davide, ^"position:y", 0.0, RIDE_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	ride.chain().tween_callback(_jump)


func _jump() -> void:
	_splash()
	_hop(_davide, JUMP_HEIGHT, JUMP_TIME)
	var tween: Tween = create_tween()
	for i: int in TURNS:
		tween.tween_interval(JUMP_TIME / TURNS)
		tween.tween_callback(func() -> void: _davide.flip_h = not _davide.flip_h)
	_after(JUMP_TIME, func() -> void:
		_splash()
		shake_wanted.emit()
		sound_wanted.emit(&"boom")
		_say("NEVE FRESCA!", TALK))


func _splash() -> void:
	_spray_at = _davide.position
	_spray_since = _time
	_spray.clear()
	for i: int in SPRAY:
		_spray.append(Vector2(randf_range(-110.0, 110.0), randf_range(-150.0, -40.0)))
	sound_wanted.emit(&"snow")


func _animate() -> void:
	queue_redraw()


func _draw() -> void:
	for peak: Vector3 in PEAKS:
		_draw_mountain(peak.x, -peak.y, peak.z, 0.0, MOUNTAIN)
		_draw_mountain(peak.x, -peak.y, peak.z * SNOW_LINE, -peak.y * (1.0 - SNOW_LINE), SNOW)
	for i: int in _flakes.size():
		var fall: float = fmod(_flakes[i].y + _time * FLAKE_SPEED * (1.0 + (i % 3) * 0.4), SKY)
		draw_rect(Rect2(Vector2(_flakes[i].x + sin(_time + i) * FLAKE_DRIFT, fall - SKY).round(), FLAKE_SIZE), SNOW)
	var age: float = _time - _spray_since
	if age < SPRAY_TIME:
		for speed: Vector2 in _spray:
			var at: Vector2 = _spray_at + speed * age + Vector2(0.0, SPRAY_GRAVITY * age * age)
			draw_rect(Rect2(at.round(), SPRAY_SIZE), SNOW)


func _draw_mountain(x: float, top: float, half: float, bottom: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(x - half, bottom), Vector2(x, top), Vector2(x + half, bottom)]), color)
