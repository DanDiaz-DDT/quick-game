class_name DeadlineAttack
extends BossAttack
## Circles appear around Leo and explode when their time runs out.
## Shuvro: "11:59 PM!" Aspen: taps her cane.

const CIRCLE_SCENE: PackedScene = preload("res://scenes/game/run/bosses/danger_circle.tscn")

@export var circles: int = 4
@export var enraged_circles: int = 6
@export var circle_radius: float = 26.0
@export var warn_time: float = 1.35
## How far from Leo the circles may appear. The first one is always right on him.
@export var scatter: float = 80.0
@export var shouts: PackedStringArray = PackedStringArray(["11:59 PM!", "DUE TODAY!", "NO EXTENSIONS!"])


func _perform() -> void:
	var count: int = enraged_circles if _boss.enraged else circles
	for i: int in count:
		var away: Vector2 = Vector2.ZERO if i == 0 else Vector2.from_angle(randf() * TAU) * randf_range(circle_radius, scatter)
		var circle: DangerCircle = CIRCLE_SCENE.instantiate()
		circle.setup(_ctx, circle_radius, warn_time + 0.12 * i, damage)
		circle.position = _ctx.leo.position + away
		_ctx.stage.add_child(circle)
	if not shouts.is_empty():
		_shout(shouts[randi() % shouts.size()])
