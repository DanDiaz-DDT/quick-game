class_name Pickups
extends Node2D
## Everything Leo can collect. Things nearby fly towards him; the rest just lies there.

signal xp_collected(amount: int)
signal espresso_collected(health: float)
signal spritz_collected
signal amp_collected

const PICKUP_SCENE: PackedScene = preload("res://scenes/game/run/pickups/pickup.tscn")
const GEM_SMALL: int = 9
const GEM_MEDIUM: int = 10
const GEM_BIG: int = 11
const MEDIUM_FROM: int = 4
const BIG_FROM: int = 12
const ITEM_ESPRESSO: int = 12
const ITEM_MAGNET: int = 13
const ITEM_SPRITZ: int = 19
const ITEM_AMP: int = 20
const SPECIAL_OFFSET: Vector2 = Vector2(8.0, 4.0)
const FLY_ACCELERATION: float = 520.0
const FLY_START: float = 60.0
const CATCH_DISTANCE: float = 9.0

@export var espresso_health: float = 25.0
## Chance for each special thing when an ordinary enemy is beaten.
@export_range(0.0, 1.0, 0.0001) var espresso_chance: float = 0.005
@export_range(0.0, 1.0, 0.0001) var magnet_chance: float = 0.002
@export_range(0.0, 1.0, 0.0001) var spritz_chance: float = 0.0012
@export_range(0.0, 1.0, 0.0001) var amp_chance: float = 0.0018
## With more things than this on the ground, the gem furthest away is moved instead of making a new one.
@export var max_gems: int = 110

var _ctx: RunContext
var _items: Array[Pickup] = []
var _pool: Array[Pickup] = []


func setup(context: RunContext) -> void:
	_ctx = context


func drop_from(enemy: Enemy) -> void:
	var at: Vector2 = enemy.position
	_drop_gem(at, enemy.data.xp)
	var total: float = espresso_chance + magnet_chance + spritz_chance + amp_chance
	# Giants always drop something special, the others need luck.
	var luck: float = randf() * (total if enemy.data.drops_special else 1.0)
	if luck < espresso_chance:
		_drop(Pickup.Kind.ESPRESSO, at + SPECIAL_OFFSET, 0, ITEM_ESPRESSO)
	elif luck < espresso_chance + magnet_chance:
		_drop(Pickup.Kind.MAGNET, at + SPECIAL_OFFSET, 0, ITEM_MAGNET)
	elif luck < espresso_chance + magnet_chance + spritz_chance:
		_drop(Pickup.Kind.SPRITZ, at + SPECIAL_OFFSET, 0, ITEM_SPRITZ)
	elif luck < total:
		_drop(Pickup.Kind.AMP, at + SPECIAL_OFFSET, 0, ITEM_AMP)


## Things worth walking to: everything but the XP gems.
func specials() -> Array[Pickup]:
	return _items.filter(func(item: Pickup) -> bool: return item.kind != Pickup.Kind.GEM)


func attract_all() -> void:
	for item: Pickup in _items:
		item.flying = true


func _drop_gem(at: Vector2, xp: int) -> void:
	var gem: Pickup = _farthest_gem() if _items.size() >= max_gems else null
	if gem == null:
		_drop(Pickup.Kind.GEM, at, xp, _gem_frame(xp))
		return
	# Bring the gem Leo left furthest behind to the new place, with its XP, so none is ever lost.
	gem.position = at
	gem.value += xp
	gem.frame = _gem_frame(gem.value)


func _farthest_gem() -> Pickup:
	var found: Pickup = null
	var farthest: float = 0.0
	for item: Pickup in _items:
		var distance: float = item.position.distance_squared_to(_ctx.leo.position)
		if item.kind == Pickup.Kind.GEM and not item.flying and distance > farthest:
			farthest = distance
			found = item
	return found


func _gem_frame(xp: int) -> int:
	if xp >= BIG_FROM:
		return GEM_BIG
	return GEM_MEDIUM if xp >= MEDIUM_FROM else GEM_SMALL


func _drop(kind: Pickup.Kind, at: Vector2, value: int, item: int) -> void:
	var pickup: Pickup = _pool.pop_back() if not _pool.is_empty() else PICKUP_SCENE.instantiate()
	if pickup.get_parent() == null:
		add_child(pickup)
	pickup.kind = kind
	pickup.value = value
	pickup.position = at
	pickup.frame = item
	pickup.flying = false
	pickup.speed = FLY_START
	pickup.visible = true
	_items.append(pickup)


func _physics_process(delta: float) -> void:
	var leo: Vector2 = _ctx.leo.center()
	var reach: float = _ctx.stats.pickup_radius * _ctx.stats.pickup_radius
	for i: int in range(_items.size() - 1, -1, -1):
		var item: Pickup = _items[i]
		if not item.flying:
			item.flying = item.position.distance_squared_to(leo) < reach
			continue
		item.speed += FLY_ACCELERATION * delta
		item.position = item.position.move_toward(leo, item.speed * delta)
		if item.position.distance_squared_to(leo) < CATCH_DISTANCE * CATCH_DISTANCE:
			_items[i] = _items[-1]
			_items.pop_back()
			item.visible = false
			_pool.append(item)
			_collect(item)


func _collect(item: Pickup) -> void:
	match item.kind:
		Pickup.Kind.GEM:
			_ctx.sounds.play(&"gem")
			xp_collected.emit(item.value)
		Pickup.Kind.ESPRESSO:
			_ctx.sounds.play(&"heal")
			_ctx.effects.text(_ctx.leo.position + Vector2(0.0, -48.0), "ESPRESSO!", Effects.HEAL)
			espresso_collected.emit(espresso_health)
		Pickup.Kind.MAGNET:
			_ctx.sounds.play(&"card")
			_ctx.effects.text(_ctx.leo.position + Vector2(0.0, -48.0), "GOLDEN PICK!", Effects.PARTY)
			attract_all()
		Pickup.Kind.SPRITZ:
			_ctx.sounds.play(&"power")
			spritz_collected.emit()
		Pickup.Kind.AMP:
			_ctx.sounds.play(&"power")
			amp_collected.emit()
