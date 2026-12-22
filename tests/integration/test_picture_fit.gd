extends GutTest
## The picture must follow the window, also when only the zoom step changes.

const MAIN_SCENE: PackedScene = preload("res://scenes/main/main.tscn")
const WINDOWS: Array[Vector2i] = [
	Vector2i(1280, 960), Vector2i(1024, 768), Vector2i(1280, 960), Vector2i(1055, 487), Vector2i(487, 1055),
]

var _old_size: Vector2i
var _old_scale_size: Vector2i


func before_each() -> void:
	_old_size = get_window().size
	_old_scale_size = get_window().content_scale_size


func after_each() -> void:
	get_window().size = _old_size
	get_window().content_scale_size = _old_scale_size


func test_the_picture_follows_the_window() -> void:
	add_child_autofree(MAIN_SCENE.instantiate())
	for size: Vector2i in WINDOWS:
		get_window().size = size
		await wait_process_frames(3)
		assert_eq(get_window().size, size, "the test could resize the window")
		assert_eq(get_window().content_scale_size, PixelScale.picture_size(size), "picture at %s" % size)
