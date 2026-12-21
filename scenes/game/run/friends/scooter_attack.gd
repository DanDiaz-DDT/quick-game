class_name ScooterAttack
extends FriendAttack
## Davide: rides his scooter straight through the crowd, then walks back to Leo.

const SCOOTER: Texture2D = preload("res://assets/sprites/scooter.png")
const SPEED: float = 260.0
const HIT_RADIUS: float = 20.0
const PUSH: float = 170.0
const HORN: Array[String] = ["BEEP BEEP!", "PERMESSO!", "ANDIAMO!"]
const RIDER_LIFT: float = -8.0

## How far he rides past Leo on each side.
@export var ride_length: float = 230.0
@export var passes: int = 1
## One more pass at this level and at every multiple of it.
@export var extra_pass_level: int = 3

var _passes_left: int = 0
var _goal: Vector2 = Vector2.ZERO
var _already_hit: Dictionary[Enemy, bool] = {}
var _vehicle: Sprite2D


func _ready() -> void:
	_vehicle = Sprite2D.new()
	_vehicle.texture = SCOOTER
	_vehicle.position = Vector2(0.0, RIDER_LIFT)
	_vehicle.visible = false
	add_child(_vehicle)


func _perform() -> void:
	_passes_left = passes + floori(float(level) / extra_pass_level)
	_friend.busy = true
	_vehicle.visible = true
	_start_pass()


func _physics_process(delta: float) -> void:
	if not _friend.busy:
		super(delta)
		return
	_friend.position = _friend.position.move_toward(_goal, SPEED * delta)
	_ctx.crowd.hit_circle(_friend.center(), HIT_RADIUS, damage(), PUSH, _already_hit)
	if _friend.position.is_equal_approx(_goal):
		_passes_left -= 1
		if _passes_left > 0:
			_start_pass()
		else:
			_friend.busy = false
			_vehicle.visible = false


func _start_pass() -> void:
	_already_hit.clear()
	var targets: Array[Enemy] = _ctx.crowd.nearest(_ctx.leo.center(), 1, ride_length)
	var through: Vector2 = targets[0].position if not targets.is_empty() else _ctx.leo.position
	var direction: Vector2 = (through - _friend.position).normalized()
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
	_goal = through + direction * ride_length * 0.5
	_vehicle.flip_h = direction.x < 0.0
	_ctx.effects.text(_friend.position + Vector2(0.0, -58.0), HORN.pick_random(), Effects.PARTY)
	_ctx.sounds.play(&"dash")
