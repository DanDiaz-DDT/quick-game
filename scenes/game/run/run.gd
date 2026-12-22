class_name Run
extends Node2D
## One complete run, from the first tortellino to the last boss. This script only connects the
## parts: they report with signals, and it tells the others what to do.

signal finished(summary: RunSummary)
signal menu_requested
signal music_wanted(track: StringName)

const CARDS_PER_LEVEL: int = 3
const KILL_XP_SOUND: StringName = &"pop"
## Everyone close to Leo is pushed away after an introduction, so he never restarts surrounded.
const RESTART_RADIUS: float = 95.0
const RESTART_PUSH: float = 260.0

@export var base_stats: RunStats
@export var cards: Array[CardData] = []
## Joins without a card at this time, in every run.
@export var first_friend: FriendData
@export var first_friend_time: float = 60.0
@export var late_music_from: float = 330.0
## Seconds between the end of the fight and the next screen.
@export var ending_delay: float = 2.2
## Health given when every card is maxed out.
@export var consolation_health: float = 20.0

var summary: RunSummary = RunSummary.new()

var _ctx: RunContext = RunContext.new()
var _levels: LevelTracker = LevelTracker.new()
var _deck: CardDeck
var _pending_cards: int = 0
var _is_over: bool = false

@onready var _leo: Leo = %Leo
@onready var _guitar: Guitar = $World/Leo/Guitar
@onready var _camera: ShakeCamera = $World/Leo/Camera
@onready var _crowd: Crowd = %Crowd
@onready var _squad: Squad = %Squad
@onready var _piazza: Piazza = %Piazza
@onready var _floor: PiazzaFloor = %Floor
@onready var _pickups: Pickups = %Pickups
@onready var _director: Director = %Director
@onready var _chaos: Chaos = %Chaos
@onready var _hud: Hud = %Hud
@onready var _level_up: LevelUpScreen = %LevelUpScreen
@onready var _power_ups: PowerUps = %PowerUps
@onready var _intros: IntroScreen = %IntroScreen
@onready var _pause_menu: PauseMenu = %PauseMenu
@onready var _joystick: TouchStick = %TouchStick


func start(options: RunOptions) -> void:
	_ctx.leo = _leo
	_ctx.crowd = _crowd
	_ctx.stats = base_stats.duplicate()
	_ctx.notes = %Notes
	_ctx.enemy_shots = %EnemyShots
	_ctx.effects = %Effects
	_ctx.sounds = %SoundBoard
	_ctx.camera = _camera
	_ctx.stage = %Stage
	summary.is_test = options.start_time > 0.0
	summary.time = options.start_time
	_deck = CardDeck.new(cards)
	_deck.set_blocked(first_friend.id, true)
	_leo.setup(_ctx.stats)
	_guitar.setup(_ctx)
	_crowd.setup(_ctx)
	_ctx.notes.setup(_ctx)
	_ctx.enemy_shots.setup(_ctx)
	_pickups.setup(_ctx)
	_squad.setup(_ctx)
	_power_ups.setup(_ctx, _guitar)
	_connect_parts()
	_piazza.start(randi())
	_crowd.obstacles = _piazza.obstacles
	_director.setup(_ctx, options.start_time)
	_chaos.setup(_ctx, options.start_time)
	_prepare_level(options.start_level)
	# Only now: friends who are already here after a late start get no introduction.
	_squad.friend_joined.connect(_intros.add_friend)
	music_wanted.emit(_run_track())


func _connect_parts() -> void:
	_crowd.enemy_died.connect(_on_enemy_died)
	_crowd.leo_touched.connect(_leo.take_damage)
	_ctx.enemy_shots.leo_hit.connect(_leo.take_damage)
	_pickups.xp_collected.connect(_levels.add)
	_pickups.espresso_collected.connect(_leo.heal)
	_pickups.spritz_collected.connect(_power_ups.drink_spritz)
	_pickups.amp_collected.connect(_power_ups.plug_in_amp)
	_power_ups.announced.connect(_hud.announce)
	_leo.hurt.connect(_on_leo_hurt)
	_leo.died.connect(_on_leo_died)
	_levels.xp_changed.connect(_hud.show_xp)
	_levels.levelled_up.connect(_on_levelled_up)
	_director.boss_incoming.connect(_intros.add_boss)
	_director.boss_started.connect(_on_boss_started)
	_director.boss_beaten.connect(_on_boss_beaten)
	_director.final_boss_beaten.connect(_on_won)
	_chaos.word_wanted.connect(_hud.big_word)
	_level_up.card_picked.connect(_on_card_picked)
	_intros.sound_wanted.connect(_ctx.sounds.play)
	_intros.finished.connect(_on_intro_finished)
	_hud.pause_pressed.connect(_open_pause)
	_pause_menu.resume_pressed.connect(_close_pause)
	_pause_menu.menu_pressed.connect(menu_requested.emit)


## Starting later (test menu) gives random cards, as if the run had been played until here.
func _prepare_level(level: int) -> void:
	if summary.time > first_friend_time:
		_first_friend_joins()
	while _levels.level < level:
		_levels.level += 1
		var hand: Array[CardData] = _deck.draw(1)
		if not hand.is_empty():
			_apply(hand[0])
	_leo.heal(_ctx.stats.max_health)
	summary.level = _levels.level
	_hud.show_level(_levels.level)
	_hud.show_xp(0, _levels.needed())


