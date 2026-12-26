extends FestivalGame

## Juice Slide, the Cat Harvest Market's drinks game (rules in SlideSip). Dragging aims, letting go slides
## the drink up the table to the three cats who are waiting for theirs.
## Art: tools/sip_art/make_sheets.py, whose header lists every sheet.

const FIELD := preload("res://assets/harvest/sip_field.png")
const SIDE := preload("res://assets/harvest/sip_side.png")
const LIGHTS := preload("res://assets/harvest/sip_lights.png")
const TABLE := preload("res://assets/harvest/sip_table.png")
const DRINKS := preload("res://assets/harvest/sip_drinks.png")
const ORDERS := preload("res://assets/harvest/sip_orders.png")
const SMALL := preload("res://assets/harvest/sip_small.png")
const GUESTS := preload("res://assets/harvest/sip_cats.png")
const GUARDS := preload("res://assets/harvest/guards.png")
const MARKET_FX := preload("res://assets/harvest/market_fx.png")

## Rows of sip_field.png, and places on it: 0 to 180 across the middle of the screen.
const FIELD_ROWS := 400
const TABLE_ROW := 150
const LIGHTS_ROW := 60  # The lamps hang over the stalls.
const SEAT_X: Array[int] = [34, 90, 146]
const GUEST_ROW := 130  # The top of a cat that's all the way up.
const PAW := Vector2(16, 145)  # Where it holds its drink, from the middle of the cat.
const BUBBLE_END := 125  # The bottom of the order bubbles.
const FEET := 396  # Of the cat that slides the drinks.
## What has to be on the screen under the buttons and the bar: from the tallest bubble down.
const FIRST_ROW := 76
const ZOOMS: Array[float] = [PX, 3.0, 2.0]

const FLY_TIME := 0.35  # From the table to the paw of the cat, getting smaller...
const SMALL_SCALE := 0.36  # ...down to this.
const DUCK_TIME := 0.25
const POP_TIME := 0.3
const FX_TIME := 0.36
const SPILL_TIME := 1.1
const TIP_TIME := 0.25
const HURRY := 10.0  # The last seconds.
const BAR_FULL := 90.0  # Seconds.
const BAR_COLOR := Color("#FFD04A")
const BONUS_COLOR := Color("#8CE26E")
const LINE_COLOR := Color("#FFF8E8")
const OUTLINE := Color("#2A1F2E")
const PAPER := Color("#FFFDF6")
const PAPER_SHADE := Color("#E2D3BC")
const SHADE := Color(0.24, 0.12, 0.08, 0.36)
const FX_STAR := 4
## The color of each drink when it's spilled.
const PUDDLES: Array[Color] = [
	Color("#EE4650"), Color("#FFDC4C"), Color("#FFA9C4"), Color("#A266E4"), Color("#FFA136"),
	Color("#B8DE48"), Color("#DDA165"), Color("#6A9CF2"), Color("#F75A62"), Color("#CE3F6C"),
]

var sip := SlideSip.new()
var _zoom := PX
var _up := 0  # The row of sip_field.png at the top of the screen, less than 0 when there's room above it.
var _finger := -1  # The one that aims.
var _queued := false  # Let go before the next drink was there: it goes as soon as it is.
var _slid := 9.0  # Seconds since the last one.
var _gain := 9.0  # And since time was added,
var _loss := 9.0  # or lost.
var _taken: Array[Dictionary] = []  # What the cats have in their paws: {"seat", "kind", "at", "age"}
var _spills: Array[Dictionary] = []  # {"kind", "at", "age"}
var _fxs: Array[Dictionary] = []  # {"at", "age"}
## Where each drink is painted, by its id. It only follows real moves, so a full table stands still.
var _shown := {}
var _bar: Dictionary
var _next_label: Label


func _mode() -> int:
	return GameMode.Mode.SIP


func current_score() -> int:
	return sip.score


func _over_key() -> String:
	return "whack.over"


func _over_lines() -> Array[String]:
	return [Loc.t("sip.served", [UITheme.format_number(sip.served)])]


func _new_run(seed_value: int) -> void:
	sip = SlideSip.new(seed_value)
	_taken.clear()
	_spills.clear()
	_fxs.clear()
	_shown.clear()
	_finger = -1
	_queued = false
	_slid = 9.0
	_gain = 9.0
	_loss = 9.0


func _announce() -> void:
	_float_text(Loc.t("rhythm.ready"), Vector2(90, _row(250)), 60, Color.WHITE, 1.2)


