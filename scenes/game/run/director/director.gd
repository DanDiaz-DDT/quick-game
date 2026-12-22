class_name Director
extends Node
## The clock of the run: decides which enemies come, how many, and when the bosses arrive.

signal boss_incoming(encounter: BossEncounter)
signal boss_started(encounter: BossEncounter, bosses: Array[Boss])
signal boss_beaten(encounter: BossEncounter)
signal final_boss_beaten

@export var phases: Array[WavePhase] = []
@export var encounters: Array[BossEncounter] = []
## Just outside the screen, so enemies walk in from every side.
@export var spawn_margin: float = 26.0
## Enemy health = 1 + minute * this + minute² * the next one.
@export var health_per_minute: float = 0.28
@export var health_per_minute_squared: float = 0.09
## Hits on Leo get harder by this much every minute.
@export var danger_per_minute: float = 0.15
## While a boss is here, only this share of the usual crowd comes.
@export_range(0.0, 1.0) var crowd_during_boss: float = 0.55
@export var boss_distance: float = 120.0

@export_group("Endless")
## Boss fights after Daniel, in this order. The last one repeats forever.
@export var endless_encounters: Array[BossEncounter] = []
## Seconds between two boss arrivals, and the shortest rest after a fight.
@export var endless_gap: float = 120.0
@export var endless_rest: float = 40.0
## Boss health in the first endless fight, and how much is added every fight.
@export var endless_first_health: float = 1.5
@export var endless_health_step: float = 0.5

var time: float = 0.0
var running: bool = false
var is_endless: bool = false

var _ctx: RunContext
var _spawn_left: float = 0.5
var _next_encounter: int = 0
var _current: BossEncounter
var _bosses_alive: Array[Boss] = []
var _endless_fights: int = 0
var _next_endless_time: float = 0.0
var _boss_health: float = 1.0


func setup(context: RunContext, start_time: float) -> void:
	_ctx = context
	time = start_time
	while _next_encounter < encounters.size() and encounters[_next_encounter].time < start_time:
		_next_encounter += 1
	_ctx.crowd.enemy_died.connect(_on_enemy_died)
	running = true


## Daniel is beaten and the player wants more.
func start_endless() -> void:
	is_endless = true
	running = true
	_next_endless_time = time + endless_gap


func health_scale() -> float:
	var minute: float = time / RunSummary.SECONDS_PER_MINUTE
	return 1.0 + minute * health_per_minute + minute * minute * health_per_minute_squared


func danger() -> float:
	return 1.0 + time / RunSummary.SECONDS_PER_MINUTE * danger_per_minute


func boss_is_here() -> bool:
	return _current != null


func current_phase() -> WavePhase:
	var found: WavePhase = phases[0]
	for phase: WavePhase in phases:
		if phase.start_time <= time:
			found = phase
	return found


func _physics_process(delta: float) -> void:
	if not running:
		return
	time += delta
	if _current == null:
		_current = _due_encounter()
		if _current != null:
			boss_incoming.emit(_current)
	_spawn_left -= delta
	if _spawn_left <= 0.0:
		var phase: WavePhase = current_phase()
		_spawn_left = phase.spawn_interval
		_spawn_group(phase)


## The boss fight that should start now, or null.
func _due_encounter() -> BossEncounter:
	if is_endless:
		if time < _next_endless_time:
			return null
		var fight: BossEncounter = endless_encounters[mini(_endless_fights, endless_encounters.size() - 1)]
		_boss_health = endless_first_health + endless_health_step * _endless_fights
		_endless_fights += 1
		_next_endless_time = time + endless_gap
		return fight
	if _next_encounter < encounters.size() and time >= encounters[_next_encounter].time:
		_next_encounter += 1
		return encounters[_next_encounter - 1]
	return null


## Where boss number [param index] lands, seen from Leo: left and right above him, then below him.
func _boss_place(index: int) -> Vector2:
	var side: float = 1.0 if index % 2 == 0 else -1.0
	var above: float = -1.0 if index < 2 else 1.0
	return Vector2(side * boss_distance * 0.6, above * boss_distance)


## Called after the introduction.
func start_boss_fight() -> void:
	for scene: PackedScene in _current.bosses:
		var boss: Boss = scene.instantiate()
		_ctx.crowd.adopt(boss, _ctx.leo.position + _boss_place(_bosses_alive.size()))
		boss.prepare(_ctx, _boss_health)
		boss.fall_from_sky()
		_bosses_alive.append(boss)
	boss_started.emit(_current, _bosses_alive.duplicate())


func _spawn_group(phase: WavePhase) -> void:
	var limit: int = phase.max_alive
	if boss_is_here():
		limit = roundi(limit * crowd_during_boss)
	for i: int in phase.group_size:
		if _ctx.crowd.alive_count() >= limit:
			return
		var kind: EnemyData = _pick_kind(phase)
		if kind.max_at_once > 0 and _ctx.crowd.count_of(kind) >= kind.max_at_once:
			kind = phase.kinds[0]
		_ctx.crowd.spawn(kind, _spawn_point(), health_scale())


func _pick_kind(phase: WavePhase) -> EnemyData:
	var total: float = 0.0
	for weight: float in phase.weights:
		total += weight
	var roll: float = randf() * total
	for i: int in phase.kinds.size():
		roll -= phase.weights[i]
		if roll <= 0.0:
			return phase.kinds[i]
	return phase.kinds[0]


## A random point on a rectangle just outside what the camera shows.
func _spawn_point() -> Vector2:
	var half: Vector2 = _ctx.leo.get_viewport_rect().size * 0.5 + Vector2(spawn_margin, spawn_margin)
	# Wide desktop screens would make everyone walk for ages, so the box is limited.
	half = half.min(Vector2(260.0, 220.0))
	var edge: float = randf() * (half.x + half.y)
	var at: Vector2
	if edge < half.x:
		at = Vector2(randf_range(-half.x, half.x), half.y * (1.0 if randf() < 0.5 else -1.0))
	else:
		at = Vector2(half.x * (1.0 if randf() < 0.5 else -1.0), randf_range(-half.y, half.y))
	return _ctx.leo.position + at


func _on_enemy_died(enemy: Enemy) -> void:
	if not enemy.is_boss or _current == null:
		return
	var boss: Boss = enemy as Boss
	_bosses_alive.erase(boss)
	if not _bosses_alive.is_empty():
		for partner: Boss in _bosses_alive:
			# Only Paul and Aspen are a duo; Shuvro does not care about anyone.
			if boss.partner_line != "" and partner.partner_line != "":
				partner.lose_partner()
		return
	var beaten: BossEncounter = _current
	_current = null
	_next_endless_time = maxf(_next_endless_time, time + endless_rest)
	boss_beaten.emit(beaten)
	if beaten.is_final and not is_endless:
		running = false
		final_boss_beaten.emit()
