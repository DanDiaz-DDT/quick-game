class_name EnemyData
extends Resource
## Everything that makes one kind of enemy different from another. Edit the .tres files in data/enemies.

enum Behaviour { CHASE, PUNCH, THROW, CHEER }

@export var display_name: String = ""
@export var behaviour: Behaviour = Behaviour.CHASE

@export_group("Look")
@export var sheet: Texture2D
@export var sheet_rows: int = 1
@export var row: int = 0
## Pixel row inside the cell where the feet are.
@export var foot_line: int = 41
## 2 or 3 makes ridiculous giants. Keep it a whole number so the pixels stay square.
@export var sprite_scale: float = 1.0
@export var puff_color: Color = Color("ffd65c")

@export_group("Fight")
@export var max_health: float = 10.0
@export var speed: float = 28.0
@export var touch_damage: float = 6.0
## Body size in pixels, used for hits and for keeping enemies apart.
@export var radius: float = 8.0
## 0 = flies back when hit, 1 = never moves.
@export_range(0.0, 1.0) var heaviness: float = 0.0
@export var xp: int = 1
## No more than this many at the same time. 0 = no limit.
@export var max_at_once: int = 0
## Always leaves an espresso or a power-up.
@export var drops_special: bool = false

@export_group("Special")
## Seconds between punches, throws or cheers.
@export var special_interval: float = 3.0
## Number of the picture in items.png used for thrown things.
@export var throw_item: int = 5
@export var throw_damage: float = 8.0
@export var punch_damage: float = 14.0
@export var line: String = ""
## Shouted when he or she is beaten.
@export var last_words: String = ""
