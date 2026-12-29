extends FestivalGame

## Pyramid Tiles, a mini-game of the Desert Cat Empire (rules in PyramidTiles). A tap on a free tile sends
## it into the tray three cats carry on their heads; three of the same disappear.
## Art: tools/desert_art/pyramid.py, whose header lists every sheet.

const BACK := preload("res://assets/desert/pyramid_back.png")
const STONE := preload("res://assets/desert/pyramid_stone.png")
const TILES := preload("res://assets/desert/pyramid_tiles.png")
const TRAY := preload("res://assets/desert/pyramid_tray.png")
const CARRIERS := preload("res://assets/desert/pyramid_cats.png")
const CHEST := preload("res://assets/desert/pyramid_chest.png")
const CLOUDS := preload("res://assets/desert/pyramid_clouds.png")
const WALKERS := preload("res://assets/merge/cat_headwear.png")

## Rows of pyramid_back.png, how wide it is, and where the middle of the screen starts in it.
const ROWS := 400
const BACK_WIDTH := 560
const BACK_LEFT := 190
const SKY := Color("#58B6EC")
const SAND := Color("#F4D594")
const FIRST_ROW := 104  # What has to be on the screen: from the tip of the pyramid
const LAST_ROW := 384  # to under the cats' feet.
const ZOOMS: Array[float] = [PX, 10.0 / 3.0, 3.0, 8.0 / 3.0, 7.0 / 3.0, 2.0]
const FOOT := Vector2(90, 267)  # The middle of the bottom row of tiles.
const STONE_AT := Vector2(3, 106)
const TRAY_AT := Vector2(1, 306)
const SLOT_AT := Vector2(6, 309)
const SLOT := 24.0
const CATS_AT: Array[Vector2] = [Vector2(7, 327), Vector2(66, 330), Vector2(125, 326)]

const FREE := 0
const HELD := 1
const STUCK := 2
const LOST := 3
const FLY_TIME := 0.32
const HOP_TIME := 0.12
const POP_WAIT := 0.12  # Three of the same show themselves for a moment,
const POP_TIME := 0.2  # hop up and are gone.
const LIGHT_TIME := 0.14  # A tile that's no longer stuck lights up.
const SHAKE_TIME := 0.28
const RAIN_TIME := 1.1  # A new pyramid's tiles come down in this time,
const FALL_TIME := 0.2  # each of them in this.
const CLEAR_TIME := 2.6  # To look at the treasure.
const LOST_TIME := 0.45
const SPARKS: Array[Color] = [Color("#FFD84A"), Color.WHITE, Color("#3CCFBE")]
const CONFETTI: Array[Color] = [Color("#FF6FA5"), Color("#FFD84A"), Color("#3CCFBE"), Color("#5088F4"), Color.WHITE]
const BAR_COLOR := Color("#F7B733")
const GOLD_TEXT := Color("#FFE26E")
const SHADE := Color(0.36, 0.2, 0.16, 0.28)

var pyramid := PyramidTiles.new()
var _zoom := PX
var _up := 0  # The row of pyramid_back.png at the top of the screen, less than 0 when there's room above it.
var _bar: Dictionary
## The tiles on their way to the tray and in it, from left to right: {"id", "kind", "from", "x", "age",
## "landed" (seconds since, less than 0 on the way), "group" (0, or the match it goes with), "pop"}.
var _row_tiles: Array[Dictionary] = []
var _groups := 0
var _light := {}  # Tile id -> how dark it still is, 1 to 0.
var _shaken := -1  # The stuck tile that was tapped.
var _since_shake := 9.0
var _taps: Array[Dictionary] = []  # {"at", "age"}
var _bursts: Array[Dictionary] = []  # {"at", "age"}
var _since_deal := 9.0
var _since_clear := -1.0  # Less than 0 while there's no treasure to see.
var _since_match := 9.0
var _since_land := 9.0
var _since_full := 0.0


func _mode() -> int:
	return GameMode.Mode.PYRAMID


func current_score() -> int:
	return pyramid.score


func _over_key() -> String:
	return "pyramid.over"


func _over_lines() -> Array[String]:
	return [Loc.t("pyramid.level", [pyramid.number]), Loc.t("pyramid.matches", [pyramid.matches])]


func _new_run(seed_value: int) -> void:
	pyramid = PyramidTiles.new(seed_value)
	_row_tiles.clear()
	_light.clear()
	_taps.clear()
	_bursts.clear()
	_shaken = -1
	_since_deal = 0.0
	_since_clear = -1.0
	_since_match = 9.0
	_since_land = 9.0
	_since_full = 0.0


