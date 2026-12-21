class_name MokaAttack
extends FriendAttack
## Gary: throws moka pots of boiling coffee into the thickest part of the crowd.

const BOMB_SCENE: PackedScene = preload("res://scenes/game/run/friends/moka_bomb.tscn")
const CANDIDATES: int = 12

@export var throw_range: float = 130.0
@export var blast_radius: float = 34.0
@export var blast_per_level: float = 5.0


func _perform() -> void:
	var targets: Array[Enemy] = _ctx.crowd.nearest(_friend.center(), CANDIDATES, throw_range)
	if targets.is_empty():
		return
	var bomb: MokaBomb = BOMB_SCENE.instantiate()
	bomb.setup(_ctx, _friend.center(), targets.pick_random().position, damage(), blast_radius + blast_per_level * (level - 1))
	_ctx.stage.add_child(bomb)
