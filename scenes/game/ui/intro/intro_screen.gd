class_name IntroScreen
extends CanvasLayer
## Everyone's entrance. The game stands still, a stage slides in and the character does a little
## act. Friends and bosses wait in a queue, so two entrances never overlap. A tap skips.

signal finished(is_boss: bool)
signal sound_wanted(sound: StringName)

const SLIDE_IN: float = 0.3
const SLIDE_OUT: float = 0.18
const FLOOR_Y: float = 168.0
## A tap skips the rest after this long.
const FRIEND_SKIP_AFTER: float = 0.45
const BOSS_SKIP_AFTER: float = 0.8
const FRIEND_COLOR: Color = Color("59d0ff")
const BOSS_COLOR: Color = Color("ff5d5d")
const SHAKE_TIME: float = 0.3
const SHAKE_SIZE: float = 5.0

var _waiting: Array[Entrance] = []
var _current: Entrance
var _act: IntroAct
var _tween: Tween
var _shown_for: float = 0.0
var _shake_left: float = 0.0

@onready var _strip: Control = %Strip
@onready var _edge: ColorRect = %Edge
@onready var _stage: Control = %Stage
@onready var _wall: ColorRect = %Wall
@onready var _ground: ColorRect = %Ground
@onready var _tag: Label = %Tag
@onready var _name: Label = %Name
@onready var _line: Label = %Line


func _ready() -> void:
	hide()
	# The background catches taps, so they skip the entrance instead of moving Leo.
	(%Dim as Control).gui_input.connect(_skip_on)


func add_friend(friend: FriendData) -> void:
	_waiting.append(Entrance.of_friend(friend))


func add_boss(encounter: BossEncounter) -> void:
	_waiting.append(Entrance.of_boss(encounter))


func has_next() -> bool:
	return not _waiting.is_empty()


## Shows the next one in the queue. Returns true when it's a boss.
func play_next() -> bool:
	_current = _waiting.pop_front()
	_act = _current.act.instantiate()
	_dress_stage()
	_shown_for = 0.0
	_shake_left = 0.0
	show()
	var width: float = _strip.get_viewport_rect().size.x
	_act.position = Vector2(roundf(width * 0.5), FLOOR_Y)
	_act.sound_wanted.connect(sound_wanted.emit)
	_act.shake_wanted.connect(func() -> void: _shake_left = SHAKE_TIME)
	_stage.add_child(_act)
	_act.play(width)
	_strip.position.x = -width
	_tween = create_tween()
	_tween.tween_property(_strip, ^"position:x", 0.0, SLIDE_IN).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(_act.seconds)
	_tween.tween_property(_strip, ^"position:x", width, SLIDE_OUT)
	_tween.tween_callback(close)
	return _current.is_boss


func close() -> void:
	if not visible:
		return
	_tween.kill()
	_act.queue_free()
	hide()
	finished.emit(_current.is_boss)


func _dress_stage() -> void:
	_edge.color = BOSS_COLOR if _current.is_boss else FRIEND_COLOR
	_tag.text = "BOSS!" if _current.is_boss else "NEW FRIEND!"
	_tag.add_theme_color_override(&"font_color", _edge.color)
	_name.text = _current.title
	_name.add_theme_font_size_override(&"font_size", Hud.fitting_size(_name, _current.title))
	_line.text = _current.line
	_wall.color = _act.wall
	_ground.color = _act.ground


func _process(delta: float) -> void:
	if not visible:
		return
	_shown_for += delta
	_shake_left = maxf(_shake_left - delta, 0.0)
	var size: float = SHAKE_SIZE * _shake_left / SHAKE_TIME
	_act.position.y = FLOOR_Y + roundf(randf_range(-size, size))


func _unhandled_input(event: InputEvent) -> void:
	_skip_on(event)


func _skip_on(event: InputEvent) -> void:
	if not visible or not event.is_pressed() or event.is_echo():
		return
	get_viewport().set_input_as_handled()
	if _shown_for > (BOSS_SKIP_AFTER if _current.is_boss else FRIEND_SKIP_AFTER):
		close()
