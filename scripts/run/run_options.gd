class_name RunOptions
extends RefCounted
## How a run starts. The secret test menu uses this to jump ahead.

var start_time: float = 0.0
var start_level: int = 1
var party_only: bool = false


static func at(time: float, level: int) -> RunOptions:
	var options := RunOptions.new()
	options.start_time = time
	options.start_level = level
	return options


static func party() -> RunOptions:
	var options := RunOptions.new()
	options.party_only = true
	return options
