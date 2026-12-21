extends SceneTree
## Reports and checks every 3D model under res://assets/models (see docs/ASSETS.md).
##
## For each model: triangles, draw calls (mesh surfaces), materials, and every texture it
## uses with size, GPU format and mipmaps. Errors (exit code 1):
## - a texture is not VRAM compressed or has no mipmaps (Godot only "detects 3D" in the
##   editor UI, so headless imports, CI included, would ship raw textures),
## - a texture used as a normal map is not imported as one,
## - a texture is larger than MAX_TEXTURE_SIZE.
## Warnings: a model above WARN_TRIANGLES triangles or with several materials.
##
## Run through tools/dev.py: `python tools/dev.py assets` (report) or `assets --fix`
## (rewrite the texture .import settings, then the script re-imports and reports again).

const MODELS_DIR := "res://assets/models"
const MODEL_EXTENSIONS: PackedStringArray = ["glb", "gltf"]
const MAX_TEXTURE_SIZE := 2048
const WARN_TRIANGLES := 20000
const COMPRESS_MODE_VRAM := 2
const NORMAL_MAP_ENABLE := 1

var _errors: int = 0
var _fixes: int = 0


func _initialize() -> void:
	var fix: bool = OS.get_cmdline_user_args().has("--fix")
	var models: PackedStringArray = _find_models(MODELS_DIR)
	if models.is_empty():
		print("ASSETS: no models under %s" % MODELS_DIR)
		quit(0)
		return
	var total_triangles: int = 0
	for path: String in models:
		total_triangles += _report_model(path, fix)
	print("ASSETS: %d model(s), %d triangles in total, %d error(s)%s" % [
		models.size(), total_triangles, _errors, (", %d import setting(s) fixed" % _fixes) if fix else ""])
	quit(1 if _errors > 0 and not fix else 0)


func _find_models(dir_path: String) -> PackedStringArray:
	var found: PackedStringArray = []
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return found
	for sub: String in dir.get_directories():
		found.append_array(_find_models(dir_path.path_join(sub)))
	for file: String in dir.get_files():
		if MODEL_EXTENSIONS.has(file.get_extension().to_lower()):
			found.append(dir_path.path_join(file))
	return found


func _report_model(path: String, fix: bool) -> int:
	var scene: PackedScene = load(path) as PackedScene
	if scene == null:
		_error("%s: could not be loaded as a scene" % path)
		return 0
	var root: Node = scene.instantiate()
	var triangles: int = 0
	var surfaces: int = 0
	var materials: Array[Material] = []
	var normal_textures: Array[Texture2D] = []
	var textures: Array[Texture2D] = []
	for node: Node in _all_nodes(root):
		var instance: MeshInstance3D = node as MeshInstance3D
		if instance == null or instance.mesh == null:
			continue
		var mesh: Mesh = instance.mesh
		for surface: int in mesh.get_surface_count():
			surfaces += 1
			triangles += _surface_triangles(mesh, surface)
			var material: Material = instance.get_active_material(surface)
			if material != null and not materials.has(material):
				materials.append(material)
				_collect_textures(material, textures, normal_textures)
	root.free()

	print("%s\n  triangles %d | draw calls %d | materials %d" % [path, triangles, surfaces, materials.size()])
	if triangles > WARN_TRIANGLES:
		print("  WARNING: above %d triangles; decimate unless this is the hero model" % WARN_TRIANGLES)
	if materials.size() > 1:
		print("  WARNING: %d materials = %d draw calls per copy; merge into one if possible" % [materials.size(), surfaces])
	for texture: Texture2D in textures:
		_report_texture(texture, normal_textures.has(texture), fix)
	return triangles


func _all_nodes(root: Node) -> Array[Node]:
	var nodes: Array[Node] = [root]
	for child: Node in root.get_children():
		nodes.append_array(_all_nodes(child))
	return nodes


func _surface_triangles(mesh: Mesh, surface: int) -> int:
	var arrays: Array = mesh.surface_get_arrays(surface)
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	if not indices.is_empty():
		return indices.size() / 3
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	return vertices.size() / 3


func _collect_textures(material: Material, textures: Array[Texture2D], normal_textures: Array[Texture2D]) -> void:
	var base: BaseMaterial3D = material as BaseMaterial3D
	if base == null:
		return
	for parameter: BaseMaterial3D.TextureParam in BaseMaterial3D.TEXTURE_MAX:
		var texture: Texture2D = base.get_texture(parameter)
		if texture == null:
			continue
		if not textures.has(texture):
			textures.append(texture)
		if parameter == BaseMaterial3D.TEXTURE_NORMAL and not normal_textures.has(texture):
			normal_textures.append(texture)


func _report_texture(texture: Texture2D, is_normal_map: bool, fix: bool) -> void:
	var image: Image = texture.get_image()
	var format_name: String = _format_name(image.get_format()) if image != null else "?"
	var compressed: bool = image != null and image.is_compressed()
	var mipmaps: bool = image != null and image.has_mipmaps()
	var source: String = texture.resource_path
	print("  texture %s  %dx%d  %s%s%s" % [
		source.get_file() if not source.is_empty() else "(embedded)",
		texture.get_width(), texture.get_height(), format_name,
		"" if mipmaps else "  NO MIPMAPS", "  (normal map)" if is_normal_map else ""])
	if texture.get_width() > MAX_TEXTURE_SIZE or texture.get_height() > MAX_TEXTURE_SIZE:
		_error("%s: larger than %d px; downscale it in Blender (tools/blender/prepare_model.py)" % [source, MAX_TEXTURE_SIZE])

	var import_path: String = source + ".import"
	if source.is_empty() or not FileAccess.file_exists(import_path):
		if not compressed:
			_error("%s: texture is embedded, not VRAM compressed; set the model's gltf/embedded_image_handling to Extract Textures" % texture.resource_name)
		return
	var config: ConfigFile = ConfigFile.new()
	if config.load(import_path) != OK:
		_error("%s: cannot read import settings" % import_path)
		return
	var wanted: Dictionary[String, Variant] = {"compress/mode": COMPRESS_MODE_VRAM, "mipmaps/generate": true}
	if is_normal_map:
		wanted["compress/normal_map"] = NORMAL_MAP_ENABLE
	var changed: bool = false
	for key: String in wanted:
		if config.get_value("params", key, null) != wanted[key]:
			if fix:
				config.set_value("params", key, wanted[key])
				changed = true
			else:
				_error("%s: import setting %s should be %s (run `python tools/dev.py assets --fix`)" % [import_path, key, str(wanted[key])])
	if changed:
		config.save(import_path)
		_fixes += 1


func _format_name(format: Image.Format) -> String:
	for constant: String in ClassDB.class_get_enum_constants("Image", "Format"):
		if ClassDB.class_get_integer_constant("Image", constant) == format:
			return constant.trim_prefix("FORMAT_")
	return str(format)


func _error(message: String) -> void:
	_errors += 1
	print("ASSET ERROR: " + message)