func _process(delta: float) -> void:
	super(delta)
	var color := BAR_COLOR
	if _loss < 0.6 or sip.time_left <= HURRY:
		color = UITheme.DANGER_RED
	elif _gain < 0.6:
		color = BONUS_COLOR
	(_bar["text"] as Label).text = str(ceili(sip.time_left))
	_set_bar(_bar, sip.time_left / BAR_FULL, color)
	_next_label.position = _to_screen(Vector2(_next_x() + 14.0, _row(_next_top() - 6.0))) - _next_label.size * 0.5


func _play(delta: float) -> void:
	clock += delta
	_slid += delta
	_gain += delta
	_loss += delta
	var before := ceili(sip.time_left)
	if _queued and sip.is_ready():
		_slide()
	for e in sip.tick(delta):
		_show(e)
	_move_effects(delta)
	var now := ceili(sip.time_left)
	if now < before and now > 0 and now <= 5:
		AudioManager.play_pop(1.4)
		_punch(_bar["back"])
	if sip.is_over():
		_finger = -1
		_queued = false
		_end_run()


# --- What happened -----------------------------------------------------------------------------------

func _show(e: Dictionary) -> void:
	var at: Vector2 = e.get("at", Vector2.ZERO)
	match e["type"]:
		"merge":
			_fxs.append({"at": at, "age": 0.0})
			_float_text("+%d" % e["points"], at + Vector2(0, _up_shift() - SlideSip.RADII[e["kind"]] - 14.0), 36, Color.WHITE, 0.5)
			AudioManager.play_merge(e["kind"])
		"punch":
			_fxs.append({"at": at, "age": 0.0})
			_gain = 0.0
			_float_text("+%d" % e["points"], at + Vector2(0, _up_shift() + 30.0), 64, UITheme.GOLD, 1.2)
			_float_text(Loc.t("sip.bonus", [e["seconds"]]), at + Vector2(0, _up_shift() + 48.0), 48, BONUS_COLOR, 1.2)
			_spills.append({"kind": e["kind"], "at": at, "age": 0.0, "won": true})
			AudioManager.play_wave_clear()
			_punch(_bar["back"])
		"serve":
			_gain = 0.0
			_taken.append({"seat": e["seat"], "kind": e["kind"], "at": at, "age": 0.0})
			_float_text(Loc.t("sip.bonus", [e["seconds"]]), Vector2(SEAT_X[e["seat"]], _row(GUEST_ROW - 12)), 46, BONUS_COLOR, 0.9)
			AudioManager.play_pop(1.2)
			_punch(_bar["back"])
		"spill":
			_loss = 0.0
			_spills.append({"kind": e["kind"], "at": at, "age": 0.0, "won": false})
			_float_text(Loc.t("whack.penalty", [int(SlideSip.SPILL_PENALTY)]), at + Vector2(0, _up_shift() - 26.0), 46, UITheme.DANGER_RED, 0.9)
			AudioManager.play_splat(0.8)
			AudioManager.play_heart_loss()
			_punch(_bar["back"])
		"come":
			_taken = _taken.filter(func(t: Dictionary) -> bool: return t["seat"] != e["seat"])


func _move_effects(delta: float) -> void:
	for list in [_taken, _spills, _fxs]:
		for thing: Dictionary in list:
			thing["age"] += delta
	_spills = _spills.filter(func(s: Dictionary) -> bool: return s["age"] < SPILL_TIME)
	_fxs = _fxs.filter(func(f: Dictionary) -> bool: return f["age"] < FX_TIME)
	var shown := {}
	for d in sip.drinks:
		var at: Vector2 = d["at"]
		var old: Vector2 = _shown.get(d["id"], at)
		shown[d["id"]] = at if old.distance_to(at) > 0.8 else old
	_shown = shown


# --- Touch -------------------------------------------------------------------------------------------

func _pointer(at: Vector2, finger: int, down: bool) -> void:
	if down and _finger < 0:
		_finger = finger
		_queued = false
		sip.aim_at(at.x)
	elif not down and finger == _finger:
		_finger = -1
		sip.aim_at(at.x)
		if sip.is_ready():
			_slide()
		else:
			_queued = true


func _pointer_moved(at: Vector2, finger: int) -> void:
	if finger == _finger:
		sip.aim_at(at.x)


func _slide() -> void:
	_queued = false
	if sip.slide():
		_slid = 0.0
		AudioManager.play_throw(0.8)


## The how-to card or the leaderboards opened while a finger was down: it doesn't count any more.
func open_tutorial() -> void:
	_finger = -1
	_queued = false
	super()


# --- The screen --------------------------------------------------------------------------------------

