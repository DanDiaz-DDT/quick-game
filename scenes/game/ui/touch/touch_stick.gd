class_name TouchStick
extends CanvasLayer
## Thumb control: touch anywhere and a stick appears there. It presses the normal move_* actions,
## so Leo doesn't know whether a thumb, a keyboard or a gamepad moves him.
## Also runs while the game is paused (process_mode Always): the thumb may stay down during a
## boss entrance, and lifting it to pick a card is noticed too.

const MOVES: Array[StringName] = [&"move_left", &"move_right", &"move_up", &"move_down"]
const SIZE: float = 64.0
const TIP: float = 28.0
const DEAD_ZONE: float = 0.12

var _stick: VirtualJoystick


func _ready() -> void:
	_build()


## Lets go of everything. Needed when the player switches to another app with the thumb down.
func release() -> void:
	for move: StringName in MOVES:
		Input.action_release(move)
	_stick.queue_free()
	_build()


func _build() -> void:
	_stick = VirtualJoystick.new()
	_stick.action_left = &"move_left"
	_stick.action_right = &"move_right"
	_stick.action_up = &"move_up"
	_stick.action_down = &"move_down"
	_stick.joystick_mode = VirtualJoystick.JOYSTICK_DYNAMIC
	_stick.visibility_mode = VirtualJoystick.VISIBILITY_WHEN_TOUCHED
	_stick.joystick_size = SIZE
	_stick.tip_size = TIP
	_stick.deadzone_ratio = DEAD_ZONE
	add_child(_stick)
	_stick.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
