class_name Effects
extends Node2D
## Short-lived visuals: numbers, words, rings and puffs. All drawn by this one node from simple
## lists, so a hundred numbers on screen cost one _draw instead of a hundred Labels.

const DANGER: Color = Color("ff5d5d")
const PARTY: Color = Color("ffe08a")
const HEAL: Color = Color("7ee06a")
const NUMBER: Color = Color("ffffff")
const INK: Color = Color("1d1230")
const FONT: Font = preload("res://assets/fonts/pixel.fnt")
const FONT_SIZE: int = 11

const WORD_TIME: float = 0.9
const NUMBER_TIME: float = 0.45
const RING_TIME: float = 0.45
const PUFF_TIME: float = 0.35
const RISE: float = 22.0
const FLASH_TIME: float = 0.14
const FLASH_COLORS: Array[Color] = [Color(1.0, 0.88, 0.54, 0.8), Color(1.0, 0.48, 0.18, 0.5)]
## More flashes than this at once would only be a white screen.
const MAX_FLASHES: int = 24
const MAX_NUMBERS: int = 18

@export var show_numbers: bool = true

var _words: Array[Word] = []
var _rings: Array[Ring] = []
var _puffs: Array[Puff] = []
var _flashes: Array[Ring] = []
var _number_count: int = 0


class Word:
	var at: Vector2
	var text: String
	var color: Color
	var left: float
	var is_number: bool


class Ring:
	var at: Vector2
	var radius: float
	var color: Color
	var left: float


class Puff:
	var at: Vector2
	var color: Color
	var left: float


## Floating words. A message with several lines is stacked upwards from `at`.
func text(at: Vector2, message: String, color: Color) -> void:
	var lines: PackedStringArray = message.split("\n")
	for i: int in lines.size():
		_add_word(at - Vector2(0.0, (lines.size() - 1 - i) * FONT_SIZE), lines[i], color, WORD_TIME, false)


func last_words(enemy: Enemy) -> void:
	if enemy.data.last_words != "":
		text(enemy.position + Vector2(0.0, -40.0), enemy.data.last_words, PARTY)


func damage_number(at: Vector2, amount: float) -> void:
	if show_numbers and _number_count < MAX_NUMBERS:
		_number_count += 1
		_add_word(at + Vector2(randf_range(-6.0, 6.0), -8.0), str(roundi(amount)), NUMBER, NUMBER_TIME, true)


func ring(at: Vector2, radius: float, color: Color) -> void:
	var r := Ring.new()
	r.at = at
	r.radius = radius
	r.color = color
	r.left = RING_TIME
	_rings.append(r)


## A quick explosion, for notes that blow up.
func flash(at: Vector2, radius: float) -> void:
	if _flashes.size() >= MAX_FLASHES:
		return
	var f := Ring.new()
	f.at = at
	f.radius = radius
	f.left = FLASH_TIME
	_flashes.append(f)


func puff(at: Vector2, color: Color) -> void:
	var p := Puff.new()
	p.at = at
	p.color = color
	p.left = PUFF_TIME
	_puffs.append(p)


func _add_word(at: Vector2, message: String, color: Color, seconds: float, is_number: bool) -> void:
	var w := Word.new()
	w.at = at - Vector2(FONT.get_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x * 0.5, 0.0)
	w.text = message
	w.color = color
	w.left = seconds
	w.is_number = is_number
	_words.append(w)


func _process(delta: float) -> void:
	for i: int in range(_words.size() - 1, -1, -1):
		var w: Word = _words[i]
		w.left -= delta
		w.at.y -= RISE * delta
		if w.left <= 0.0:
			_number_count -= 1 if w.is_number else 0
			_words.remove_at(i)
	for i: int in range(_rings.size() - 1, -1, -1):
		_rings[i].left -= delta
		if _rings[i].left <= 0.0:
			_rings.remove_at(i)
	for i: int in range(_flashes.size() - 1, -1, -1):
		_flashes[i].left -= delta
		if _flashes[i].left <= 0.0:
			_flashes.remove_at(i)
	for i: int in range(_puffs.size() - 1, -1, -1):
		_puffs[i].left -= delta
		if _puffs[i].left <= 0.0:
			_puffs.remove_at(i)
	queue_redraw()


func _draw() -> void:
	for f: Ring in _flashes:
		var part: float = f.left / FLASH_TIME
		draw_circle(f.at, f.radius, FLASH_COLORS[1])
		draw_circle(f.at, f.radius * part * 0.7, FLASH_COLORS[0])
	for p: Puff in _puffs:
		var t: float = 1.0 - p.left / PUFF_TIME
		var size: float = roundf(lerpf(5.0, 1.0, t))
		for k: int in 6:
			var spot: Vector2 = p.at + Vector2.from_angle(k * TAU / 6.0) * lerpf(3.0, 15.0, t)
			draw_rect(Rect2(spot.round(), Vector2(size, size)), p.color)
	for r: Ring in _rings:
		draw_arc(r.at, r.radius * (1.0 - r.left / RING_TIME), 0.0, TAU, 40, r.color, 2.0)
	for w: Word in _words:
		var at: Vector2 = w.at.round()
		draw_string(FONT, at + Vector2.ONE, w.text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, INK)
		draw_string(FONT, at, w.text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, w.color)
