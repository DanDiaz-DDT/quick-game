class_name NameEntry
extends Control
## Asks for a nickname, arcade style: big letter buttons, because browsers on phones don't open their
## keyboard reliably inside a game. A real keyboard works too. Saves the name and sends the best run.

signal closed

const LETTERS: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
const KEY_SIZE: Vector2 = Vector2(27, 28)
const SPACE_KEY: String = "_"
const DELETE_KEY: String = "<-"
const EMPTY_SPOT: String = "_"

var _name: String = ""
var _is_busy: bool = false

@onready var _shown: Label = %Shown
@onready var _message: Label = %Message
@onready var _keys: GridContainer = %Keys
@onready var _ok: Button = %OkButton
@onready var _skip: Button = %SkipButton
@onready var _client: LeaderboardClient = %Client


func _ready() -> void:
	_name = ScoreProfile.load_from(_client.save_path).nickname
	for letter: String in LETTERS:
		_add_key(letter, _type.bind(letter))
	_add_key(SPACE_KEY, _type.bind(" "))
	_add_key(DELETE_KEY, _delete)
	_ok.pressed.connect(_confirm)
	_skip.pressed.connect(_on_skip)
	_client.board_received.connect(func(_board: ScoreBoard) -> void: closed.emit())
	_client.failed.connect(_on_failed)
	_show_name()
	(_keys.get_child(0) as Button).grab_focus()


func _input(event: InputEvent) -> void:
	if _is_busy:
		return
	if event.is_action_pressed(&"ui_text_backspace", true):
		_delete()
	elif event is InputEventKey and event.is_pressed() and (event as InputEventKey).unicode > 0 and ScoreProfile.clean_name("A" + char((event as InputEventKey).unicode)).length() == 2:
		_type(char((event as InputEventKey).unicode))
		_ok.grab_focus()
	else:
		return
	get_viewport().set_input_as_handled()


func _add_key(text: String, action: Callable) -> void:
	var key := Button.new()
	key.text = text
	key.custom_minimum_size = KEY_SIZE
	key.pressed.connect(action)
	_keys.add_child(key)


func _type(letter: String) -> void:
	_name = ScoreProfile.clean_name(_name + letter)
	_show_name()


func _delete() -> void:
	_name = _name.left(-1)
	_show_name()


func _show_name() -> void:
	_shown.text = _name.replace(" ", EMPTY_SPOT if _name.ends_with(" ") else " ").rpad(ScoreProfile.NAME_LENGTH, EMPTY_SPOT)
	_ok.disabled = _name.strip_edges() == ""


func _confirm() -> void:
	_name = _name.strip_edges()
	ScoreProfile.load_from(_client.save_path).set_nickname(_name)
	_set_busy(true)
	_message.text = "Saving..."
	_client.sync()


func _on_skip() -> void:
	var profile: ScoreProfile = ScoreProfile.load_from(_client.save_path)
	if profile.nickname == "":
		profile.declined = true
		profile.save()
	closed.emit()


func _on_failed(reason: StringName) -> void:
	if reason != LeaderboardClient.BAD_NAME:
		# No internet: the name is saved and the run goes out the next time.
		closed.emit()
		return
	_set_busy(false)
	_message.text = "Nonna says no.\nPick a nicer name!"


func _set_busy(busy: bool) -> void:
	_is_busy = busy
	_ok.disabled = busy
	_skip.disabled = busy
	for key: Button in _keys.get_children():
		key.disabled = busy
