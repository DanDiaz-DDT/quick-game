extends GutTest
## The rules of a run that don't need a running game: XP, cards, stats, the grid and the data files.


func _cards() -> Array[CardData]:
	var cards: Array[CardData] = []
	for id: String in ["a", "b", "c", "d"]:
		var card := CardData.new()
		card.id = id
		card.max_level = 2
		cards.append(card)
	return cards


func test_enough_xp_levels_up_and_keeps_the_rest() -> void:
	var levels := LevelTracker.new()
	levels.add(LevelTracker.FIRST_LEVEL_COST + 2)
	assert_eq(levels.level, 2)
	assert_eq(levels.xp, 2)


func test_a_lot_of_xp_gives_every_level() -> void:
	var levels := LevelTracker.new()
	watch_signals(levels)
	levels.add(1000)
	assert_signal_emit_count(levels, "levelled_up", levels.level - 1)


func test_each_level_costs_more() -> void:
	var levels := LevelTracker.new()
	var last: int = 0
	for level: int in range(1, 40):
		levels.level = level
		assert_gt(levels.needed(), last)
		last = levels.needed()


func test_hand_has_different_cards() -> void:
	var hand: Array[CardData] = CardDeck.new(_cards(), 7).draw(3)
	assert_eq(hand.size(), 3)
	assert_ne(hand[0], hand[1])
	assert_ne(hand[1], hand[2])
	assert_ne(hand[0], hand[2])


func test_maxed_and_blocked_cards_are_not_offered() -> void:
	var cards: Array[CardData] = _cards()
	var deck := CardDeck.new(cards, 7)
	deck.take(cards[0])
	deck.take(cards[0])
	deck.set_blocked(cards[1].id, true)
	var hand: Array[CardData] = deck.draw(4)
	assert_eq(hand.size(), 2)
	assert_does_not_have(hand, cards[0])
	assert_does_not_have(hand, cards[1])


func test_card_changes_stat() -> void:
	var stats := RunStats.new()
	var card := CardData.new()
	card.stat = &"damage"
	card.amount = 2.0
	card.multiply = true
	stats.apply_card(card)
	assert_almost_eq(stats.damage, 20.0, 0.001)
	card.multiply = false
	stats.apply_card(card)
	assert_almost_eq(stats.damage, 22.0, 0.001)


func test_grid_finds_neighbours_even_far_outside() -> void:
	var grid := SpatialGrid.new()
	var spots := PackedVector2Array([Vector2(5, 5), Vector2(12, 0), Vector2(200, 200), Vector2(9999, 0)])
	grid.rebuild(spots, Vector2.ZERO)
	var near: PackedInt32Array = grid.near(Vector2.ZERO, 20.0)
	assert_true(near.has(0))
	assert_true(near.has(1))
	assert_false(near.has(2))
	assert_true(grid.near(Vector2(9999, 0), 5.0).has(3))


func test_clock_text() -> void:
	assert_eq(RunSummary.clock(0.0), "0:00")
	assert_eq(RunSummary.clock(65.9), "1:05")
	assert_eq(RunSummary.clock(600.0), "10:00")


func test_every_card_file_works() -> void:
	var files: PackedStringArray = ResourceLoader.list_directory("res://data/cards")
	assert_gt(files.size(), 9)
	for file: String in files:
		var card: CardData = load("res://data/cards/" + file)
		assert_ne(card.title, "", file)
		if card.friend != null:
			assert_not_null(card.friend.attack_scene, file)
		else:
			assert_true(RunStats.new().get(card.stat) is float, "%s changes '%s'" % [file, card.stat])


func test_waves_have_a_weight_for_every_kind() -> void:
	var last_start: float = -1.0
	for file: String in ResourceLoader.list_directory("res://data/waves"):
		var phase: WavePhase = load("res://data/waves/" + file)
		assert_eq(phase.kinds.size(), phase.weights.size(), file)
		assert_gt(phase.start_time, last_start, file)
		last_start = phase.start_time


func test_picture_fills_the_screen_with_square_pixels() -> void:
	for screen: Vector2i in [Vector2i(1170, 1992), Vector2i(780, 1328), Vector2i(1920, 950), Vector2i(2560, 1300), Vector2i(828, 1500)]:
		var picture: Vector2i = PixelScale.picture_size(screen)
		assert_gte(picture.x, PixelScale.DESIGN_SIZE.x)
		assert_gte(picture.y, PixelScale.DESIGN_SIZE.y)
		var scale: int = mini(floori(float(screen.x) / picture.x), floori(float(screen.y) / picture.y))
		assert_lt(screen.x - picture.x * scale, scale, "bar on the side at %s" % screen)
		assert_lt(screen.y - picture.y * scale, scale, "bar at the top at %s" % screen)


func test_tiny_window_keeps_the_design_size() -> void:
	assert_eq(PixelScale.picture_size(Vector2i(100, 100)), PixelScale.DESIGN_SIZE)