func _build_more_hud() -> void:
	_bar = _make_bar(30)
	_next_label = _hud_label(Loc.t("game.next"), 22, Color.WHITE, 9)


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
	_next_label.size = Vector2(160.0, 30.0)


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
	_set_place()
	_paint_ground()
	_canvas.draw_texture_rect(TABLE, Rect2(0, TABLE_ROW * PX, 180 * PX, 250 * PX), false)
	for seat in range(SlideSip.SEATS):
		_paint_guest(seat)
	_paint_line()
	for s in _spills:
		if not s["won"]:
			_paint_puddle(s)
	var waiting := sip.is_ready() and is_running()
	if waiting:
		_paint_aim()
	var list := sip.drinks.duplicate()
	if waiting:
		list.append({"id": 0, "kind": sip.kind, "at": Vector2(sip.aim, SlideSip.START), "age": 9.0, "over": 0.0, "merged": false})
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["at"].y < b["at"].y)
	for d: Dictionary in list:
		var r := SlideSip.RADII[d["kind"]]
		var at: Vector2 = _shown.get(d["id"], d["at"])
		_oval(at + Vector2(0, r * 0.5 - 1.0), Vector2(r * 0.8, r * 0.32), SHADE)
	for d: Dictionary in list:
		_paint_drink(d)
	for s in _spills:
		_paint_tipped(s)
	for t in _taken:
		_paint_taken(t)
	for seat in range(SlideSip.SEATS):
		_paint_order(seat)
	for f in _fxs:
		var frame := clampi(int(float(f["age"]) / FX_TIME * 4.0), 0, 3)
		_art(MARKET_FX, 32, 32, frame, FX_STAR, f["at"].x - 16, f["at"].y - 24)
	_art(GUARDS, 48, 56, 3, 3, clampf(sip.aim, 20.0, 160.0) - 24.0, FEET - 52 - (6 if _slid < 0.2 else 0))
	_paint_next()


func _set_place(at := Vector2.ZERO, turn := 0.0) -> void:
	var z := _zoom / PX
	_canvas.draw_set_transform(Vector2(_left() + roundf(at.x) * _zoom, (roundf(at.y) - _up) * _zoom), turn, Vector2(z, z))


func _paint_ground() -> void:
	var span := Vector2(-_left() / _zoom, (size.x - _left()) / _zoom)
	if _up < 0:  # More sky.
		_box(span.x, _up, span.y - span.x, -_up, Color("#6FC0EE"))
	_paint_field(FIELD, -30.0, 1.0)
	# On both sides the place goes on, mirrored each time so it has no seam.
	var left := -30.0
	var right := 210.0
	var turn := -1.0
	while left > span.x or right < span.y:
		left -= 240.0
		for x: float in [left, right]:
			_paint_field(SIDE, x, turn)
		right += 240.0
		turn = -turn
	_box(span.x, FIELD_ROWS, span.y - span.x, 40, Color("#A08D80"))  # By the phone's bottom edge.


func _paint_field(place: Texture2D, x: float, turn: float) -> void:
	_canvas.draw_texture_rect_region(place, Rect2(x * PX, 0, 240 * PX * turn, FIELD_ROWS * PX), Rect2(0, 0, 240, FIELD_ROWS))
	_canvas.draw_texture_rect_region(LIGHTS, Rect2(x * PX, LIGHTS_ROW * PX, 240 * PX * turn, 24 * PX), Rect2(0, 0, 240, 24))


## How far a cat has come up from behind the table, 0 to 1.
func _guest_up(seat: int) -> float:
	var c := sip.cats[seat]
	var up := clampf(float(c["age"]) / POP_TIME, 0.0, 1.0)
	if c["served"] >= 0.0:
		up = clampf((SlideSip.SIP - float(c["served"])) / DUCK_TIME, 0.0, 1.0)
	return 1.0 - (1.0 - up) * (1.0 - up)


## A served cat hops with joy.
func _guest_hop(seat: int) -> int:
	var served: float = sip.cats[seat]["served"]
	if served >= 0.0:
		return int(absf(sin(served * 9.0)) * 3.0) if served < SlideSip.SIP - DUCK_TIME else 0
	return 1 if int(_time * 2.5 + seat) % 3 == 0 else 0


