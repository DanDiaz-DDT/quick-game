class_name SoundWave
extends Node2D
## A ring of sound that grows, hurts everyone it passes and pushes them away.

const SPEED: float = 190.0
const COLORS: Array[Color] = [Color("ff5da2"), Color("ffe08a"), Color("59d0ff")]
const RING_GAP: float = 5.0
const RING_WIDTH: float = 3.0
const POINTS: int = 40
const FILL: Color = Color(1.0, 0.88, 0.54, 0.16)
## The rings fade over this distance before the end.
const FADE_ROOM: float = 26.0
## Notes riding on the ring.
const NOTES: int = 8
const NOTE_TURN: float = 2.2
const NOTE_SIZE: Vector2 = Vector2(16.0, 16.0)
const ITEMS: Texture2D = preload("res://assets/sprites/items.png")

@export var push: float = 190.0

var _ctx: RunContext
var _radius: float = 10.0
var _max_radius: float = 0.0
var _damage: float = 0.0
var _speed: float = SPEED
var _already_hit: Dictionary[Enemy, bool] = {}


func setup(context: RunContext, max_radius: float, wave_damage: float, speed: float = SPEED) -> void:
	_ctx = context
	_max_radius = max_radius
	_damage = wave_damage
	_speed = speed


func _physics_process(delta: float) -> void:
	_radius += _speed * delta
	_ctx.crowd.hit_circle(position, _radius, _damage, push, _already_hit)
	queue_redraw()
	if _radius >= _max_radius:
		queue_free()


func _draw() -> void:
	var fade: float = clampf((_max_radius - _radius) / FADE_ROOM, 0.2, 1.0)
	draw_circle(Vector2.ZERO, _radius, Color(FILL, FILL.a * fade))
	for i: int in COLORS.size():
		var r: float = _radius - i * RING_GAP
		if r > RING_WIDTH:
			draw_arc(Vector2.ZERO, r, 0.0, TAU, POINTS, Color(COLORS[i], fade), RING_WIDTH)
	for i: int in NOTES:
		var at: Vector2 = Vector2.from_angle(TAU * i / NOTES + _radius / _max_radius * NOTE_TURN) * _radius
		var source := Rect2(Vector2((i % Guitar.NOTE_COLORS) * NOTE_SIZE.x, 0.0), NOTE_SIZE)
		draw_texture_rect_region(ITEMS, Rect2((at - NOTE_SIZE * 0.5).round(), NOTE_SIZE), source, Color(1.0, 1.0, 1.0, fade))
