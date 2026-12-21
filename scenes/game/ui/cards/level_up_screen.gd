class_name LevelUpScreen
extends CanvasLayer
## Three cards; the player picks one. Runs while the game is paused.

signal card_picked(card: CardData)

const CARD_SCENE: PackedScene = preload("res://scenes/game/ui/cards/card_button.tscn")
## Taps are ignored this long, so a thumb that is steering doesn't pick a card by accident.
const LOCK_TIME: float = 0.35

var _buttons: Array[CardButton] = []
var _lock_left: float = 0.0

@onready var _title: Label = %Title
@onready var _list: VBoxContainer = %List


func _ready() -> void:
	hide()


func open(level: int, cards: Array[CardData], levels: PackedInt32Array) -> void:
	_title.text = "LEVEL %d!" % level
	for old: CardButton in _buttons:
		old.queue_free()
	_buttons.clear()
	for i: int in cards.size():
		var button: CardButton = CARD_SCENE.instantiate()
		_list.add_child(button)
		button.show_card(cards[i], levels[i])
		button.pressed.connect(_on_pressed.bind(cards[i]))
		_buttons.append(button)
	_lock_left = LOCK_TIME
	show()
	_buttons[0].grab_focus()


func _process(delta: float) -> void:
	_lock_left = maxf(_lock_left - delta, 0.0)


## Lets WASD and the stick move between cards too; arrows already work by themselves.
func _unhandled_input(event: InputEvent) -> void:
	if not visible or not (event.is_action_pressed(&"move_up") or event.is_action_pressed(&"move_down")):
		return
	var step: int = 1 if event.is_action_pressed(&"move_down") else -1
	for i: int in _buttons.size():
		if _buttons[i].has_focus():
			_buttons[posmod(i + step, _buttons.size())].grab_focus()
			get_viewport().set_input_as_handled()
			return


func _on_pressed(card: CardData) -> void:
	if _lock_left > 0.0 or not visible:
		return
	hide()
	card_picked.emit(card)
