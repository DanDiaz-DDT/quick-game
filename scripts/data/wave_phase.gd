class_name WavePhase
extends Resource
## From start_time on, the crowd is spawned with these settings.

@export var start_time: float = 0.0
@export var spawn_interval: float = 1.0
@export var group_size: int = 2
@export var max_alive: int = 30
@export var kinds: Array[EnemyData] = []
## Same length as kinds: how often each one is picked.
@export var weights: PackedFloat32Array = PackedFloat32Array()
