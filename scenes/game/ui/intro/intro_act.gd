class_name IntroAct
extends Node2D
## One character's little entrance. (0, 0) is the middle of the stage, on the floor.
## A new character is a new script that overrides _perform(); IntroScreen does the rest.

signal sound_wanted(sound: StringName)
signal shake_wanted

const ITEMS: Texture2D = preload("res://assets/sprites/items.png")
const ITEM_FRAMES: int = 25
## People sheets are 4 by 4 pictures; the offset puts the feet on the floor.
const ACTOR_FRAMES: int = 4
const ACTOR_OFFSET: Vector2 = Vector2(0.0, -56.0)
## Far enough to be outside the stage.
const OFF_STAGE: float = 60.0
const STEP_TIME: float = 0.09
const INK: Color = Color("1d1230")
const GOLD: Color = Color("ffe08a")
const BUBBLE_ROOM: float = 5.0
const BUBBLE_JUMP: float = 4.0
const EDGE_ROOM: float = 2.0

## How long the act takes. The screen closes by itself afterwards.
@export var seconds: float = 3.0
@export var wall: Color = Color("3a2a5c")
@export var ground: Color = Color("6b5f88")
## The sheet with the big pictures of this character.
@export var people: Texture2D

## Half the width of the stage; different on a phone and on a computer.
var half_width: float = 108.0

var _time: float = 0.0
var _bubble: Label


func play(stage_width: float) -> void:
	half_width = stage_width * 0.5
	_perform()


func _process(delta: float) -> void:
	_time += delta
	_animate()


## Sets everything up and plans what happens when.
func _perform() -> void:
	pass


## Runs every frame, for things that keep moving. The act's clock is _time.
func _animate() -> void:
	pass


func _add_picture(texture: Texture2D, at: Vector2, columns: int = 1, first: int = 0, size: int = 1) -> Sprite2D:
	var picture := Sprite2D.new()
	picture.texture = texture
	picture.hframes = columns
	picture.frame = first
	picture.position = at
	picture.scale = Vector2(size, size)
	add_child(picture)
	return picture


func _add_actor(row: int, x: float) -> Sprite2D:
	var actor := Sprite2D.new()
	actor.texture = people
	actor.hframes = ACTOR_FRAMES
	actor.vframes = ACTOR_FRAMES
	actor.frame = row * ACTOR_FRAMES
	actor.offset = ACTOR_OFFSET
	actor.position.x = x
	add_child(actor)
	return actor


func _walk_to(actor: Sprite2D, x: float, time: float) -> void:
	var standing: int = actor.frame
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(actor, ^"position:x", x, time)
	tween.tween_method(func(at: float) -> void: actor.frame = standing + int(at / STEP_TIME) % ACTOR_FRAMES, 0.0, time, time)
	tween.chain().tween_callback(func() -> void: actor.frame = standing)


## Up and down again.
func _hop(node: Node2D, height: float, time: float) -> void:
	var from: float = node.position.y
	var tween: Tween = create_tween()
	tween.tween_property(node, ^"position:y", from - height, time * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, ^"position:y", from, time * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


## Does something later: _after(1.2, func() -> void: ...).
func _after(delay: float, action: Callable) -> void:
	var tween: Tween = create_tween()
	tween.tween_interval(delay)
	tween.tween_callback(action)


## A speech bubble around a point. The next one replaces it.
func _say(words: String, at: Vector2) -> void:
	if _bubble != null:
		_bubble.queue_free()
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color.WHITE
	paper.border_color = INK
	paper.set_border_width_all(1)
	paper.set_content_margin_all(BUBBLE_ROOM)
	paper.anti_aliasing = false
	_bubble = _add_text(words, INK, Effects.FONT_SIZE)
	_bubble.add_theme_stylebox_override(&"normal", paper)
	_place(_bubble, at)
	var rest: float = _bubble.position.y
	_bubble.position.y = rest + BUBBLE_JUMP
	create_tween().tween_property(_bubble, ^"position:y", rest, 0.1)


func _add_text(words: String, color: Color, size: int) -> Label:
	var label := Label.new()
	label.text = words
	label.add_theme_color_override(&"font_color", color)
	label.add_theme_font_size_override(&"font_size", size)
	add_child(label)
	return label


## Puts the middle of a text on a point, but never outside the stage.
func _place(label: Label, at: Vector2) -> void:
	label.reset_size()
	var left: float = EDGE_ROOM - half_width
	var x: float = clampf(at.x - label.size.x * 0.5, left, maxf(-left - label.size.x, left))
	label.position = Vector2(x, at.y - label.size.y * 0.5).round()
