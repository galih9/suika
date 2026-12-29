extends FestivalGame

## Fruit Shooter, the Summer Melon Island's bubble shooter (rules in FruitShoot). Dragging aims, letting
## go throws the fruit off the cat's head; a tap on the plank swaps it for the next one.
## Art: tools/summer_art/shooter.py, whose header lists every sheet.

const FIELD := preload("res://assets/summer/shoot_field.png")
const TRUNKS := preload("res://assets/summer/shoot_trunks.png")
const CROWNS := preload("res://assets/summer/shoot_crowns.png")
const FRUITS := preload("res://assets/summer/shoot_fruits.png")
const CATS_SHEET := preload("res://assets/summer/shoot_cats.png")
const GULL := preload("res://assets/summer/shoot_gull.png")
const PLANK := preload("res://assets/summer/shoot_plank.png")
const CRAB := preload("res://assets/summer/shoot_crab.png")

## Rows of shoot_field.png, and places on it: 0 to 180 across the middle of the screen.
const FIELD_ROWS := 400
const FIRST_ROW := 38  # What has to be on the screen: from under the leaves
const LAST_ROW := 362  # to under the plank.
const TRUNKS_ROW := 36
const SEA := 188  # The horizon.
const FEET := 324  # Of the cat that throws,
const BASKET_FEET := 329  # and of the two with the baskets.
const BASKET := 287
const PLANK_AT := Vector2(15, 334)
const NEXT_AT := Vector2(66, 347)
const SWAP_ROW := 296  # A tap from here down swaps.
const HOMES: Array[float] = [34.0, 146.0]  # Where the baskets wait.
const ZOOMS: Array[float] = [PX, 10.0 / 3.0, 3.0, 8.0 / 3.0, 7.0 / 3.0, 2.0]

const SMILE := 0
const HAPPY := 1
const WORRIED := 2
const DROP_TIME := 0.35  # A new row pushes the others down.
const WOBBLE_TIME := 0.22
const POP_TIME := 0.55
const POP_GAP := 0.045  # From one fruit of a group to the next.
const GRAVITY := 620.0
const SWAP_TIME := 0.3
const CATCH_TIME := 0.45
const PARTY_TIME := 2.2
const GULL_TIME := 6.5  # A seagull is gone after this.
## The colors of each fruit, dark to light.
const COLORS: Array[Array] = [
	[Color("#B81434"), Color("#E02C48"), Color("#F8506A"), Color("#FF97A2")],
	[Color("#DDAA10"), Color("#FACC1E"), Color("#FFE452"), Color("#FFF6A8")],
	[Color("#2C42AE"), Color("#4264DC"), Color("#648CF6"), Color("#A8C4FF")],
	[Color("#3C9428"), Color("#62BE34"), Color("#8ADC4C"), Color("#C8F68E")],
	[Color("#5C2AA4"), Color("#8040CC"), Color("#A668EC"), Color("#D6AEFF")],
	[Color("#DA6208"), Color("#FA8618"), Color("#FFA53A"), Color("#FFD084")],
	[Color("#CC2482"), Color("#F04CA4"), Color("#FF7EC2"), Color("#FFC0E0")],
]
const CONFETTI: Array[Color] = [Color("#FF6FA5"), Color("#FFD84A"), Color("#54C975"), Color("#5088F4"), Color.WHITE]
const BAR_COLOR := Color("#FF8278")
const STREAK_COLOR := Color("#FFE26E")
const WOOD_INK := Color("#542C14")
const WOOD_RED := Color("#C82428")
const DOT := Color("#3A284A")
const GLINT := Color("#C8F2FA")
const SHADE := Color(0.47, 0.29, 0.16, 0.32)

