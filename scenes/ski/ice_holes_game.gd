extends FestivalGame

## Patch the Ice, a mini-game of the Winter Skiing Resort (rules in IceHoles). The player drags the
## blocks of ice from the sled into the holes the fishing cats sawed; once enough holes are closed, the
## cats skate over the lake and the next one comes.
## Art: tools/ice_holes_art/make_sheets.py, whose header lists every sheet.

const FIELD := preload("res://assets/ski/ice_field.png")
const SIDE := preload("res://assets/ski/ice_side.png")
const WATER := preload("res://assets/ski/ice_water.png")
const BLOCKS := preload("res://assets/ski/ice_blocks.png")
const SMALL := preload("res://assets/ski/ice_small.png")
const FISHERS := preload("res://assets/ski/ice_cats.png")
const BITS := preload("res://assets/ski/ice_bits.png")

## Rows of ice_field.png that are used, and places on it: 0 to 180 across the middle of the screen.
const FIELD_ROWS := 388
const FIRST_ROW := 68  # What has to be on the screen under the buttons and the bar: the cats' hats...
const LAST_ROW := 384  # ...down to the sled.
const ZOOMS: Array[float] = [PX, 3.0, 2.0]
const CELL := 20
const GRID := Vector2i(10, 126)  # Its corner.
const SLED_ROW := 304  # Touches from here on down are for the sled.
const SLOTS: Array[Vector2] = [Vector2(40, 346), Vector2(90, 346), Vector2(140, 346)]
const SMALL_CELL := 12
const CAT_X: Array[int] = [42, 81, 120]
const FLOAT_ROW := 110  # Of the cats' floats.
const WAIT := 0  # Columns of ice_cats.png.
const HAPPY := 1
const CRY := 2
const SKATE := 3

const LIFT := 13.0  # A block is held this far above the finger, so it can be seen.
const SNAP := 15.0  # It drops into place from this close.
const PICK_TIME := 0.12
const BACK_TIME := 0.16
const CLOSE_TIME := 1.1
const FREEZE_TIME := 0.42
const MELT_TIME := 0.6
const CRACK_TIME := 0.28
const OPEN_TIME := 0.75
const SPLASH_TIME := 0.28
const DEAL_TIME := 0.2
const SKATE_TIME := 3.8
const CHEER_TIME := 1.1
const BAR_COLOR := Color("#7ACCFA")
const CHAIN_COLOR := Color("#FFE26E")
const SKY := Color("#6DB4E6")
const SNOW := Color("#E8F1FB")
const DROP := Color("#BEE8FA")
const CRACK := Color("#3C74AE")
const LINE := Color("#5A688C")
const CONFETTI: Array[Color] = [Color("#FF6FA5"), Color("#FFC533"), Color("#54C975"), Color("#5088F4"), Color.WHITE]

var ice := IceHoles.new()
var _zoom := PX
var _up := 0  # The row of ice_field.png at the top of the screen, less than 0 when there's room above it.
var _finger := -1  # The one that holds a block,
var _slot := -1  # which is this one of the sled's.
var _held_at := Vector2.ZERO  # Where the finger is, in the field.
var _held := 0.0  # Since when.
var _back := {}  # A block on its way back to the sled: {"slot", "from", "age"}
var _dealt := 9.0  # Seconds since the last three blocks came,
var _cheered := 9.0  # and since a hole was closed.
var _skated := -1.0  # How long the cats have been skating, -1 when they aren't.
var _born := {}  # Hole id -> how long ago it was sawed.
var _closing: Array[Dictionary] = []  # {"hole", "age", "done": frozen by the player}
var _splashes: Array[Dictionary] = []  # {"cells", "age"}
var _bar: Dictionary


func _mode() -> int:
	return GameMode.Mode.ICE_HOLES


func current_score() -> int:
	return ice.score


func _over_key() -> String:
	return "holes.over"


func _over_lines() -> Array[String]:
	return [Loc.t("holes.closed", [UITheme.format_number(ice.closed_ever)])]


func _new_run(seed_value: int) -> void:
	ice = IceHoles.new(seed_value)
	_let_go()
	_back = {}
	_dealt = 0.0
	_cheered = 9.0
	_skated = -1.0
	_closing.clear()
	_splashes.clear()
	_saw_all()


