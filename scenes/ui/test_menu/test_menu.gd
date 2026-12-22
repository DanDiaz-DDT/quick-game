class_name TestMenu
extends Control
## Hidden menu for trying any part of the run without playing up to it.
## Opened by tapping the moon on the title screen five times.

signal start_requested(options: RunOptions)
signal back_requested

## How strong Leo usually is at each boss, as his level.
@export var level_at_boss_1: int = 17
@export var level_at_boss_2: int = 29
@export var level_at_boss_3: int = 37
@export var level_after_daniel: int = 41

@onready var _start: Button = %StartButton
@onready var _mati: Button = %MatiButton
@onready var _boss_1: Button = %Boss1Button
@onready var _boss_2: Button = %Boss2Button
@onready var _boss_3: Button = %Boss3Button
@onready var _endless: Button = %EndlessButton
@onready var _party: Button = %PartyButton
@onready var _back: Button = %BackButton


func _ready() -> void:
	_start.pressed.connect(func() -> void: start_requested.emit(RunOptions.new()))
	_mati.pressed.connect(func() -> void: start_requested.emit(RunOptions.at(55.0, 3)))
	_boss_1.pressed.connect(func() -> void: start_requested.emit(RunOptions.at(172.0, level_at_boss_1)))
	_boss_2.pressed.connect(func() -> void: start_requested.emit(RunOptions.at(352.0, level_at_boss_2)))
	_boss_3.pressed.connect(func() -> void: start_requested.emit(RunOptions.at(532.0, level_at_boss_3)))
	_endless.pressed.connect(func() -> void: start_requested.emit(RunOptions.after_daniel(570.0, level_after_daniel)))
	_party.pressed.connect(func() -> void: start_requested.emit(RunOptions.party()))
	_back.pressed.connect(back_requested.emit)
	_start.grab_focus()
