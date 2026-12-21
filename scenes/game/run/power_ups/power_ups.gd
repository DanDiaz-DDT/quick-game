class_name PowerUps
extends Node
## The two special drinks... or rather one drink and one amplifier.
## Spritz: for a few seconds everyone attacks much faster and nothing can hurt Leo.
## Amp: one enormous sound wave that reaches everyone on the screen.

signal announced(word: String, hint: String)

@export var spritz_seconds: float = 7.0
@export var spritz_tempo: float = 2.4

## True during spritz time.
var is_fever: bool = false

var _ctx: RunContext
var _guitar: Guitar
var _left: float = 0.0


func setup(context: RunContext, guitar: Guitar) -> void:
	_ctx = context
	_guitar = guitar


func drink_spritz() -> void:
	is_fever = true
	_left = spritz_seconds
	_ctx.tempo = spritz_tempo
	_ctx.leo.protect(spritz_seconds)
	announced.emit("SPRITZ TIME!", "Everyone plays twice as fast!")


func plug_in_amp() -> void:
	_guitar.blast()
	announced.emit("AMP TO 11!", "Did they hear that in Modena?")


func _physics_process(delta: float) -> void:
	if not is_fever:
		return
	_left -= delta
	if _left <= 0.0:
		is_fever = false
		_ctx.tempo = 1.0
