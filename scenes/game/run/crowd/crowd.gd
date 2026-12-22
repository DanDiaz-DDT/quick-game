class_name Crowd
extends Node2D
## Owns every enemy: spawns them from a pool, moves them in one loop, and answers
## "who is near here?" for the guitar and the friends.

signal enemy_died(enemy: Enemy)
signal leo_touched(damage: float)

const ENEMY_SCENE: PackedScene = preload("res://scenes/game/run/crowd/enemy.tscn")
const NAME_TAG_SCENE: PackedScene = preload("res://scenes/game/run/crowd/name_tag.tscn")
## Neighbours are checked for one third of the crowd per tick.
const SEPARATION_STEPS: int = 3
const SEPARATION_FORCE: float = 46.0

## Enemies further away than this come back in on the other side, so the crowd never gets lost.
@export var leash: float = 330.0

## Circles to walk around: x, y, radius. Set by Run when the piazza changes.
var obstacles: Array[Vector3] = []

var _ctx: RunContext
var _enemies: Array[Enemy] = []
var _positions: PackedVector2Array = PackedVector2Array()
var _pool: Array[Enemy] = []
var _grid: SpatialGrid = SpatialGrid.new()
var _step: int = 0


func setup(context: RunContext) -> void:
	_ctx = context


func alive_count() -> int:
	return _enemies.size()


## The whole crowd, bosses included. Only for looking, please.
func everyone() -> Array[Enemy]:
	return _enemies


func count_of(data: EnemyData) -> int:
	var count: int = 0
	for enemy: Enemy in _enemies:
		if enemy.alive and enemy.data == data:
			count += 1
	return count


func spawn(data: EnemyData, at: Vector2, health_scale: float = 1.0) -> Enemy:
	var enemy: Enemy = _pool.pop_back() if not _pool.is_empty() else ENEMY_SCENE.instantiate()
	if enemy.get_parent() == null:
		add_child(enemy)
	enemy.position = at
	enemy.brain = EnemyBrain.for_data(data, _ctx)
	enemy.setup(data, health_scale)
	if data.display_name != "":
		var tag: Label = NAME_TAG_SCENE.instantiate()
		tag.text = data.display_name
		enemy.add_child(tag)
	_enemies.append(enemy)
	return enemy


## Bosses are their own scenes, but live and get hit like everyone else.
func adopt(boss: Enemy, at: Vector2) -> void:
	add_child(boss)
	boss.position = at
	_enemies.append(boss)


func _physics_process(delta: float) -> void:
	_remove_dead()
	var leo_position: Vector2 = _ctx.leo.position
	_step = (_step + 1) % SEPARATION_STEPS
	_positions.resize(_enemies.size())
	for i: int in _enemies.size():
		_positions[i] = _enemies[i].position
	_grid.rebuild(_positions, leo_position)
	for i: int in _enemies.size():
		var enemy: Enemy = _enemies[i]
		if i % SEPARATION_STEPS == _step:
			enemy.separation = _separation(i)
			_walk_around(enemy)
		enemy.tick(delta, leo_position)
		if not enemy.is_boss and enemy.position.distance_squared_to(leo_position) > leash * leash:
			enemy.position = leo_position + (leo_position - enemy.position).normalized() * leash * 0.9
	_touch_leo()


func hit(enemy: Enemy, damage: float, push: Vector2 = Vector2.ZERO) -> void:
	if not enemy.alive:
		return
	enemy.take_damage(damage, push)
	_ctx.effects.damage_number(enemy.center(), damage)
	if enemy.health <= 0.0:
		enemy.alive = false
		enemy_died.emit(enemy)


## Hits everyone in the circle, except enemies already in [param already_hit]. Returns how many.
func hit_circle(center: Vector2, radius: float, damage: float, push: float, already_hit: Dictionary[Enemy, bool] = {}) -> int:
	var count: int = 0
	for enemy: Enemy in in_circle(center, radius):
		if already_hit.has(enemy):
			continue
		already_hit[enemy] = true
		hit(enemy, damage, (enemy.center() - center).normalized() * push)
		count += 1
	return count


func in_circle(center: Vector2, radius: float) -> Array[Enemy]:
	var found: Array[Enemy] = []
	for i: int in _grid.near(center, radius + SpatialGrid.CELL):
		if i >= _enemies.size() or not _enemies[i].alive:
			continue
		var reach: float = radius + _enemies[i].data.radius
		if _enemies[i].center().distance_squared_to(center) < reach * reach:
			found.append(_enemies[i])
	return found


## The [param count] closest living enemies, closest first.
func nearest(from: Vector2, count: int, max_distance: float) -> Array[Enemy]:
	var close: Array[Enemy] = []
	var limit: float = max_distance * max_distance
	for enemy: Enemy in _enemies:
		if enemy.alive and enemy.center().distance_squared_to(from) < limit:
			close.append(enemy)
	close.sort_custom(func(a: Enemy, b: Enemy) -> bool:
		return a.center().distance_squared_to(from) < b.center().distance_squared_to(from))
	if close.size() > count:
		close.resize(count)
	return close


func bosses() -> Array[Enemy]:
	return _enemies.filter(func(enemy: Enemy) -> bool: return enemy.is_boss and enemy.alive)


func boost_near(center: Vector2, radius: float, seconds: float) -> void:
	for enemy: Enemy in in_circle(center, radius):
		if not enemy.is_boss:
			enemy.boost(seconds)


func slow_near(center: Vector2, radius: float, seconds: float, speed_share: float) -> void:
	for enemy: Enemy in in_circle(center, radius):
		enemy.slow(seconds, speed_share)


## Everyone but the bosses vanishes (used when the final boss falls).
func clear() -> void:
	for enemy: Enemy in _enemies:
		if enemy.alive:
			_ctx.effects.puff(enemy.center(), enemy.data.puff_color)
			enemy.alive = false


func _separation(index: int) -> Vector2:
	var me: Enemy = _enemies[index]
	var push := Vector2.ZERO
	for other: int in _grid.near(_positions[index], me.data.radius + 8.0):
		if other == index:
			continue
		var away: Vector2 = _positions[index] - _positions[other]
		var room: float = me.data.radius + _enemies[other].data.radius
		var distance: float = away.length()
		if distance < room:
			push += (away / distance if distance > 0.1 else Vector2.from_angle(index)) * (1.0 - distance / room)
	return push.limit_length(1.5) * SEPARATION_FORCE * (1.0 - me.data.heaviness)


func _walk_around(enemy: Enemy) -> void:
	for circle: Vector3 in obstacles:
		var away := Vector2(enemy.position.x - circle.x, enemy.position.y - circle.y)
		if away.length_squared() < circle.z * circle.z:
			enemy.position = Vector2(circle.x, circle.y) + away.normalized() * circle.z


## For enemies with their own way of hitting him.
func hurt_leo(damage: float) -> void:
	leo_touched.emit(damage)


func _touch_leo() -> void:
	var worst: float = 0.0
	for enemy: Enemy in in_circle(_ctx.leo.center(), _ctx.leo.radius):
		if not enemy.harmless:
			worst = maxf(worst, enemy.data.touch_damage)
	if worst > 0.0:
		leo_touched.emit(worst)


func _remove_dead() -> void:
	for i: int in range(_enemies.size() - 1, -1, -1):
		var enemy: Enemy = _enemies[i]
		if enemy.alive:
			continue
		_enemies[i] = _enemies[-1]
		_enemies.pop_back()
		enemy.visible = false
		if enemy.is_boss:
			enemy.queue_free()
		else:
			for tag: Node in enemy.get_children():
				tag.queue_free()
			_pool.append(enemy)
