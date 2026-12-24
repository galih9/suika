extends FestivalGame

## Dance Floor: five cats dance above a floor of coloured tiles (rules in DanceBoard). Hold a tile and
## slide over its neighbours of the same colour; three or more turn white and change colour, and the
## cats cheer. The run is over when the time is up.

const CLUB := preload("res://assets/festival/club.png")
const FLOOR := preload("res://assets/festival/floor.png")
const TILES := preload("res://assets/festival/tiles.png")
const TILES_FX := preload("res://assets/festival/tiles_fx.png")
const DANCERS := preload("res://assets/festival/dancers.png")

const RUN_TIME := 60.0
const HURRY := 10.0  # The clock turns red for the last seconds.
const TILE := 24
const WHITE_TIME := 0.5
const RISE_TIME := 0.22  # Coming up in its new colour. It can be used already.
const CHEER_TIME := 0.8
const GRIP := 9.5  # How far from the middle of a tile a sliding finger takes it, in art pixels.
## Where the five dance, the ones at the back first: x, y (their feet) and which cat.
const DANCE_SPOTS := [[56, 136, 3], [124, 136, 1], [28, 162, 0], [90, 164, 4], [150, 162, 2]]
const MOVES := 5
const MOVE_CHEER := 5
const MOVE_TIRED := 6
const MOVES_PER_CAT := 7

var board := DanceBoard.new()
var time_left := RUN_TIME
var _floor_y := 170
## On wide screens the floor is on the right and the cats dance on the left of it.
var _floor_x := 0
var _cats_x := 0
var _cats_up := 0
var _whites: Array[Dictionary] = []  # {"cells", "age"}
var _rising := {}  # Vector2i -> seconds since it got its new colour
var _cheer := 0.0
var _finger := -1
var _last_at := Vector2.ZERO
var _timer: Dictionary
var _count_label: Label


func _mode() -> int:
	return GameMode.Mode.DANCE


func current_score() -> int:
	return board.score


func _over_key() -> String:
	return "dance.over"


func _over_lines() -> Array[String]:
	return [Loc.t("dance.tiles", [UITheme.format_number(board.lit)]), Loc.t("dance.longest", [board.longest])]


func _new_run(seed_value: int) -> void:
	board = DanceBoard.new(seed_value)
	time_left = RUN_TIME
	_whites.clear()
	_rising.clear()
	_cheer = 0.0
	_finger = -1
	_show_count()


func _build_more_hud() -> void:
	_timer = _make_bar(28)
	_count_label = _hud_label("", 44, Color.WHITE, 12)


func _place() -> void:
	_floor_x = 0
	_cats_x = 0
	if _wide:
		_floor_x = clampi(int(size.x / PX / 4.0), 104, 118)
		_cats_x = -_floor_x
		_put_score(_to_screen(Vector2(90 + _cats_x, 0)).x + 150.0, float(_inset) * PX + 20.0)
	var back: Panel = _timer["back"]
	back.size = Vector2(250.0 if _compact else 340.0, 46.0)
	back.position = _gauge_at - back.size * 0.5
	var spare := maxi(_tall - _foot - _inset - 360, 0)
	_floor_y = _tall - _foot - 190 - spare / 2
	_cats_up = _floor_y - 170
	if _wide:  # Both in the middle of what the ad leaves.
		_floor_y = _inset + maxi((_tall - _foot - _inset - 188) / 2, 0)
		_cats_up = _tall - _foot - 214


func _play(delta: float) -> void:
	clock += _song_time(delta)
	time_left = maxf(time_left - delta, 0.0)
	_cheer = maxf(_cheer - delta, 0.0)
	for cell in _rising.keys():
		_rising[cell] += delta
		if _rising[cell] >= RISE_TIME:
			_rising.erase(cell)
	for w in _whites.duplicate():
		w["age"] += delta
		if w["age"] < WHITE_TIME:
			continue
		_whites.erase(w)
		var changed: Array = w["cells"]
		if board.refill(w["cells"]):
			changed = board.tiles.keys()
			_finger = -1
			_show_count()
		for cell in changed:
			_rising[cell] = 0.0
	if time_left <= 0.0:
		board.path.clear()
		for w in _whites:
			board.refill(w["cells"])
		_whites.clear()
		_show_count()
		_end_run()


func _process(delta: float) -> void:
	super(delta)
	_set_bar(_timer, time_left / RUN_TIME, UITheme.DANGER_RED if time_left <= HURRY else UITheme.GOLD)
	var left := ceili(time_left)
	(_timer["text"] as Label).text = "%d:%02d" % [left / 60, left % 60]


# --- Holding tiles -------------------------------------------------------------------------------

func _pointer(at: Vector2, finger: int, down: bool) -> void:
	if down and _finger < 0:
		_finger = finger
		_last_at = at
		_touch(at, TILE)
	elif not down and finger == _finger:
		_finger = -1
		_let_go()


func _pointer_moved(at: Vector2, finger: int) -> void:
	if finger != _finger:
		return
	# In small steps, so a quick finger doesn't skip a tile.
	var steps := maxi(ceili(_last_at.distance_to(at) / 4.0), 1)
	for i in range(1, steps + 1):
		_touch(_last_at.lerp(at, float(i) / float(steps)), GRIP)
	_last_at = at


func _corner(cell: Vector2i) -> Vector2:
	return Vector2(_floor_x + 6 + cell.x * TILE, _floor_y + 8 + cell.y * TILE)


