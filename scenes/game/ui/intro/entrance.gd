class_name Entrance
extends RefCounted
## Someone waiting for their introduction.

var title: String
var line: String
var act: PackedScene
var is_boss: bool


static func of_friend(friend: FriendData) -> Entrance:
	var entrance := Entrance.new()
	entrance.title = friend.display_name
	entrance.line = friend.join_line
	entrance.act = friend.intro_act
	return entrance


static func of_boss(encounter: BossEncounter) -> Entrance:
	var entrance := Entrance.new()
	entrance.title = encounter.title
	entrance.line = encounter.joke
	entrance.act = encounter.intro_act
	entrance.is_boss = true
	return entrance
