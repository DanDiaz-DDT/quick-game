class_name Growth
extends Node
## How Leo gets stronger: XP, levels, the cards he picks and the friends they bring.

signal level_changed(level: int)

const CARDS_PER_LEVEL: int = 3

## Health given when every card is maxed out.
@export var consolation_health: float = 20.0

var levels: LevelTracker = LevelTracker.new()

var _ctx: RunContext
var _squad: Squad
var _deck: CardDeck
var _cards: Array[CardData] = []
var _first_friend: FriendData
var _pending: int = 0


func setup(context: RunContext, squad: Squad, cards: Array[CardData], first_friend: FriendData) -> void:
	_ctx = context
	_squad = squad
	_cards = cards
	_first_friend = first_friend
	_deck = CardDeck.new(cards)
	_deck.set_blocked(first_friend.id, true)
	levels.levelled_up.connect(_on_levelled_up)


## Starting later (test menu) gives random cards, as if the run had been played until here.
func start_at(level: int) -> void:
	while levels.level < level:
		levels.level += 1
		var hand: Array[CardData] = _deck.draw(1)
		if not hand.is_empty():
			apply(hand[0])
	_ctx.leo.heal(_ctx.stats.max_health)


func has_cards_waiting() -> bool:
	return _pending > 0


## Fills the screen with the next choice. False when there is nothing left to choose.
func deal(screen: LevelUpScreen) -> bool:
	_pending -= 1
	var hand: Array[CardData] = _deck.draw(CARDS_PER_LEVEL)
	if hand.is_empty():
		_ctx.leo.heal(consolation_health)
		return false
	var taken := PackedInt32Array()
	for card: CardData in hand:
		taken.append(_deck.level_of(card))
	_ctx.sounds.play(&"level_up")
	screen.open(levels.level - _pending, hand, taken)
	return true


func apply(card: CardData) -> void:
	_deck.take(card)
	if card.friend != null:
		_squad.add_or_improve(card.friend)
		return
	var old_max: float = _ctx.stats.max_health
	_ctx.stats.apply_card(card)
	_ctx.leo.heal(maxf(_ctx.stats.max_health - old_max, 0.0))


func first_friend_joins() -> void:
	_deck.set_blocked(_first_friend.id, false)
	for card: CardData in _cards:
		if card.friend == _first_friend:
			apply(card)


func _on_levelled_up(level: int) -> void:
	_pending += 1
	level_changed.emit(level)