func _paint_guest(seat: int) -> void:
	var up := _guest_up(seat)
	if up <= 0.0:
		return
	var c := sip.cats[seat]
	var x := SEAT_X[seat] - 18
	var from := Vector2((40 if c["served"] >= 0.0 else 0), int(c["look"]) * 32)
	if up < 1.0:  # Only what's above the edge of the table.
		var down := roundi((1.0 - up) * 26.0)
		if down < 24:
			_piece(GUESTS, Rect2(from, Vector2(40, 24 - down)), Vector2(x, GUEST_ROW + down))
		return
	# The paws on the table stay where they are.
	_piece(GUESTS, Rect2(from + Vector2(0, 20), Vector2(40, 8)), Vector2(x, GUEST_ROW + 20))
	_piece(GUESTS, Rect2(from, Vector2(40, 22)), Vector2(x, GUEST_ROW - _guest_hop(seat)))


func _piece(sheet: Texture2D, from: Rect2, at: Vector2) -> void:
	_canvas.draw_texture_rect_region(sheet, Rect2(at * PX, from.size * PX), from)


func _paint_line() -> void:
	var color := LINE_COLOR
	if int(_time * 6.0) % 2 == 0 and sip.drinks.any(func(d: Dictionary) -> bool: return d["over"] > 0.2):
		color = UITheme.DANGER_RED
	var half := int(SlideSip.half_width(SlideSip.LINE))
	for x in range(90 - half + 4, 90 + half - 6, 9):
		_box(x, SlideSip.LINE, 5, 2, color)


## Dots up to whatever the drink would touch first.
func _paint_aim() -> void:
	var end := SlideSip.FAR
	for d in sip.drinks:
		var r := SlideSip.RADII[d["kind"]]
		if absf(d["at"].x - sip.aim) < r + SlideSip.RADII[sip.kind] - 1.0 and d["at"].y < SlideSip.LINE:
			end = maxf(end, d["at"].y + r * SlideSip.SQUASH * 0.8)
	for y in range(int(end), int(SlideSip.START) - 8, 7):
		_box(roundf(sip.aim) - 1.0, y, 2, 4, Color(1, 1, 1, 0.82))


func _paint_drink(d: Dictionary) -> void:
	var at: Vector2 = _shown.get(d["id"], d["at"])
	if d["merged"] and d["age"] < POP_TIME:
		at.y -= 5.0 * sin(PI * float(d["age"]) / POP_TIME)
	if d["over"] > 0.8:
		at.x += 1.0 if int(_time * 15.0) % 2 == 0 else -1.0
	_art(DRINKS, 56, 64, d["kind"], 0, at.x - 28.0, at.y + SlideSip.RADII[d["kind"]] * 0.5 - 60.0)


## On its way to the cat it gets smaller, so the happy face can be seen next to it.
func _paint_taken(t: Dictionary) -> void:
	var seat: int = t["seat"]
	var up := _guest_up(seat)
	var paw := PAW + Vector2(SEAT_X[seat], -_guest_hop(seat))
	var k := float(t["age"]) / FLY_TIME
	if k >= 1.0:
		var down := roundi((1.0 - up) * 26.0)
		var rows := mini(26, int(SlideSip.TOP) - int(paw.y) + 23 - down)
		if rows > 0:
			_piece(SMALL, Rect2(int(t["kind"]) * 24, 0, 24, rows), Vector2(paw.x - 12, paw.y - 23 + down))
		return
	var from: Vector2 = t["at"] + Vector2(0, SlideSip.RADII[t["kind"]] * 0.5)
	var at := from.lerp(paw, k) - Vector2(0, 14.0 * sin(PI * k))
	var big := lerpf(1.0, SMALL_SCALE, k)
	_canvas.draw_texture_rect_region(DRINKS, Rect2((at - Vector2(28, 60) * big) * PX, Vector2(56, 64) * big * PX), Rect2(int(t["kind"]) * 56, 0, 56, 64))


func _paint_puddle(s: Dictionary) -> void:
	var r := SlideSip.RADII[s["kind"]] * (0.8 + 0.8 * minf(float(s["age"]) / 0.4, 1.0))
	var color := PUDDLES[s["kind"]]
	color.a = 0.9 * clampf((SPILL_TIME - float(s["age"])) / 0.25, 0.0, 1.0)
	_oval(s["at"] + Vector2(3, 6), Vector2(r, r * 0.42), color)


func _paint_tipped(s: Dictionary) -> void:
	var age := float(s["age"])
	var at: Vector2 = s["at"]
	if s["won"]:  # The Harvest Punch, shown for a moment before it's gone.
		if age < 0.8 or int(age * 12.0) % 2 == 0:
			_art(DRINKS, 56, 64, s["kind"], 0, at.x - 28.0, at.y + 12.0 - 60.0 - 5.0 * absf(sin(age * 8.0)))
		return
	if age > 0.8:
		return
	_set_place(at + Vector2(0, 4), PI * 0.5 * minf(age / TIP_TIME, 1.0))
	_canvas.draw_texture_rect_region(DRINKS, Rect2(-28 * PX, -48 * PX, 56 * PX, 64 * PX), Rect2(int(s["kind"]) * 56, 0, 56, 64))
	_set_place()


