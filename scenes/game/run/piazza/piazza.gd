class_name Piazza
extends Node2D
## Fills the endless piazza with porticoes, fountains, cafés and towers. The world is cut into
## square chunks; each chunk always gets the same content in one run, and only chunks near Leo exist.

const START_CHUNK: Vector2i = Vector2i.ZERO

@export var chunk_size: float = 290.0
## Chunks kept around Leo in each direction.
@export var reach: int = 2
@export var landmarks: Array[PackedScene] = []
@export var weights: PackedFloat32Array = PackedFloat32Array()
@export var fountain: PackedScene
@export var lamp: PackedScene
@export_range(0.0, 1.0) var empty_chance: float = 0.22
@export var jitter: float = 38.0

## Circles enemies have to walk around: x, y, radius.
var obstacles: Array[Vector3] = []

var _chunks: Dictionary[Vector2i, Array] = {}
var _center: Vector2i = Vector2i(9999, 9999)
var _seed: int = 0


func start(run_seed: int) -> void:
	_seed = run_seed
	follow(Vector2.ZERO)


func follow(point: Vector2) -> void:
	var chunk := Vector2i((point / chunk_size).round())
	if chunk == _center:
		return
	_center = chunk
	for old: Vector2i in _chunks.keys():
		if maxi(absi(old.x - chunk.x), absi(old.y - chunk.y)) > reach:
			for node: Landmark in _chunks[old]:
				node.queue_free()
			_chunks.erase(old)
	for y: int in range(chunk.y - reach, chunk.y + reach + 1):
		for x: int in range(chunk.x - reach, chunk.x + reach + 1):
			if not _chunks.has(Vector2i(x, y)):
				_build(Vector2i(x, y))
	_collect_obstacles()


func _build(chunk: Vector2i) -> void:
	var middle: Vector2 = Vector2(chunk) * chunk_size
	var made: Array[Landmark] = []
	if chunk == START_CHUNK:
		made.append(_place(fountain, middle + Vector2(0.0, -62.0)))
		made.append(_place(lamp, middle + Vector2(-74.0, 8.0)))
		made.append(_place(lamp, middle + Vector2(74.0, 8.0)))
	else:
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([_seed, chunk])
		if rng.randf() > empty_chance:
			var offset := Vector2(rng.randf_range(-jitter, jitter), rng.randf_range(-jitter, jitter))
			made.append(_place(landmarks[rng.rand_weighted(weights)], middle + offset))
		if rng.randf() < 0.6:
			var corner := Vector2(chunk_size * 0.5, rng.randf_range(-0.4, 0.4) * chunk_size)
			made.append(_place(lamp, middle + corner))
	_chunks[chunk] = made


func _place(scene: PackedScene, at: Vector2) -> Landmark:
	var node: Landmark = scene.instantiate()
	node.position = at.round()
	add_child(node)
	return node


func _collect_obstacles() -> void:
	obstacles.clear()
	for list: Array in _chunks.values():
		for node: Landmark in list:
			if node.obstacle_radius > 0.0:
				var at: Vector2 = node.position + node.obstacle_offset
				obstacles.append(Vector3(at.x, at.y, node.obstacle_radius))