func _touch(at: Vector2, grip: float) -> void:
	var cell := Vector2i(((at - _corner(Vector2i.ZERO)) / float(TILE)).floor())
	var off := at - _corner(cell) - Vector2(12, 12)
	if maxf(absf(off.x), absf(off.y)) > grip:
		return  # On its edge, which a finger going round a corner also brushes.
	var held := board.path.size()
	if board.touch(cell):
		AudioManager.play_pop((1.0 if board.path.size() > held else 0.8) + 0.06 * float(mini(board.path.size(), 12)))
		_show_count()


func _let_go() -> void:
	var before := board.score
	var end: Vector2i = board.path[-1] if not board.path.is_empty() else Vector2i.ZERO
	var chain := board.release()
	_show_count()
	if chain.is_empty():
		return
	_whites.append({"cells": chain, "age": 0.0})
	_cheer = CHEER_TIME
	_float_text("+%d" % (board.score - before), _corner(end) + Vector2(12, -2), 64, UITheme.GOLD, 0.8)
	AudioManager.play_merge(mini(chain.size(), 10))


## How many tiles are held, on the last one.
func _show_count() -> void:
	_count_label.visible = not board.path.is_empty()
	if _count_label.visible:
		_count_label.text = "x%d" % board.path.size()
		_count_label.size = Vector2(120.0, 56.0)
		_count_label.position = _to_screen(_corner(board.path[-1]) + Vector2(12, 12)) - _count_label.size * 0.5


# --- Painting ------------------------------------------------------------------------------------

func _paint() -> void:
	var up := _cats_up
	var blink := int(_beats()) % 2
	# The club and its cats, moved to the left on wide screens.
	_canvas.draw_set_transform(Vector2(_left() + _cats_x * PX, 0.0))
	_backdrop(CLUB, 176, blink, up - 8, 8 if up <= 0 else 0)
	_paint_wings(blink, up - 8)
	var frame := int(_beats() * 4.0)
	for spot: Array in DANCE_SPOTS:
		var move := (frame / 16) % MOVES
		var col := frame % 8
		if _over:
			move = MOVE_TIRED
			col = int(_time * 4.0) % 8
		elif _cheer > 0.0:
			move = MOVE_CHEER
			col = int((CHEER_TIME - _cheer) * 10.0) % 4
		_art(SHEETS["shadow"], 40, 8, 0, 0, spot[0] - 20, spot[1] + up - 5)
		_art(DANCERS, 80, 80, col, int(spot[2]) * MOVES_PER_CAT + move, spot[0] - 40, spot[1] + up - 76)
	if _over:
		_small(FX_SIGH, 22, 54 + up)
		_small(FX_SIGH, 136, 54 + up)
	else:
		_paint_notes([FX_NOTE, FX_NOTE + 1], [38, 78, 104, 140], 104.0 + up)
	_canvas.draw_set_transform(Vector2(_left(), 0.0))
	_art(FLOOR, 184, 188, blink, 0, _floor_x - 2, _floor_y)
	var tint := Color(0.62, 0.58, 0.72) if _over else Color.WHITE
	for cell: Vector2i in board.tiles:
		var tone := int(board.tiles[cell])
		if tone != DanceBoard.WHITE and not _rising.has(cell):
			var at := _corner(cell)
			_art(TILES, TILE, TILE, 0, tone, at.x, at.y, tint)
	for cell in board.path:  # The outlines first: they run together under the tiles.
		var at := _corner(cell)
		_art(TILES_FX, 32, 32, 2, 0, at.x - 4, at.y - 4)
	for cell in board.path:
		var at := _corner(cell)
		_art(TILES, TILE, TILE, 1, board.tiles[cell], at.x, at.y)
	for cell in _rising:
		var at := _corner(cell)
		_art(TILES, TILE, TILE, 2, board.tiles[cell], at.x, at.y, tint)
	for w in _whites:
		for cell: Vector2i in w["cells"]:
			var at := _corner(cell)
			_art(TILES_FX, 32, 32, int(float(w["age"]) / 0.12) % 2, 0, at.x - 4, at.y - 4)


func _art_row(sheet: Texture2D, row: int, y: int) -> void:
	_canvas.draw_texture_rect_region(sheet, Rect2(-30 * PX, y * PX, 240 * PX, PX), Rect2(0, row, 240, 1))
	_sides(sheet, row, 1, y, 240, _cats_x)


## The club goes on to both sides and further down on wide screens.
func _paint_wings(blink: int, y: int) -> void:
	if not _wide:
		return
	_sides(CLUB, blink * 176, 176, y, 240, _cats_x)
	for below in range(y + 176, _tall):  # The floor's last row, on to the bottom of the screen.
		_art_row(CLUB, blink * 176 + 175, below)


func _tutorial_rows() -> Array:
	var hold := []
	for i in range(2):
		hold.append([TILES_FX, Rect2(64, 0, 32, 32), Vector2(4 + 24 * i, 2)])
	for i in range(2):
		hold.append([TILES, Rect2(24, 0, 24, 24), Vector2(8 + 24 * i, 6)])
	return [
		[_picture(64, 36, hold), "dance.tut_1"],
		[_picture(64, 36, [[TILES_FX, Rect2(32, 0, 32, 32), Vector2(4, 2)], [TILES, Rect2(0, 48, 24, 24), Vector2(34, 6)]]), "dance.tut_2"],
		[_picture(64, 72, [[DANCERS, Rect2(160, 80 * MOVE_CHEER, 80, 80), Vector2(-8, 0)]]), "dance.tut_3"],
	]