func _announce() -> void:
	_float_text(Loc.t("rhythm.ready"), Vector2(90, _row(216)), 60, Color.WHITE, 1.2)


func _process(delta: float) -> void:
	super(delta)
	(_bar["text"] as Label).text = Loc.t("holes.bar", [ice.lake, ice.closed, ice.goal])
	_set_bar(_bar, float(ice.closed) / ice.goal, BAR_COLOR)


func _play(delta: float) -> void:
	clock += delta
	_dealt += delta
	_cheered += delta
	_held += delta
	for id: int in _born:
		_born[id] += delta
	for list in [_closing, _splashes]:
		for thing: Dictionary in list:
			thing["age"] += delta
	_closing = _closing.filter(func(c: Dictionary) -> bool: return c["age"] < (CLOSE_TIME if c["done"] else MELT_TIME))
	_splashes = _splashes.filter(func(s: Dictionary) -> bool: return s["age"] < SPLASH_TIME)
	if not _back.is_empty():
		_back["age"] += delta
		if _back["age"] >= BACK_TIME:
			_back = {}
	if _skated >= 0.0:
		_skated += delta
		if _skated >= SKATE_TIME:
			_skated = -1.0
			ice.next_lake()
			_dealt = 0.0
			_saw_all()
			AudioManager.play_concrete_crush()
	elif ice.is_over():
		_let_go()
		_end_run()


func _saw_all() -> void:
	_born.clear()
	for i in range(ice.holes.size()):
		_born[ice.holes[i]["id"]] = -0.2 * i


# --- Touch -------------------------------------------------------------------------------------------

func _pointer(at: Vector2, finger: int, down: bool) -> void:
	var here := Vector2(at.x, at.y + _up)
	if down and _finger < 0:
		var slot := clampi(floori((here.x - 15.0) / 50.0), 0, IceHoles.TRAY - 1)
		if here.y < SLED_ROW or here.x < 0.0 or here.x > ART_WIDTH or ice.finished or ice.tray[slot] == IceHoles.EMPTY:
			return
		_finger = finger
		_slot = slot
		_held_at = here
		_held = 0.0
		_back = {}
		AudioManager.play_pop(1.1)
	elif not down and finger == _finger:
		_held_at = here
		_drop()


func _pointer_moved(at: Vector2, finger: int) -> void:
	if finger == _finger:
		_held_at = Vector2(at.x, at.y + _up)


func _let_go() -> void:
	_finger = -1
	_slot = -1


## The how-to card or the leaderboards opened while a block was held: it goes back.
func open_tutorial() -> void:
	_let_go()
	super()


## The top left of the block in the player's hand.
func _held_corner() -> Vector2:
	var box := _box_of(ice.tray[_slot]) * CELL
	return _held_at - Vector2(box.x * 0.5, box.y + LIFT)


## The place a block at `corner` drops into, (-1, -1) when there's none close by.
func _place_for(shape: int, corner: Vector2) -> Vector2i:
	var best := Vector2i(-1, -1)
	var least := SNAP
	for at in IceHoles.spots(ice.water(), shape):
		var off := corner.distance_to(Vector2(GRID + at * CELL))
		if off < least:
			least = off
			best = at
	return best


func _drop() -> void:
	var slot := _slot
	var shape := ice.tray[slot]
	var corner := _held_corner()
	var at := _place_for(shape, corner)
	_let_go()
	if at.x < 0:
		_back = {"slot": slot, "from": corner, "age": 0.0}
		AudioManager.play_pop(0.8)
		return
	_splashes.append({"cells": IceHoles.cells_at(shape, at), "age": 0.0})
	AudioManager.play_splash()
	for e in ice.place(slot, at):
		_show(e)


