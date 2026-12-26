extends FestivalGame

## Whack-a-Rat, the Cat Harvest Market's whack-a-mole (rules in RatWhack). A tap on a burrow makes the cat
## at the bottom throw a fruit at it. Rats are worth points, the cats with a flower cost time.
## Art: tools/generate_rat_whack_assets.gd and tools/generate_harvest_games_assets.gd, whose headers list
## every sheet.

const FIELD := preload("res://assets/harvest/burrow_field.png")
const BURROW := preload("res://assets/harvest/burrow.png")
const CATS_UP := preload("res://assets/harvest/burrow_cats.png")
const BURST := preload("res://assets/harvest/fruit_burst.png")
const GUARDS := preload("res://assets/harvest/guards.png")
const RATS := preload("res://assets/harvest/rats.png")
const KING := preload("res://assets/harvest/king.png")
const POT := preload("res://assets/harvest/pot.png")
const MARKET_FX := preload("res://assets/harvest/market_fx.png")
const FRUITS := preload("res://assets/harvest/fruits.png")
const CRATE := preload("res://assets/harvest/crate.png")

## Rows of burrow_field.png, and places on it: 0 to 180 across the middle of the screen.
const FIELD_ROWS := 400
const HOLE_X: Array[int] = [34, 90, 146]
const HOLE_Y := 150
const HOLE_STEP := 46
const HOLE_HALF := Vector2(19, 7)
const BOX_X: Array[int] = [6, 40, 108, 142]
const BOX_Y := 342
const CAT_FEET := Vector2(90, 371)
const PAW := Vector2(101, 356)
## What has to be on the screen under the ad: the buttons and everything from the fence down.
const ROWS_NEEDED := 344
const ZOOM_SMALL := 3.0  # For short screens and wide ones, where that doesn't fit at PX.

const RAT_ROWS := {RatWhack.STREET: 0, RatWhack.RUNNER: 1, RatWhack.POT: 2}
const NO_POT_ROW := 3
const FX_PUFF := 3
const FX_STAR := 4
## The row of fruit_burst.png for each fruit of fruits.png.
const BURST_ROWS: Array[int] = [0, 1, 2, 3, 1, 0, 0, 4, 3, 5]
const FX_TIME := 0.36
const HURT_TIME := 0.25
const LEAP_TIME := 0.3  # A beaten rat jumps out of the burrow...
const FALL_TIME := 1.1  # ...and is gone after this.
const HURRY := 10.0  # The last seconds.
const SHADOW := Color("#7A9638")
const BAR_COLOR := Color("#FFD04A")

var whack := RatWhack.new()
var _zoom := PX
var _up := 0  # The row of burrow_field.png at the top of the screen, less than 0 when there's room above it.
var _fxs: Array[Dictionary] = []  # {"sheet", "row", "at", "age", "life"}, or with "pot" instead of a sheet
var _fallen: Array[Dictionary] = []  # Beaten rats: {"kind", "hole", "age"}
var _flying: Array[int] = []  # The fruit of each of whack.throws.
var _fruit := 0  # The one in the cat's paw.
var _thrown := 9.0  # Seconds since the last throw.
var _penalty := 9.0  # And since a cat was hit.
var _bar: Dictionary


func _mode() -> int:
	return GameMode.Mode.WHACK


func current_score() -> int:
	return whack.score


func _over_key() -> String:
	return "whack.over"


func _over_lines() -> Array[String]:
	return [Loc.t("guard.beaten", [UITheme.format_number(whack.beaten)])]


func _new_run(seed_value: int) -> void:
	whack = RatWhack.new(seed_value)
	_fxs.clear()
	_fallen.clear()
	_flying.clear()
	_thrown = 9.0
	_penalty = 9.0


func _announce() -> void:
	_float_text(Loc.t("rhythm.ready"), Vector2(90, _row(HOLE_Y + 70)), 60, Color.WHITE, 1.2)


