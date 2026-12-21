class_name Landmark
extends Node2D
## Something that stands in the piazza. Its position is where it touches the ground.

## Enemies walk around a circle of this size. 0 = they don't care (they come out of the porticoes).
@export var obstacle_radius: float = 0.0
## Middle of that circle, relative to the landmark.
@export var obstacle_offset: Vector2 = Vector2.ZERO
