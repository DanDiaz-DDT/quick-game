extends Node3D
## Dev-only scene: shows one model on a turntable under neutral light, with live
## FPS / triangles / draw calls (see docs/ASSETS.md). Set `model` in the Inspector to
## preview another .glb. Excluded from the web build (export preset exclude_filter).

const STATS_INTERVAL := 0.5

@export var model: PackedScene
@export_range(0.0, 90.0, 1.0, "suffix:°/s") var turn_speed_degrees: float = 20.0

var _stats_timer: float = 0.0

@onready var _turntable: Node3D = %Turntable
@onready var _camera: Camera3D = %Camera3D
@onready var _stats: Label = %Stats


func _ready() -> void:
	if model == null:
		_stats.text = "No model set: choose one in the Inspector (model)."
		return
	var instance: Node = model.instantiate()
	_turntable.add_child(instance)
	_frame_camera(_model_bounds(instance))


func _process(delta: float) -> void:
	_turntable.rotate_y(deg_to_rad(turn_speed_degrees) * delta)
	_stats_timer += delta
	if _stats_timer >= STATS_INTERVAL and model != null:
		_stats_timer = 0.0
		_stats.text = "%s\nFPS %d | triangles %d | draw calls %d (incl. shadows, ground, sky)" % [
			model.resource_path.get_file(),
			Engine.get_frames_per_second(),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		]


func _model_bounds(root: Node) -> AABB:
	var bounds: AABB = AABB()
	var first: bool = true
	for node: Node in root.find_children("*", "VisualInstance3D", true, false):
		var visual: VisualInstance3D = node as VisualInstance3D
		var box: AABB = visual.global_transform * visual.get_aabb()
		bounds = box if first else bounds.merge(box)
		first = false
	return bounds


func _frame_camera(bounds: AABB) -> void:
	var center: Vector3 = bounds.get_center()
	var radius: float = maxf(bounds.size.length() * 0.5, 0.1)
	var distance: float = radius / sin(deg_to_rad(_camera.fov) * 0.5) * 1.1
	_camera.position = center + Vector3(0.0, radius * 0.35, distance)
	_camera.look_at(center)
