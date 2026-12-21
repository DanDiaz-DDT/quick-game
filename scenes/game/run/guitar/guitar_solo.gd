class_name GuitarSolo
extends Node
## Every few seconds Leo gets carried away: notes fly out in spirals in every direction.

const WORDS: Array[String] = ["SOLO!!", "ASSOLO!", "WHEEDLY WHEEE!", "ENCORE!"]

@export var rest_time: float = 7.0
@export_range(0.5, 1.0) var rest_per_level: float = 0.9
@export var play_time: float = 1.3
@export var note_gap: float = 0.085
## The spiral turns by this many radians per note.
@export var turn: float = 0.33

var _ctx: RunContext
var _guitar: Guitar
var _rest_left: float = 2.0
var _play_left: float = 0.0
var _note_wait: float = 0.0
var _angle: float = 0.0
var _count: int = 0


func setup(context: RunContext, guitar: Guitar) -> void:
	_ctx = context
	_guitar = guitar


func _physics_process(delta: float) -> void:
	var level: float = _ctx.stats.solo_level
	if level <= 0.0:
		return
	if _play_left <= 0.0:
		_rest_left -= delta * _ctx.tempo
		if _rest_left <= 0.0:
			_rest_left = rest_time * pow(rest_per_level, level - 1.0)
			_play_left = play_time
			_ctx.effects.text(_ctx.leo.position + Vector2(0.0, -56.0), WORDS.pick_random(), Effects.PARTY)
			_ctx.sounds.play(&"power")
		return
	_play_left -= delta
	_note_wait -= delta
	if _note_wait <= 0.0:
		_note_wait = note_gap
		_angle += turn
		_count += 1
		var arms: int = 1 + int(level)
		for arm: int in arms:
			_guitar.play_note(Vector2.from_angle(_angle + TAU * arm / arms), _count + arm)
