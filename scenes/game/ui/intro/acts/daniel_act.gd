class_name DanielAct
extends IntroAct
## Daniel types himself into the game. It works on his machine.

const ROW: int = 3
const CODE: Array[String] = ["> boss = Daniel.new()", "> boss.health = 9999", "> leo.luck = 0", "> run()"]
const CODE_COLOR: Color = Color("59ffc4")
const CODE_PLACE: Vector2 = Vector2(-96.0, -158.0)
const CODE_LINE: float = 13.0
const FIRST_LINE: float = 0.25
const LETTER_TIME: float = 0.022
const LINE_PAUSE: float = 0.1
const GLITCH_TIME: float = 0.7
const GLITCH_SIZE: float = 14.0
const GLITCH_COLORS: Array[Color] = [Color(1.0, 0.2, 0.55, 0.65), Color(0.2, 0.9, 1.0, 0.65)]
const HEAD_ROOM: float = -146.0
## Bleeped, because the page is public.
const CATCHPHRASE: String = "ARE YOU F@#%ING\nR@#%&*ED, MAN?"
const CATCHPHRASE_WAIT: float = 1.2

var _lines: Array[Label] = []
var _daniel: Sprite2D
var _ghosts: Array[Sprite2D] = []
var _glitching: bool = false


func _perform() -> void:
	var start: float = FIRST_LINE
	for i: int in CODE.size():
		var line: Label = _add_text(CODE[i], CODE_COLOR, Effects.FONT_SIZE)
		line.position = CODE_PLACE + Vector2(0.0, i * CODE_LINE)
		line.visible_characters = 0
		_lines.append(line)
		_after(start, _type.bind(line))
		start += CODE[i].length() * LETTER_TIME + LINE_PAUSE
	_after(start + LINE_PAUSE, _appear)


func _type(line: Label) -> void:
	sound_wanted.emit(&"hit")
	create_tween().tween_property(line, ^"visible_characters", line.text.length(), line.text.length() * LETTER_TIME)


func _appear() -> void:
	for color: Color in GLITCH_COLORS:
		var ghost: Sprite2D = _add_actor(ROW, 0.0)
		ghost.modulate = color
		_ghosts.append(ghost)
	_daniel = _add_actor(ROW, 0.0)
	_glitching = true
	shake_wanted.emit()
	sound_wanted.emit(&"boom")
	_after(GLITCH_TIME, _settle)


func _settle() -> void:
	_glitching = false
	for ghost: Sprite2D in _ghosts:
		ghost.hide()
	for line: Label in _lines:
		line.hide()
	_daniel.position.x = 0.0
	_daniel.show()
	_say("IT WORKS ON MY MACHINE.", Vector2(0.0, HEAD_ROOM))
	_hop(_daniel, 6.0, 0.2)
	sound_wanted.emit(&"stamp")
	_after(CATCHPHRASE_WAIT, _ask)


func _ask() -> void:
	_say(CATCHPHRASE, Vector2(0.0, HEAD_ROOM))
	_bubble.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hop(_daniel, 6.0, 0.2)
	shake_wanted.emit()
	sound_wanted.emit(&"stamp")


func _animate() -> void:
	if not _glitching:
		return
	_daniel.visible = randf() > 0.25
	_daniel.position.x = roundf(randf_range(-0.3, 0.3) * GLITCH_SIZE)
	for ghost: Sprite2D in _ghosts:
		ghost.position = (Vector2(randf_range(-1.0, 1.0), randf_range(-0.3, 0.3)) * GLITCH_SIZE).round()
