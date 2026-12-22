class_name ScoreBoard
extends RefCounted
## The leaderboard as the service sent it.

class Row:
	var rank: int = 0
	var name: String = ""
	var time: float = 0.0
	var level: int = 0
	var kills: int = 0
	var is_me: bool = false


var total: int = 0
var rows: Array[Row] = []


## Null when the answer doesn't look like a leaderboard.
static func from_data(data: Variant) -> ScoreBoard:
	if data is not Dictionary or (data as Dictionary).get("rows") is not Array:
		return null
	var board := ScoreBoard.new()
	board.total = int((data as Dictionary).get("total", 0))
	for entry: Variant in (data as Dictionary)["rows"]:
		if entry is not Dictionary:
			return null
		var fields: Dictionary = entry
		var row := Row.new()
		row.rank = int(fields.get("rank", 0))
		row.name = str(fields.get("name", "?")).left(ScoreProfile.NAME_LENGTH)
		row.time = float(fields.get("time", 0.0))
		row.level = int(fields.get("level", 0))
		row.kills = int(fields.get("kills", 0))
		row.is_me = bool(fields.get("me", false))
		board.rows.append(row)
	return board


func me() -> Row:
	for row: Row in rows:
		if row.is_me:
			return row
	return null


## One or two lines: how the player compares with the others.
func comparison() -> String:
	var mine: Row = me()
	if mine == null:
		return "Play a run to get on the list!"
	if total == 1:
		return "You are the first one here!"
	if mine.rank == 1:
		return "You are number 1 of %d!" % total
	var line: String = "You are number %d of %d" % [mine.rank, total]
	for row: Row in rows:
		if row.rank == mine.rank - 1:
			line += "\n%s behind %s" % [RunSummary.clock(ceilf(row.time - mine.time)), row.name]
	return line
