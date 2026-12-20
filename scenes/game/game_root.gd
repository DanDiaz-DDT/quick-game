class_name GameRoot
extends Node
## Placeholder for the game itself. 2D or 3D content goes here once DESIGN.md is decided.
## For now the "pause" action just returns to the main menu.

signal exit_requested


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		exit_requested.emit()
