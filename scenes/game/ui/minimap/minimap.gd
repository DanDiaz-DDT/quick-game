class_name Minimap
extends CanvasLayer
## A small map of the piazza around Leo. It is painted into one tiny picture a few times per second,
## which costs a phone far less than filming the whole game with a second camera.

const SIZE: int = 54
const HALF: Vector2 = Vector2(SIZE, SIZE) * 0.5
## Game pixels per map pixel. The crowd never gets further away than the edge of the map.
const SCALE: float = 12.0
const ICONS: Texture2D = preload("res://assets/sprites/map_icons.png")
const ICON_SIZE: Vector2i = Vector2i(18, 14)

const FLOOR_COLOR: Color = Color("2a1d40ec")
const CROWD_COLOR: Color = Color("c4b0e0")
const SPECIAL_COLOR: Color = Color("ff9a3c")
const LEO_COLOR: Color = Color.WHITE
const BOSS_COLOR: Color = Color("ff3b4e")
const BOSS_BLINK_COLOR: Color = Color.WHITE
const OUTLINE_COLOR: Color = Color("1d1230")
const ITEM_COLORS: Dictionary[Pickup.Kind, Color] = {
	Pickup.Kind.ESPRESSO: Color("7ee06a"),
	Pickup.Kind.MAGNET: Color("ffe03c"),
	Pickup.Kind.SPRITZ: Color("ff5da2"),
	Pickup.Kind.AMP: Color("59d0ff"),
}
const CROWD_DOT: int = 1
const ITEM_DOT: int = 3
const LEO_DOT: int = 3
const BOSS_DOT: int = 5

## Seconds between two paintings.
@export var refresh_time: float = 0.12

var _ctx: RunContext
var _piazza: Piazza
var _pickups: Pickups
var _image: Image = Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGBA8)
var _texture: ImageTexture = ImageTexture.create_from_image(_image)
var _icons: Image
var _left: float = 0.0
var _blink: bool = false

@onready var _picture: TextureRect = %Picture
@onready var _pointers: BossPointers = %BossPointers


func setup(context: RunContext, piazza: Piazza, pickups: Pickups) -> void:
	_ctx = context
	_piazza = piazza
	_pickups = pickups
	_icons = ICONS.get_image()
	_icons.convert(Image.FORMAT_RGBA8)
	_picture.texture = _texture
	_pointers.setup(context.crowd, %Frame as Control)
	_paint()


func _process(delta: float) -> void:
	_left -= delta
	if _ctx == null or _left > 0.0:
		return
	_left = refresh_time
	_blink = not _blink
	_paint()


## Where a place in the game is on the map. Can be outside the map.
func spot_of(place: Vector2) -> Vector2i:
	return Vector2i(((place - _ctx.leo.position) / SCALE + HALF).floor())


func _paint() -> void:
	_image.fill(FLOOR_COLOR)
	for sight: Landmark in _piazza.sights():
		if sight.map_icon >= 0:
			var corner: Vector2i = spot_of(sight.position) - Vector2i(ICON_SIZE.x >> 1, ICON_SIZE.y - 1)
			_image.blend_rect(_icons, Rect2i(Vector2i(sight.map_icon * ICON_SIZE.x, 0), ICON_SIZE), corner)
	var important: Array[Enemy] = []
	for enemy: Enemy in _ctx.crowd.everyone():
		if not enemy.alive:
			continue
		if enemy.is_boss or enemy.data.display_name != "":
			important.append(enemy)
		else:
			_dot(spot_of(enemy.position), CROWD_DOT, CROWD_COLOR)
	for item: Pickup in _pickups.specials():
		_dot(spot_of(item.position), ITEM_DOT, ITEM_COLORS[item.kind])
	for enemy: Enemy in important:
		if not enemy.is_boss:
			_dot(spot_of(enemy.position), ITEM_DOT, SPECIAL_COLOR)
	_dot(spot_of(_ctx.leo.position), LEO_DOT, LEO_COLOR, true)
	for enemy: Enemy in important:
		if enemy.is_boss:
			# A boss who is too far away stays visible at the edge.
			var rim := Vector2i.ONE * (BOSS_DOT >> 1)
			var spot: Vector2i = spot_of(enemy.position).clamp(rim, Vector2i.ONE * (SIZE - 1) - rim)
			_dot(spot, BOSS_DOT, BOSS_BLINK_COLOR if _blink else BOSS_COLOR, true)
	_texture.update(_image)


func _dot(spot: Vector2i, size: int, color: Color, outlined: bool = false) -> void:
	var corner: Vector2i = spot - Vector2i.ONE * (size >> 1)
	if outlined:
		_image.fill_rect(Rect2i(corner - Vector2i.ONE, Vector2i.ONE * (size + 2)), OUTLINE_COLOR)
	_image.fill_rect(Rect2i(corner, Vector2i.ONE * size), color)
