class_name BasketballAttack
extends FriendAttack
## Filippo: throws a basketball that bounces from enemy to enemy and ends with a dunk.

const BALL_SCENE: PackedScene = preload("res://scenes/game/run/friends/basketball.tscn")

@export var bounces: int = 5
@export var bounces_per_level: int = 2
@export var throw_range: float = 170.0
## One more ball at this level and at every multiple of it.
@export var extra_ball_level: int = 3


func _perform() -> void:
	var count: int = 1 + floori(float(level) / extra_ball_level)
	for target: Enemy in _ctx.crowd.nearest(_friend.center(), count, throw_range):
		var ball: Basketball = BALL_SCENE.instantiate()
		ball.setup(_ctx, _friend.center(), target, damage(), bounces + bounces_per_level * (level - 1))
		_ctx.stage.add_child(ball)
		_ctx.sounds.play(&"dash")