func _process(delta: float) -> void:
	super(delta)
	var warn := _penalty < 0.6 or whack.time_left <= HURRY
	(_bar["text"] as Label).text = str(ceili(whack.time_left))
	_set_bar(_bar, whack.time_left / RatWhack.ROUND_TIME, UITheme.DANGER_RED if warn else BAR_COLOR)


func _play(delta: float) -> void:
	clock += delta
	_thrown += delta
	_penalty += delta
	var before := ceili(whack.time_left)
	for e in whack.tick(delta):
		_show(e)
	_move_effects(delta)
	var now := ceili(whack.time_left)
	if now < before and now > 0 and now <= 5:
		AudioManager.play_pop(1.4)
		_punch(_bar["back"])
	if whack.is_over():
		_end_run()


# --- What happened -----------------------------------------------------------------------------------

func _show(e: Dictionary) -> void:
	var at := hole_middle(e["hole"])
	match e["type"]:
		"up":
			if e["kind"] == RatWhack.KING:
				AudioManager.play_wave_clear()
				_float_text(Loc.t("guard.king"), Vector2(90, _row(HOLE_Y - 34)), 48, UITheme.GOLD, 1.2)
			else:
				AudioManager.play_pop(0.7 if e["kind"] != RatWhack.CAT else 1.2)
		"land":
			var fruit: int = _flying.pop_front()
			var who := whack.holes[e["hole"]]
			var high := 24 if e["aimed"] and who.get("kind", RatWhack.KING) == RatWhack.KING else (12 if e["aimed"] else 0)
			_add_fx(BURST, BURST_ROWS[fruit], at - Vector2(0, high))
			AudioManager.play_splat(1.0)
		"pot":
			_fxs.append({"pot": true, "at": at - Vector2(0, 12), "age": 0.0, "life": 0.8})
			AudioManager.play_clang()
		"beaten":
			_fallen.append({"kind": e["kind"], "hole": e["hole"], "age": -0.18})
			_float_text("+%d" % e["points"], at + Vector2(0, _up_shift() - 26.0), 46, UITheme.GOLD, 0.6)
			AudioManager.play_squeak(0.6 if e["kind"] == RatWhack.KING else 1.0)
			if e["kind"] == RatWhack.KING:
				_add_fx(MARKET_FX, FX_STAR, at - Vector2(0, 24))
		"cat":
			_penalty = 0.0
			_float_text(Loc.t("whack.penalty", [int(RatWhack.CAT_PENALTY)]), at + Vector2(0, _up_shift() - 28.0), 44, UITheme.DANGER_RED, 0.8)
			AudioManager.play_heart_loss()
			_punch(_bar["back"])


func _add_fx(sheet: Texture2D, row: int, at: Vector2) -> void:
	_fxs.append({"sheet": sheet, "row": row, "at": at, "age": 0.0, "life": FX_TIME})


func _move_effects(delta: float) -> void:
	for list in [_fxs, _fallen]:
		for thing: Dictionary in list:
			thing["age"] += delta
	_fxs = _fxs.filter(func(f: Dictionary) -> bool: return f["age"] < f["life"])
	for f in _fallen:
		if f["age"] >= FALL_TIME:
			_add_fx(MARKET_FX, FX_PUFF, hole_middle(f["hole"]) + Vector2(0, 8))
	_fallen = _fallen.filter(func(f: Dictionary) -> bool: return f["age"] < FALL_TIME)


# --- Touch -------------------------------------------------------------------------------------------

## Every finger throws, on the way down.
func _pointer(at: Vector2, _finger: int, down: bool) -> void:
	var hole := hole_at(at - Vector2(0, _up_shift())) if down else -1
	if hole < 0:
		return
	whack.throw_at(hole)
	_flying.append(_fruit)
	_fruit = (_fruit + randi_range(1, 9)) % 10  # Another one than the last.
	_thrown = 0.0
	AudioManager.play_throw(1.0)


