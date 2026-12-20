extends GutTest
## SaveSystem round trips. Uses its own files in user:// so real saves are never touched.

const TEST_SETTINGS_PATH: String = "user://test_settings.cfg"
const TEST_SAVE_PATH: String = "user://test_savegame.json"
const FLOAT_MARGIN: float = 0.0001


func after_each() -> void:
	SaveSystem.delete_save(TEST_SETTINGS_PATH)
	SaveSystem.delete_save(TEST_SAVE_PATH)


func test_settings_survive_a_save_and_load() -> void:
	var settings := GameSettings.new()
	settings.master_volume = 0.35
	settings.fullscreen = true

	assert_eq(SaveSystem.save_settings(settings, TEST_SETTINGS_PATH), OK)
	var loaded: GameSettings = SaveSystem.load_settings(TEST_SETTINGS_PATH)

	assert_almost_eq(loaded.master_volume, 0.35, FLOAT_MARGIN)
	assert_true(loaded.fullscreen)


func test_missing_settings_file_gives_defaults() -> void:
	var loaded: GameSettings = SaveSystem.load_settings(TEST_SETTINGS_PATH)
	var defaults := GameSettings.new()

	assert_almost_eq(loaded.master_volume, defaults.master_volume, FLOAT_MARGIN)
	assert_eq(loaded.fullscreen, defaults.fullscreen)


func test_game_data_survives_a_save_and_load() -> void:
	var data: Dictionary = {"level": "forest", "coins": 12}

	assert_eq(SaveSystem.save_game(data, TEST_SAVE_PATH), OK)
	assert_true(SaveSystem.has_save(TEST_SAVE_PATH))
	var loaded: Dictionary = SaveSystem.load_game(TEST_SAVE_PATH)

	assert_eq(loaded.get("level"), "forest")
	assert_almost_eq(float(loaded.get("coins")), 12.0, FLOAT_MARGIN)
