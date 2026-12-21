class_name Guitar
extends Node2D
## Leo's guitar. Shoots notes at the nearest enemies by itself and sends out sound waves.
## The guitar solo is a component of its own (GuitarSolo).

const WAVE_SCENE: PackedScene = preload("res://scenes/game/run/guitar/sound_wave.tscn")
const NOTE_SOUNDS: Array[StringName] = [&"note_1", &"note_2", &"note_3"]
const NOTE_COLORS: int = 3
## Number of the first big note in items.png.
const BIG_NOTE: int = 16
## Extra notes for the same enemy fan out by this angle.
const FAN_ANGLE: float = 0.16
const RETRY_TIME: float = 0.1

## Notes look big once they do this many times the starting damage.
@export var big_note_from: float = 2.0
@export_group("Sound wave")
@export var wave_radius: float = 62.0
@export var wave_radius_per_level: float = 15.0
## Part of the note damage dealt at level 1, and what each level adds.
@export var wave_damage: float = 1.5
@export var wave_damage_per_level: float = 0.5
@export_range(0.5, 1.0) var wave_interval_per_level: float = 0.92
@export var echo_gap: float = 0.35
@export_group("Amp to eleven")
## The power-up that clears the screen: one enormous wave.
@export var blast_radius: float = 290.0
@export var blast_speed: float = 420.0
@export var blast_damage: float = 7.0

var _ctx: RunContext
var _start_damage: float = 1.0
var _note_left: float = 0.4
var _wave_left: float = 1.0
var _echoes_left: int = 0
var _echo_wait: float = 0.0
var _strum: int = 0

@onready var _solo: GuitarSolo = $Solo


func setup(context: RunContext) -> void:
	_ctx = context
	_start_damage = _ctx.stats.damage
	_solo.setup(context, self)


func _physics_process(delta: float) -> void:
	var beat: float = delta * _ctx.tempo
	_note_left -= beat
	if _note_left <= 0.0:
		_note_left = _ctx.stats.fire_interval if _play_notes() else RETRY_TIME
	if _ctx.stats.wave_level > 0.0:
		_advance_waves(beat)


## One note in a fixed direction, with everything the cards added to it.
func play_note(direction: Vector2, color: int) -> void:
	var stats: RunStats = _ctx.stats
	var item: int = color % NOTE_COLORS
	if stats.damage >= _start_damage * big_note_from:
		item += BIG_NOTE
	_ctx.notes.fire(global_position, direction * stats.note_speed, stats.damage, item, stats.note_range / stats.note_speed, int(stats.note_pierce), stats.note_blast)


## The amp power-up: a wave that reaches everyone on the screen.
func blast() -> void:
	_send_wave(blast_radius, _ctx.stats.damage * blast_damage, blast_speed)
	_ctx.camera.shake(0.9)
	_ctx.sounds.play(&"boom")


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
		play_note((target.center() - global_position).normalized().rotated(side * FAN_ANGLE), _strum + i)
	_ctx.sounds.play(NOTE_SOUNDS[_strum % NOTE_SOUNDS.size()])
	_strum += 1
	return true


func _advance_waves(beat: float) -> void:
	_wave_left -= beat
	if _wave_left <= 0.0:
		_wave_left = _ctx.stats.wave_interval * pow(wave_interval_per_level, _ctx.stats.wave_level - 1.0)
		_echoes_left = int(_ctx.stats.wave_echo)
		_echo_wait = echo_gap
		_play_wave()
	elif _echoes_left > 0:
		_echo_wait -= beat
		if _echo_wait <= 0.0:
			_echoes_left -= 1
			_echo_wait = echo_gap
			_play_wave()


func _play_wave() -> void:
	var extra: float = _ctx.stats.wave_level - 1.0
	_send_wave(wave_radius + wave_radius_per_level * extra, _ctx.stats.damage * (wave_damage + wave_damage_per_level * extra), SoundWave.SPEED)
	_ctx.sounds.play(&"wave")


func _send_wave(radius: float, damage: float, speed: float) -> void:
	var wave: SoundWave = WAVE_SCENE.instantiate()
	wave.setup(_ctx, radius, damage, speed)
	wave.position = _ctx.leo.center()
	_ctx.stage.add_child(wave)
