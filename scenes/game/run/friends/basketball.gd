class_name Basketball
extends Sprite2D
## Hops in arcs from enemy to enemy. Every landing hits everyone close by; the last one is a dunk.

const FLIGHT_SPEED: float = 260.0
const SHORTEST_HOP: float = 0.18
const LONGEST_HOP: float = 0.42
const HOP_HEIGHT: float = 26.0
const SPIN: float = 14.0
const PUSH: float = 90.0
const NEXT_RANGE: float = 120.0
const CANDIDATES: int = 7
## A target that suddenly is this far away was reused for a new enemy: stay with the old place.
const JUMPED_AWAY: float = 40.0
const DUNK_WORDS: Array[String] = ["DUNK!", "SWISH!", "3 POINTS!", "MVP!"]

@export var splash_radius: float = 17.0
@export var dunk_radius: float = 46.0
@export var dunk_power: float = 2.2

var _ctx: RunContext
var _target: Enemy
var _from: Vector2
var _goal: Vector2
var _damage: float = 0.0
var _bounces: int = 0
var _time: float = 0.0
var _hop_time: float = SHORTEST_HOP


func setup(context: RunContext, from: Vector2, target: Enemy, ball_damage: float, bounce_count: int) -> void:
	_ctx = context
	_damage = ball_damage
	_bounces = bounce_count
	position = from
	_hop_to(target, from)


func _physics_process(delta: float) -> void:
	_time += delta
	# Bosses are removed when they lose, everyone else is reused.
	if is_instance_valid(_target) and _target.alive and _target.center().distance_to(_goal) < JUMPED_AWAY:
		_goal = _target.center()
	var t: float = minf(_time / _hop_time, 1.0)
	position = _from.lerp(_goal, t) + Vector2(0.0, -sin(t * PI) * HOP_HEIGHT)
	rotation += SPIN * delta
	if t >= 1.0:
		_land()


func _land() -> void:
	_bounces -= 1
	var next: Enemy = _find_next() if _bounces > 0 else null
	if next == null:
		_dunk()
		return
	_ctx.crowd.hit_circle(_goal, splash_radius, _damage, PUSH)
	_ctx.sounds.play(&"bounce")
	_hop_to(next, _goal)


func _hop_to(enemy: Enemy, from: Vector2) -> void:
	_target = enemy
	_from = from
	_goal = enemy.center()
	_time = 0.0
	_hop_time = clampf(from.distance_to(_goal) / FLIGHT_SPEED, SHORTEST_HOP, LONGEST_HOP)


## Another enemy nearby, or the same one again when it's alone (a boss).
func _find_next() -> Enemy:
	var others: Array[Enemy] = _ctx.crowd.nearest(_goal, CANDIDATES, NEXT_RANGE)
	if others.size() > 1 and is_instance_valid(_target):
		others.erase(_target)
	return null if others.is_empty() else others.pick_random()


func _dunk() -> void:
	_ctx.crowd.hit_circle(_goal, dunk_radius, _damage * dunk_power, PUSH * dunk_power)
	_ctx.effects.ring(_goal, dunk_radius, Effects.PARTY)
	_ctx.effects.text(_goal + Vector2(0.0, -14.0), DUNK_WORDS.pick_random(), Effects.PARTY)
	_ctx.camera.shake(0.25)
	_ctx.sounds.play(&"boom")
	queue_free()