func _show(e: Dictionary) -> void:
	match e["type"]:
		"close":
			_closing.append({"hole": e["hole"], "age": 0.0, "done": true})
			_cheered = 0.0
			var middle := _middle(e["hole"]["cells"])
			var at := Vector2(clampf(middle.x, 46.0, 134.0), _row(middle.y))
			var many: int = e["chain"]
			_float_text(Loc.t("holes.done") if many < 2 else Loc.t("holes.chain", [many]), at, 46, Color.WHITE if many < 2 else CHAIN_COLOR, 0.9)
			_float_text("+%d" % e["points"], at + Vector2(0, 14), 40, Color.WHITE, 0.9)
			AudioManager.play_merge(mini(2 + many, 8))
			_punch(_bar["back"])
		"lake":
			for hole in e["holes"]:
				_closing.append({"hole": hole, "age": 0.0, "done": false})
			_skated = 0.0
			_float_text(Loc.t("holes.lake"), Vector2(90, _row(106)), 66, CHAIN_COLOR, 2.8)
			_float_text("+%d" % e["points"], Vector2(90, _row(125)), 46, Color.WHITE, 2.8)
			AudioManager.play_wave_clear()
		"open":
			_born[e["hole"]["id"]] = -0.45  # Once the other one is frozen.
		"deal":
			_dealt = -0.15


# --- The screen --------------------------------------------------------------------------------------

func _build_more_hud() -> void:
	_bar = _make_bar(28)


func _place() -> void:
	var below := float(_foot) * PX
	var top := _home_button.position.y
	var back: Panel = _bar["back"]
	var free := top + 148.0
	if _wide:
		back.position = Vector2(size.x - 24.0 - SIDE_W, top + 84.0)
		back.size = Vector2(SIDE_W, 48.0)
		_challenge_label.position.y = top + 140.0
		free = top
	else:
		_score_label.position = Vector2(size.x - 24.0 - 380.0, top - 4.0)
		_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_leaderboard_button.place(top, size.x)  # The score is out of its way here.
		back.position = Vector2(24.0, top + 92.0)
		back.size = Vector2(size.x - 48.0, 48.0)
		if not _challenge.is_empty():
			_challenge_label.position.y = top + 146.0
			free += 36.0
	_zoom = ZOOMS[-1]
	for z in ZOOMS:
		if (size.y - below - free) / z >= FIELD_ROWS - FIRST_ROW:
			_zoom = z
			break
	_up = FIELD_ROWS - floori((size.y - below) / _zoom)


func _left() -> float:
	return roundf((size.x - float(ART_WIDTH) * _zoom) * 0.5)


func _to_art(at: Vector2) -> Vector2:
	return Vector2((at.x - _left()) / _zoom, at.y / _zoom)


func _to_screen(at: Vector2) -> Vector2:
	return Vector2(_left() + at.x * _zoom, at.y * _zoom)


## From a row of the field to the row of the screen it's on.
func _row(field_row: float) -> float:
	return field_row - _up


# --- Painting ----------------------------------------------------------------------------------------

func _paint() -> void:
	# Everything below is in pixels of the field.
	var z := _zoom / PX
	_canvas.draw_set_transform(Vector2(_left(), -_up * _zoom), 0.0, Vector2(z, z))
	_paint_ground()
	if _skated < 0.0:
		for i in range(CAT_X.size()):
			_paint_fisher(i)
	for hole in ice.holes:
		_paint_hole(hole)
	for c in _closing:
		_paint_closing(c)
	for s in _splashes:
		_paint_splash(s)
	if _skated >= 0.0:
		_paint_skaters()
	_paint_snow()
	for slot in range(IceHoles.TRAY):
		_paint_on_sled(slot)
	if not _back.is_empty():
		_paint_going_back()
	if _slot >= 0:
		_paint_held()


func _paint_ground() -> void:
	var span := Vector2(-_left() / _zoom, (size.x - _left()) / _zoom)
	if _up < 0:  # More sky.
		_box(span.x, _up, span.y - span.x, -_up, SKY)
	_paint_field(FIELD, -30.0, 1.0)
	# On both sides the snow goes on, mirrored each time so it has no seam.
	var left := -30.0
	var right := 210.0
	var turn := -1.0
	while left > span.x or right < span.y:
		left -= 240.0
		for x: float in [left, right]:
			_paint_field(SIDE, x, turn)
		right += 240.0
		turn = -turn
	_box(span.x, FIELD_ROWS, span.y - span.x, 40, SNOW)  # By the phone's bottom edge.


func _paint_field(place: Texture2D, x: float, turn: float) -> void:
	_canvas.draw_texture_rect_region(place, Rect2(x * PX, 0, 240 * PX * turn, FIELD_ROWS * PX), Rect2(0, 0, 240, FIELD_ROWS))