func _announce() -> void:
	_float_text(Loc.t("pyramid.level", [pyramid.number]), Vector2(90, _row(196)), 64, GOLD_TEXT, 1.0)


func _process(delta: float) -> void:
	super(delta)
	var left := pyramid.tiles.size()
	(_bar["text"] as Label).text = "%s   %s" % [Loc.t("pyramid.level", [pyramid.number]), Loc.t("pyramid.left", [left])]
	_set_bar(_bar, 1.0 - float(left) / pyramid.total, BAR_COLOR)


func _play(delta: float) -> void:
	clock += delta
	_since_shake += delta
	_since_match += delta
	_since_land += delta
	if _since_deal < 9.0:
		_since_deal += delta
	for list: Array in [_taps, _bursts]:
		for e: Dictionary in list:
			e["age"] += delta
	_taps = _taps.filter(func(e: Dictionary) -> bool: return e["age"] < 0.28)
	_bursts = _bursts.filter(func(e: Dictionary) -> bool: return e["age"] < 0.6)
	for id: int in _light.keys():
		_light[id] -= delta / LIGHT_TIME
		if _light[id] <= 0.0:
			_light.erase(id)
	_move_tray(delta)
	if _since_clear >= 0.0:
		_since_clear += delta
		if _since_clear >= CLEAR_TIME:
			_since_clear = -1.0
			_since_deal = 0.0
			pyramid.next_pyramid()
			AudioManager.play_whoosh()
			_announce()
	elif _row_tiles.is_empty() and pyramid.is_cleared():
		_since_clear = 0.0
		AudioManager.play_unlock()
		_float_text(Loc.t("pyramid.cleared"), Vector2(90, _row(166)), 76, GOLD_TEXT, 1.7)
		_float_text("+%d" % PyramidTiles.CLEAR_POINTS, Vector2(90, _row(190)), 56, Color.WHITE, 1.7)
	elif pyramid.is_over() and not _row_tiles.any(func(t: Dictionary) -> bool: return t["landed"] < 0.0):
		_since_full += delta
		if _since_full >= LOST_TIME:
			_end_run()


func _move_tray(delta: float) -> void:
	for i in range(_row_tiles.size()):
		var t := _row_tiles[i]
		var goal := SLOT_AT.x + mini(i, PyramidTiles.TRAY - 1) * SLOT
		t["age"] += delta
		if t["landed"] >= 0.0:
			t["landed"] += delta
			t["x"] = lerpf(t["x"], goal, minf(delta * 16.0, 1.0))
		elif t["age"] >= FLY_TIME:
			t["landed"] = 0.0
			t["x"] = goal
			_since_land = 0.0
			AudioManager.play_drop()
	for g in range(1, _groups + 1):
		var three := _row_tiles.filter(func(t: Dictionary) -> bool: return t["group"] == g)
		if three.is_empty() or three.any(func(t: Dictionary) -> bool: return t["landed"] < 0.0):
			continue
		if three[0]["pop"] < -1.0:
			for t: Dictionary in three:
				t["pop"] = -POP_WAIT
			continue
		var before: float = three[0]["pop"]
		for t: Dictionary in three:
			t["pop"] += delta
		if before < POP_TIME and three[0]["pop"] >= POP_TIME:
			var at := Vector2(three[1]["x"] + 12.0, SLOT_AT.y + 8.0)
			_bursts.append({"at": at, "age": 0.0})
			_since_match = 0.0
			AudioManager.play_merge(mini(2 + pyramid.matches % 6, 8))
			_float_text("+%d" % PyramidTiles.MATCH_POINTS, Vector2(at.x, _row(SLOT_AT.y - 8.0)), 46, GOLD_TEXT, 0.6)
			_row_tiles = _row_tiles.filter(func(t: Dictionary) -> bool: return t["group"] != g)


# --- Touch -------------------------------------------------------------------------------------------

