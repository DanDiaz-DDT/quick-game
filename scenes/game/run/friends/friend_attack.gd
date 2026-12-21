class_name FriendAttack
extends Node2D
## Base for what a friend does in a fight. Subclasses override _perform(); this class only
## counts down to it.

## Seconds between attacks at level 1.
@export var interval: float = 3.0
## Each level shortens the wait to this share.
@export_range(0.5, 1.0) var interval_per_level: float = 0.92
## Damage compared with one guitar note, so friends grow together with Leo.
@export var damage_share: float = 1.5
@export var damage_share_per_level: float = 0.4

var level: int = 1

var _friend: Friend
var _ctx: RunContext
var _wait: float = 1.0


func setup(friend: Friend, context: RunContext) -> void:
	_friend = friend
	_ctx = context


func damage() -> float:
	return _ctx.stats.damage * (damage_share + damage_share_per_level * (level - 1))


func _physics_process(delta: float) -> void:
	_wait -= delta * _ctx.tempo
	if _wait <= 0.0:
		_wait = interval * pow(interval_per_level, level - 1)
		_perform()


func _perform() -> void:
	pass