func _physics_process(delta: float) -> void:
	_floor.follow(_leo.position)
	_piazza.follow(_leo.position)
	if _is_over:
		return
	summary.time = _director.time
	_leo.danger = _director.danger()
	_hud.show_time(summary.time)
	_floor.disco = 1.0 if _power_ups.is_fever else _chaos.disco(summary.time)
	_chaos.advance(delta, summary.time, _director.health_scale(), _director.boss_is_here())
	if summary.time >= first_friend_time and not _squad.has_friend(first_friend.id):
		_first_friend_joins()
	# Only one of these can open per tick; the other waits until the game runs again.
	if _intros.has_next():
		_show_intro()
	elif _pending_cards > 0:
		_show_cards()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause") and not _is_over:
		get_viewport().set_input_as_handled()
		_open_pause()


func _notification(what: int) -> void:
	# Someone switched to another tab or app: don't let Leo get eaten meanwhile.
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT and is_node_ready() and not _is_over and not get_tree().paused:
		_joystick.release()
		_open_pause()


# --- Levels, cards and friends ---

func _on_levelled_up(level: int) -> void:
	summary.level = level
	_pending_cards += 1
	_hud.show_level(level)


func _show_cards() -> void:
	_pending_cards -= 1
	var hand: Array[CardData] = _deck.draw(CARDS_PER_LEVEL)
	if hand.is_empty():
		_leo.heal(consolation_health)
		return
	var taken := PackedInt32Array()
	for card: CardData in hand:
		taken.append(_deck.level_of(card))
	_set_paused(true)
	_ctx.sounds.play(&"level_up")
	_level_up.open(_levels.level - _pending_cards, hand, taken)


func _on_card_picked(card: CardData) -> void:
	_ctx.sounds.play(&"card")
	_apply(card)
	_set_paused(false)


func _apply(card: CardData) -> void:
	_deck.take(card)
	if card.friend != null:
		_squad.add_or_improve(card.friend)
		return
	var old_max: float = _ctx.stats.max_health
	_ctx.stats.apply_card(card)
	_leo.heal(maxf(_ctx.stats.max_health - old_max, 0.0))


func _first_friend_joins() -> void:
	_deck.set_blocked(first_friend.id, false)
	for card: CardData in cards:
		if card.friend == first_friend:
			_apply(card)


# --- Introductions and bosses ---

func _show_intro() -> void:
	_set_paused(true)
	if _intros.play_next():
		_ctx.sounds.play(&"boss")
		music_wanted.emit(&"boss")
	else:
		_ctx.sounds.play(&"level_up")


func _on_intro_finished(is_boss: bool) -> void:
	_set_paused(false)
	_crowd.hit_circle(_leo.center(), RESTART_RADIUS, 0.0, RESTART_PUSH)
	if is_boss:
		_director.start_boss_fight()


func _on_boss_started(encounter: BossEncounter, bosses: Array[Boss]) -> void:
	_camera.shake(0.8)
	_hud.show_bosses(encounter.title, bosses)


func _on_boss_beaten(_encounter: BossEncounter) -> void:
	_hud.hide_bosses()
	_ctx.enemy_shots.clear()
	_pickups.attract_all()
	music_wanted.emit(_run_track())


func _run_track() -> StringName:
	return &"late" if summary.time >= late_music_from else &"run"


# --- Hits and endings ---

func _on_enemy_died(enemy: Enemy) -> void:
	summary.kills += 1
	_hud.show_kills(summary.kills)
	_chaos.count_kill(summary.kills)
	_pickups.drop_from(enemy)
	_ctx.effects.puff(enemy.center(), enemy.data.puff_color)
	_ctx.effects.last_words(enemy)
	_ctx.sounds.play(&"boom" if enemy.is_boss else KILL_XP_SOUND)
	if enemy.is_boss:
		_camera.shake(1.0)


func _on_leo_hurt(_amount: float) -> void:
	_camera.shake(0.45)
	_hud.flash_hurt()
	_ctx.sounds.play(&"hurt")


func _on_leo_died() -> void:
	_ctx.sounds.play(&"game_over")
	_end(false)


func _on_won() -> void:
	summary.time = _director.time
	_leo.invincible = true
	_ctx.enemy_shots.clear()
	_crowd.clear()
	_hud.big_word("HAI VINTO!")
	_end(true)


func _end(won: bool) -> void:
	_is_over = true
	_director.running = false
	summary.won = won
	_leo.set_physics_process(won)
	_guitar.set_physics_process(won)
	get_tree().create_timer(ending_delay, false).timeout.connect(finished.emit.bind(summary))


# --- Pause ---

func _open_pause() -> void:
	if get_tree().paused:
		return
	_set_paused(true)
	_pause_menu.open()


func _close_pause() -> void:
	_pause_menu.hide()
	_set_paused(false)


func _set_paused(paused: bool) -> void:
	get_tree().paused = paused
	GameState.set_state(GameState.State.PAUSED if paused else GameState.State.PLAYING)
