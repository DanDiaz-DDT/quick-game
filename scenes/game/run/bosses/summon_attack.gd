class_name SummonAttack
extends BossAttack
## Calls helpers that appear in a circle around the boss.

@export var helpers: EnemyData
@export var count: int = 5
@export var distance: float = 46.0
@export var health_scale: float = 2.0
@export var shout: String = ""
## Doesn't call more when this many enemies are already here.
@export var crowd_limit: int = 120


func _perform() -> void:
	if _ctx.crowd.alive_count() > crowd_limit:
		return
	for i: int in count:
		var at: Vector2 = _boss.position + Vector2.from_angle(TAU * i / count) * distance
		_ctx.crowd.spawn(helpers, at, health_scale)
		_ctx.effects.puff(at, helpers.puff_color)
	if shout != "":
		_shout(shout)
