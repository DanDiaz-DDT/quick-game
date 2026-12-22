class_name Boss
extends Enemy
## A big enemy. It walks slowly towards Leo; its attacks are child nodes (BossAttack),
## so a new boss is mostly a new scene with other attacks in it.

const ENRAGE_COLOR: Color = Color(1.35, 0.8, 0.8)
const ENRAGE_SPEED: float = 1.25
## Bosses that keep this distance or closer stop walking.
const STOP_DISTANCE: float = 14.0
## The entrance: falls from the sky and pushes everyone away.
const FALL_TIME: float = 0.6
const FALL_HEIGHT: float = 320.0
const LANDING_RADIUS: float = 80.0
const LANDING_PUSH: float = 340.0

@export var boss_data: EnemyData
@export var enrage_line: String = ""
## Shouted when the other boss of a duo is beaten.
@export var partner_line: String = ""
## Gets angry on its own below this share of health.
@export_range(0.0, 1.0) var enrage_below: float = 0.4
## However strong Leo has become, nobody can beat this boss faster than this.
@export var shortest_fight: float = 18.0

var enraged: bool = false

var _ctx: RunContext
## Set by attacks that move the boss themselves.
var _override_velocity: Vector2 = Vector2.ZERO
var _has_override: bool = false
var _falling: bool = false
## How much more damage counts right now; fills up again all the time.
var _damage_room: float = 0.0


func prepare(context: RunContext, health_scale: float) -> void:
	_ctx = context
	is_boss = true
	setup(boss_data, health_scale)
	for child: Node in get_children():
		if child is BossAttack:
			var attack: BossAttack = child
			attack.setup(self, context)


## Comes down from above. Until the landing it neither attacks nor hurts anyone.
func fall_from_sky() -> void:
	_falling = true
	harmless = true
	_let_attack(false)
	var ground: float = offset.y
	offset.y = ground - FALL_HEIGHT
	_ctx.effects.ring(position, LANDING_RADIUS, Effects.DANGER)
	var tween: Tween = create_tween()
	tween.tween_property(self, ^"offset:y", ground, FALL_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(_land)


func enrage() -> void:
	_get_angry(enrage_line)


## The other boss of the duo was beaten. Says so even when it was angry already.
func lose_partner() -> void:
	enraged = false
	_get_angry(partner_line)


func _get_angry(line: String) -> void:
	if enraged or not alive:
		return
	enraged = true
	_ctx.effects.text(position + Vector2(0.0, -120.0), line, Effects.DANGER)
	_ctx.sounds.play(&"boss")


func _physics_process(delta: float) -> void:
	var per_second: float = max_health / shortest_fight
	_damage_room = minf(_damage_room + per_second * delta, per_second)


func move_by_attack(new_velocity: Vector2) -> void:
	_override_velocity = new_velocity
	_has_override = true


func stop_attack_move() -> void:
	_has_override = false


func take_damage(amount: float, push: Vector2) -> void:
	var counted: float = minf(amount, _damage_room)
	_damage_room -= counted
	super(counted, push)
	if health > 0.0 and health < max_health * enrage_below:
		enrage()


func _land() -> void:
	_falling = false
	harmless = false
	_let_attack(true)
	var spare_me: Dictionary[Enemy, bool] = {self: true}
	_ctx.crowd.hit_circle(position, LANDING_RADIUS, 0.0, LANDING_PUSH, spare_me)
	_ctx.effects.ring(position, LANDING_RADIUS, Effects.PARTY)
	_ctx.effects.puff(position, Effects.PARTY)
	_ctx.camera.shake(0.9)
	_ctx.sounds.play(&"boom")


func _let_attack(allowed: bool) -> void:
	for child: Node in get_children():
		if child is BossAttack:
			child.set_physics_process(allowed)


func _walk_velocity(to_leo: Vector2, _delta: float) -> Vector2:
	if _falling:
		return Vector2.ZERO
	if _has_override:
		return _override_velocity
	if to_leo.length() < STOP_DISTANCE:
		return Vector2.ZERO
	return to_leo.normalized() * data.speed * (ENRAGE_SPEED if enraged else 1.0)


func _animate(delta: float, to_leo: Vector2) -> void:
	super(delta, to_leo)
	if enraged and modulate == Color.WHITE:
		modulate = ENRAGE_COLOR
