extends FestivalGame

## Dance Floor: five cats dance above a floor of coloured tiles (rules in DanceBoard). Hold a tile and
## slide over its neighbours of the same colour; three or more turn white and change colour, and the
## cats cheer. The run is over when the time is up.

const CLUB := preload("res://assets/festival/club.png")
const FLOOR := preload("res://assets/festival/floor.png")
const TILES := preload("res://assets/festival/tiles.png")
const TILES_FX := preload("res://assets/festival/tiles_fx.png")
const TILES_MOVE := preload("res://assets/festival/tiles_move.png")
const TILES_POP := preload("res://assets/festival/tiles_pop.png")
const TILES_RING := preload("res://assets/festival/tiles_ring.png")
const DANCERS := preload("res://assets/festival/dancers.png")

const RUN_TIME := 60.0
const HURRY := 10.0  # The clock turns red for the last seconds.
const TILE := 24
const WHITE_TIME := 0.5
const RISE_TIME := 0.3  # Coming up in its new colour. It can be used already.
const CHEER_TIME := 0.8
## Columns of tiles_move.png: being connected, then a glint that keeps going over it, then its new colour.
const LINK_FRAMES := 6
const GLINT_FRAMES := 8
const RISE_FRAMES := 6
const LINK_TIME := 0.24
const GLINT_TIME := 0.8  # One round of the glint, with a pause.
const POP_FRAMES := 8
const POP_TIME := 0.32
const POP_SPREAD := 0.16  # How long the wave takes from the first tile of a chain to the last.
const RING_FRAMES := 8
const RING_TIME := 0.36
const LOOSE_TIME := 0.12
const HOP_TIME := 0.26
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
var _whites: Array[Dictionary] = []  # {"cells", "age", "tone"}
var _held := {}  # Vector2i -> seconds since it was connected
var _loose := {}  # Vector2i -> seconds since it was let go of without scoring
var _rings: Array[Dictionary] = []  # {"cell", "tone", "age"}
var _bits: Array[Dictionary] = []  # Notes and stars flying off the floor: {"what", "at", "speed", "age", "life"}
var _hop := HOP_TIME  # Seconds since the cats last hopped to a new tile.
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
	for list in [_held, _loose, _rings, _bits]:
		list.clear()
	_hop = HOP_TIME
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
	_move_effects(delta)
	for w in _whites.duplicate():
		var tiles: Array = w["cells"]
		for i in range(tiles.size()):  # The wave reaches one tile after the other.
			var at := _pop_delay(i, tiles.size())
			if float(w["age"]) <= at and float(w["age"]) + delta > at:
				_ring(tiles[i], w["tone"])
				_throw_bits(tiles[i], 1 if tiles.size() > 12 else 2)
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
			_loose.erase(cell)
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


# --- Effects ---------------------------------------------------------------------------------------

func _move_effects(delta: float) -> void:
	_hop = minf(_hop + delta, HOP_TIME)
	for cell in _held:
		_held[cell] += delta
	for cell in _loose.keys():
		_loose[cell] += delta
		if _loose[cell] >= LOOSE_TIME:
			_loose.erase(cell)
	for ring in _rings:
		ring["age"] += delta
	_rings = _rings.filter(func(ring: Dictionary) -> bool: return ring["age"] < RING_TIME)
	for bit in _bits:
		bit["age"] += delta
		bit["at"] += bit["speed"] * delta
		bit["speed"] += Vector2(0.0, 60.0) * delta
	_bits = _bits.filter(func(bit: Dictionary) -> bool: return bit["age"] < bit["life"])


## Looks at which tiles the finger holds now: new ones light up, others go back down.
func _follow_path() -> void:
	for cell in _held.keys():
		if not board.path.has(cell):
			_held.erase(cell)
			if int(board.tiles[cell]) != DanceBoard.WHITE:
				_loose[cell] = 0.0
	for cell in board.path:
		if not _held.has(cell):
			_held[cell] = 0.0
			_loose.erase(cell)
			_rising.erase(cell)
			_ring(cell, board.tiles[cell])
			_hop = 0.0


func _ring(cell: Vector2i, tone: int) -> void:
	_rings.append({"cell": cell, "tone": tone, "age": 0.0})


func _throw_bits(cell: Vector2i, count: int) -> void:
	for i in range(count):
		_bits.append({
			"what": [FX_NOTE, FX_NOTE + 1, FX_NOTE + 2, FX_SPARK].pick_random(),
			"at": _corner(cell) + Vector2(12, 12),
			"speed": Vector2(randf_range(-34.0, 34.0), randf_range(-80.0, -45.0)),
			"age": 0.0,
			"life": randf_range(0.6, 0.95),
		})


func _pop_delay(i: int, count: int) -> float:
	return POP_SPREAD * float(i) / float(maxi(count - 1, 1))


