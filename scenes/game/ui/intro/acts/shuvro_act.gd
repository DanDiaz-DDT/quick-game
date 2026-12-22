class_name ShuvroAct
extends IntroAct
## Shuvro is the main character: spotlight, red carpet, cameras. He likes the game, so he buys it.

const ROW: int = 2
const BANKNOTE: int = 5
const COIN: int = 22
const LIGHT: Color = Color(1.0, 0.95, 0.75, 0.2)
const FLOOR_LIGHT: Color = Color(1.0, 0.95, 0.75, 0.3)
const LAMP: Vector2 = Vector2(0.0, -200.0)
const LIGHT_SIZE: Vector2 = Vector2(46.0, 9.0)
const POINTS: int = 24
const WALK_TIME: float = 1.4
const FLASHES: int = 9
const FLASH_GAP: float = 0.15
const FLASH_TIME: float = 0.12
const FLASH_SIZE: float = 9.0
const FLASH_ROOM: Rect2 = Rect2(-0.9, -120.0, 1.8, 70.0)
const LOOK_AT: float = 1.6
const BUY_AT: float = 2.6
const HEAD_ROOM: float = -136.0
const MONEY: int = 26
const MONEY_SPEED: float = 95.0
const MONEY_SWING: float = 9.0
const SKY: float = 190.0

var _shuvro: Sprite2D
var _money: Array[Sprite2D] = []
var _starts: PackedVector2Array = PackedVector2Array()
var _flash_at: Vector2 = Vector2.ZERO
var _flash_left: float = 0.0
var _rain_time: float = 0.0


func _perform() -> void:
	_shuvro = _add_actor(ROW, -half_width - OFF_STAGE)
	_walk_to(_shuvro, 0.0, WALK_TIME)
	for i: int in FLASHES:
		_after(i * FLASH_GAP, _flash)
	_after(LOOK_AT, _talk.bind("NICE GAME."))
	_after(BUY_AT, _buy)


func _talk(words: String) -> void:
	_say(words, Vector2(0.0, HEAD_ROOM))
	_hop(_shuvro, 5.0, 0.2)


## Someone in the crowd takes a picture.
func _flash() -> void:
	_flash_at = Vector2(randf_range(FLASH_ROOM.position.x, FLASH_ROOM.end.x) * half_width, randf_range(FLASH_ROOM.position.y, FLASH_ROOM.end.y)).round()
	_flash_left = FLASH_TIME
	sound_wanted.emit(&"hit")


func _buy() -> void:
	_talk("I'LL BUY IT.")
	shake_wanted.emit()
	sound_wanted.emit(&"power")
	for i: int in MONEY:
		_starts.append(Vector2(randf_range(-half_width, half_width), -randf_range(0.0, SKY)))
		var piece: Sprite2D = _add_picture(ITEMS, Vector2(0.0, -SKY), ITEM_FRAMES, COIN if i % 3 == 0 else BANKNOTE, 2)
		# Behind him, so nobody misses his face.
		move_child(piece, 0)
		_money.append(piece)


func _process(delta: float) -> void:
	super(delta)
	_flash_left -= delta
	queue_redraw()
	if _money.is_empty():
		return
	_rain_time += delta
	for i: int in _money.size():
		var way: float = _starts[i].y + _rain_time * MONEY_SPEED * (1.0 + (i % 3) * 0.25)
		var fall: float = fmod(way, SKY) if way > 0.0 else 0.0
		_money[i].visible = way > 0.0
		_money[i].position = Vector2(_starts[i].x + sin(_rain_time * 3.0 + i) * MONEY_SWING, fall - SKY).round()


## The spotlight follows him everywhere.
func _draw() -> void:
	var x: float = roundf(_shuvro.position.x)
	draw_colored_polygon(PackedVector2Array([LAMP + Vector2(-4.0, 0.0), LAMP + Vector2(4.0, 0.0), Vector2(x + LIGHT_SIZE.x, 0.0), Vector2(x - LIGHT_SIZE.x, 0.0)]), LIGHT)
	var pool := PackedVector2Array()
	for i: int in POINTS:
		pool.append(Vector2(x, 0.0) + Vector2.from_angle(TAU * i / POINTS) * LIGHT_SIZE)
	draw_colored_polygon(pool, FLOOR_LIGHT)
	if _flash_left > 0.0:
		draw_rect(Rect2(_flash_at - Vector2(FLASH_SIZE, 1.0), Vector2(FLASH_SIZE * 2.0, 2.0)), Color.WHITE)
		draw_rect(Rect2(_flash_at - Vector2(1.0, FLASH_SIZE), Vector2(2.0, FLASH_SIZE * 2.0)), Color.WHITE)
		draw_rect(Rect2(_flash_at - Vector2(4.0, 4.0), Vector2(8.0, 8.0)), Color.WHITE)
