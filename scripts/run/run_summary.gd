class_name RunSummary
extends RefCounted
## What happened in a run, for the end screens and the saved record.

const SECONDS_PER_MINUTE: int = 60

var time: float = 0.0
var kills: int = 0
var level: int = 1
## True as soon as Daniel is beaten, also when the player goes on and loses later.
var won: bool = false
## Runs started from the test menu never count as records.
var is_test: bool = false


static func clock(seconds: float) -> String:
	var total: int = floori(seconds)
	return "%d:%02d" % [floori(float(total) / SECONDS_PER_MINUTE), total % SECONDS_PER_MINUTE]