var shoot := FruitShoot.new()
var _zoom := PX
var _up := 0  # The row of shoot_field.png at the top of the screen, less than 0 when there's room above it.
var _finger := -1  # The one that aims,
var _low := false  # and whether it came down on the plank or the cat.
var _queued := false  # Let go before the next fruit was there: it goes as soon as it is.
var _since_throw := 9.0
var _since_land := 9.0
var _since_swap := 9.0
var _since_rows := 9.0
var _since_level := 9.0
var _since_pop := 9.0
var _rows := 0  # How many came in at once.
var _landed := Vector2.ZERO
var _pops: Array[Dictionary] = []  # {"at", "kind", "age" (less than 0 before it pops)}
var _drops: Array[Dictionary] = []  # {"at", "kind", "cat", "to", "age", "fall"}
var _baskets: Array[float] = HOMES.duplicate()
var _basket_goals: Array[float] = HOMES.duplicate()
var _caught: Array[float] = [9.0, 9.0]
var _gulls: Array[Dictionary] = []  # {"left", "row", "age", "number"}
var _gull_wait := 0.0
var _bar: Dictionary
var _next_label: Label
var _row_label: Label


func _mode() -> int:
	return GameMode.Mode.SHOOTER


func current_score() -> int:
	return shoot.score


func _over_key() -> String:
	return "shooter.over"


func _over_lines() -> Array[String]:
	return [Loc.t("jumble.reached", [shoot.level]), Loc.t("shooter.cleared", [UITheme.format_number(shoot.cleared)])]


func _new_run(seed_value: int) -> void:
	shoot = FruitShoot.new(seed_value)
	_pops.clear()
	_drops.clear()
	_gulls.clear()
	_gull_wait = 1.0
	_baskets = HOMES.duplicate()
	_basket_goals = HOMES.duplicate()
	_caught = [9.0, 9.0]
	_finger = -1
	_queued = false
	_since_throw = 9.0
	_since_land = 9.0
	_since_swap = 9.0
	_since_rows = 9.0
	_since_level = 9.0
	_since_pop = 9.0


func _announce() -> void:
	_float_text(Loc.t("rhythm.ready"), Vector2(90, _row(210)), 60, Color.WHITE, 1.2)


func _process(delta: float) -> void:
	super(delta)
	(_bar["text"] as Label).text = "%s   %d/%d" % [Loc.t("jumble.level", [shoot.level]), shoot.done, shoot.goal()]
	_set_bar(_bar, float(shoot.done) / shoot.goal(), BAR_COLOR)
	_row_label.text = Loc.t("shooter.new_row", [shoot.row_in()])
	_row_label.add_theme_color_override("font_color", WOOD_RED if shoot.row_in() <= 2 else WOOD_INK)
	_move_scenery(delta)


func _play(delta: float) -> void:
	clock += delta
	if _queued and shoot.is_ready():
		_throw()
	for e in shoot.tick(delta):
		_show(e)
	if shoot.is_over() and is_running():
		_finger = -1
		_queued = false
		_end_run()


# --- What happened -----------------------------------------------------------------------------------

func _show(e: Dictionary) -> void:
	match e["type"]:
		"land":
			_since_land = 0.0
			_landed = e["at"]
			AudioManager.play_squeak(1.1)
		"pop":
			_since_pop = 0.0
			var places: Array = e["at"]
			var middle := Vector2.ZERO
			places.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_squared_to(_landed) < b.distance_squared_to(_landed))
			for i in range(places.size()):
				middle += places[i] / places.size()
				_pops.append({"at": places[i], "kind": e["kind"], "age": -POP_GAP * i, "number": i})
			middle.x = clampf(middle.x, 36.0, 144.0)
			_float_text("+%d" % e["points"], Vector2(middle.x, _row(middle.y)), 60, Color.WHITE, 0.8)
			if e["streak"] > 1:
				_float_text(Loc.t("shooter.streak", [e["streak"]]), Vector2(middle.x, _row(middle.y - 14.0)), 42, STREAK_COLOR, 0.8)
		"drop":
			_drop(e["fruits"], e["points"])
		"clear":
			_since_level = 0.0
			_float_text(Loc.t("shooter.clear", [e["points"]]), Vector2(90, _row(130)), 64, UITheme.GOLD, 1.4)
			AudioManager.play_wave_clear()
		"level":
			_since_level = 0.0
			_float_text(Loc.t("level.up", [shoot.level]), Vector2(90, _row(180)), 84, STREAK_COLOR, 1.3)
			AudioManager.play_wave_clear()
			_punch(_bar["back"])
		"rows":
			_since_rows = 0.0
			_rows = e["count"]
			AudioManager.play_fruit_land(3)


