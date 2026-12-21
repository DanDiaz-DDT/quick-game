class_name DashAttack
extends BossAttack
## Shows a line on the ground, then charges along it.

const LINE_SCENE: PackedScene = preload("res://scenes/game/run/bosses/danger_line.tscn")

@export var warn_time: float = 0.9
@export var dash_speed: float = 260.0
@export var dash_length: float = 230.0
@export var shout: String = "ALL ABOARD!"

var _warn_left: float = 0.0
var _dash_left: float = 0.0
var _direction: Vector2 = Vector2.ZERO


func _perform() -> void:
	_warn_left = warn_time
	_direction = (_ctx.leo.position - _boss.position).normalized()
	_boss.move_by_attack(Vector2.ZERO)
	var line: DangerLine = LINE_SCENE.instantiate()
	line.setup(_direction * dash_length, _boss.boss_data.radius, warn_time)
	line.position = _boss.position
	_ctx.stage.add_child(line)
	_shout(shout)


func _physics_process(delta: float) -> void:
	super(delta)
	if _warn_left > 0.0:
		_warn_left -= delta
		if _warn_left <= 0.0:
			_dash_left = dash_length / dash_speed
			_boss.move_by_attack(_direction * dash_speed)
			_ctx.sounds.play(&"dash")
	elif _dash_left > 0.0:
		_dash_left -= delta
		if _dash_left <= 0.0:
			_boss.stop_attack_move()