func _pointer(at: Vector2, _finger: int, down: bool) -> void:
	if not down or _is_raining():
		return
	var place := at + Vector2(0, _up)
	var id := tile_at(place)
	if id < 0:
		return
	var tile := pyramid.tiles[pyramid.index_of(id)]
	var from: Vector2 = FOOT + Vector2(tile["at"])
	var taken := pyramid.take(id)
	if taken.is_empty():
		if not pyramid.is_over():
			_shaken = id
			_since_shake = 0.0
			AudioManager.play_pop(0.6)
		return
	AudioManager.play_pop(1.1)
	_taps.append({"at": from + Vector2(12, 12), "age": 0.0})
	for freed: int in taken["freed"]:
		_light[freed] = 1.0
	var kind: int = taken["kind"]
	var index := _row_tiles.size()
	for i in range(_row_tiles.size()):
		if _row_tiles[i]["kind"] == kind and _row_tiles[i]["group"] == 0:
			index = i + 1
	_row_tiles.insert(index, {"id": id, "kind": kind, "from": from, "x": from.x, "age": 0.0, "landed": -1.0, "group": 0, "pop": -9.0})
	if not (taken["matched"] as Array).is_empty():
		_groups += 1
		for t in _row_tiles:
			if (taken["matched"] as Array).has(t["id"]):
				t["group"] = _groups


## The tile on top at a place of the field, -1 for none.
func tile_at(place: Vector2) -> int:
	for i in range(pyramid.tiles.size() - 1, -1, -1):
		var at: Vector2 = FOOT + Vector2(pyramid.tiles[i]["at"])
		if Rect2(at, Vector2(PyramidTiles.TILE) + Vector2(0, PyramidTiles.FRONT)).has_point(place):
			return pyramid.tiles[i]["id"]
	return -1


func _is_raining() -> bool:
	return _since_deal < RAIN_TIME + FALL_TIME


# --- The screen --------------------------------------------------------------------------------------

func _build_more_hud() -> void:
	_bar = _make_bar(30)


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
		if (size.y - below - free) / z >= LAST_ROW - FIRST_ROW:
			_zoom = z
			break
	# On a tall screen some sand stays free below the cats, and the rest goes to the sky.
	var spare := (size.y - below - free) / _zoom - (LAST_ROW - FIRST_ROW)
	_up = LAST_ROW - floori((size.y - below) / _zoom) + mini(floori(spare * 0.4), 30)


func _left() -> float:
	return roundf((size.x - float(ART_WIDTH) * _zoom) * 0.5)


func _to_art(at: Vector2) -> Vector2:
	return Vector2((at.x - _left()) / _zoom, at.y / _zoom)


func _to_screen(at: Vector2) -> Vector2:
	return Vector2(_left() + at.x * _zoom, at.y * _zoom)


## A row of the picture as a row of the screen.
func _row(picture_row: float) -> float:
	return picture_row - _up


# --- Painting ----------------------------------------------------------------------------------------

func _paint() -> void:
	# Everything below is in pixels of the picture.
	_canvas.draw_set_transform(Vector2(_left(), float(-_up) * _zoom), 0.0, Vector2.ONE * _zoom / PX)
	_paint_desert()
	_paint_stone()
	_paint_tiles()
	_paint_carriers()
	_paint_row()
	for e in _taps:
		_canvas.draw_arc((e["at"] as Vector2) * PX, (7.0 + 46.0 * float(e["age"])) * PX, 0.0, TAU, 32, Color(1, 1, 1, 1.0 - float(e["age"]) * 3.0), 5.0)
	for e in _bursts:
		_paint_burst(e["at"], e["age"])
	if _since_clear >= 0.0:
		_paint_confetti()


func _paint_desert() -> void:
	var from := -_left() / _zoom
	var to := (size.x - _left()) / _zoom
	if _up < 0:  # More sky.
		_box(from, _up, to - from, -_up, SKY)
	var left := float(-BACK_LEFT)
	var right := left + BACK_WIDTH
	var turn := 1.0
	_canvas.draw_texture_rect(BACK, Rect2(left * PX, 0, BACK_WIDTH * PX, ROWS * PX), false)
	# On very wide screens the desert goes on, mirrored so it has no seam.
	while left > from or right < to:
		turn = -turn
		left -= BACK_WIDTH
		_canvas.draw_texture_rect_region(BACK, Rect2(left * PX, 0, BACK_WIDTH * PX * turn, ROWS * PX), Rect2(0, 0, BACK_WIDTH, ROWS))
		_canvas.draw_texture_rect_region(BACK, Rect2(right * PX, 0, BACK_WIDTH * PX * turn, ROWS * PX), Rect2(0, 0, BACK_WIDTH, ROWS))
		right += BACK_WIDTH
	var below := _up + size.y / _zoom - ROWS
	if below > 0.0:
		_box(from, ROWS, to - from, below, SAND)
	var span := to - from + 60.0
	for i in range(4):
		_art(CLOUDS, 46, 20, i % 2, 0, from - 50.0 + fposmod(i * span * 0.27 + _time * (2.2 + i % 3 * 0.6), span), 44 + (i * 17) % 34)
	for i in range(2):  # Two cats out for a walk.
		var x := from - 40.0 + fposmod(_time * 8.0 + 30.0 - i * 24.0, span + 20.0)
		_art(WALKERS, 24, 26, int(_time * 7.0 + i) % 4, 60 if i == 0 else 32, x, 118.0 + 2.0 * sin(x * 0.035) + i)


