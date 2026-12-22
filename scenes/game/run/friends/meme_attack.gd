class_name MemeAttack
extends FriendAttack
## Gary: throws memes into the crowd. "Do you know that meme?"

const MEME_SCENE: PackedScene = preload("res://scenes/game/run/friends/meme.tscn")
## Said in this order, one with every throw, then from the start again.
const WORDS: Array[String] = ["Do you know that meme?", "Are you farting?", "Will you fart?", "FART FART FART FART!", "I love this meme!"]
const CANDIDATES: int = 14

@export var throw_range: float = 135.0
@export var blast_radius: float = 42.0
@export var blast_per_level: float = 5.0
## One more meme at this level and at every multiple of it.
@export var extra_meme_level: int = 2

var _next_words: int = 0


func _perform() -> void:
	var targets: Array[Enemy] = _ctx.crowd.nearest(_friend.center(), CANDIDATES, throw_range)
	if targets.is_empty():
		return
	targets.shuffle()
	var count: int = mini(1 + floori(float(level) / extra_meme_level), targets.size())
	for i: int in count:
		var meme: Meme = MEME_SCENE.instantiate()
		meme.setup(_ctx, _friend.center(), targets[i].position, damage(), blast_radius + blast_per_level * (level - 1))
		_ctx.stage.add_child(meme)
	_ctx.effects.text(_friend.position + Vector2(0.0, -56.0), WORDS[_next_words], Effects.PARTY)
	_next_words = (_next_words + 1) % WORDS.size()
	_ctx.sounds.play(&"dash")
