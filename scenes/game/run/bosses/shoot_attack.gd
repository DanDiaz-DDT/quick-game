class_name ShootAttack
extends BossAttack
## Shoots a fan towards Leo, a full ring, or a turning spiral, depending on the numbers.

@export var item: int = 6
@export var speed: float = 70.0
@export var life: float = 4.0
@export var shots: int = 5
## Angle covered by one burst in degrees. 360 = a full ring.
@export_range(0.0, 360.0) var spread: float = 60.0
## More than 1 = several bursts after each other.
@export var bursts: int = 1
@export var burst_gap: float = 0.25
## Every burst is turned by this many degrees more. Makes spirals.
@export var turn: float = 0.0
## One of these is shouted at the start. Empty = says nothing.
@export var shouts: PackedStringArray = PackedStringArray()
## Played at the start, for example the choir. Empty = no extra sound.
@export var opening_sound: StringName = &""

var _bursts_left: int = 0
var _gap_left: float = 0.0
var _angle: float = 0.0
var _turned: float = 0.0


func _perform() -> void:
	_bursts_left = bursts
	_gap_left = 0.0
	_turned = 0.0
	if not shouts.is_empty():
		_shout(shouts[randi() % shouts.size()])
	if opening_sound != &"":
		_ctx.sounds.play(opening_sound)


func _physics_process(delta: float) -> void:
	super(delta)
	if _bursts_left <= 0 or not _boss.alive:
		return
	_gap_left -= delta
	if _gap_left <= 0.0:
		_gap_left = burst_gap
		_bursts_left -= 1
		_burst()


func _burst() -> void:
	var from: Vector2 = _boss.center()
	var is_ring: bool = spread >= 360.0
	if turn == 0.0 or _turned == 0.0:
		_angle = (_ctx.leo.center() - from).angle()
	var wide: float = deg_to_rad(spread)
	var step: float = wide / shots if is_ring else wide / maxf(shots - 1, 1.0)
	var start: float = _angle + deg_to_rad(_turned) - (0.0 if is_ring else wide * 0.5)
	for i: int in shots:
		_ctx.enemy_shots.fire(from, Vector2.from_angle(start + step * i) * speed, damage, item, life)
	_turned += turn
	_ctx.sounds.play(&"shot")