func _paint_snow() -> void:
	for i in range(36):
		var y := fposmod(i * 73.7 + _time * (8.0 + i % 5 * 2.2), 330.0) - 30.0
		var x := fposmod(i * 47.3 + 3.0 * sin(_time * 0.9 + i), 240.0) - 30.0
		var big := 2 if i % 6 == 0 else 1
		_box(roundf(x), roundf(y), big, big, Color(1, 1, 1, 0.88))


func _paint_fisher(i: int) -> void:
	var pose := WAIT
	var hop := 1 if sin(_time * 2.6 + i * 1.9) > 0.4 else 0
	if is_over():
		pose = CRY
		hop = 0
	elif _cheered < CHEER_TIME:
		pose = HAPPY
		hop = int(absf(sin((_time + i * 0.2) * 8.0)) * 3.0)
	var x := CAT_X[i] - 8
	_art(FISHERS, 72, 72, pose, i, x, 40 - hop)
	var bite := 1 if sin(_time * 1.7 + i * 2.2) > 0.86 else 0
	var line_x := CAT_X[i] + 47
	var tip: int = 40 - hop + [25, 21, 30][pose]
	_box(line_x, tip, 1, FLOAT_ROW + bite - tip, LINE)
	_box(line_x - 1, FLOAT_ROW - 1 + bite, 3, 2, Color("#EE5A50"))
	_box(line_x - 1, FLOAT_ROW + 1 + bite, 3, 1, Color.WHITE)


## The water of a hole, put together from what's around each corner of the grid.
func _paint_water(cells: Dictionary, alpha: float) -> void:
	var tint := Color(1, 1, 1, alpha)
	var seen := {}
	for c: Vector2i in cells:
		for corner: Vector2i in [c, c + Vector2i(1, 0), c + Vector2i(0, 1), c + Vector2i(1, 1)]:
			if seen.has(corner):
				continue
			seen[corner] = true
			var at := GRID + corner * CELL - Vector2i(10, 10)
			_art(WATER, CELL, CELL, _around(cells, corner), corner.y % 3 * 3 + corner.x % 3, at.x, at.y, tint)


## Which of the four cells around a corner of the grid are open: the column of ice_water.png.
static func _around(cells: Dictionary, corner: Vector2i) -> int:
	return int(cells.has(corner - Vector2i(1, 1))) + 2 * int(cells.has(corner - Vector2i(0, 1))) + 4 * int(cells.has(corner - Vector2i(1, 0))) + 8 * int(cells.has(corner))


func _paint_block(shape: int, x: float, y: float, frozen := false, tint := Color.WHITE) -> void:
	_art(BLOCKS, 84, 66, shape, int(frozen), x - 1.0, y - 1.0, tint)


## The blocks that lie in a hole, the far ones first; frozen is how far they've turned to plain ice.
func _paint_laid(hole: Dictionary, frozen: float, alpha: float) -> void:
	var list: Array = hole["blocks"].duplicate()
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["at"].y < b["at"].y)
	for b: Dictionary in list:
		var at := GRID + (b["at"] as Vector2i) * CELL
		if frozen < 1.0:
			_paint_block(b["shape"], at.x, at.y, false, Color(1, 1, 1, alpha))
		if frozen > 0.0:
			_paint_block(b["shape"], at.x, at.y, true, Color(1, 1, 1, alpha * frozen))


func _paint_hole(hole: Dictionary) -> void:
	var age: float = _born.get(hole["id"], 9.0)
	if age < 0.0:
		return
	if age < CRACK_TIME:
		_paint_crack(hole["cells"], age / CRACK_TIME)
		return
	_paint_water(hole["cells"], minf((age - CRACK_TIME) / 0.16, 1.0))
	_paint_laid(hole, 0.0, 1.0)
	if age < OPEN_TIME:
		_paint_chips(hole["cells"], age - CRACK_TIME)
	else:
		_paint_fish(hole)


