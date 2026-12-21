class_name Friend
extends Node2D
## A friend walking next to Leo. Everyone uses this same scene; the attack is a child node that
## comes from FriendData, so a new friend needs no change here.

const FRAMES: int = 4
const FRAME_TIME: float = 0.12
const CATCH_UP: float = 5.0
## Never faster than this, so a new friend really runs into the picture.
const TOP_SPEED: float = 230.0
const STANDING_SPEED: float = 6.0
## Teleports back to Leo when further away than this (after a snowboard ride, for example).
const LOST_DISTANCE: float = 260.0
## The name is only shown for a while, or five names would cover the fight.
const NAME_TIME: float = 7.0

var data: FriendData
var level: int = 0
## Where to walk, relative to Leo.
var slot: Vector2 = Vector2.ZERO
## True while the attack moves the friend itself (snowboard).
var busy: bool = false

var _ctx: RunContext
var _attack: FriendAttack
var _anim: float = 0.0

@onready var _sprite: Sprite2D = $Sprite
@onready var _tag: Label = $NameTag


func setup(friend_data: FriendData, context: RunContext) -> void:
	data = friend_data
	_ctx = context
	_sprite.frame = data.row * FRAMES
	_tag.text = data.display_name
	_attack = data.attack_scene.instantiate()
	add_child(_attack)
	_attack.setup(self, context)
	var fade: Tween = create_tween()
	fade.tween_interval(NAME_TIME)
	fade.tween_property(_tag, ^"modulate:a", 0.0, 0.5)


func level_up() -> void:
	level += 1
	_attack.level = level


func center() -> Vector2:
	return position + Vector2(0.0, -14.0)


func face(left: bool) -> void:
	_sprite.flip_h = left


func _physics_process(delta: float) -> void:
	if busy:
		return
	var before: Vector2 = position
	var goal: Vector2 = _ctx.leo.position + slot
	if position.distance_squared_to(goal) > LOST_DISTANCE * LOST_DISTANCE:
		position = goal
	position = position.move_toward(goal, minf(position.distance_to(goal) * CATCH_UP, TOP_SPEED) * delta)
	_animate(delta, (position - before) / delta)


func _animate(delta: float, velocity: Vector2) -> void:
	if velocity.length() < STANDING_SPEED:
		_anim = 0.0
	else:
		_anim = fmod(_anim + delta / FRAME_TIME, float(FRAMES))
		_sprite.flip_h = velocity.x < 0.0
	_sprite.frame = data.row * FRAMES + int(_anim)
