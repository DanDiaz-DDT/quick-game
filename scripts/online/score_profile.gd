class_name ScoreProfile
extends RefCounted
## Who is playing on this phone and their best run for the leaderboard. Lives inside the normal save
## file. A run stays "unsent" until the service has it, so nothing is lost without internet.

const KEY: String = "leaderboard"
const NAME_LENGTH: int = 10
const ID_BYTES: int = 16

## Secret random number that lets this phone improve its own entry.
var id: String = ""
var nickname: String = ""
## The player said "not now", so the game doesn't ask again by itself.
var declined: bool = false
var time: float = 0.0
var level: int = 1
var kills: int = 0
var is_sent: bool = true

var _path: String = SaveSystem.SAVE_PATH


static func load_from(path: String = SaveSystem.SAVE_PATH) -> ScoreProfile:
	var profile := ScoreProfile.new()
	profile._path = path
	var stored: Variant = SaveSystem.load_game(path).get(KEY)
	if stored is Dictionary:
		var data: Dictionary = stored
		profile.id = str(data.get("id", ""))
		profile.nickname = str(data.get("nickname", ""))
		profile.declined = bool(data.get("declined", false))
		profile.time = float(data.get("time", 0.0))
		profile.level = int(data.get("level", 1))
		profile.kills = int(data.get("kills", 0))
		profile.is_sent = bool(data.get("is_sent", true))
	if profile.id == "":
		profile.id = Crypto.new().generate_random_bytes(ID_BYTES).hex_encode()
		profile.save()
	return profile


func save() -> void:
	var game: Dictionary = SaveSystem.load_game(_path)
	game[KEY] = {
		"id": id, "nickname": nickname, "declined": declined,
		"time": time, "level": level, "kills": kills, "is_sent": is_sent,
	}
	SaveSystem.save_game(game, _path)


## Remembers the run when it's the best one so far. Runs from the test menu never count.
func add_run(summary: RunSummary) -> void:
	if summary.is_test or summary.time < 1.0:
		return
	if summary.time < time or (summary.time == time and summary.kills <= kills):
		return
	time = summary.time
	level = summary.level
	kills = summary.kills
	is_sent = false
	save()


func has_run() -> bool:
	return time > 0.0


func should_ask_name() -> bool:
	return nickname == "" and not declined and has_run()


func set_nickname(new_name: String) -> void:
	nickname = new_name
	declined = new_name == ""
	is_sent = false
	save()


## Capital letters, numbers and single spaces; the service follows the same rule.
static func clean_name(text: String) -> String:
	var clean: String = ""
	for letter: String in text.to_upper():
		var is_letter: bool = (letter >= "A" and letter <= "Z") or (letter >= "0" and letter <= "9")
		if is_letter or (letter == " " and clean != "" and not clean.ends_with(" ")):
			clean += letter
	return clean.left(NAME_LENGTH)
