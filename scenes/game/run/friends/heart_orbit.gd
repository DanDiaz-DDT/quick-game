class_name HeartOrbit
extends FriendAttack
## Mati: hearts circle around Leo. They hurt enemies and heal Leo a little every few seconds.

const HEART_FRAME: int = 3
const ITEM_FRAMES: int = 16
const SPIN: float = 2.6
const HEART_RADIUS: float = 7.0
const PUSH: float = 70.0
## The same enemy can be hit again after this long.
const HIT_RESET: float = 0.45
const ITEMS: Texture2D = preload("res://assets/sprites/items.png")

@export var hearts_at_start: int = 2
@export var orbit_radius: float = 40.0
@export var orbit_per_level: float = 3.0
@export var heal_amount: float = 2.0

var _angle: float = 0.0
var _hearts: Array[Sprite2D] = []
var _already_hit: Dictionary[Enemy, bool] = {}
var _reset_left: float = HIT_RESET


## Runs every `interval` seconds.
func _perform() -> void:
	if _ctx.leo.health < _ctx.stats.max_health:
		_ctx.leo.heal(heal_amount + level)
		_ctx.effects.text(_ctx.leo.position + Vector2(0.0, -44.0), "♥", Effects.HEAL)


func _physics_process(delta: float) -> void:
	super(delta)
	while _hearts.size() < hearts_at_start + level - 1:
		_add_heart()
	_reset_left -= delta
	if _reset_left <= 0.0:
		_reset_left = HIT_RESET
		_already_hit.clear()
	_angle = fmod(_angle + SPIN * delta, TAU)
	var radius: float = orbit_radius + orbit_per_level * (level - 1)
	for i: int in _hearts.size():
		var at: Vector2 = _ctx.leo.center() + Vector2.from_angle(_angle + TAU * i / _hearts.size()) * radius
		_hearts[i].position = at
		_ctx.crowd.hit_circle(at, HEART_RADIUS, damage(), PUSH, _already_hit)


func _add_heart() -> void:
	var heart := Sprite2D.new()
	heart.texture = ITEMS
	heart.hframes = ITEM_FRAMES
	heart.frame = HEART_FRAME
	_ctx.stage.add_child(heart)
	_hearts.append(heart)
