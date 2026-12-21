class_name MusicPlayer
extends AudioStreamPlayer
## One track at a time, with a short fade between tracks. Keeps playing while the game is paused.

const TRACKS: Dictionary[StringName, AudioStream] = {
	&"menu": preload("res://assets/audio/music_menu.wav"),
	&"run": preload("res://assets/audio/music_run.wav"),
	&"late": preload("res://assets/audio/music_late.wav"),
	&"boss": preload("res://assets/audio/music_boss.wav"),
	&"party": preload("res://assets/audio/music_party.wav"),
}
const SILENT_DB: float = -40.0

@export var level_db: float = -9.0
@export var fade_time: float = 0.35

var _track: StringName = &""
var _tween: Tween


func play_track(track: StringName) -> void:
	if track == _track:
		return
	_track = track
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	if playing:
		_tween.tween_property(self, ^"volume_db", SILENT_DB, fade_time)
	_tween.tween_callback(_switch)


func fade_out() -> void:
	_track = &""
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, ^"volume_db", SILENT_DB, fade_time)
	_tween.tween_callback(stop)


func _switch() -> void:
	stream = TRACKS[_track]
	volume_db = level_db
	play()
