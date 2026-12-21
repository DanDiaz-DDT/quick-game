class_name FootballAttack
extends FriendAttack
## Filippo: kicks a football that bounces from enemy to enemy.

const BALL_SCENE: PackedScene = preload("res://scenes/game/run/friends/football.tscn")

@export var bounces: int = 4
@export var bounces_per_level: int = 2
@export var kick_range: float = 170.0
## From this level on he kicks two balls.
@export var second_ball_level: int = 4


func _perform() -> void:
	var count: int = 2 if level >= second_ball_level else 1
	for target: Enemy in _ctx.crowd.nearest(_friend.center(), count, kick_range):
		var ball: Football = BALL_SCENE.instantiate()
		ball.setup(_ctx, target, damage(), bounces + bounces_per_level * (level - 1))
		ball.position = _friend.center()
		_ctx.stage.add_child(ball)
		_ctx.sounds.play(&"dash")