## An oval out of whole pixels.
func _oval(at: Vector2, half: Vector2, color: Color) -> void:
	for y in range(floori(at.y - half.y), ceili(at.y + half.y)):
		var off := (y + 0.5 - at.y) / half.y
		var w := roundf(half.x * sqrt(maxf(1.0 - off * off, 0.0)))
		if w > 0.0:
			_box(roundf(at.x) - w, y, w * 2.0, 1, color)


## A white card with cut corners.
func _paper(x: int, y: int, w: int, h: int) -> void:
	_box(x + 2, y, w - 4, h, OUTLINE)
	_box(x + 1, y + 1, w - 2, h - 2, OUTLINE)
	_box(x, y + 2, w, h - 4, OUTLINE)
	_box(x + 2, y + 1, w - 4, h - 2, PAPER)
	_box(x + 1, y + 2, w - 2, h - 4, PAPER)
	_box(x + 2, y + h - 3, w - 4, 2, PAPER_SHADE)


const ORDER_HEIGHTS: Array[int] = [18, 23, 27, 32, 31, 35, 37, 39, 41, 40]
const ORDER_WIDTHS: Array[int] = [20, 22, 24, 26, 28, 32, 38, 36, 40, 42]


func _paint_order(seat: int) -> void:
	var c := sip.cats[seat]
	if c["served"] >= 0.0 or float(c["age"]) < POP_TIME:
		return
	var what: int = c["want"]
	var w := ORDER_WIDTHS[what]
	var h := ORDER_HEIGHTS[what] + 7
	var x := SEAT_X[seat]
	_paper(x - w / 2, BUBBLE_END - h, w, h)
	for i in range(3):  # Its point.
		_box(x - 3 + i, BUBBLE_END - 1 + i, 6 - i * 2, 1, PAPER)
		_box(x - 4 + i, BUBBLE_END - 1 + i, 1, 1, OUTLINE)
		_box(x + 3 - i, BUBBLE_END - 1 + i, 1, 1, OUTLINE)
	_box(x - 1, BUBBLE_END + 2, 2, 1, OUTLINE)
	_art(ORDERS, 40, 46, what, 0, x - 20, BUBBLE_END - 4 - 44)


## The next drink waits in the corner the cat isn't in.
func _next_x() -> int:
	return 146 if sip.aim < 96.0 else 2


func _next_top() -> int:
	return FEET + 1 - ORDER_HEIGHTS[sip.next] - 7


func _paint_next() -> void:
	var w := maxi(ORDER_WIDTHS[sip.next], 28)
	var x := _next_x() + 16 - w / 2
	_paper(x, _next_top(), w, ORDER_HEIGHTS[sip.next] + 7)
	_art(ORDERS, 40, 46, sip.next, 0, x + w / 2 - 20, FEET + 1 - 4 - 44)


# --- How-to card -------------------------------------------------------------------------------------

func _tutorial_rows() -> Array:
	var wood := [TABLE, Rect2(58, 60, 64, 44), Vector2.ZERO]
	var over := _picture(64, 44, [wood, [ORDERS, Rect2(120, 0, 40, 46), Vector2(12, -2)]])
	for i in range(7):  # The line, behind the drink.
		var dash := ColorRect.new()
		dash.color = UITheme.DANGER_RED
		dash.position = Vector2(2 + i * 9, 30) * 3.0
		dash.size = Vector2(5, 2) * 3.0
		over.add_child(dash)
		over.move_child(dash, 1)
	return [
		[_picture(64, 44, [wood, [ORDERS, Rect2(0, 0, 40, 46), Vector2(-8, -4)], [ORDERS, Rect2(0, 0, 40, 46), Vector2(8, -4)], [ORDERS, Rect2(40, 0, 40, 46), Vector2(30, -4)]]), "sip.tut_1"],
		[_picture(64, 44, [[FIELD, Rect2(88, 116, 64, 44), Vector2.ZERO], [TABLE, Rect2(58, 4, 64, 12), Vector2(0, 32)], [GUESTS, Rect2(40, 0, 40, 28), Vector2(9, 8)], [SMALL, Rect2(96, 0, 24, 26), Vector2(31, 0)]]), "sip.tut_2"],
		[over, "sip.tut_3"],
	]
