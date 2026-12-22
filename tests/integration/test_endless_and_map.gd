extends GutTest
## Beating Daniel, playing on, and finding the bosses with the minimap and the arrows.

const RUN_SCENE: PackedScene = preload("res://scenes/game/run/run.tscn")
const PIGEON: EnemyData = preload("res://data/enemies/pigeon.tres")
const DANIEL: BossEncounter = preload("res://data/bosses/encounter_3_daniel.tres")

var _run: Run


func before_each() -> void:
	_run = RUN_SCENE.instantiate()
	_run.ending_delay = 0.05
	add_child_autofree(_run)
	watch_signals(_run)


func after_each() -> void:
	get_tree().paused = false


func _crowd() -> Crowd:
	return _run.get_node("%Crowd")


func _director() -> Director:
	return _run.get_node("%Director")


func _leo() -> Leo:
	return _run.get_node("%Leo")


func _victory() -> VictoryScreen:
	return _run.get_node("%VictoryScreen")


func _kill_bosses() -> void:
	for boss: Enemy in _crowd().bosses():
		boss.health = 0.0
		(boss as Boss)._damage_room = 10.0
		_crowd().hit(boss, 1.0)


func _beat_daniel() -> void:
	_run.start(RunOptions.at(539.9, 5))
	_leo().invincible = true
	await wait_physics_frames(20)
	(_run.get_node("%IntroScreen") as IntroScreen).close()
	_kill_bosses()
	# The game is paused by then, which would stop the normal test timers too.
	await get_tree().create_timer(0.3).timeout


func test_party_right_after_daniel() -> void:
	await _beat_daniel()
	assert_signal_emitted(_run, "daniel_beaten")
	assert_true(_victory().visible)
	assert_true(get_tree().paused)
	assert_signal_not_emitted(_run, "finished")
	_victory()._party.pressed.emit()
	assert_signal_emitted(_run, "finished")
	assert_true(_run.summary.won)


func test_playing_on_and_losing_still_counts_as_a_win() -> void:
	await _beat_daniel()
	var time: float = _run.summary.time
	_victory()._more.pressed.emit()
	assert_false(get_tree().paused)
	await wait_physics_frames(30)
	assert_gt(_run.summary.time, time)
	assert_gt(_crowd().alive_count(), 0)
	_leo().invincible = false
	_leo()._shield_left = 0.0
	_leo().take_damage(99999.0)
	await wait_for_signal(_run.finished, 2.0)
	assert_true(_run.summary.won)


func test_quitting_after_daniel_leads_to_the_party() -> void:
	_run.start(RunOptions.after_daniel(570.0, 5))
	_run._open_pause()
	(_run.get_node("%PauseMenu") as PauseMenu).menu_pressed.emit()
	assert_signal_emitted(_run, "finished")
	assert_signal_not_emitted(_run, "menu_requested")
	assert_false(get_tree().paused)


func test_endless_bosses_come_back_together_and_stronger() -> void:
	_run.start(RunOptions.after_daniel(570.0, 1))
	_leo().invincible = true
	# No XP, or the card screen would stop the game in between.
	(_run.get_node("%Pickups") as Pickups).set_physics_process(false)
	var counts: Array[int] = []
	var last_health: float = 0.0
	for fight: int in 8:
		_director().time = _director()._next_endless_time
		await wait_physics_frames(2)
		var bosses: Array[Enemy] = _crowd().bosses()
		counts.append(bosses.size())
		var places: Dictionary[Vector2, bool] = {}
		for boss: Enemy in bosses:
			places[boss.position.snappedf(30.0)] = true
		assert_eq(places.size(), bosses.size(), "nobody lands on somebody else")
		assert_gt(_director()._boss_health, last_health)
		last_health = _director()._boss_health
		_kill_bosses()
		await wait_physics_frames(2)
		assert_false(_director().boss_is_here())
		assert_gte(_director()._next_endless_time - _director().time, _director().endless_rest - 0.1)
	assert_eq(counts, [2, 1, 1, 3, 2, 3, 4, 4] as Array[int])
	assert_signal_not_emitted(_run, "finished")


func test_arrow_shows_only_for_bosses_out_of_sight() -> void:
	_run.start(RunOptions.after_daniel(570.0, 1))
	var pointers: BossPointers = _run.get_node("%Minimap").get_node("%BossPointers")
	assert_eq(pointers.hidden_bosses().size(), 0)
	_director().time = _director()._next_endless_time
	await wait_physics_frames(2)
	var bosses: Array[Enemy] = _crowd().bosses()
	bosses[0].position = _leo().position + Vector2(20.0, 20.0)
	bosses[1].position = _leo().position + Vector2(2000.0, 0.0)
	assert_eq(pointers.hidden_bosses(), [bosses[1]] as Array[Enemy])


func test_arrows_stay_on_the_screen_and_off_the_map() -> void:
	_run.start(RunOptions.new())
	var minimap: Minimap = _run.get_node("%Minimap")
	var pointers: BossPointers = minimap.get_node("%BossPointers")
	var map_area: Rect2 = (minimap.get_node("%Frame") as Control).get_global_rect()
	var middle: Vector2 = pointers.get_viewport_rect().get_center()
	for step: int in 72:
		var place: Vector2 = pointers.arrow_place(middle + Vector2.from_angle(TAU * step / 72.0) * 900.0)
		assert_true(pointers.get_viewport_rect().has_point(place))
		assert_false(map_area.has_point(place), "arrow on the map at step %d" % step)


func test_minimap_shows_the_crowd_and_far_bosses_at_the_edge() -> void:
	_run.start(RunOptions.new())
	var minimap: Minimap = _run.get_node("%Minimap")
	var enemy: Enemy = _crowd().spawn(PIGEON, _leo().position + Vector2(-240.0, 120.0))
	minimap._paint()
	assert_eq(minimap._image.get_pixelv(minimap.spot_of(enemy.position)), Minimap.CROWD_COLOR)
	assert_eq(minimap._image.get_pixel(Minimap.SIZE >> 1, Minimap.SIZE >> 1), Minimap.LEO_COLOR)
	enemy.is_boss = true
	enemy.position.x -= 5000.0
	minimap._blink = false
	minimap._paint()
	assert_eq(minimap._image.get_pixel(2, minimap.spot_of(enemy.position).y), Minimap.BOSS_COLOR)
	enemy.is_boss = false
