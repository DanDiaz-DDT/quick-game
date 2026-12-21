class_name TeleportAttack
extends BossAttack
## Daniel glitches to another place near Leo. A ring shows where the glitch ends.

const GLITCH: Color = Color("59ffc4")
const WARN_RADIUS: float = 30.0

@export var min_distance: float = 80.0
@export var max_distance: float = 120.0
@export var warn_time: float = 0.45
@export var shouts: PackedStringArray = PackedStringArray(["git push --force", "it works on my PC", "ctrl + Z"])

var _warn_left: float = 0.0
var _goal: Vector2 = Vector2.ZERO


func _perform() -> void:
	_warn_left = warn_time
	_goal = _ctx.leo.position + Vector2.from_angle(randf() * TAU) * randf_range(min_distance, max_distance)
	_ctx.effects.ring(_goal, WARN_RADIUS, GLITCH)
	if not shouts.is_empty():
		_shout(shouts[randi() % shouts.size()])


func _physics_process(delta: float) -> void:
	super(delta)
	if _warn_left <= 0.0:
		return
	_warn_left -= delta
	if _warn_left <= 0.0 and _boss.alive:
		_ctx.effects.puff(_boss.center(), GLITCH)
		_boss.position = _goal
		_ctx.effects.puff(_boss.center(), GLITCH)
		_ctx.sounds.play(&"card")
