class_name BossAttack
extends Node
## Base for one boss attack: waits, then calls _perform(). Add it as a child of a Boss.

@export var first_wait: float = 1.5
@export var interval: float = 4.0
## When the boss is angry the wait is multiplied by this.
@export_range(0.2, 1.0) var enraged_interval: float = 0.65
## Only used once the boss is angry.
@export var only_enraged: bool = false
@export var damage: float = 10.0

var _boss: Boss
var _ctx: RunContext
var _wait: float = 0.0


func setup(boss: Boss, context: RunContext) -> void:
	_boss = boss
	_ctx = context
	_wait = first_wait


func _physics_process(delta: float) -> void:
	if _boss == null or not _boss.alive or (only_enraged and not _boss.enraged):
		return
	_wait -= delta
	if _wait <= 0.0:
		_wait = interval * (enraged_interval if _boss.enraged else 1.0)
		_perform()


func _perform() -> void:
	pass


func _shout(message: String) -> void:
	_ctx.effects.text(_boss.position + Vector2(0.0, -116.0), message, Effects.DANGER)
