class_name Pickup
extends Sprite2D
## XP gem, espresso or guitar pick lying on the ground. Moved by Pickups.

enum Kind { GEM, ESPRESSO, MAGNET }

var kind: Kind = Kind.GEM
var value: int = 0
var flying: bool = false
var speed: float = 0.0