## A crack runs round the hole before the ice pops out.
func _paint_crack(cells: Dictionary, k: float) -> void:
	var edges: Array[Rect2] = []
	for c: Vector2i in cells:
		var at := Vector2(GRID + c * CELL)
		for side in IceHoles.SIDES:
			if not cells.has(c + side):
				var from := at + Vector2(maxi(side.x, 0), maxi(side.y, 0)) * CELL
				edges.append(Rect2(from, Vector2(1, CELL) if side.x != 0 else Vector2(CELL, 1)))
	var middle := _middle(cells)
	edges.sort_custom(func(a: Rect2, b: Rect2) -> bool: return (a.get_center() - middle).angle() < (b.get_center() - middle).angle())
	for i in range(int(edges.size() * k)):
		var e := edges[i]
		_box(e.position.x + 1, e.position.y + 1, e.size.x, e.size.y, Color.WHITE)
		_box(e.position.x, e.position.y, e.size.x, e.size.y, CRACK)


func _paint_chips(cells: Dictionary, age: float) -> void:
	var list := cells.keys()
	for i in range(18):
		var c: Vector2i = list[i % list.size()]
		var turn := i * 2.4
		var fast := 15.0 + (i * 7) % 27
		var at := Vector2(GRID + c * CELL) + Vector2(10, 10) + Vector2(cos(turn), sin(turn)) * fast * age + Vector2(0, -26.0 * age + 90.0 * age * age)
		var big := 2 + i % 2
		_box(roundf(at.x), roundf(at.y), big, big, Color(1, 1, 1, clampf(1.0 - age / (OPEN_TIME - CRACK_TIME), 0.0, 1.0)))


## A fish swims where two free cells lie side by side, and the water glitters.
func _paint_fish(hole: Dictionary) -> void:
	var left: Dictionary = hole["left"]
	var pairs: Array[Vector2i] = []
	for c: Vector2i in hole["cells"]:
		if left.has(c) and left.has(c + Vector2i(1, 0)):
			pairs.append(c)
		var k := fposmod(_time * 0.45 + c.x * 0.31 + c.y * 0.57, 1.0)
		if k < 0.5 and left.has(c) and (c.x * 3 + c.y * 5) % 4 == 0:
			var at := GRID + c * CELL + Vector2i(6 + (c.x * 7 + c.y * 3) % 8, 12)
			var half := roundi(k * 6.0)
			_box(at.x - half, roundf(at.y - k * 5.0), half * 2 + 1, 1, Color(0.55, 0.81, 0.91, 0.8 * (1.0 - k * 2.0)))
	if pairs.is_empty():
		return
	var where := pairs[pairs.size() / 2]
	var swim := fposmod(_time * 0.32 + where.x * 0.37 + where.y * 0.21, 2.0)
	var back := swim >= 1.0
	var along := 2.0 - swim if back else swim
	var place := Vector2(GRID + where * CELL) + Vector2(2.0 + 19.0 * along, 8.0 + 1.5 * sin(_time * 2.0 + where.x))
	var from := Rect2(36 * (int(_time * 6.0) % 2), 0, 17, 9)
	_canvas.draw_texture_rect_region(BITS, Rect2(place.round() * PX, Vector2(-17 if back else 17, 9) * PX), from)


## A full hole: the fruit freezes over, then it's lake again. The rest of a finished lake just freezes.
func _paint_closing(c: Dictionary) -> void:
	var hole: Dictionary = c["hole"]
	var age: float = c["age"]
	if not c["done"]:
		if float(_born.get(hole["id"], 9.0)) >= CRACK_TIME:
			_paint_water(hole["cells"], 1.0 - age / MELT_TIME)
			_paint_laid(hole, 0.0, 1.0 - age / MELT_TIME)
		return
	var alpha := 1.0 - clampf((age - 0.62) / 0.45, 0.0, 1.0)
	_paint_water(hole["cells"], alpha)
	_paint_laid(hole, clampf((age - 0.08) / (FREEZE_TIME - 0.08), 0.0, 1.0), alpha)
	var list: Array = hole["cells"].keys()
	for i in range(list.size() * 3):
		var k := age - fposmod(i * 0.618, 1.0) * 0.75
		if k <= 0.0 or k >= 0.3:
			continue
		var at: Vector2i = GRID + (list[i % list.size()] as Vector2i) * CELL + Vector2i(2 + i * 7 % 16, 2 + i * 11 % 16)
		var arm := 2 if k > 0.08 and k < 0.2 else 1
		_box(at.x - arm, at.y, arm * 2 + 1, 1, Color.WHITE)
		_box(at.x, at.y - arm, 1, arm * 2 + 1, Color.WHITE)