## What isn't held any more falls into the baskets of the two cats, who run under it.
func _drop(list: Array, points: int) -> void:
	var sums: Array[float] = [0.0, 0.0]
	var counts: Array[int] = [0, 0]
	for f: Dictionary in list:
		var cat := 0 if f["at"].x < 90.0 else 1
		sums[cat] += f["at"].x
		counts[cat] += 1
	var middle := 0.0
	var cats := 0
	for cat in range(2):
		if counts[cat] > 0:
			var x := sums[cat] / counts[cat]
			_basket_goals[cat] = clampf(x, 26.0, 48.0) if cat == 0 else clampf(x, 132.0, 154.0)
			middle += _basket_goals[cat]
			cats += 1
	for i in range(list.size()):
		var at: Vector2 = list[i]["at"]
		var cat := 0 if at.x < 90.0 else 1
		# Thrown up a little first: at.y - 60 t + GRAVITY t² / 2 = BASKET.
		var fall := (60.0 + sqrt(3600.0 + 2.0 * GRAVITY * maxf(BASKET - at.y, 0.0))) / GRAVITY
		_drops.append({"at": at, "kind": list[i]["kind"], "cat": cat, "to": _basket_goals[cat] + randf_range(-9.0, 9.0), "age": -0.12 - 0.035 * i, "fall": fall})
	_float_text("+%d" % points, Vector2(middle / maxi(cats, 1), _row(262)), 60, STREAK_COLOR, 1.2)


## Everything that only looks nice goes on after the end, too.
func _move_scenery(delta: float) -> void:
	_since_throw += delta
	_since_land += delta
	_since_swap += delta
	_since_rows += delta
	_since_level += delta
	_since_pop += delta
	for p in _pops:
		if p["age"] < 0.0 and p["age"] + delta >= 0.0 and int(p["number"]) < 8:
			AudioManager.play_pop(0.9 + 0.07 * int(p["number"]))
		p["age"] += delta
	for d in _drops:
		if d["age"] < d["fall"] and d["age"] + delta >= d["fall"]:
			_caught[d["cat"]] = 0.0
			AudioManager.play_drop()
		d["age"] += delta
	_pops = _pops.filter(func(p: Dictionary) -> bool: return p["age"] < POP_TIME)
	_drops = _drops.filter(func(d: Dictionary) -> bool: return d["age"] < float(d["fall"]) + CATCH_TIME)
	for cat in range(2):
		_caught[cat] += delta
		if not _drops.any(func(d: Dictionary) -> bool: return d["cat"] == cat):
			_basket_goals[cat] = HOMES[cat]
		_baskets[cat] = move_toward(_baskets[cat], _basket_goals[cat], 78.0 * delta)
	_gull_wait -= delta
	if _gull_wait <= 0.0:
		_gull_wait = randf_range(11.0, 18.0)
		var left := randf() < 0.5
		var row := randf_range(170.0, 205.0)
		for i in range(randi_range(1, 3)):
			_gulls.append({"left": left, "row": row + [0.0, -15.0, 9.0][i], "age": -0.8 * i, "number": i})
	for g in _gulls:
		g["age"] += delta
	_gulls = _gulls.filter(func(g: Dictionary) -> bool: return g["age"] < GULL_TIME)


# --- Touch -------------------------------------------------------------------------------------------

func _pointer(at: Vector2, finger: int, down: bool) -> void:
	var place := at + Vector2(0, _up)
	if down and _finger < 0:
		_finger = finger
		_queued = false
		_low = place.y >= SWAP_ROW
		if not _low:
			shoot.aim_at(place)
	elif not down and finger == _finger:
		_finger = -1
		if place.y >= SWAP_ROW:  # Back on the plank: a tap there swaps, a drag there throws nothing.
			if _low and shoot.swap():
				_since_swap = 0.0
				AudioManager.play_whoosh()
			return
		shoot.aim_at(place)
		if shoot.is_ready():
			_throw()
		else:
			_queued = true


