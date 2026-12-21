class_name Shot
extends Sprite2D
## A flying note, exam paper, snowball... Moved by ShotField.

var velocity: Vector2 = Vector2.ZERO
var damage: float = 0.0
var life: float = 0.0
var pierce: int = 0
## Radius of the explosion where it hits. 0 = none.
var blast: float = 0.0
var already_hit: Dictionary[Enemy, bool] = {}
