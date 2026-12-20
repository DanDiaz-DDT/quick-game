extends Node
## Saves and loads data in user://, which is browser storage (IndexedDB) on the web.
## Settings use a ConfigFile; game progress uses a JSON file (numbers come back as floats).

const SETTINGS_PATH: String = "user://settings.cfg"
const SAVE_PATH: String = "user://savegame.json"
const SETTINGS_SECTION: String = "settings"


func save_settings(settings: GameSettings, path: String = SETTINGS_PATH) -> Error:
	var config := ConfigFile.new()
	var data: Dictionary = settings.to_dict()
	for key: String in data:
		config.set_value(SETTINGS_SECTION, key, data[key])
	var error: Error = config.save(path)
	if error != OK:
		push_error("SaveSystem: could not save settings to %s (%s)" % [path, error_string(error)])
	return error


## Returns saved settings, or defaults when there is no (readable) settings file.
func load_settings(path: String = SETTINGS_PATH) -> GameSettings:
	var settings := GameSettings.new()
	var config := ConfigFile.new()
	if config.load(path) != OK or not config.has_section(SETTINGS_SECTION):
		return settings
	var data: Dictionary = {}
	for key: String in config.get_section_keys(SETTINGS_SECTION):
		data[key] = config.get_value(SETTINGS_SECTION, key)
	settings.apply_dict(data)
	return settings


func save_game(data: Dictionary, path: String = SAVE_PATH) -> Error:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		var error: Error = FileAccess.get_open_error()
		push_error("SaveSystem: could not open %s for writing (%s)" % [path, error_string(error)])
		return error
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return OK


## Returns the saved game data, or an empty Dictionary when there is no valid save.
func load_game(path: String = SAVE_PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		return parsed
	push_warning("SaveSystem: %s is not a valid save file, ignoring it" % path)
	return {}


func has_save(path: String = SAVE_PATH) -> bool:
	return FileAccess.file_exists(path)


func delete_save(path: String = SAVE_PATH) -> Error:
	if not FileAccess.file_exists(path):
		return OK
	return DirAccess.remove_absolute(path)
