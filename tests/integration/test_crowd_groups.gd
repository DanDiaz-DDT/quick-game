extends GutTest
## Pigeons first, Swedish fika from the moment Paul and Aspen arrive.

const RUN_SCENE: PackedScene = preload("res://scenes/game/run/run.tscn")
const FIKA: Array[EnemyData] = [
	preload("res://data/enemies/kanelbulle.tres"),
	preload("res://data/enemies/chokladboll.tres"),
	preload("res://data/enemies/semla.tres"),
	preload("res://data/enemies/prinsesstarta.tres"),
]
const TRIES: int = 60

var _run: Run


func before_each() -> void:
	_run = RUN_SCENE.instantiate()
	add_child_autofree(_run)


func after_each() -> void:
	get_tree().paused = false


func test_fika_comes_with_the_first_bosses() -> void:
	var director: Director = _run.get_node("%Director")
	var first_boss: float = director.encounters[0].time
	for phase: WavePhase in director.phases:
		assert_eq(phase.kinds.size(), phase.weights.size())
		var has_fika: bool = phase.kinds.any(func(kind: EnemyData) -> bool: return FIKA.has(kind))
		assert_eq(has_fika, phase.start_time >= first_boss, "wave at %d s" % int(phase.start_time))


func test_crazy_moments_only_use_groups_that_are_here() -> void:
	var chaos: Chaos = _run.get_node("%Chaos")
	var early: Dictionary[ChaosTheme, bool] = {}
	var late: Dictionary[ChaosTheme, bool] = {}
	for i: int in TRIES:
		early[chaos.pick_theme(100.0)] = true
		late[chaos.pick_theme(300.0)] = true
	assert_eq(early.size(), 1)
	assert_eq(late.size(), 2)


func test_leo_starts_between_the_cathedral_and_neptune() -> void:
	_run.start(RunOptions.new())
	var piazza: Piazza = _run.get_node("%Piazza")
	assert_not_null(piazza.find_child("CathedralPicture", true, false))
	var leo: Leo = _run.get_node("%Leo")
	for circle: Vector3 in piazza.obstacles:
		assert_gt(leo.position.distance_to(Vector2(circle.x, circle.y)), circle.z + leo.radius)
