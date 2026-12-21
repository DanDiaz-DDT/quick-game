class_name SoundWave
extends Node2D
## A ring of sound that grows, hurts everyone it passes and pushes them away.

const SPEED: float = 150.0
const COLORS: Array[Color] = [Color("ff5da2"), Color("ffe08a"), Color("59d0ff")]
const RING_GAP: float = 4.0
const POINTS: int = 40

@export var base_radius: float = 44.0
@export var radius_per_level: float = 13.0
## Part of the note damage dealt at level 1, and what each level adds.
@export var damage_share: float = 1.1
@export var damage_share_per_level: float = 0.35
@export var push: float = 150.0

var _ctx: RunContext
var _radius: float = 8.0
var _max_radius: float = 0.0
var _damage: float = 0.0
var _already_hit: Dictionary[Enemy, bool] = {}


func setup(context: RunContext, level: float) -> void:
	_ctx = context
	_max_radius = base_radius + radius_per_level * (level - 1.0)
	_damage = _ctx.stats.damage * (damage_share + damage_share_per_level * (level - 1.0))


func _physics_process(delta: float) -> void:
	_radius += SPEED * delta
	_ctx.crowd.hit_circle(position, _radius, _damage, push, _already_hit)
	queue_redraw()
	if _radius >= _max_radius:
		queue_free()


func _draw() -> void:
	var fade: float = clampf((_max_radius - _radius) / 20.0, 0.25, 1.0)
	for i: int in COLORS.size():
		var r: float = _radius - i * RING_GAP
		if r > 2.0:
			draw_arc(Vector2.ZERO, r, 0.0, TAU, POINTS, Color(COLORS[i], fade), 2.0)
