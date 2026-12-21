class_name CardData
extends Resource
## One level-up card. It either changes a number in RunStats or brings / improves a friend.

@export var id: StringName
@export var title: String = ""
@export_multiline var description: String = ""
## Position of the picture in icons.png.
@export var icon: int = 0
@export var max_level: int = 5
## Higher = offered more often.
@export var weight: float = 1.0

@export_group("Changes a stat")
@export var stat: StringName
@export var amount: float = 0.0
## Multiply the stat by the amount instead of adding it.
@export var multiply: bool = false

@export_group("Brings a friend")
@export var friend: FriendData
