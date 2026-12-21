class_name BossEncounter
extends Resource
## One boss fight: who comes, when, and what the introduction shows.

@export var time: float = 180.0
@export var title: String = ""
@export var joke: String = ""
## The entrance: a scene with an IntroAct.
@export var intro_act: PackedScene
@export var bosses: Array[PackedScene] = []
@export var is_final: bool = false