## The burrow whose part of the field was tapped, -1 for none. A rat stands up out of its hole, so each
## part reaches up further than down.
func hole_at(at: Vector2) -> int:
	var row := floori((at.y - (HOLE_Y - 31)) / HOLE_STEP)
	if row < 0 or row >= RatWhack.ROWS or at.x < -10.0 or at.x >= ART_WIDTH + 10.0:
		return -1
	return row * RatWhack.COLUMNS + clampi(floori((at.x - 6.0) / 56.0), 0, RatWhack.COLUMNS - 1)


func hole_middle(hole: int) -> Vector2:
	return Vector2(HOLE_X[hole % RatWhack.COLUMNS], HOLE_Y + hole / RatWhack.COLUMNS * HOLE_STEP)


# --- The screen --------------------------------------------------------------------------------------

func _build_more_hud() -> void:
	_bar = _make_bar(30)


func _place() -> void:
	var above := float(_inset) * PX
	var below := float(_foot) * PX
	_zoom = PX if (size.y - above - below) / PX >= ROWS_NEEDED and not _wide else ZOOM_SMALL
	_up = FIELD_ROWS - floori((size.y - below) / _zoom)
	var top := _home_button.position.y
	var back: Panel = _bar["back"]
	if _wide:
		back.position = Vector2(size.x - 24.0 - SIDE_W, top + 84.0)
		back.size = Vector2(SIDE_W, 48.0)
		_challenge_label.position.y = top + 140.0
	else:
		_score_label.position = Vector2(size.x - 24.0 - 380.0, top - 4.0)
		_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_leaderboard_button.place(top, size.x)  # The score is out of its way here.
		back.position = Vector2(24.0, top + 92.0)
		back.size = Vector2(size.x - 48.0, 48.0)


func _left() -> float:
	return roundf((size.x - float(ART_WIDTH) * _zoom) * 0.5)


func _to_art(at: Vector2) -> Vector2:
	return Vector2((at.x - _left()) / _zoom, at.y / _zoom)


func _to_screen(at: Vector2) -> Vector2:
	return Vector2(_left() + at.x * _zoom, at.y * _zoom)


## Down from a row of the field to the row of the screen it's on.
func _up_shift() -> float:
	return -float(_up)


func _row(field_row: float) -> float:
	return field_row + _up_shift()


# --- Painting ----------------------------------------------------------------------------------------

func _paint() -> void:
	# Everything below is in pixels of the field.
	_canvas.draw_set_transform(Vector2(_left(), float(-_up) * _zoom), 0.0, Vector2.ONE * _zoom / PX)
	_paint_ground()
	for hole in range(RatWhack.HOLES):
		var at := hole_middle(hole)
		_art(BURROW, 56, 36, 0, 0, at.x - 28, at.y - 14)
		if not whack.holes[hole].is_empty():
			_paint_up(hole)
		for f in _fallen:
			if f["hole"] == hole and f["age"] < 0.0:
				_paint_in_hole(KING if f["kind"] == RatWhack.KING else RATS, _size_of(f["kind"]), 6, _row_of(f["kind"], true), at, 1.0, 2.0)
		_art(BURROW, 56, 36, 1, 0, at.x - 28, at.y - 14)
		for f in _fallen:
			if f["hole"] == hole and f["age"] >= 0.0:
				_paint_fallen(f)
	_paint_boxes()
	_paint_thrower()
	for i in range(whack.throws.size()):
		_paint_flying(whack.throws[i], _flying[i])
	for f in _fxs:
		_paint_fx(f)


