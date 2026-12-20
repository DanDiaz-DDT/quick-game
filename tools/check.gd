extends SceneTree
## Headless project check: loads every script and scene outside addons/ and exits with 1 on any error.
## Run through tools/dev.py check (which also imports the project first).

const SKIP_DIRS: PackedStringArray = ["res://.godot", "res://addons", "res://art_src", "res://build", "res://docs", "res://tools"]
const SCRIPT_EXTENSIONS: PackedStringArray = ["gd"]
const SCENE_EXTENSIONS: PackedStringArray = ["tscn", "scn"]


func _initialize() -> void:
	var files: PackedStringArray = []
	_collect_files("res://", files)
	var failures: PackedStringArray = []
	var checked: int = 0
	for path: String in files:
		var extension: String = path.get_extension()
		if extension in SCRIPT_EXTENSIONS:
			checked += 1
			_check_script(path, failures)
		elif extension in SCENE_EXTENSIONS:
			checked += 1
			_check_scene(path, failures)
	for failure: String in failures:
		printerr("CHECK FAILED: ", failure)
	print("CHECK: %d files checked, %d failed" % [checked, failures.size()])
	quit(1 if failures.size() > 0 else 0)


func _collect_files(dir_path: String, out: PackedStringArray) -> void:
	for skip: String in SKIP_DIRS:
		if dir_path.trim_suffix("/") == skip:
			return
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	for file: String in dir.get_files():
		out.append(dir_path.path_join(file))
	for sub_dir: String in dir.get_directories():
		_collect_files(dir_path.path_join(sub_dir), out)


func _check_script(path: String, failures: PackedStringArray) -> void:
	var script := ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as Script
	if script == null:
		failures.append("%s did not load" % path)
	elif not script.can_instantiate():
		failures.append("%s has errors (cannot be instantiated)" % path)


func _check_scene(path: String, failures: PackedStringArray) -> void:
	var scene := ResourceLoader.load(path) as PackedScene
	if scene == null or not scene.can_instantiate():
		failures.append("%s did not load" % path)
		return
	var node: Node = scene.instantiate()
	if node == null:
		failures.append("%s could not be instantiated" % path)
		return
	node.free()
