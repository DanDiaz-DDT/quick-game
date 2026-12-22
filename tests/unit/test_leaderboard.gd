extends GutTest
## What this phone remembers for the leaderboard and how it reads the answers. Never goes online.

const SAVE: String = "user://test_leaderboard.json"

var _client: LeaderboardClient


func before_each() -> void:
	SaveSystem.delete_save(SAVE)
	_client = LeaderboardClient.new()
	_client.service_url = ""
	_client.save_path = SAVE
	add_child_autofree(_client)
	watch_signals(_client)


func after_all() -> void:
	SaveSystem.delete_save(SAVE)


func _run(time: float, kills: int, is_test: bool = false) -> RunSummary:
	var summary := RunSummary.new()
	summary.time = time
	summary.kills = kills
	summary.level = 7
	summary.is_test = is_test
	return summary


func _profile() -> ScoreProfile:
	return ScoreProfile.load_from(SAVE)


func _sent() -> Dictionary:
	return {"name": _profile().nickname, "time": _profile().time}


func test_only_a_better_real_run_replaces_the_best() -> void:
	SaveSystem.save_game({"best_time": 12.0}, SAVE)
	_profile().add_run(_run(100.0, 50))
	_profile().add_run(_run(90.0, 500))
	_profile().add_run(_run(900.0, 500, true))
	assert_eq([_profile().time, _profile().kills], [100.0, 50])
	_profile().add_run(_run(100.0, 60))
	assert_eq(_profile().kills, 60)
	assert_eq(SaveSystem.load_game(SAVE).get("best_time"), 12.0, "the rest of the save stays")


func test_the_id_stays_the_same() -> void:
	var id: String = _profile().id
	assert_eq(id.length(), 32)
	assert_eq(_profile().id, id)


func test_the_name_is_asked_once_and_only_after_a_run() -> void:
	assert_false(_profile().should_ask_name())
	_profile().add_run(_run(30.0, 5))
	assert_true(_profile().should_ask_name())
	var profile: ScoreProfile = _profile()
	profile.declined = true
	profile.save()
	assert_false(_profile().should_ask_name())


func test_names_are_tidied_up() -> void:
	assert_eq(ScoreProfile.clean_name("  gary  the 1st! "), "GARY THE 1")
	assert_eq(ScoreProfile.clean_name("[b]"), "B")


func test_a_run_waits_until_the_service_has_it() -> void:
	_profile().add_run(_run(30.0, 5))
	_profile().set_nickname("LEO")
	_client.sync()
	await wait_for_signal(_client.failed, 1.0)
	assert_false(_profile().is_sent)
	var answer: String = JSON.stringify({"total": 1, "rows": [{"rank": 1, "name": "LEO", "time": 30, "level": 7, "kills": 5, "me": true}]})
	_client.read_answer(HTTPRequest.RESULT_SUCCESS, 200, answer, _sent())
	assert_signal_emitted(_client, "board_received")
	assert_true(_profile().is_sent)


func test_a_better_run_made_meanwhile_is_still_unsent() -> void:
	_profile().add_run(_run(30.0, 5))
	_profile().set_nickname("LEO")
	var sent: Dictionary = _sent()
	_profile().add_run(_run(60.0, 9))
	_client.read_answer(HTTPRequest.RESULT_SUCCESS, 200, '{"total": 0, "rows": []}', sent)
	assert_false(_profile().is_sent)


func test_a_refused_name_is_forgotten() -> void:
	_profile().add_run(_run(30.0, 5))
	_profile().set_nickname("RUDE")
	_client.read_answer(HTTPRequest.RESULT_SUCCESS, 422, '{"error": "bad_name"}', _sent())
	assert_signal_emitted_with_parameters(_client, "failed", [LeaderboardClient.BAD_NAME])
	assert_true(_profile().should_ask_name())


func test_strange_answers_count_as_no_connection() -> void:
	for text: String in ["<html>", "[]", '{"rows": 3}', '{"rows": [4]}']:
		_client.read_answer(HTTPRequest.RESULT_SUCCESS, 200, text, {})
	_client.read_answer(HTTPRequest.RESULT_TIMEOUT, 0, "", {})
	assert_signal_emit_count(_client, "failed", 5)


func test_comparison() -> void:
	var data: Dictionary = {"total": 3, "rows": [
		{"rank": 1, "name": "GARY", "time": 100.0, "level": 5, "kills": 1, "me": false},
		{"rank": 2, "name": "LEO", "time": 58.5, "level": 5, "kills": 1, "me": true}]}
	assert_eq(ScoreBoard.from_data(data).comparison(), "You are number 2 of 3\n0:42 behind GARY")
	(data["rows"] as Array).reverse()
	data["rows"][0]["rank"] = 1
	assert_eq(ScoreBoard.from_data(data).comparison(), "You are number 1 of 3!")
	assert_eq(ScoreBoard.from_data({"total": 0, "rows": []}).comparison(), "Play a run to get on the list!")
