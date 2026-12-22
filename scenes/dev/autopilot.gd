class_name Autopilot
extends Node
## Dev tool: a simple bot that plays whole runs and prints how they went, for balancing.
## godot_console --headless --fixed-fps 60 --path . res://scenes/dev/autopilot.tscn -- runs=3 start=0 level=1

const RUN_SCENE: PackedScene = preload("res://scenes/game/run/run.tscn")
const DANGER_RADIUS: float = 72.0
const SHOT_RADIUS: float = 46.0
const GEM_RADIUS: float = 170.0
const MINUTE_TICKS: int = 3600
const USEC_PER_MSEC: float = 1000.0
## Card choices: this share is random, the rest prefers damage and friends like a person would.
const RANDOM_PICKS: float = 0.35
const FAVOURITES: Array[StringName] = [&"feedback", &"guitar_solo", &"encore", &"power_chord", &"louder_amp", &"new_strings", &"sound_wave", &"filippo", &"gary", &"davide", &"mati"]

var _run: Run
var _runs_left: int = 1
var _start: float = 0.0
var _level: int = 1
var _god: bool = false
## endless=1 keeps playing after Daniel; endless=2 also starts right after him (with start= and level=).
var _endless: int = 0
var _speed_log: bool = false
var _ticks: int = 0
var _worst_ms: float = 0.0
var _total_ms: float = 0.0
var _most_enemies: int = 0
var _hurt: float = 0.0
var _wander: float = 0.0
var _last_position: Vector2 = Vector2.ZERO
var _stuck: int = 0
var _boss_since: float = 0.0
var _last_usec: int = 0
## Saves a picture of the game every _shot_every ticks when a folder is given (not in headless mode).
var _shot_folder: String = ""
var _shot_every: int = 600
var _frames: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for argument: String in OS.get_cmdline_user_args():
		var pair: PackedStringArray = argument.split("=")
		match pair[0]:
			"runs": _runs_left = pair[1].to_int()
			"start": _start = pair[1].to_float()
			"level": _level = pair[1].to_int()
			"god": _god = pair[1] == "1"
			"endless": _endless = pair[1].to_int()
			"seed": seed(pair[1].to_int())
			"shots": _shot_folder = pair[1]
			"every": _shot_every = pair[1].to_int()
	_begin()


func _begin() -> void:
	_run = RUN_SCENE.instantiate()
	# This tool runs during a pause; the game itself must not.
	_run.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_run)
	_run.finished.connect(_on_finished)
	if _endless == 2:
		_run.start(RunOptions.after_daniel(_start, _level))
	else:
		_run.start(RunOptions.at(_start, _level) if _start > 0.0 else RunOptions.new())
	_run.get_node("%Leo").invincible = _god
	(_run.get_node("%Leo") as Leo).hurt.connect(func(amount: float) -> void: _hurt += amount)
	(_run.get_node("%Director") as Director).boss_started.connect(func(_e: BossEncounter, _b: Array[Boss]) -> void: _boss_since = _run.summary.time)
	(_run.get_node("%Director") as Director).boss_beaten.connect(func(e: BossEncounter) -> void:
		print("    %s beaten in %.0f s" % [e.title, _run.summary.time - _boss_since]))
	_ticks = 0
	_hurt = 0.0


func _on_finished(summary: RunSummary) -> void:
	print("RUN %s at %s, level %d, %d kills" % ["WON" if summary.won else "lost", RunSummary.clock(summary.time), summary.level, summary.kills])
	_run.queue_free()
	_runs_left -= 1
	get_tree().paused = false
	if _runs_left <= 0:
		get_tree().quit()
	else:
		_begin()


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(_run) or _run.is_queued_for_deletion():
		return
	_frames += 1
	if _shot_folder != "" and _frames % _shot_every == 0:
		get_viewport().get_texture().get_image().save_png("%s/shot_%05d.png" % [_shot_folder, _frames])
	var screen: LevelUpScreen = _run.get_node("%LevelUpScreen")
	if screen.visible and _shot_folder != "" and _frames % 60 != 0:
		return
	if screen.visible:
		_pick_card(screen)
		return
	var victory: VictoryScreen = _run.get_node("%VictoryScreen")
	if victory.visible:
		print("    Daniel beaten at %s" % RunSummary.clock(_run.summary.time))
		(victory.get_node("%MoreButton" if _endless > 0 else "%PartyButton") as Button).pressed.emit()
		return
	if get_tree().paused:
		return
	_measure()
	_steer()


