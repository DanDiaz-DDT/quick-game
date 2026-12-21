class_name BossEncounter
extends Resource
## One boss fight: who comes, when, and what the big banner says.

@export var time: float = 180.0
@export var title: String = ""
@export var joke: String = ""
@export var bosses: Array[PackedScene] = []
@export var is_final: bool = false
