class_name VictoryScreen
extends CanvasLayer
## Daniel is beaten: go to the party, or keep playing for the leaderboard and get the party later.

signal party_pressed
signal more_pressed

## The thumb is often still down when this opens, so the buttons wait a moment.
@export var wake_up: float = 0.7

@onready var _time: Label = %Time
@onready var _party: Button = %PartyButton
@onready var _more: Button = %MoreButton


func _ready() -> void:
	hide()
	_party.pressed.connect(_choose.bind(party_pressed))
	_more.pressed.connect(_choose.bind(more_pressed))


func open(summary: RunSummary) -> void:
	_time.text = "Daniel is beaten!\nTime %s" % RunSummary.clock(summary.time)
	_party.disabled = true
	_more.disabled = true
	show()
	create_tween().tween_callback(_enable).set_delay(wake_up)


func _enable() -> void:
	_party.disabled = false
	_more.disabled = false
	_party.grab_focus()


func _choose(choice: Signal) -> void:
	hide()
	choice.emit()
