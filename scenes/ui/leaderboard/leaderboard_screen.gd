class_name LeaderboardScreen
extends Control
## Everybody's best run, longest first, and how the player compares.

signal back_requested

const NAME_ENTRY: PackedScene = preload("res://scenes/ui/name_entry/name_entry.tscn")
const HEADER_COLOR: Color = Color("c9bcdc")
const ME_COLOR: Color = Color("ffe08a")
const TOP_COLORS: Array[Color] = [Color("ffd23c"), Color("d8e2f0"), Color("e59a5c")]
const COLUMNS: PackedStringArray = ["#", "NAME", "TIME", "LV", "KILLS"]
const NAME_COLUMN: int = 1

@onready var _compare: Label = %Compare
@onready var _rows: GridContainer = %Rows
@onready var _scroll: ScrollContainer = %Scroll
@onready var _retry: Button = %RetryButton
@onready var _name: Button = %NameButton
@onready var _back: Button = %BackButton
@onready var _items: Control = %Items
@onready var _client: LeaderboardClient = %Client


func _ready() -> void:
	_back.pressed.connect(back_requested.emit)
	_name.pressed.connect(_open_name_entry)
	_retry.pressed.connect(_refresh)
	_client.board_received.connect(show_board)
	_client.failed.connect(_on_failed)
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if _items.visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		back_requested.emit()


func show_board(board: ScoreBoard) -> void:
	_retry.hide()
	_compare.text = board.comparison()
	if board.me() == null and ScoreProfile.load_from(_client.save_path).has_run():
		_compare.text = "Set a name to get on the list!"
	_clear()
	for column: int in COLUMNS.size():
		_add_cell(COLUMNS[column], column, HEADER_COLOR)
	var my_cell: Label = null
	for row: ScoreBoard.Row in board.rows:
		var color: Color = TOP_COLORS[row.rank - 1] if row.rank <= TOP_COLORS.size() else Color.WHITE
		var texts: PackedStringArray = [str(row.rank), row.name, RunSummary.clock(row.time), str(row.level), str(row.kills)]
		for column: int in texts.size():
			var cell: Label = _add_cell(texts[column], column, ME_COLOR if row.is_me else color)
			if row.is_me:
				cell.add_theme_stylebox_override(&"normal", _my_background())
				my_cell = cell
	if my_cell != null:
		await get_tree().process_frame
		if is_instance_valid(my_cell):
			_scroll.ensure_control_visible(my_cell)


func _open_name_entry() -> void:
	_items.hide()
	var entry: NameEntry = NAME_ENTRY.instantiate()
	add_child(entry)
	entry.closed.connect(func() -> void:
		entry.queue_free()
		_items.show()
		_refresh())


func _refresh() -> void:
	_name.text = "Set name" if ScoreProfile.load_from(_client.save_path).nickname == "" else "Change name"
	_back.grab_focus()
	_retry.hide()
	_clear()
	_compare.text = "Loading..."
	_client.sync()


func _on_failed(reason: StringName) -> void:
	_compare.text = "Nonna says no.\nPick a nicer name!" if reason == LeaderboardClient.BAD_NAME else "No connection.\nYour best run is kept and sent later."
	_retry.show()


func _clear() -> void:
	for cell: Node in _rows.get_children():
		_rows.remove_child(cell)
		cell.queue_free()


func _add_cell(text: String, column: int, color: Color) -> Label:
	var cell := Label.new()
	cell.text = text
	cell.add_theme_color_override(&"font_color", color)
	if column == NAME_COLUMN:
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else:
		cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_rows.add_child(cell)
	return cell


func _my_background() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color("6b3fa0")
	box.anti_aliasing = false
	# Wide enough to close the gaps between the columns.
	box.expand_margin_left = 3.0
	box.expand_margin_right = 3.0
	return box
