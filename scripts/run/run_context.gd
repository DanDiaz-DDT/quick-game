class_name RunContext
extends RefCounted
## The shared parts of a run, handed to whoever needs them (guitar, friends, bosses...),
## so nobody has to search the scene tree.

var leo: Leo
var crowd: Crowd
var stats: RunStats
## Things Leo and his friends shoot.
var notes: ShotField
## Things enemies shoot.
var enemy_shots: ShotField
var effects: Effects
var sounds: SoundBoard
var camera: ShakeCamera
## Where attacks put temporary nodes such as balls and bombs.
var stage: Node2D
## How fast Leo and his friends attack. 1 = normal, more during spritz time (see PowerUps).
var tempo: float = 1.0