static func _frame(age: float, time: float, frames: int) -> int:
	return clampi(int(age / time * float(frames)), 0, frames - 1)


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
		if _count_label.visible:
			_punch(_count_label)


func _let_go() -> void:
	var before := board.score
	var end: Vector2i = board.path[-1] if not board.path.is_empty() else Vector2i.ZERO
	var tone := int(board.tiles[end])
	var chain := board.release()
	_show_count()
	if chain.is_empty():
		return
	_whites.append({"cells": chain, "age": 0.0, "tone": tone})
	_cheer = CHEER_TIME
	_float_text("+%d" % (board.score - before), _corner(end) + Vector2(12, -2), 64, UITheme.GOLD, 0.8)
	AudioManager.play_merge(mini(chain.size(), 10))


## How many tiles are held, on the last one.
func _show_count() -> void:
	_follow_path()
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
		var lift := 0
		if _over:
			pass
		elif _hop < HOP_TIME:  # A little hop for every tile that's connected.
			lift = roundi(sin(_hop / HOP_TIME * PI) * 4.0)
		_art(SHEETS["shadow"], 40, 8, 0, 0, spot[0] - 20, spot[1] + up - 5)
		_art(DANCERS, 80, 80, col, int(spot[2]) * MOVES_PER_CAT + move, spot[0] - 40, spot[1] + up - 76 - lift)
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
		if tone != DanceBoard.WHITE and not _rising.has(cell) and not _held.has(cell) and not _loose.has(cell):
			var at := _corner(cell)
			_art(TILES, TILE, TILE, 0, tone, at.x, at.y, tint)
	for cell in _rising:
		_moving_tile(LINK_FRAMES + GLINT_FRAMES + _frame(_rising[cell], RISE_TIME, RISE_FRAMES), cell, tint)
	for cell in _loose:  # Back down, the way it came up.
		_moving_tile(LINK_FRAMES - 1 - _frame(_loose[cell], LOOSE_TIME, LINK_FRAMES - 1), cell, tint)
	for cell in board.path:  # The outlines first: they run together under the tiles.
		var at := _corner(cell)
		_art(TILES_FX, 32, 32, 2, 0, at.x - 4, at.y - 4)
	for i in range(board.path.size()):
		var cell := board.path[i]
		var age := float(_held.get(cell, LINK_TIME))
		if age < LINK_TIME:
			_moving_tile(_frame(age, LINK_TIME, LINK_FRAMES), cell)
			continue
		# The glint goes along the chain, tile after tile.
		var glint := int(fposmod(_time - float(i) * 0.09, GLINT_TIME) / 0.05)
		_moving_tile(LINK_FRAMES + glint if glint < GLINT_FRAMES else LINK_FRAMES - 1, cell)
	_paint_beam()
	for w in _whites:
		var cells: Array = w["cells"]
		for i in range(cells.size()):
			var age := float(w["age"]) - _pop_delay(i, cells.size())
			var at := _corner(cells[i])
			if age < 0.0:
				_art(TILES, TILE, TILE, 1, w["tone"], at.x, at.y)
			else:
				_art(TILES_POP, 40, 40, _frame(age, POP_TIME, POP_FRAMES), w["tone"], at.x - 8, at.y - 8)
	for ring in _rings:
		var at := _corner(ring["cell"])
		_art(TILES_RING, 48, 48, _frame(ring["age"], RING_TIME, RING_FRAMES), ring["tone"], at.x - 12, at.y - 12)
	for bit in _bits:
		var k := float(bit["age"]) / float(bit["life"])
		_small(bit["what"], bit["at"].x - 12.0, bit["at"].y - 12.0, 1.0 - k * k)


func _moving_tile(col: int, cell: Vector2i, tint := Color.WHITE) -> void:
	var at := _corner(cell)
	_art(TILES_MOVE, 32, 32, col, board.tiles[cell], at.x - 4, at.y - 4, tint)


## Lights running along the chain towards the finger, more of them on a longer one.
func _paint_beam() -> void:
	var links := board.path.size() - 1
	if links < 1:
		return
	for i in range(1 + links / 3):
		for tail in range(4):
			var along := fposmod(_time * 9.0 + float(i) * 3.0 - float(tail) * 0.16, float(links))
			var from := _corner(board.path[int(along)])
			var to := _corner(board.path[int(along) + 1])
			var at := (from.lerp(to, along - floorf(along)) + Vector2(12, 12)).round()
			var r := 4 - tail
			_box(at.x - r, at.y - r + 1, r * 2, r * 2 - 2, Color(1.0, 1.0, 0.85, 0.9 - 0.2 * tail))
			_box(at.x - r + 1, at.y - r, r * 2 - 2, r * 2, Color(1.0, 1.0, 0.85, 0.9 - 0.2 * tail))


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