func _pointer_moved(at: Vector2, finger: int) -> void:
	if finger == _finger and at.y + _up < SWAP_ROW:
		shoot.aim_at(at + Vector2(0, _up))


func _throw() -> void:
	_queued = false
	if shoot.throw_fruit():
		_since_throw = 0.0
		_since_swap = 9.0
		AudioManager.play_throw(1.1)


## The how-to card or the leaderboards opened while a finger was down: it doesn't count any more.
func open_tutorial() -> void:
	_finger = -1
	_queued = false
	super()


# --- The screen --------------------------------------------------------------------------------------

func _build_more_hud() -> void:
	_bar = _make_bar(30)
	_next_label = _wood_label(Loc.t("game.next"))
	_row_label = _wood_label(Loc.t("shooter.new_row", [10]))


## Words painted on the plank.
func _wood_label(text: String) -> Label:
	var lbl := UITheme.make_label(text, 30, WOOD_INK, true)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lbl)
	return lbl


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
	_up = LAST_ROW - floori((size.y - below) / _zoom)
	_place_on_plank(_next_label, 20.0, 34.0, 8.0)
	_place_on_plank(_row_label, 80.0, 80.0, 9.0)


## The words between x and x + width of the field, as large as fits.
func _place_on_plank(lbl: Label, x: float, width: float, rows: float) -> void:
	var font_size := int(rows * _zoom)
	var font := lbl.get_theme_font("font")
	var needs := font.get_string_size(lbl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	font_size = int(font_size * minf(width * _zoom / maxf(needs, 1.0), 1.0))
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.position = _to_screen(Vector2(x, _row(PLANK_AT.y)))
	lbl.size = Vector2(width, 26.0) * _zoom


func _left() -> float:
	return roundf((size.x - float(ART_WIDTH) * _zoom) * 0.5)


func _to_art(at: Vector2) -> Vector2:
	return Vector2((at.x - _left()) / _zoom, at.y / _zoom)


func _to_screen(at: Vector2) -> Vector2:
	return Vector2(_left() + at.x * _zoom, at.y * _zoom)


## The row of the screen a row of the field is on.
func _row(field_row: float) -> float:
	return field_row - _up


# --- Painting ----------------------------------------------------------------------------------------

func _paint() -> void:
	# Everything below is in pixels of the field.
	var z := _zoom / PX
	_canvas.draw_set_transform(Vector2(_left(), -_up * _zoom), 0.0, Vector2(z, z))
	_paint_ground()
	for g in _gulls:
		_paint_gull(g)
	_paint_glints()
	_art(TRUNKS, 240, 230, 0, 0, -30, TRUNKS_ROW)
	var walk := fmod(_time * 9.0, 130.0)
	_art(CRAB, 20, 14, 0, 0, 18.0 + absf(walk - 65.0) * 0.5, 262 + int(_time * 7.0) % 2)
	if is_running() and _finger >= 0 and shoot.is_ready():
		_paint_aim()
	_paint_fruits()
	_art(CROWNS, 240, 80, 0, 0, -30, 0)
	if not shoot.flying.is_empty():
		_paint_flying()
	for p in _pops:
		if p["age"] < 0.0:
			_fruit(p["kind"], p["at"], HAPPY)
	for d in _drops:
		_paint_falling(d)
	for p in _pops:
		if p["age"] >= 0.0:
			_paint_pop(p)
	_paint_baskets()
	_paint_cat()
	if _since_level < PARTY_TIME:
		_paint_confetti()


func _paint_ground() -> void:
	var span := Vector2(-_left() / _zoom, (size.x - _left()) / _zoom)
	if _up < 0:  # More sky.
		_box(span.x, _up, span.y - span.x, -_up, Color("#62BCEE"))
	_paint_field(-30.0, 1.0)
	# On both sides the beach goes on, mirrored each time so it has no seam.
	var left := -30.0
	var right := 210.0
	var turn := -1.0
	while left > span.x or right < span.y:
		left -= 240.0
		_paint_field(left, turn)
		_paint_field(right, turn)
		right += 240.0
		turn = -turn
	_box(span.x, FIELD_ROWS, span.y - span.x, 80, Color("#F0CF90"))  # By the phone's bottom edge.


func _paint_field(x: float, turn: float) -> void:
	_canvas.draw_texture_rect_region(FIELD, Rect2(x * PX, 0, 240 * PX * turn, FIELD_ROWS * PX), Rect2(0, 0, 240, FIELD_ROWS))


## The sun on the open sea.
func _paint_glints() -> void:
	var from := -_left() / _zoom
	var wide := size.x / _zoom
	for i in range(ceili(wide / 8.0)):
		var a := fposmod(i * 0.618034, 1.0)
		var b := fposmod(i * 0.754878, 1.0)
		if fposmod(_time * 0.5 + b, 1.0) > 0.6:
			continue
		var y := roundf(5.0 + a * 50.0)
		var half := roundf(1.0 + y * 0.13)
		_box(from + roundf(fposmod(b * wide + i * 7.0 + _time * 2.0, wide)) - half, SEA + y, half * 2.0, 1, GLINT)


## Now and then some fly away over the sea, getting smaller.
func _paint_gull(g: Dictionary) -> void:
	var gone := float(g["age"]) / GULL_TIME
	if gone <= 0.0:
		return
	var n: int = g["number"]
	var x := -20.0 + (172.0 - n * 22.0) * (1.0 - pow(1.0 - gone, 1.5))
	var y := float(g["row"]) - 46.0 * pow(gone, 0.8) + 3.0 * sin(_time * 1.7 + n * 2.0)
	var beat := int(_time * (5.0 + n * 0.6) + n) % 4 if fmod(_time + n, 2.6) < 1.7 else 1
	var tint := Color(1, 1, 1, clampf((1.0 - gone) / 0.12, 0.0, 1.0))
	var rect := Rect2(roundf((180.0 - x if g["left"] else x) - 17.0) * PX, roundf(y - 14.0) * PX, (-34 if g["left"] else 34) * PX, 28 * PX)
	_canvas.draw_texture_rect_region(GULL, rect, Rect2(beat * 34, mini(5, int(gone * 6.2)) * 28, 34, 28), tint)


func _fruit(kind: int, at: Vector2, mood: int) -> void:
	_art(FRUITS, 24, 26, kind, mood, at.x - 12.0, at.y - 14.0)


## Dots along the way of the throw and a ring where the fruit will stick.
func _paint_aim() -> void:
	var way := shoot.trace(shoot.angle)
	var far := 16.0 + fmod(_time * 22.0, 9.0)
	while far < float(way["length"]) - 14.0:
		var at := FruitShoot.along(way["path"], far).round()
		_box(at.x - 2, at.y - 2, 4, 4, DOT)
		_box(at.x - 1, at.y - 1, 2, 2, Color.WHITE)
		far += 9.0
	_ring(shoot.place(way["cell"]), 9.0, 2.0, Color.WHITE)


## A ring out of whole pixels.
func _ring(at: Vector2, radius: float, thick: float, color: Color) -> void:
	at = at.round()
	var reach := ceili(radius)
	for y in range(-reach, reach):
		var out := sqrt(maxf(radius * radius - (y + 0.5) * (y + 0.5), 0.0))
		var inner := maxf(radius - thick, 0.0)
		var into := sqrt(maxf(inner * inner - (y + 0.5) * (y + 0.5), 0.0))
		out = roundf(out)
		into = minf(roundf(into), out)
		if out > into:
			_box(at.x - out, at.y + y, out - into, 1, color)
			_box(at.x + into, at.y + y, out - into, 1, color)


func _paint_fruits() -> void:
	var down := 0.0
	if _since_rows < DROP_TIME:  # They come down a bit too far and swing back.
		var k := _since_rows / DROP_TIME - 1.0
		down = -(1.0 - (1.0 + 2.2 * k * k * k + 1.2 * k * k)) * FruitShoot.DOWN * _rows
	var cells := shoot.fruits.keys()
	cells.sort()
	for cell: Vector2i in cells:
		var at := shoot.place(cell)
		if _since_land < WOBBLE_TIME and down == 0.0:
			var far := at.distance_to(_landed)
			if far > 1.0 and far < 30.0:
				at += (at - _landed) / far * sin(PI * _since_land / WOBBLE_TIME) * 2.4 * (1.0 - far / 40.0)
		var worried := _over or cell.y >= FruitShoot.ROWS - 2
		if cell.y >= FruitShoot.ROWS - 1:
			at.x += sin(_time * 38.0 + cell.x) * 0.7
		_fruit(shoot.fruits[cell], at + Vector2(0, down), WORRIED if worried else SMILE)


func _paint_flying() -> void:
	var f := shoot.flying
	var gone: float = f["gone"]
	for i in range(3, 0, -1):
		var at := FruitShoot.along(f["path"], gone - i * 7.0)
		_ring(at, 6.0 - i * 1.3, 9.0, COLORS[f["kind"]][2])
	_fruit(f["kind"], FruitShoot.along(f["path"], gone), HAPPY)


func _paint_falling(d: Dictionary) -> void:
	var age: float = d["age"]
	var fall: float = d["fall"]
	var from: Vector2 = d["at"]
	if age < fall:
		var t := maxf(age, 0.0)
		_fruit(d["kind"], Vector2(lerpf(from.x, d["to"], t / fall), from.y - 60.0 * t + GRAVITY * t * t * 0.5), WORRIED)
		return
	var u := age - fall
	for i in range(3):  # Stars out of the basket.
		_box(roundf(float(d["to"]) + (i - 1) * 40.0 * u), roundf(BASKET - 4 - 52.0 * u + 120.0 * u * u), 2, 2, Color("#FFF096") if i % 2 == 0 else Color.WHITE)


func _paint_pop(p: Dictionary) -> void:
	var age: float = p["age"]
	var at: Vector2 = p["at"]
	var colors: Array = COLORS[p["kind"]]
	if age < 0.07:
		_ring(at, 12.0, 12.0, Color.WHITE)
		_ring(at, 9.0, 9.0, colors[3])
	elif age < 0.2:
		_ring(at, 9.0 + 45.0 * (age - 0.07), 2.0 if age < 0.14 else 1.0, colors[3])
	for i in range(9):  # Drops of juice.
		var turn := i * 0.698 + at.x
		var speed := 30.0 + fposmod(i * 23.7 + at.y, 55.0)
		var big := 3 if age < 0.25 and i % 2 == 1 else 2
		_box(roundf(at.x + cos(turn) * speed * age), roundf(at.y + sin(turn) * speed * age - 20.0 * age + 190.0 * age * age), big, big, colors[1 + i % 3])


func _shadow(x: float, y: float) -> void:
	for i in range(4):
		var half: int = [10, 14, 14, 10][i]
		_box(roundf(x) - half, y + i * 2, half * 2, 2, SHADE)


func _paint_baskets() -> void:
	var glad := _since_level < 1.0 or _drops.any(func(d: Dictionary) -> bool: return d["age"] > 0.0)
	for cat in range(2):
		var x := _baskets[cat]
		var walks := absf(_basket_goals[cat] - x) > 0.5
		var frame := int(_time * (9.0 if walks else 2.2) + cat) % 2
		var dip := 2 if _caught[cat] < 0.09 else -2 if walks and int(_time * 9.0) % 2 == 1 else 0
		if _over:
			frame = 3
		elif glad:
			frame = 2
		_shadow(x, BASKET_FEET - 5)
		_art(CATS_SHEET, 48, 56, frame, cat + 1, x - 24.0, BASKET_FEET - 54 + dip)


## The fruit lies on the cat's head. It hops and flings it off.
func _paint_cat() -> void:
	var hop := roundf(8.0 * sin(PI * _since_throw / 0.3)) if _since_throw < 0.3 else 0.0
	var frame := int(_time * 2.2) % 2
	if _over:
		frame = 3
	elif _since_throw < 0.3 or _since_pop < 0.75 or _since_level < 1.0:
		frame = 2
	var aims := _finger >= 0 and shoot.is_ready() and is_running()
	var duck := 1.0 if aims else 0.0
	_shadow(FruitShoot.LAUNCH.x, FEET - 5)
	_art(CATS_SHEET, 48, 56, frame, 0, FruitShoot.LAUNCH.x - 24.0, FEET - 54 - hop + duck)
	_art(PLANK, 150, 26, 0, 0, PLANK_AT.x, PLANK_AT.y)
	if _over:
		return
	var hands := FruitShoot.LAUNCH + Vector2(0, duck)
	if _since_swap < SWAP_TIME:  # The two trade places.
		var k := smoothstep(0.0, 1.0, _since_swap / SWAP_TIME)
		var arc := Vector2(0, 14.0 * sin(PI * k))
		_fruit(shoot.next, hands.lerp(NEXT_AT, k) + arc, SMILE)
		_fruit(shoot.kind, NEXT_AT.lerp(hands, k) - arc, SMILE)
	elif not shoot.flying.is_empty():  # The one from the plank is on its way up already.
		_fruit(shoot.kind, NEXT_AT, SMILE)
	else:
		var k := clampf(_since_land / FruitShoot.PAUSE, 0.0, 1.0)
		_fruit(shoot.kind, NEXT_AT.lerp(hands, smoothstep(0.0, 1.0, k)) - Vector2(0, 10.0 * sin(PI * k)), SMILE)
		if k > 0.6:
			_fruit(shoot.next, NEXT_AT, SMILE)


func _paint_confetti() -> void:
	for i in range(44):
		var a := fposmod(i * 0.618034, 1.0)
		var b := fposmod(i * 0.754878, 1.0)
		var t := _since_level - a * 0.5
		if t > 0.0 and t < 1.7:
			_box(roundf(4.0 + b * 172.0), roundf(60.0 + a * 60.0 + 80.0 * t + 9.0 * sin(t * 5.0 + i)), 3, 3, CONFETTI[i % CONFETTI.size()])


# --- How-to card -------------------------------------------------------------------------------------

func _tutorial_rows() -> Array:
	var sky := [FIELD, Rect2(88, 150, 64, 44), Vector2.ZERO]
	var beach := [FIELD, Rect2(88, 232, 64, 44), Vector2.ZERO]
	var fruit := func(kind: int, mood: int, x: int, y: int) -> Array:
		return [FRUITS, Rect2(kind * 24, mood * 26, 24, 26), Vector2(x, y)]
	var aim := _picture(64, 44, [sky, fruit.call(2, 0, 30, -5), fruit.call(2, 0, 50, -5), fruit.call(0, 0, 10, -5),
			[CATS_SHEET, Rect2(96, 20, 48, 36), Vector2(-12, 25)], fruit.call(2, 1, 0, 14)])
	for i in range(3):
		var dot := ColorRect.new()
		dot.position = Vector2(25 + i * 7, 22 - i * 4) * 3.0
		dot.size = Vector2(9, 9)
		aim.add_child(dot)
	return [
		[aim, "shooter.tut_1"],
		[_picture(64, 44, [beach, fruit.call(1, 2, 6, -8), fruit.call(4, 2, 24, -2), [CATS_SHEET, Rect2(96, 64, 48, 48), Vector2(-3, 14)], fruit.call(5, 0, 42, 6)]), "shooter.tut_2"],
		[_picture(64, 44, [[FIELD, Rect2(88, 222, 64, 44), Vector2.ZERO], [TRUNKS, Rect2(84, 194, 64, 30), Vector2(0, 14)],
				fruit.call(6, 2, 0, -2), fruit.call(3, 2, 20, 6), fruit.call(0, 2, 40, -2)]), "shooter.tut_3"],
	]
