class_name SnowboardAttack
extends FriendAttack
## Davide: carves through the crowd on a snowboard and leaves deep snow behind.

const BOARD: Texture2D = preload("res://assets/sprites/snowboard.png")
const SPEED: float = 300.0
const HIT_RADIUS: float = 24.0
const PUSH: float = 190.0
const WORDS: Array[String] = ["POWDER!", "WOOOO!", "NEVE FRESCA!", "360!", "NO BRAKES!"]
const BOARD_PLACE: Vector2 = Vector2(0.0, 1.0)
## Carving: how far left and right of the line, and how quickly.
const CARVE_WIDTH: float = 15.0
const CARVE_SPEED: float = 11.0
const SPOT_GAP: float = 15.0

## How far the ride goes past the target.
@export var ride_length: float = 230.0
@export var passes: int = 1
## One more pass at this level and at every multiple of it.
@export var extra_pass_level: int = 2
## Damage of the snow compared with the ride itself.
@export var snow_share: float = 0.12

var _passes_left: int = 0
var _line_position: Vector2 = Vector2.ZERO
var _goal: Vector2 = Vector2.ZERO
var _side: Vector2 = Vector2.ZERO
var _ride_time: float = 0.0
var _last_spot: Vector2 = Vector2.ZERO
var _already_hit: Dictionary[Enemy, bool] = {}
var _board: Sprite2D
var _trail: SnowTrail


func _ready() -> void:
	_board = Sprite2D.new()
	_board.texture = BOARD
	_board.position = BOARD_PLACE
	_board.visible = false
	add_child(_board)


func _perform() -> void:
	_passes_left = passes + floori(float(level) / extra_pass_level)
	_friend.busy = true
	_board.visible = true
	_start_pass()


func _physics_process(delta: float) -> void:
	if not _friend.busy:
		super(delta)
		return
	_ride_time += delta
	_line_position = _line_position.move_toward(_goal, SPEED * delta)
	_friend.position = _line_position + _side * sin(_ride_time * CARVE_SPEED) * CARVE_WIDTH
	_ctx.crowd.hit_circle(_friend.center(), HIT_RADIUS, damage(), PUSH, _already_hit)
	if is_instance_valid(_trail) and _friend.position.distance_to(_last_spot) > SPOT_GAP:
		_last_spot = _friend.position
		_trail.add_spot(_last_spot)
	if _line_position.is_equal_approx(_goal):
		_passes_left -= 1
		if _passes_left > 0:
			_start_pass()
		else:
			_friend.busy = false
			_board.visible = false


func _start_pass() -> void:
	_already_hit.clear()
	_ride_time = 0.0
	_line_position = _friend.position
	_last_spot = _friend.position
	var targets: Array[Enemy] = _ctx.crowd.nearest(_ctx.leo.center(), 1, ride_length)
	var through: Vector2 = targets[0].position if not targets.is_empty() else _ctx.leo.position
	var direction: Vector2 = (through - _friend.position).normalized()
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
	_goal = through + direction * ride_length * 0.5
	_side = direction.orthogonal()
	_friend.face(direction.x < 0.0)
	_trail = SnowTrail.new()
	_trail.setup(_ctx, damage() * snow_share)
	_trail.z_index = -1
	_ctx.stage.add_child(_trail)
	_ctx.effects.text(_friend.position + Vector2(0.0, -58.0), WORDS.pick_random(), Effects.PARTY)
	_ctx.sounds.play(&"snow")
