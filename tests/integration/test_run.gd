extends GutTest
## Plays small pieces of a real run.

const RUN_SCENE: PackedScene = preload("res://scenes/game/run/run.tscn")
const TORTELLINO: EnemyData = preload("res://data/enemies/tortellino.tres")

var _run: Run


func before_each() -> void:
	_run = RUN_SCENE.instantiate()
	add_child_autofree(_run)


func after_each() -> void:
	get_tree().paused = false


func _crowd() -> Crowd:
	return _run.get_node("%Crowd")


func _leo() -> Leo:
	return _run.get_node("%Leo")


## Bosses only take a limited amount of damage per second, so their health is set first.
func _kill(boss: Enemy) -> void:
	boss.health = 0.0
	_crowd().hit(boss, 1.0)


func _kill_bosses() -> void:
	for boss: Enemy in _crowd().bosses():
		_kill(boss)


func test_enemies_come_by_themselves() -> void:
	_run.start(RunOptions.new())
	await wait_physics_frames(60)
	assert_gt(_crowd().alive_count(), 0)


func test_guitar_pops_an_enemy() -> void:
	_run.start(RunOptions.new())
	_crowd().spawn(TORTELLINO, Vector2(60, 0))
	await wait_physics_frames(90)
	assert_gt(_run.summary.kills, 0)


func test_xp_opens_cards_and_a_pick_continues() -> void:
	_run.start(RunOptions.new())
	(_run.get_node("%Pickups") as Pickups).xp_collected.emit(LevelTracker.FIRST_LEVEL_COST)
	await wait_physics_frames(2)
	var screen: LevelUpScreen = _run.get_node("%LevelUpScreen")
	assert_true(screen.visible)
	assert_true(get_tree().paused)
	screen.hide()
	screen.card_picked.emit(_run.cards[0])
	assert_false(get_tree().paused)


func test_lost_gems_never_swallow_xp() -> void:
	_run.start(RunOptions.new())
	var pickups: Pickups = _run.get_node("%Pickups")
	var enemy: Enemy = _crowd().spawn(TORTELLINO, Vector2(4000, 0))
	for i: int in pickups.max_gems + 20:
		pickups.drop_from(enemy)
	enemy.position = Vector2(100, 0)
	pickups.drop_from(enemy)
	var close: int = 0
	for item: Pickup in pickups.get_children():
		if item.position.distance_to(Vector2(100, 0)) < 1.0:
			close += 1
	assert_eq(close, 1)


func test_nick_punches_leo_and_swears_when_beaten() -> void:
	_run.start(RunOptions.new())
	_leo().invincible = true
	var nick: EnemyData = load("res://data/enemies/nick.tres")
	watch_signals(_crowd())
	(_run.get_node("World/Leo/Guitar") as Guitar).set_physics_process(false)
	var enemy: Enemy = _crowd().spawn(nick, Vector2(28.0, 0.0), 1000.0)
	await wait_physics_frames(70)
	assert_signal_emitted_with_parameters(_crowd(), "leo_touched", [nick.punch_damage], 0)
	_kill(enemy)
	var effects: Effects = _run._ctx.effects
	assert_true(effects._words.any(func(word: Effects.Word) -> bool: return word.text == nick.last_words))
	await wait_physics_frames(3)
	assert_false(enemy.alive)


func test_leo_goes_down() -> void:
	_run.ending_delay = 0.05
	watch_signals(_run)
	_run.start(RunOptions.new())
	_leo().take_damage(9999.0)
	await wait_for_signal(_run.finished, 2.0)
	assert_signal_emitted(_run, "finished")
	assert_false(_run.summary.won)


func test_mati_joins_when_starting_late() -> void:
	_run.start(RunOptions.at(172.0, 9))
	assert_true((_run.get_node("%Squad") as Squad).has_friend(&"mati"))
	assert_true(_run.summary.is_test)


func test_duo_boss_arrives_and_partner_gets_angry() -> void:
	_run.start(RunOptions.at(179.9, 1))
	_leo().invincible = true
	var intro: IntroScreen = _run.get_node("%IntroScreen")
	await wait_physics_frames(30)
	assert_true(intro.visible)
	intro.close()
	var bosses: Array[Enemy] = _crowd().bosses()
	assert_eq(bosses.size(), 2)
	_kill(bosses[0])
	assert_true((bosses[1] as Boss).enraged)
	var effects: Effects = _run._ctx.effects
	assert_true(effects._words.any(func(word: Effects.Word) -> bool: return word.text == "NEJ! MY LOVE!"))
	_kill_bosses()
	assert_false((_run.get_node("%Director") as Director).boss_is_here())


func test_beating_the_last_boss_wins() -> void:
	_run.ending_delay = 0.05
	_run.start(RunOptions.at(539.9, 1))
	_leo().invincible = true
	var intro: IntroScreen = _run.get_node("%IntroScreen")
	await wait_physics_frames(30)
	intro.close()
	_kill_bosses()
	await wait_for_signal(_run.finished, 2.0)
	assert_true(_run.summary.won)
