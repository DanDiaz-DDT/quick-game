extends GutTest
## The birthday message must be readable on every screen.

const PARTY_SCENE: PackedScene = preload("res://scenes/game/party/party.tscn")
## iPhone, small iPhone, iPhone on its side, tablet both ways, square-ish, laptop, computer, very wide.
const WINDOWS: Array[Vector2i] = [
	Vector2i(1170, 2532), Vector2i(750, 1334), Vector2i(2532, 1170), Vector2i(1536, 2048), Vector2i(2048, 1536),
	Vector2i(1211, 908), Vector2i(1440, 900), Vector2i(1920, 1080), Vector2i(3440, 1440),
]

var _view: SubViewport


func before_each() -> void:
	_view = SubViewport.new()
	add_child_autofree(_view)


func _check_fit(party: Party, window: Vector2i) -> void:
	var screen := Rect2(Vector2.ZERO, PixelScale.picture_size(window))
	for text: Control in [party._greeting, party._panel]:
		assert_true(screen.encloses(text.get_rect()), "%s at %s: %s in %s" % [text.name, window, text.get_rect(), screen.size])
	assert_false(party._greeting.get_rect().intersects(party._panel.get_rect()), "texts overlap at %s" % window)
	var guests := Rect2(screen.get_center() - Vector2(party.ring.x, Party.GUESTS_TOP), Vector2(party.ring.x * 2.0, Party.GUESTS_TOP))
	assert_false(party._greeting.get_rect().intersects(guests), "greeting covers a guest at %s: %s, guests %s" % [window, party._greeting.get_rect(), guests])


func test_the_message_fits_every_screen() -> void:
	for window: Vector2i in WINDOWS:
		_view.size = PixelScale.picture_size(window)
		var party: Party = PARTY_SCENE.instantiate()
		_view.add_child(party)
		party._greeting.show()
		party._panel.show()
		await wait_process_frames(3)
		_check_fit(party, window)
		party.free()


func test_the_message_still_fits_after_turning_the_screen() -> void:
	_view.size = PixelScale.picture_size(WINDOWS[0])
	var party: Party = PARTY_SCENE.instantiate()
	_view.add_child(party)
	party._greeting.show()
	party._panel.show()
	for window: Vector2i in [WINDOWS[2], WINDOWS[0], WINDOWS[7], WINDOWS[4]]:
		_view.size = PixelScale.picture_size(window)
		await wait_process_frames(3)
		_check_fit(party, window)
