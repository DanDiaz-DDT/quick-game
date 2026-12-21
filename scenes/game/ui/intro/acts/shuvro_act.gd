class_name ShuvroAct
extends IntroAct
## One minute to midnight. The group project is due, and Shuvro would like to have a word.

const ROW: int = 2
const PAPER: int = 5
const PAPERS: int = 16
const PAPER_SPEED: float = 95.0
const PAPER_SWING: float = 9.0
const SKY: float = 190.0
const TIMES: Array[String] = ["23:56", "23:57", "23:58", "23:59"]
const FIRST_TICK: float = 0.3
const TICK: float = 0.35
const CLOCK_SIZE: int = 33
const CLOCK_PLACE: Vector2 = Vector2(0.0, -96.0)
const CLOCK_TOP: Vector2 = Vector2(0.0, -146.0)
const DROP_TIME: float = 0.3
const LATE_COLOR: Color = Color("ff5d5d")
const BLINK: float = 0.36
const TALK: Vector2 = Vector2(0.0, -8.0)

var _clock: Label
var _papers: Array[Sprite2D] = []
var _starts: PackedVector2Array = PackedVector2Array()
var _is_late: bool = false


func _perform() -> void:
	_clock = _add_text(TIMES[0], GOLD, CLOCK_SIZE)
	_clock.z_index = 1
	_place(_clock, CLOCK_PLACE)
	for i: int in TIMES.size():
		_after(FIRST_TICK + i * TICK, _show_time.bind(TIMES[i]))
	_after(FIRST_TICK + TIMES.size() * TICK, _arrive)


func _show_time(time: String) -> void:
	_clock.text = time
	var y: float = _clock.position.y
	_clock.position.y = y - 3.0
	create_tween().tween_property(_clock, ^"position:y", y, 0.1)
	sound_wanted.emit(&"hit")


func _arrive() -> void:
	_is_late = true
	_clock.text = "LATE!"
	_clock.add_theme_color_override(&"font_color", LATE_COLOR)
	_place(_clock, CLOCK_TOP)
	for i: int in PAPERS:
		_starts.append(Vector2(randf_range(-half_width, half_width), randf_range(0.0, SKY)))
		_papers.append(_add_picture(ITEMS, Vector2(0.0, -SKY), ITEM_FRAMES, PAPER, 2))
	var shuvro: Sprite2D = _add_actor(ROW, 0.0)
	shuvro.position.y = -SKY
	var tween: Tween = create_tween()
	tween.tween_property(shuvro, ^"position:y", 0.0, DROP_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(func() -> void:
		shake_wanted.emit()
		sound_wanted.emit(&"boom"))
	_after(DROP_TIME + 0.4, func() -> void:
		_say("WHERE IS YOUR PART?", TALK)
		_hop(shuvro, 6.0, 0.2))


func _animate() -> void:
	if not _is_late:
		return
	_clock.visible = fmod(_time, BLINK) > BLINK * 0.3
	for i: int in _papers.size():
		var fall: float = fmod(_starts[i].y + _time * PAPER_SPEED * (1.0 + (i % 3) * 0.25), SKY)
		_papers[i].position = Vector2(_starts[i].x + sin(_time * 3.0 + i) * PAPER_SWING, fall - SKY).round()
