class_name EnemyBrain
extends RefCounted
## Base for special walking and attacking. One brain per enemy; the enemy stays a simple sprite.

var ctx: RunContext


func _init(context: RunContext) -> void:
	ctx = context


## Returns the walking velocity for this tick, and does the special move when it's time.
func steer(enemy: Enemy, to_leo: Vector2, _delta: float) -> Vector2:
	return to_leo.normalized() * enemy.data.speed


static func for_data(data: EnemyData, context: RunContext) -> EnemyBrain:
	match data.behaviour:
		EnemyData.Behaviour.CHARGE:
			return ChargeBrain.new(context)
		EnemyData.Behaviour.THROW:
			return ThrowBrain.new(context)
		EnemyData.Behaviour.CHEER:
			return CheerBrain.new(context)
	return null
