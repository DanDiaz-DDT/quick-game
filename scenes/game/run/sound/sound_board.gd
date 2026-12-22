class_name SoundBoard
extends Node
## Plays short sounds from a small pool. The same sound can't repeat faster than min_gap,
## or a hundred popping tortellini would turn into noise.

const SOUNDS: Dictionary[StringName, AudioStream] = {
	&"note_1": preload("res://assets/audio/note_1.wav"),
	&"note_2": preload("res://assets/audio/note_2.wav"),
	&"note_3": preload("res://assets/audio/note_3.wav"),
	&"wave": preload("res://assets/audio/wave.wav"),
	&"hit": preload("res://assets/audio/hit.wav"),
	&"pop": preload("res://assets/audio/pop.wav"),
	&"gem": preload("res://assets/audio/gem.wav"),
	&"level_up": preload("res://assets/audio/level_up.wav"),
	&"card": preload("res://assets/audio/card.wav"),
	&"hurt": preload("res://assets/audio/hurt.wav"),
	&"boss": preload("res://assets/audio/boss.wav"),
	&"boom": preload("res://assets/audio/boom.wav"),
	&"dash": preload("res://assets/audio/dash.wav"),
	&"shot": preload("res://assets/audio/shot.wav"),
	&"heal": preload("res://assets/audio/heal.wav"),
	&"bounce": preload("res://assets/audio/bounce.wav"),
	&"stamp": preload("res://assets/audio/stamp.wav"),
	&"whistle": preload("res://assets/audio/whistle.wav"),
	&"snow": preload("res://assets/audio/snow.wav"),
	&"choir": preload("res://assets/audio/choir.wav"),
	&"laugh": preload("res://assets/audio/laugh.wav"),
	&"power": preload("res://assets/audio/power.wav"),
	&"game_over": preload("res://assets/audio/game_over.wav"),
}
const MSEC: float = 1000.0

@export var voices: int = 10
@export var min_gap: float = 0.06
@export var volume_db: float = -7.0

var _players: Array[AudioStreamPlayer] = []
var _last_played: Dictionary[StringName, int] = {}
var _next: int = 0


func _ready() -> void:
	for i: int in voices:
		var player := AudioStreamPlayer.new()
		player.volume_db = volume_db
		add_child(player)
		_players.append(player)


func play(sound: StringName) -> void:
	var now: int = Time.get_ticks_msec()
	if now - _last_played.get(sound, -1000) < min_gap * MSEC:
		return
	_last_played[sound] = now
	var player: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % _players.size()
	player.stream = SOUNDS[sound]
	player.play()