func _paint_splash(s: Dictionary) -> void:
	var age: float = s["age"]
	var i := 0
	for c: Vector2i in s["cells"]:
		for j in range(3):
			i += 1
			var turn := i * 2.4
			var at := Vector2(GRID + c * CELL) + Vector2(10, 10) + Vector2(cos(turn) * (9.0 + 26.0 * age), sin(turn) * (9.0 + 20.0 * age) - 12.0 * age)
			_box(roundf(at.x), roundf(at.y), 2, 2, Color(DROP, 1.0 - age / SPLASH_TIME))


func _skater_at(i: int, age: float) -> Vector2:
	var a := age * 1.75 + i * TAU / 3.0
	return Vector2(90.0 + 56.0 * sin(a), 226.0 + 33.0 * sin(2.0 * a))


## The lake is closed: the cats leave their rods and skate.
func _paint_skaters() -> void:
	var out := minf(_skated / 0.5, 1.0)
	var age := maxf(_skated - 0.5, 0.0)
	var cats: Array[Dictionary] = []
	for i in range(CAT_X.size()):
		var at := _skater_at(i, age)
		if out < 1.0:
			at = Vector2(CAT_X[i] + 22, 102).lerp(at, smoothstep(0.0, 1.0, out)) - Vector2(0, 14.0 * sin(PI * out))
		for j in range(26):
			var then := age - j * 0.035
			if then > 0.0:
				var mark := _skater_at(i, then)
				_box(roundf(mark.x) + (-3 if j % 2 == 0 else 3), roundf(mark.y) + 1, 1, 1, Color(1, 1, 1, 0.9 - j * 0.03))
		cats.append({"look": i, "at": at, "left": cos(age * 1.75 + i * TAU / 3.0) < 0.0})
	cats.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["at"].y < b["at"].y)
	for c in cats:
		var at: Vector2 = (c["at"] as Vector2).round()
		for half: Vector2i in [Vector2i(9, -2), Vector2i(13, -1), Vector2i(14, 0), Vector2i(13, 1), Vector2i(9, 2)]:
			_box(at.x - half.x, at.y + half.y, half.x * 2, 1, Color(0.27, 0.47, 0.7, 0.3))
		var turn := -1.0 if c["left"] else 1.0
		var x := at.x - (25.0 if c["left"] else 23.0)
		_canvas.draw_texture_rect_region(FISHERS, Rect2(Vector2(x, at.y - 68.0) * PX, Vector2(48.0 * turn, 72.0) * PX), Rect2(72 * SKATE, 72 * int(c["look"]), 48, 72))
	for i in range(34):
		var k := _skated - fposmod(i * 0.618, 1.0) * 1.2
		if k > 0.0 and k < 1.9:
			_box(roundf(4.0 + i * 61 % 172 + 8.0 * sin(k * 5.0 + i)), roundf(90.0 + i * 17 % 40 + 58.0 * k), 2, 2, CONFETTI[i % CONFETTI.size()])


# --- The sled ----------------------------------------------------------------------------------------

## How many cells wide and high a block is.
static func _box_of(shape: int) -> Vector2:
	var most := Vector2i.ZERO
	for c: Vector2i in IceHoles.SHAPES[shape]:
		most = most.max(c)
	return Vector2(most + Vector2i.ONE)


## The top left of a block that lies on the sled.
func _sled_corner(slot: int, shape: int, cell: float = SMALL_CELL) -> Vector2:
	return SLOTS[slot] - _box_of(shape) * cell * 0.5


