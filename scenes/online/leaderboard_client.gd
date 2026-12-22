class_name LeaderboardClient
extends Node
## Talks to the score service (see server/leaderboard). Sends this phone's best run when the service
## doesn't have it yet, and always gets the current list back.

signal board_received(board: ScoreBoard)
signal failed(reason: StringName)

const OFFLINE: StringName = &"offline"
const BAD_NAME: StringName = &"bad_name"
const BAD_RUN: StringName = &"bad_run"
const HTTP_OK: int = 200
const HEADERS: PackedStringArray = ["Content-Type: application/json"]

@export var service_url: String = "https://quick-game-scores.pages.dev"
@export var timeout: float = 10.0

var save_path: String = SaveSystem.SAVE_PATH


func sync() -> void:
	var profile: ScoreProfile = ScoreProfile.load_from(save_path)
	var data: Dictionary = {"id": profile.id}
	var path: String = "/board"
	if profile.nickname != "" and profile.has_run() and not profile.is_sent:
		path = "/scores"
		data.merge({"name": profile.nickname, "time": profile.time, "level": profile.level, "kills": profile.kills})
	var request := HTTPRequest.new()
	request.timeout = timeout
	add_child(request)
	request.request_completed.connect(func(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
		request.queue_free()
		read_answer(result, code, body.get_string_from_utf8(), data))
	if service_url == "" or request.request(service_url + path, HEADERS, HTTPClient.METHOD_POST, JSON.stringify(data)) != OK:
		request.queue_free()
		failed.emit.call_deferred(OFFLINE)


## [param sent] is what the game sent, to know which run arrived.
func read_answer(result: int, code: int, text: String, sent: Dictionary) -> void:
	var json := JSON.new()
	if result != HTTPRequest.RESULT_SUCCESS or json.parse(text) != OK:
		failed.emit(OFFLINE)
		return
	if code == HTTP_OK:
		var board: ScoreBoard = ScoreBoard.from_data(json.data)
		if board == null:
			failed.emit(OFFLINE)
			return
		_mark_sent(sent)
		board_received.emit(board)
		return
	var error: String = str((json.data as Dictionary).get("error", "")) if json.data is Dictionary else ""
	if error == BAD_NAME:
		var profile: ScoreProfile = ScoreProfile.load_from(save_path)
		profile.set_nickname("")
		profile.declined = false
		profile.save()
		failed.emit(BAD_NAME)
	elif error == BAD_RUN:
		# Trying again would never work.
		_mark_sent(sent)
		failed.emit(BAD_RUN)
	else:
		failed.emit(OFFLINE)


func _mark_sent(sent: Dictionary) -> void:
	var profile: ScoreProfile = ScoreProfile.load_from(save_path)
	if sent.get("name", "") == profile.nickname and is_equal_approx(float(sent.get("time", -1.0)), profile.time):
		profile.is_sent = true
		profile.save()
