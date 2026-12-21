class_name DecreeAttack
extends FriendAttack
## Mati, the dictator: her tortellini guards march around Leo, and with every order a giant
## stamp falls on the crowd. Leo is allowed to feel better.

const DECREE_SCENE: PackedScene = preload("res://scenes/game/run/friends/decree.tscn")
const ITEMS: Texture2D = preload("res://assets/sprites/items.png")
const ITEM_FRAMES: int = 24
const GUARD_FRAME: int = 21
const ORDERS: Array[String] = ["VIETATO!", "SILENZIO!", "IN FILA!", "I DECIDE!", "MULTA!", "NOT ALLOWED!"]
const SPIN: float = 2.4
const GUARD_RADIUS: float = 9.0
const PUSH: float = 90.0
const STEP_SPEED: float = 11.0
const STEP_HEIGHT: float = 3.0
## The same enemy can be hit by a guard again after this long.
const HIT_RESET: float = 0.4
const CANDIDATES: int = 14

@export var guards_at_start: int = 3
@export var orbit_radius: float = 42.0
@export var orbit_per_level: float = 4.0
## Damage of a guard compared with a stamp.
@export var guard_share: float = 0.45
@export var stamp_range: float = 135.0
@export var stamp_radius: float = 34.0
@export var stamp_per_level: float = 4.0
## One more stamp at this level and at every multiple of it.
@export var extra_stamp_level: int = 2
@export var heal_amount: float = 2.0

var _angle: float = 0.0
var _march: float = 0.0
var _guards: Array[Sprite2D] = []
var _already_hit: Dictionary[Enemy, bool] = {}
var _reset_left: float = HIT_RESET


func _perform() -> void:
	if _ctx.leo.health < _ctx.stats.max_health:
		_ctx.leo.heal(heal_amount + level)
		_ctx.effects.text(_ctx.leo.position + Vector2(0.0, -44.0), "♥", Effects.HEAL)
	var targets: Array[Enemy] = _ctx.crowd.nearest(_ctx.leo.center(), CANDIDATES, stamp_range)
	if targets.is_empty():
		return
	targets.shuffle()
	for i: int in mini(1 + floori(float(level) / extra_stamp_level), targets.size()):
		var decree: Decree = DECREE_SCENE.instantiate()
		decree.setup(_ctx, targets[i].position, damage(), stamp_radius + stamp_per_level * (level - 1))
		_ctx.stage.add_child(decree)
	_ctx.effects.text(_friend.position + Vector2(0.0, -62.0), ORDERS.pick_random(), Effects.DANGER)
	_ctx.sounds.play(&"whistle")


func _physics_process(delta: float) -> void:
	super(delta)
	while _guards.size() < guards_at_start + level - 1:
		_add_guard()
	_reset_left -= delta
	if _reset_left <= 0.0:
		_reset_left = HIT_RESET
		_already_hit.clear()
	_angle = fmod(_angle + SPIN * delta, TAU)
	_march += STEP_SPEED * delta
	var radius: float = orbit_radius + orbit_per_level * (level - 1)
	for i: int in _guards.size():
		var at: Vector2 = _ctx.leo.center() + Vector2.from_angle(_angle + TAU * i / _guards.size()) * radius
		_guards[i].position = at + Vector2(0.0, -absf(sin(_march)) * STEP_HEIGHT)
		_ctx.crowd.hit_circle(at, GUARD_RADIUS, damage() * guard_share, PUSH, _already_hit)


func _add_guard() -> void:
	var guard := Sprite2D.new()
	guard.texture = ITEMS
	guard.hframes = ITEM_FRAMES
	guard.frame = GUARD_FRAME
	_ctx.stage.add_child(guard)
	_guards.append(guard)
