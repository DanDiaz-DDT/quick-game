class_name ShotField
extends Node2D
## Moves all flying things of one side and checks what they hit. Shots are reused, not recreated.

signal leo_hit(damage: float)

const SHOT_SCENE: PackedScene = preload("res://scenes/game/run/shots/shot.tscn")
const PUSH: float = 55.0
## Part of the damage that everyone around the hit gets when a note explodes.
const BLAST_SHARE: float = 0.6

## True: hits Leo. False: hits the crowd.
@export var hostile: bool = false
@export var shot_radius: float = 4.0
@export var max_shots: int = 200

var _ctx: RunContext
var _shots: Array[Shot] = []
var _pool: Array[Shot] = []


func setup(context: RunContext) -> void:
	_ctx = context


func fire(from: Vector2, velocity: Vector2, damage: float, item: int, life: float, pierce: int = 0, blast: float = 0.0) -> void:
	if _shots.size() >= max_shots:
		return
	var shot: Shot = _pool.pop_back() if not _pool.is_empty() else SHOT_SCENE.instantiate()
	if shot.get_parent() == null:
		add_child(shot)
	shot.position = from
	shot.velocity = velocity
	shot.damage = damage
	shot.life = life
	shot.pierce = pierce
	shot.blast = blast
	shot.frame = item
	shot.already_hit.clear()
	shot.visible = true
	_shots.append(shot)


func clear() -> void:
	for shot: Shot in _shots:
		shot.life = 0.0


func _physics_process(delta: float) -> void:
	for i: int in range(_shots.size() - 1, -1, -1):
		var shot: Shot = _shots[i]
		shot.life -= delta
		shot.position += shot.velocity * delta
		if shot.life > 0.0:
			if hostile:
				_check_leo(shot)
			else:
				_check_crowd(shot)
		if shot.life <= 0.0:
			_retire(i)


func _check_leo(shot: Shot) -> void:
	var reach: float = shot_radius + _ctx.leo.radius
	if shot.position.distance_squared_to(_ctx.leo.center()) < reach * reach:
		shot.life = 0.0
		leo_hit.emit(shot.damage)


func _check_crowd(shot: Shot) -> void:
	for enemy: Enemy in _ctx.crowd.in_circle(shot.position, shot_radius):
		if shot.already_hit.has(enemy):
			continue
		shot.already_hit[enemy] = true
		_ctx.crowd.hit(enemy, shot.damage, shot.velocity.normalized() * PUSH)
		if shot.blast > 0.0:
			_ctx.crowd.hit_circle(shot.position, shot.blast, shot.damage * BLAST_SHARE, PUSH, shot.already_hit)
			_ctx.effects.flash(shot.position, shot.blast)
		shot.pierce -= 1
		if shot.pierce < 0:
			shot.life = 0.0
			return


func _retire(index: int) -> void:
	var shot: Shot = _shots[index]
	_shots[index] = _shots[-1]
	_shots.pop_back()
	shot.visible = false
	_pool.append(shot)
