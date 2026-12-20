class_name GameSettings
extends Resource
## Player-facing settings. Defaults are the exported values below; change them here or in a .tres.

const MIN_VOLUME: float = 0.0
const MAX_VOLUME: float = 1.0

@export_range(0.0, 1.0, 0.05) var master_volume: float = 0.8
@export var fullscreen: bool = false


func to_dict() -> Dictionary:
	return {
		"master_volume": master_volume,
		"fullscreen": fullscreen,
	}


## Copies known keys from [param data]; missing or invalid keys keep their current value.
func apply_dict(data: Dictionary) -> void:
	var volume: Variant = data.get("master_volume", master_volume)
	if volume is float or volume is int:
		master_volume = clampf(float(volume), MIN_VOLUME, MAX_VOLUME)
	var is_fullscreen: Variant = data.get("fullscreen", fullscreen)
	if is_fullscreen is bool:
		fullscreen = is_fullscreen