func _paint_on_sled(slot: int) -> void:
	var shape := ice.tray[slot]
	if shape == IceHoles.EMPTY or slot == _slot or _back.get("slot", -1) == slot:
		return
	var k := (_dealt - 0.09 * slot) / DEAL_TIME
	if k <= 0.0:
		return
	var at := _sled_corner(slot, shape).round() - Vector2.ONE
	if k < 1.0:  # It pops up.
		var big := 1.0 + 2.2 * pow(k - 1.0, 3.0) + 1.2 * pow(k - 1.0, 2.0)
		var from := SLOTS[slot] - (SLOTS[slot] - at) * big
		_canvas.draw_texture_rect_region(SMALL, Rect2(from * PX, Vector2(50, 40) * big * PX), Rect2(50 * shape, 0, 50, 40))
		return
	_art(SMALL, 50, 40, shape, 0, at.x + 1, at.y + 2, Color(0.1, 0.05, 0.02, 0.35))
	# A block that fits nowhere right now is dimmed.
	_art(SMALL, 50, 40, shape, 0, at.x, at.y, Color.WHITE if ice.fits(slot) else Color(0.6, 0.6, 0.66))


## A block between the sled and full size: k 0 to 1.
func _paint_grown(shape: int, slot: int, corner: Vector2, k: float) -> void:
	var share := float(SMALL_CELL) / CELL
	var big := lerpf(share, 1.0, k)
	var at := _sled_corner(slot, shape).lerp(corner, k) - Vector2(big, big)
	_canvas.draw_texture_rect_region(BLOCKS, Rect2(at * PX, Vector2(84, 66) * big * PX), Rect2(84 * shape, 0, 84, 66))


func _paint_going_back() -> void:
	var slot: int = _back["slot"]
	_paint_grown(ice.tray[slot], slot, _back["from"], 1.0 - smoothstep(0.0, 1.0, float(_back["age"]) / BACK_TIME))


func _paint_held() -> void:
	var shape := ice.tray[_slot]
	var corner := _held_corner()
	if _held < PICK_TIME:
		_paint_grown(shape, _slot, corner, smoothstep(0.0, 1.0, _held / PICK_TIME))
		return
	var place := _place_for(shape, corner)
	if place.x >= 0:  # Where it will lie.
		var at := GRID + place * CELL
		_paint_block(shape, at.x, at.y, false, Color(1, 1, 1, 0.5))
	_paint_block(shape, corner.x + 3.0, corner.y + 6.0, false, Color(0.03, 0.08, 0.2, 0.25))
	_paint_block(shape, corner.x, corner.y)


## The middle of some cells, in the field.
static func _middle(cells: Dictionary) -> Vector2:
	var sum := Vector2.ZERO
	for c: Vector2i in cells:
		sum += Vector2(c)
	return Vector2(GRID) + (sum / cells.size() + Vector2(0.5, 0.5)) * CELL


# --- How-to card -------------------------------------------------------------------------------------

func _tutorial_rows() -> Array:
	var ground := [FIELD, Rect2(60, 200, 64, 44), Vector2.ZERO]
	var fill := [ground] + _water_pieces([Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)], Vector2(2, 3))
	var block := func(shape: int, frozen: bool, at: Vector2) -> Array: return [BLOCKS, Rect2(84 * shape, 66 * int(frozen), 84, 66), at - Vector2.ONE]
	var small := func(shape: int, at: Vector2) -> Array: return [SMALL, Rect2(50 * shape, 0, 50, 40), at]
	return [
		[_picture(64, 44, fill + [block.call(5, false, Vector2(2, 3)), block.call(0, false, Vector2(42, 12)), [BITS, Rect2(72, 0, 34, 20), Vector2(34, 33)]]), "holes.tut_1"],
		[_picture(64, 44, [ground, block.call(5, true, Vector2(2, 2)), block.call(0, true, Vector2(42, 22)), [FISHERS, Rect2(72 + 6, 18, 32, 40), Vector2(36, -18)]]), "holes.tut_2"],
		[_picture(64, 44, [[FIELD, Rect2(56, 322, 64, 44), Vector2.ZERO], small.call(4, Vector2(7, 6)), small.call(9, Vector2(2, 23)), small.call(3, Vector2(38, 23))]), "holes.tut_3"],
	]


## The water of a hole for the how-to card, its first cell at `at`.
func _water_pieces(cells: Array, at: Vector2) -> Array:
	var open := {}
	for c: Vector2i in cells:
		open[c] = true
	var out := []
	for y in range(4):
		for x in range(5):
			var around := _around(open, Vector2i(x, y))
			if around > 0:
				out.append([WATER, Rect2(around * CELL, (y % 3 * 3 + x % 3) * CELL, CELL, CELL), at + Vector2(x, y) * CELL - Vector2(10, 10)])
	return out
