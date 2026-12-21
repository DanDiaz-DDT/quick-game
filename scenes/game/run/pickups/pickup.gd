class_name Pickup
extends Sprite2D
## XP gem or something special lying on the ground. Moved by Pickups.

enum Kind { GEM, ESPRESSO, MAGNET, SPRITZ, AMP }

var kind: Kind = Kind.GEM
var value: int = 0
var flying: bool = false
var speed: float = 0.0
