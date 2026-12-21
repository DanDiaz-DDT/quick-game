class_name CardDeck
extends RefCounted
## Decides which cards are offered and remembers how often each was taken.

var _cards: Array[CardData] = []
var _levels: Dictionary[StringName, int] = {}
var _blocked: Dictionary[StringName, bool] = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(cards: Array[CardData], random_seed: int = 0) -> void:
	_cards = cards
	if random_seed == 0:
		_rng.randomize()
	else:
		_rng.seed = random_seed


func level_of(card: CardData) -> int:
	return _levels.get(card.id, 0)


## A blocked card is never offered (Mati's card before Mati has joined, for example).
func set_blocked(id: StringName, blocked: bool) -> void:
	_blocked[id] = blocked


func take(card: CardData) -> void:
	_levels[card.id] = level_of(card) + 1


## Up to [param count] different cards that aren't maxed out yet.
func draw(count: int) -> Array[CardData]:
	var pool: Array[CardData] = _cards.filter(func(card: CardData) -> bool:
		return level_of(card) < card.max_level and not _blocked.get(card.id, false))
	var hand: Array[CardData] = []
	while hand.size() < count and not pool.is_empty():
		var weights := PackedFloat32Array()
		for card: CardData in pool:
			weights.append(card.weight)
		var pick: int = _rng.rand_weighted(weights)
		hand.append(pool[pick])
		pool.remove_at(pick)
	return hand
