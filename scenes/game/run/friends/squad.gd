class_name Squad
extends Node2D
## The friends who joined this run. Gives everyone a place behind Leo.

signal friend_joined(friend: FriendData)

const FRIEND_SCENE: PackedScene = preload("res://scenes/game/run/friends/friend.tscn")
## Places around Leo, in the order friends join. All a bit behind him, so nobody ever hides him.
const SLOTS: Array[Vector2] = [Vector2(-29, -5), Vector2(29, -5), Vector2(-17, -21), Vector2(17, -21)]

## Friends arrive from outside the picture, on their own side of Leo.
const ARRIVAL_DISTANCE: float = 190.0

var _ctx: RunContext
var _friends: Dictionary[StringName, Friend] = {}


func setup(context: RunContext) -> void:
	_ctx = context


func has_friend(id: StringName) -> bool:
	return _friends.has(id)


func size() -> int:
	return _friends.size()


## A friend who isn't here yet joins; one who is gets stronger.
func add_or_improve(data: FriendData) -> void:
	if _friends.has(data.id):
		_friends[data.id].level_up()
		return
	var friend: Friend = FRIEND_SCENE.instantiate()
	friend.slot = SLOTS[_friends.size() % SLOTS.size()]
	friend.position = _ctx.leo.position + Vector2(signf(friend.slot.x) * ARRIVAL_DISTANCE, friend.slot.y)
	add_child(friend)
	friend.setup(data, _ctx)
	friend.level_up()
	_friends[data.id] = friend
	friend_joined.emit(data)
