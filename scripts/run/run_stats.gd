class_name RunStats
extends Resource
## Leo's numbers for one run. The .tres holds the starting values; each run works on a copy.

@export_group("Leo")
@export var max_health: float = 100.0
@export var move_speed: float = 66.0
@export var pickup_radius: float = 34.0
@export var regeneration: float = 0.0
@export var armor: float = 0.0

@export_group("Guitar")
@export var damage: float = 10.0
@export var fire_interval: float = 0.75
@export var note_count: float = 1.0
@export var note_pierce: float = 0.0
@export var note_speed: float = 150.0
@export var note_range: float = 150.0
## Radius of the explosion where a note hits. 0 = notes don't explode.
@export var note_blast: float = 0.0

@export_group("Sound wave")
## 0 = not unlocked yet.
@export var wave_level: float = 0.0
@export var wave_interval: float = 3.2
## How many extra waves follow each wave.
@export var wave_echo: float = 0.0

@export_group("Guitar solo")
## 0 = not unlocked yet.
@export var solo_level: float = 0.0


func apply_card(card: CardData) -> void:
	var current: Variant = get(card.stat)
	if not current is float:
		push_error("RunStats has no number called '%s' (card %s)" % [card.stat, card.id])
		return
	var value: float = current
	set(card.stat, value * card.amount if card.multiply else value + card.amount)