func _paint_ground() -> void:
	var span := Vector2(-_left() / _zoom, (size.x - _left()) / _zoom)
	if _up < 0:  # More sky.
		_box(span.x, _up, span.y - span.x, -_up, Color("#6FC0EE"))
	_canvas.draw_texture_rect_region(FIELD, Rect2(-30 * PX, 0, 240 * PX, FIELD_ROWS * PX), Rect2(0, 0, 240, FIELD_ROWS))
	# On both sides the place goes on, mirrored each time so it has no seam.
	var left := -30.0
	var right := 210.0
	var turn := -1.0
	while left > span.x or right < span.y:
		left -= 240.0
		for x: float in [left, right]:
			_canvas.draw_texture_rect_region(FIELD, Rect2(x * PX, 0, 240 * PX * turn, FIELD_ROWS * PX), Rect2(0, 0, 240, FIELD_ROWS))
		right += 240.0
		turn = -turn
	_box(span.x, FIELD_ROWS, span.y - span.x, 40, Color("#6B4028"))  # By the phone's bottom edge.


func _size_of(kind: String) -> Vector2i:
	if kind == RatWhack.KING:
		return Vector2i(64, 72)
	return Vector2i(48, 56) if kind == RatWhack.CAT else Vector2i(40, 48)


func _row_of(kind: String, pot_gone: bool) -> int:
	return NO_POT_ROW if kind == RatWhack.POT and pot_gone else int(RAT_ROWS.get(kind, 0))


func _paint_up(hole: int) -> void:
	var who := whack.holes[hole]
	var kind: String = who["kind"]
	var age := float(who["age"])
	var hurt := float(who["hurt"]) < HURT_TIME
	var at := hole_middle(hole)
	if hurt:
		at.x += 1.0 if int(_time * 15.0) % 2 == 0 else -1.0
	var sheet := RATS
	var row := _row_of(kind, int(who["hits"]) > 0)
	var frame := 6 if hurt else 4 + int(age * 6.0) % 2  # Teasing with both paws.
	if kind == RatWhack.CAT:
		sheet = CATS_UP
		row = who["look"]
		frame = 3 if int(who["hits"]) > 0 else int(age * 5.0) % 2
	elif kind == RatWhack.KING:
		sheet = KING
		row = 0
	elif kind == RatWhack.POT and not hurt and int(who["hits"]) == 0:
		frame = int(age * 4.0) % 4  # Waving its spoon.
	_paint_in_hole(sheet, _size_of(kind), frame, row, at, whack.height(hole), 2.0 if float(who["hurt"]) < 0.12 else 0.0)


## Someone in a burrow, `up` (0 to 1) of the way out. Only what's above the hole or inside it is painted.
func _paint_in_hole(sheet: Texture2D, frame_size: Vector2i, frame: int, row: int, at: Vector2, up: float, dip: float) -> void:
	var king := frame_size.x == 64
	var deep := 50.0 if king else 36.0
	var feet := 21.0 if king else (13.0 if frame_size.x == 48 else 11.0)
	# The feet are 4 (a rat, a cat) or 6 (the King) above the bottom of the frame.
	var top := roundi(at.y + feet + dip + deep * (1.0 - up) * (1.0 - up)) - frame_size.y + (6 if king else 4)
	var left := roundi(at.x) - frame_size.x / 2
	var middle := int(at.y)
	var x := frame * frame_size.x
	var y := row * frame_size.y
	var whole := clampi(middle - 4 - top, 0, frame_size.y)
	if whole > 0:
		_canvas.draw_texture_rect_region(sheet, Rect2(left * PX, top * PX, frame_size.x * PX, whole * PX), Rect2(x, y, frame_size.x, whole))
	for line in range(maxi(whole, middle - 4 - top), mini(frame_size.y, middle + int(HOLE_HALF.y) - top)):
		# The hole gets narrower below its middle.
		var down := maxf(top + line - middle + 0.5, 0.0) / HOLE_HALF.y
		var half := mini(floori(HOLE_HALF.x * sqrt(maxf(1.0 - down * down, 0.0))), frame_size.x / 2)
		if line >= 0 and half > 0:
			var from := frame_size.x / 2 - half
			_canvas.draw_texture_rect_region(sheet, Rect2((left + from) * PX, (top + line) * PX, half * 2 * PX, PX), Rect2(x + from, y + line, half * 2, 1))