func _paint_stone() -> void:
	_paint_oval(Vector2(90, 298), 90 if PyramidTiles.stone_rows(pyramid.number) == 7 else 66, 5)
	var open := 1 if _since_clear > 0.1 else 0
	_art(STONE, 175, 192, (2 if PyramidTiles.stone_rows(pyramid.number) == 7 else 0) + open, 0, STONE_AT.x, STONE_AT.y)
	if open == 0:
		return
	var grow := minf((_since_clear - 0.1) / 0.3, 1.0)
	grow = 1.0 + 2.2 * pow(grow - 1.0, 3.0) + 1.2 * pow(grow - 1.0, 2.0)
	for i in range(3):
		_paint_oval(Vector2(90, 258), int((30 - i * 7) * minf(grow, 1.0)), int((26 - i * 6) * minf(grow, 1.0)), Color(1.0, 0.84, 0.29, 0.22))
	var tall := roundf(46.0 * grow)
	_canvas.draw_texture_rect(CHEST, Rect2(62 * PX, (285.0 - tall) * PX, 56 * PX, tall * PX), false)
	for i in range(8):
		var k := fposmod(_time * 0.9 + i * 0.37, 1.0)
		var reach := roundf(3.0 * sin(k * PI))
		var at := Vector2(61 + (i * 23) % 58, 236 + (i * 17) % 44)
		if reach > 0.0:
			_box(at.x - reach, at.y, reach * 2.0 + 1.0, 1, Color.WHITE)
			_box(at.x, at.y - reach, 1, reach * 2.0 + 1.0, Color.WHITE)


func _paint_tiles() -> void:
	var layers: float = (PyramidTiles.pyramid(pyramid.number)["layers"] as Array).size()
	for tile in pyramid.tiles:
		var at: Vector2 = FOOT + Vector2(tile["at"])
		if _is_raining():
			var place: Vector2i = tile["at"]
			var late := (float(tile["layer"]) + clampf((place.y + 170.0) / 200.0 + (place.x + 90.0) / 900.0, 0.0, 1.0)) / layers
			var fell := (_since_deal - late * RAIN_TIME) / FALL_TIME
			if fell <= 0.0:
				continue
			at.y -= roundf(150.0 * (1.0 - minf(fell, 1.0)))
		else:
			_box(at.x + 3, at.y + 31, 24, 4, SHADE)
		if tile["id"] == _shaken and _since_shake < SHAKE_TIME:
			at.x += roundf(sin(_since_shake * 50.0) * 2.0)
		_paint_tile(tile["kind"], FREE if tile["free"] else STUCK, at.x, at.y)
		if _light.has(tile["id"]):
			_paint_tile(tile["kind"], STUCK, at.x, at.y, _light[tile["id"]])


func _paint_tile(kind: int, look: int, x: float, y: float, alpha: float = 1.0) -> void:
	_art(TILES, 25, 31, kind, look, x, y, Color(1, 1, 1, alpha))


## How far the tray is off its place: it dips when a tile lands, and trembles when it's nearly full.
func _tray_shift() -> Vector2:
	if _since_clear >= 0.0:
		return Vector2(0, -roundf(absf(sin(_since_clear * 8.0)) * 5.0))
	var tight := pyramid.tray.size() >= PyramidTiles.TRAY - 1
	return Vector2(roundf(sin(_time * 40.0)) if tight else 0.0, 2.0 if _since_land < 0.09 else 0.0)


func _paint_carriers() -> void:
	var shift := _tray_shift()
	for i in range(3):
		var at := CATS_AT[i]
		_paint_oval(at + Vector2(24, 54), 14, 3)
		var look := int(_time * 2.2 + i * 0.4) % 2
		if pyramid.is_over():
			look = 3
		elif _since_match < 0.7 or _since_clear >= 0.0:
			look = 2
		_art(CARRIERS, 48, 56, look, i, at.x, at.y + shift.y)
	var alarm := pyramid.is_over() or (pyramid.tray.size() >= PyramidTiles.TRAY - 1 and int(_time * 5.0) % 2 == 0)
	_art(TRAY, 178, 42, 1 if alarm else 0, 0, TRAY_AT.x + shift.x, TRAY_AT.y + shift.y)


