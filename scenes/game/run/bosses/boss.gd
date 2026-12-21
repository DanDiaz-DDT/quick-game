class_name Boss
extends Enemy
## A big enemy. It walks slowly towards Leo; its attacks are child nodes (BossAttack),
## so a new boss is mostly a new scene with other attacks in it.

const ENRAGE_COLOR: Color = Color(1.35, 0.8, 0.8)
const ENRAGE_SPEED: float = 1.25
## Bosses that keep this distance or closer stop walking.
const STOP_DISTANCE: float = 14.0

@export var boss_data: EnemyData
@export var enrage_line: String = ""
## Gets angry on its own below this share of health.
@export_range(0.0, 1.0) var enrage_below: float = 0.4

var enraged: bool = false

var _ctx: RunContext
## Set by attacks that move the boss themselves (charge).
var _override_velocity: Vector2 = Vector2.ZERO
var _has_override: bool = false


func prepare(context: RunContext, health_scale: float) -> void:
	_ctx = context
	is_boss = true
	setup(boss_data, health_scale)
	for child: Node in get_children():
		if child is BossAttack:
			var attack: BossAttack = child
			attack.setup(self, context)


func enrage() -> void:
	if enraged or not alive:
		return
	enraged = true
	_ctx.effects.text(position + Vector2(0.0, -120.0), enrage_line, Effects.DANGER)
	_ctx.sounds.play(&"boss")


func move_by_attack(new_velocity: Vector2) -> void:
	_override_velocity = new_velocity
	_has_override = true


func stop_attack_move() -> void:
	_has_override = false


func take_damage(amount: float, push: Vector2) -> void:
	super(amount, push)
	if health > 0.0 and health < max_health * enrage_below:
		enrage()


func _walk_velocity(to_leo: Vector2, _delta: float) -> Vector2:
	if _has_override:
		return _override_velocity
	if to_leo.length() < STOP_DISTANCE:
		return Vector2.ZERO
	return to_leo.normalized() * data.speed * (ENRAGE_SPEED if enraged else 1.0)


func _animate(delta: float, to_leo: Vector2) -> void:
	super(delta, to_leo)
	if enraged and modulate == Color.WHITE:
		modulate = ENRAGE_COLOR
