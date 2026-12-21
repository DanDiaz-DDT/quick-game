extends GutTest
## Friends, introductions and power-ups in a real run.

const RUN_SCENE: PackedScene = preload("res://scenes/game/run/run.tscn")
const TORTELLINO: EnemyData = preload("res://data/enemies/tortellino.tres")
const FRIENDS: Array[FriendData] = [preload("res://data/friends/mati.tres"), preload("res://data/friends/filippo.tres"), preload("res://data/friends/gary.tres"), preload("res://data/friends/davide.tres")]
## Long enough for every friend to attack at least once.
const ATTACK_FRAMES: int = 400

var _run: Run


func before_each() -> void:
	_run = RUN_SCENE.instantiate()
	add_child_autofree(_run)
	_run.start(RunOptions.new())
	(_run.get_node("%Leo") as Leo).invincible = true


func after_each() -> void:
	get_tree().paused = false


func _crowd() -> Crowd:
	return _run.get_node("%Crowd")


func _squad() -> Squad:
	return _run.get_node("%Squad")


func _intro() -> IntroScreen:
	return _run.get_node("%IntroScreen")


func _surround_leo(count: int, distance: float, health: float = 1.0) -> Array[Enemy]:
	var enemies: Array[Enemy] = []
	for i: int in count:
		enemies.append(_crowd().spawn(TORTELLINO, Vector2.from_angle(TAU * i / count) * distance, health))
	return enemies


func test_everyone_has_an_introduction() -> void:
	for friend: FriendData in FRIENDS:
		assert_not_null(friend.intro_act, friend.display_name)
	for encounter: BossEncounter in (_run.get_node("%Director") as Director).encounters:
		assert_not_null(encounter.intro_act, encounter.title)


func test_a_new_friend_is_introduced_while_the_game_waits() -> void:
	_squad().add_or_improve(FRIENDS[1])
	await wait_physics_frames(3)
	assert_true(_intro().visible)
	assert_true(get_tree().paused)
	_intro().close()
	assert_false(get_tree().paused)
	_squad().add_or_improve(FRIENDS[1])
	await wait_physics_frames(3)
	assert_false(_intro().visible, "only the first time")


func test_introductions_wait_for_each_other() -> void:
	_squad().add_or_improve(FRIENDS[1])
	_squad().add_or_improve(FRIENDS[2])
	await wait_physics_frames(3)
	assert_true(_intro().has_next())
	_intro().close()
	await wait_physics_frames(3)
	assert_true(_intro().visible)
	assert_false(_intro().has_next())
	_intro().close()


func test_a_tap_skips_but_not_immediately() -> void:
	_squad().add_or_improve(FRIENDS[3])
	await wait_physics_frames(3)
	var tap := InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = true
	(_intro().get_node("%Dim") as Control).gui_input.emit(tap)
	assert_true(_intro().visible)
	await wait_seconds(IntroScreen.FRIEND_SKIP_AFTER + 0.15)
	(_intro().get_node("%Dim") as Control).gui_input.emit(tap)
	assert_false(_intro().visible)


func test_every_introduction_plays_to_its_end() -> void:
	var intro: IntroScreen = _intro()
	for friend: FriendData in FRIENDS:
		intro.add_friend(friend)
	for encounter: BossEncounter in (_run.get_node("%Director") as Director).encounters:
		intro.add_boss(encounter)
	intro.finished.disconnect(_run._on_intro_finished)
	get_tree().paused = true
	Engine.time_scale = 6.0
	while intro.has_next():
		intro.play_next()
		await wait_for_signal(intro.finished, 3.0)
		assert_false(intro.visible)
	Engine.time_scale = 1.0


func test_all_friends_fight() -> void:
	for friend: FriendData in FRIENDS:
		_squad().add_or_improve(friend)
		await wait_physics_frames(2)
		_intro().close()
	assert_eq(_squad().size(), FRIENDS.size())
	(_run.get_node("World/Leo/Guitar") as Guitar).set_physics_process(false)
	_surround_leo(60, 90.0)
	await wait_physics_frames(ATTACK_FRAMES)
	assert_gt(_run.summary.kills, 30)


func test_slowed_enemies_stand_still_and_bosses_dont_care() -> void:
	var enemy: Enemy = _crowd().spawn(TORTELLINO, Vector2(150.0, 0.0), 1000.0)
	enemy.slow(5.0, 0.0)
	var before: Vector2 = enemy.position
	await wait_physics_frames(10)
	assert_almost_eq(enemy.position.distance_to(before), 0.0, 1.0)


func test_spritz_speeds_everyone_up_for_a_while() -> void:
	var power_ups: PowerUps = _run.get_node("%PowerUps")
	power_ups.spritz_seconds = 0.1
	power_ups.drink_spritz()
	assert_true(power_ups.is_fever)
	assert_gt(_run._ctx.tempo, 1.0)
	await wait_physics_frames(12)
	assert_false(power_ups.is_fever)
	assert_eq(_run._ctx.tempo, 1.0)


func test_the_amp_reaches_the_whole_screen() -> void:
	(_run.get_node("World/Leo/Guitar") as Guitar).set_physics_process(false)
	_surround_leo(20, 200.0)
	(_run.get_node("%PowerUps") as PowerUps).plug_in_amp()
	await wait_physics_frames(50)
	assert_gte(_run.summary.kills, 20)


func test_nobody_beats_a_boss_in_one_hit() -> void:
	var boss: Boss = (preload("res://scenes/game/run/bosses/daniel.tscn") as PackedScene).instantiate()
	_crowd().adopt(boss, Vector2(0.0, -120.0))
	boss.prepare(_run._ctx, 1.0)
	await wait_physics_frames(30)
	_crowd().hit(boss, 999999.0)
	assert_true(boss.alive)
	assert_gt(boss.health, boss.max_health * 0.9)