func _measure() -> void:
	var now: int = Time.get_ticks_usec()
	var spent: float = (now - _last_usec) / USEC_PER_MSEC
	_last_usec = now
	_ticks += 1
	if _ticks > 2:
		_total_ms += spent
		_worst_ms = maxf(_worst_ms, spent)
	_most_enemies = maxi(_most_enemies, (_run.get_node("%Crowd") as Crowd).alive_count())
	if _ticks % MINUTE_TICKS == 0:
		var leo: Leo = _run.get_node("%Leo")
		print("  %s  level %2d  health %3.0f/%3.0f  hurt %4.0f  kills %4d  enemies max %3d  tick avg %.2f ms, worst %.1f ms  nodes %d" % [
			RunSummary.clock(_run.summary.time), _run.summary.level, leo.health, leo.stats.max_health, _hurt, _run.summary.kills, _most_enemies,
			_total_ms / MINUTE_TICKS, _worst_ms, get_tree().get_node_count()])
		_total_ms = 0.0
		_worst_ms = 0.0
		_most_enemies = 0
		_hurt = 0.0


func _pick_card(screen: LevelUpScreen) -> void:
	var list: Node = screen.get_node("%List")
	var choice: int = randi() % list.get_child_count()
	if randf() > RANDOM_PICKS:
		for i: int in list.get_child_count():
			var label: Label = list.get_child(i).get_node("%Name")
			for card: CardData in _run.cards:
				if card.title == label.text and FAVOURITES.has(card.id):
					choice = i
	(list.get_child(choice) as Button).pressed.emit()


func _steer() -> void:
	var leo: Leo = _run.get_node("%Leo")
	var crowd: Crowd = _run.get_node("%Crowd")
	var push := Vector2.ZERO
	for enemy: Enemy in crowd.in_circle(leo.center(), DANGER_RADIUS):
		var away: Vector2 = leo.center() - enemy.center()
		var room: float = maxf(away.length() - enemy.data.radius, 4.0)
		push += away.normalized() * (DANGER_RADIUS / room)
	for shot: Shot in _run.get_node("%EnemyShots").get_children():
		if shot.visible and shot.position.distance_to(leo.center()) < SHOT_RADIUS:
			var side: Vector2 = shot.velocity.orthogonal().normalized()
			push += side * signf(side.dot(leo.center() - shot.position)) * 9.0
	for thing: Node in _run.get_node("%Stage").get_children():
		if thing is DangerCircle and (thing as DangerCircle).position.distance_to(leo.position) < 40.0:
			push += (leo.position - (thing as DangerCircle).position + Vector2(0.1, 0.0)).normalized() * 12.0
	var nearest: float = GEM_RADIUS
	var gem := Vector2.ZERO
	for item: Pickup in _run.get_node("%Pickups").get_children():
		var distance: float = item.position.distance_to(leo.position)
		if item.visible and distance < nearest:
			nearest = distance
			gem = (item.position - leo.position).normalized()
	_wander += randf_range(-0.12, 0.12)
	var want: Vector2 = push + gem * 5.0 + Vector2.from_angle(_wander) * 1.5
	if leo.position.distance_to(_last_position) < 0.2:
		_stuck += 1
	else:
		_stuck = maxi(_stuck - 1, 0)
	if _stuck > 20:
		want = want.orthogonal()
		if _stuck > 60:
			_stuck = 0
	_last_position = leo.position
	_press(want.normalized())


func _press(direction: Vector2) -> void:
	for pair: Array in [[&"move_left", -direction.x], [&"move_right", direction.x], [&"move_up", -direction.y], [&"move_down", direction.y]]:
		var strength: float = pair[1]
		var action: StringName = pair[0]
		if strength > 0.0:
			Input.action_press(action, strength)
		else:
			Input.action_release(action)
