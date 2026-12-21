class_name Guitar
extends Node2D
## Leo's guitar. Shoots notes at the nearest enemies by itself and, once unlocked, sound waves.

const WAVE_SCENE: PackedScene = preload("res://scenes/game/run/guitar/sound_wave.tscn")
const NOTE_SOUNDS: Array[StringName] = [&"note_1", &"note_2", &"note_3"]
const NOTE_COLORS: int = 3
## Extra notes for the same enemy fan out by this angle.
const FAN_ANGLE: float = 0.16
const RETRY_TIME: float = 0.1

var _ctx: RunContext
var _note_left: float = 0.4
var _wave_left: float = 1.0
var _strum: int = 0


func setup(context: RunContext) -> void:
	_ctx = context


func _physics_process(delta: float) -> void:
	_note_left -= delta
	if _note_left <= 0.0:
		_note_left = _ctx.stats.fire_interval if _play_notes() else RETRY_TIME
	if _ctx.stats.wave_level > 0.0:
		_wave_left -= delta
		if _wave_left <= 0.0:
			_wave_left = _ctx.stats.wave_interval
			_play_wave()


## Returns false when nobody is in range.
func _play_notes() -> bool:
	var count: int = int(_ctx.stats.note_count)
	var targets: Array[Enemy] = _ctx.crowd.nearest(global_position, count, _ctx.stats.note_range)
	if targets.is_empty():
		return false
	# Every second strum starts with a boss, or the crowd would shield it forever.
	if _strum % 2 == 0:
		for boss: Enemy in _ctx.crowd.bosses():
			if boss.center().distance_to(global_position) < _ctx.stats.note_range:
				targets[0] = boss
	for i: int in count:
		var target: Enemy = targets[i % targets.size()]
		var lap: int = floori(float(i) / targets.size())
		var side: float = ceilf(lap * 0.5) * (1.0 if lap % 2 == 0 else -1.0)
		var aim: Vector2 = (target.center() - global_position).normalized().rotated(side * FAN_ANGLE)
		var life: float = _ctx.stats.note_range / _ctx.stats.note_speed
		_ctx.notes.fire(global_position, aim * _ctx.stats.note_speed, _ctx.stats.damage, (_strum + i) % NOTE_COLORS, life, int(_ctx.stats.note_pierce))
	_ctx.sounds.play(NOTE_SOUNDS[_strum % NOTE_SOUNDS.size()])
	_strum += 1
	return true


func _play_wave() -> void:
	var wave: SoundWave = WAVE_SCENE.instantiate()
	wave.setup(_ctx, _ctx.stats.wave_level)
	wave.position = _ctx.leo.center()
	_ctx.stage.add_child(wave)
	_ctx.sounds.play(&"wave")