## Beaten: it leaps out, tips over, lies in front of the burrow, blinks and is gone.
func _paint_fallen(f: Dictionary) -> void:
	var age := float(f["age"])
	if age > 0.7 and int(age * 12.0) % 2 == 0:
		return
	var at := hole_middle(f["hole"]) + Vector2(0, 20)
	if age < LEAP_TIME:
		var k := age / LEAP_TIME
		at.y += -8.0 * (1.0 - k) - 20.0 * sin(PI * k)
	var frame := 6 if age < 0.1 else (7 if age < LEAP_TIME else 8)
	if f["kind"] == RatWhack.KING:
		_art(KING, 64, 72, frame, 0, at.x - 32, at.y - 66)
	else:
		_art(RATS, 40, 48, frame, _row_of(f["kind"], true), at.x - 20, at.y - 44)


func _paint_boxes() -> void:
	for b in range(BOX_X.size()):
		_box(BOX_X[b], BOX_Y + 24, 33, 3, SHADOW)
		_art(CRATE, 32, 28, 0, 0, BOX_X[b], BOX_Y)
		for i in [0, 1]:
			_art(FRUITS, 16, 16, b * 2 + i, 0, BOX_X[b] + 1 + i * 14, BOX_Y + 1)
		_art(CRATE, 32, 28, 1, 0, BOX_X[b], BOX_Y)


func _paint_thrower() -> void:
	var busy := _thrown < 0.17
	_box(CAT_FEET.x - 13, CAT_FEET.y - 2, 26, 3, SHADOW)
	_box(CAT_FEET.x - 11, CAT_FEET.y + 1, 22, 1, SHADOW)
	_art(GUARDS, 48, 56, 3 if busy else 2, 0, CAT_FEET.x - 24, CAT_FEET.y - 52)
	if not busy:
		_art(FRUITS, 16, 16, _fruit, 0, PAW.x - 8, PAW.y - 8)


func _paint_flying(t: Dictionary, fruit: int) -> void:
	var k := clampf(float(t["age"]) / RatWhack.FLIGHT, 0.0, 1.0)
	var at := PAW.lerp(hole_middle(t["hole"]) - Vector2(0, 12), k) - Vector2(0, 26.0 * sin(PI * k))
	_art(FRUITS, 16, 16, fruit, 0, at.x - 8, at.y - 8)


func _paint_fx(f: Dictionary) -> void:
	var at: Vector2 = f["at"]
	var age := float(f["age"])
	if f.has("pot"):
		_art(POT, 24, 20, int(age * 14.0) % 4, 0, at.x - 12 + 45.0 * age, at.y - 10 - 70.0 * age + 150.0 * age * age)
	else:
		_art(f["sheet"], 32, 32, clampi(int(age / float(f["life"]) * 4.0), 0, 3), f["row"], at.x - 16, at.y - 16)


# --- How-to card -------------------------------------------------------------------------------------

func _tutorial_rows() -> Array:
	var burrow := [BURROW, Rect2(0, 0, 56, 36), Vector2(4, 16)]
	return [
		[_picture(64, 44, [burrow, [RATS, Rect2(160, 0, 40, 29), Vector2(12, 1)], [FRUITS, Rect2(0, 0, 16, 16), Vector2(45, 3)]]), "whack.tut_1"],
		[_picture(64, 44, [[RATS, Rect2(0, 96, 40, 48), Vector2(-6, -2)], [KING, Rect2(0, 0, 64, 72), Vector2(12, -6)]]), "whack.tut_2"],
		[_picture(64, 44, [burrow, [CATS_UP, Rect2(0, 0, 48, 42), Vector2(8, -12)]]), "whack.tut_3"],
	]
