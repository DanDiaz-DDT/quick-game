class_name Chaos
extends Node
## Makes the run sillier over time: big words, giant food, tortellini rain, a disco floor.

signal word_wanted(word: String)

const RAIN_COUNT: int = 16
const RAIN_DISTANCE: float = 150.0

@export var first_event: float = 95.0
## Seconds between events at the start and at the end of the run.
@export var slow_gap: float = 34.0
@export var fast_gap: float = 13.0
## Time at which everything is at its most insane.
@export var full_time: float = 540.0
@export var disco_from: float = 240.0
@export var tortellino: EnemyData
@export var giants: Array[EnemyData] = []
@export var rain_words: PackedStringArray = PackedStringArray()
@export var giant_words: PackedStringArray = PackedStringArray()
@export var silly_words: PackedStringArray = PackedStringArray()

var _ctx: RunContext
var _left: float = 0.0


func setup(context: RunContext, start_time: float) -> void:
	_ctx = context
	_left = maxf(first_event - start_time, slow_gap * 0.5)


func intensity(time: float) -> float:
	return clampf(time / full_time, 0.0, 1.0)


func disco(time: float) -> float:
	return clampf((time - disco_from) / (full_time - disco_from), 0.0, 1.0)


## Called by Run every tick with the run time. Nothing happens while a boss is on stage.
func advance(delta: float, time: float, health_scale: float, boss_here: bool) -> void:
	_left -= delta
	if _left > 0.0 or boss_here:
		return
	_left = lerpf(slow_gap, fast_gap, intensity(time))
	var roll: float = randf()
	if roll < 0.4:
		_rain(health_scale)
	elif roll < 0.4 + 0.45 * intensity(time) + 0.1:
		_giant(health_scale)
	else:
		_say(silly_words)


func _rain(health_scale: float) -> void:
	_say(rain_words)
	for i: int in RAIN_COUNT:
		var at: Vector2 = _ctx.leo.position + Vector2.from_angle(TAU * i / RAIN_COUNT) * RAIN_DISTANCE
		_ctx.crowd.spawn(tortellino, at, health_scale)
		_ctx.effects.puff(at, tortellino.puff_color)


func _giant(health_scale: float) -> void:
	_say(giant_words)
	var side: float = 1.0 if randf() < 0.5 else -1.0
	var giant: EnemyData = giants.pick_random()
	_ctx.crowd.spawn(giant, _ctx.leo.position + Vector2(side * RAIN_DISTANCE, -30.0), health_scale)


func _say(words: PackedStringArray) -> void:
	if not words.is_empty():
		word_wanted.emit(words[randi() % words.size()])