func _paint_row() -> void:
	var shift := _tray_shift()
	for t in _row_tiles:
		if t["landed"] < 0.0:
			continue
		var y := SLOT_AT.y + shift.y
		var pop: float = t["pop"]
		if pop >= 0.0:
			var part := pop / POP_TIME
			if part < 0.5:
				_paint_tile(t["kind"], HELD, t["x"], y - roundf(part * 12.0))
			else:
				var part_left := 0.8 * (2.0 - part * 2.0)
				var box := (Vector2(25, 31) * part_left).round()
				_box(roundf(t["x"] + 12.5 - box.x * 0.5), roundf(y + 9.0 - box.y * 0.5), box.x, box.y, Color.WHITE)
			continue
		if t["landed"] < HOP_TIME:
			y -= roundf(3.0 * sin(PI * float(t["landed"]) / HOP_TIME))
		_paint_tile(t["kind"], LOST if pyramid.is_over() else (HELD if pop > -1.0 else FREE), t["x"] + shift.x, y)
	for i in range(_row_tiles.size()):
		var t := _row_tiles[i]
		if t["landed"] >= 0.0:
			continue
		var part := minf(float(t["age"]) / FLY_TIME, 1.0)
		var goal := Vector2(SLOT_AT.x + mini(i, PyramidTiles.TRAY - 1) * SLOT, SLOT_AT.y)
		var at := (t["from"] as Vector2).lerp(goal, smoothstep(0.0, 1.0, part)) - Vector2(0, 22.0 * sin(PI * part))
		_paint_oval(at + Vector2(13, 35.0 + 14.0 * sin(PI * part)), 11, 4)
		_paint_tile(t["kind"], HELD, at.x, at.y)


func _paint_oval(at: Vector2, half: int, rows: int, color := SHADE) -> void:
	for line in range(-rows, rows + 1):
		var w := roundf(half * sqrt(1.0 - pow(line / (rows + 0.5), 2.0)))
		_box(roundf(at.x) - w, roundf(at.y) + line, w * 2.0, 1, color)


func _paint_burst(at: Vector2, age: float) -> void:
	for n in range(26):
		var way := Vector2.from_angle(n * 2.4) * (25.0 + (n * 13) % 60) * age
		var big := 3.0 if n % 3 > 0 and age < 0.3 else 2.0
		_box(roundf(at.x + (n * 7) % 52 - 26.0 + way.x), roundf(at.y + way.y - 40.0 * age + 170.0 * age * age), big, big, SPARKS[n % SPARKS.size()])


func _paint_confetti() -> void:
	for n in range(64):
		var age := _since_clear - (n * 0.37 - floorf(n * 0.37)) * 0.7
		if age > 0.0:
			_box(roundf(4.0 + (n * 53) % 172 + 9.0 * sin(age * 5.0 + n)), roundf(maxf(_up, 0) + 20.0 + (n * 29) % 90 + 75.0 * age), 3, 3, Color(CONFETTI[n % CONFETTI.size()], clampf((CLEAR_TIME - _since_clear) * 3.0, 0.0, 1.0)))


# --- How-to card -------------------------------------------------------------------------------------

func _tutorial_rows() -> Array:
	var ground := [BACK, Rect2(250, 200, 64, 48), Vector2.ZERO]
	var tile := func(kind: int, look: int, x: int, y: int) -> Array: return [TILES, Rect2(kind * 25, look * 31, 25, 31), Vector2(x, y)]
	var tray := [TRAY, Rect2(0, 0, 80, 42), Vector2(-3, 4)]
	return [
		[_picture(64, 48, [ground, tile.call(1, STUCK, 7, 13), tile.call(5, STUCK, 31, 13), tile.call(0, HELD, 19, 1)]), "pyramid.tut_1"],
		[_picture(64, 48, [tray, tile.call(3, HELD, 1, 5), tile.call(3, HELD, 25, 5), tile.call(3, HELD, 49, 5)]), "pyramid.tut_2"],
		[_picture(64, 48, [tray, tile.call(2, LOST, 1, 7), tile.call(6, LOST, 25, 7), tile.call(4, LOST, 49, 7)]), "pyramid.tut_3"],
	]
