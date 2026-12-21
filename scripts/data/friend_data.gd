class_name FriendData
extends Resource
## A friend who can join Leo during a run.

@export var id: StringName
@export var display_name: String = ""
## Row in people.png.
@export var row: int = 1
@export var attack_scene: PackedScene
## Said below the name when they join.
@export var join_line: String = ""
## The entrance: a scene with an IntroAct.
@export var intro_act: PackedScene
