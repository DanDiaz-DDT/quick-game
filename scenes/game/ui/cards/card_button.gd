class_name CardButton
extends Button
## One card: picture, name, what it does, and how many times you already have it.

const ICON_SIZE: int = 28
const FRIEND_COLOR: Color = Color("b8f2ff")

@onready var _icon: TextureRect = %Icon
@onready var _name: Label = %Name
@onready var _text: Label = %Text
@onready var _level: Label = %Level


func show_card(card: CardData, taken: int) -> void:
	var region: AtlasTexture = AtlasTexture.new()
	region.atlas = preload("res://assets/sprites/icons.png")
	region.region = Rect2(card.icon * ICON_SIZE, 0, ICON_SIZE, ICON_SIZE)
	_icon.texture = region
	_name.text = card.title
	if card.friend != null:
		_name.add_theme_color_override(&"font_color", FRIEND_COLOR)
	_text.text = card.description
	_level.text = "NEW" if taken == 0 else "%d→%d" % [taken, taken + 1]
