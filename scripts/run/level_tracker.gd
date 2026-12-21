class_name LevelTracker
extends RefCounted
## Counts XP and says when Leo levels up.

signal xp_changed(current: int, needed: int)
signal levelled_up(level: int)

const FIRST_LEVEL_COST: int = 5
const COST_STEP: int = 5
## Later levels get steeper, so the last minutes don't drown in cards.
const COST_CURVE: float = 0.8

var level: int = 1
var xp: int = 0


func needed() -> int:
	return FIRST_LEVEL_COST + COST_STEP * (level - 1) + roundi(COST_CURVE * (level - 1) * (level - 1))


func add(amount: int) -> void:
	xp += amount
	while xp >= needed():
		xp -= needed()
		level += 1
		levelled_up.emit(level)
	xp_changed.emit(xp, needed())
