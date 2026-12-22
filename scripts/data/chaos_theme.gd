class_name ChaosTheme
extends Resource
## One group of enemies for the crazy moments, with the words that fit them.

## From this time of the run on, this group can turn up.
@export var start_time: float = 0.0
## Falls from the sky in big circles.
@export var rain: EnemyData
## Comes running in a block.
@export var runner: EnemyData
@export var giants: Array[EnemyData] = []
@export var rain_words: PackedStringArray = PackedStringArray()
@export var giant_words: PackedStringArray = PackedStringArray()
