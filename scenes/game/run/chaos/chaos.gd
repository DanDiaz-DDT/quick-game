class_name Chaos
extends Node
## Makes the run sillier over time: pigeon rain, stampedes, giants, big words, a disco
## floor, and applause when Leo has popped a lot of them.

signal word_wanted(word: String)

const RAIN_COUNT: int = 28
## The rain falls in this many circles.
const RAIN_CIRCLES: int = 2
const RAIN_CIRCLE_GAP: float = 26.0
const STAMPEDE_SIZE: Vector2i = Vector2i(5, 8)
const STAMPEDE_GAP: float = 19.0
const STAMPEDE_DISTANCE: float = 170.0
const STAMPEDE_TIME: float = 5.0
const MILESTONES: Array[int] = [100, 250, 500, 1000, 2000, 3000, 4000, 5000, 7500, 10000, 15000]
const RAIN_DISTANCE: float = 150.0

@export var first_event: float = 40.0
## Seconds between events at the start and at the end of the run.
@export var slow_gap: float = 20.0
@export var fast_gap: float = 7.0
## Time at which everything is at its most insane.
@export var full_time: float = 540.0
@export var disco_from: float = 240.0
## Pigeons from the start, fika later.
@export var themes: Array[ChaosTheme] = []
@export var silly_words: PackedStringArray = PackedStringArray()
@export var stampede_words: PackedStringArray = PackedStringArray()
@export var milestone_words: PackedStringArray = PackedStringArray()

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
	var theme: ChaosTheme = pick_theme(time)
	var roll: float = randf()
	if roll < 0.35:
		_rain(theme, health_scale)
	elif roll < 0.65:
		_stampede(theme, health_scale)
	elif roll < 0.7 + 0.25 * intensity(time):
		_giant(theme, health_scale)
	else:
		_say(silly_words)


## One of the groups that have already arrived by this time.
func pick_theme(time: float) -> ChaosTheme:
	return themes.filter(func(theme: ChaosTheme) -> bool: return theme.start_time <= time).pick_random()


## Tells the player now and then how many are already gone.
func count_kill(kills: int) -> void:
	if MILESTONES.has(kills) and not milestone_words.is_empty():
		word_wanted.emit("%d! %s" % [kills, milestone_words[randi() % milestone_words.size()]])


func _rain(theme: ChaosTheme, health_scale: float) -> void:
	_say(theme.rain_words)
	for i: int in RAIN_COUNT:
		var distance: float = RAIN_DISTANCE + (i % RAIN_CIRCLES) * RAIN_CIRCLE_GAP
		var at: Vector2 = _ctx.leo.position + Vector2.from_angle(TAU * i / RAIN_COUNT) * distance
		_ctx.crowd.spawn(theme.rain, at, health_scale)
		_ctx.effects.puff(at, theme.rain.puff_color)


## A whole block of fast ones comes running from one side.
func _stampede(theme: ChaosTheme, health_scale: float) -> void:
	_say(stampede_words)
	var side: float = 1.0 if randf() < 0.5 else -1.0
	for column: int in STAMPEDE_SIZE.x:
		for line: int in STAMPEDE_SIZE.y:
			var spot := Vector2(side * (STAMPEDE_DISTANCE + column * STAMPEDE_GAP), (line - STAMPEDE_SIZE.y * 0.5) * STAMPEDE_GAP)
			_ctx.crowd.spawn(theme.runner, _ctx.leo.position + spot, health_scale).boost(STAMPEDE_TIME)


func _giant(theme: ChaosTheme, health_scale: float) -> void:
	_say(theme.giant_words)
	var side: float = 1.0 if randf() < 0.5 else -1.0
	var giant: EnemyData = theme.giants.pick_random()
	_ctx.crowd.spawn(giant, _ctx.leo.position + Vector2(side * RAIN_DISTANCE, -30.0), health_scale)


func _say(words: PackedStringArray) -> void:
	if not words.is_empty():
		word_wanted.emit(words[randi() % words.size()])
