extends FestivalGame

## Cat Caravan, the Desert Cat Empire's Snake (rules in CatCaravan). A swipe anywhere turns the caravan; the
## arrow keys do, too. Art: tools/desert_art/caravan.py, whose header lists every sheet.

const FIELD := preload("res://assets/desert/caravan_field.png")
const GATE := preload("res://assets/desert/caravan_gate.png")
const RUINS := preload("res://assets/desert/caravan_ruins.png")
const FINDS := preload("res://assets/desert/caravan_finds.png")
const CAMELS := preload("res://assets/desert/caravan_camels.png")
const RIDER := preload("res://assets/desert/caravan_rider.png")
const HAND := preload("res://assets/summer/coco_hand.png")

## Rows of caravan_field.png, and places on it: 0 to 180 across the middle of the screen.
const FIELD_ROWS := 400
const FIRST_ROW := 38  # What has to be on the screen: from over the gate
const LAST_ROW := 384  # to under the number of camels.
const CORNER := Vector2(10, 102)  # Of the first square,
const SQUARE := 20.0
const FOOT := 17.0  # and the row in a square that things stand on.
const GATE_AT := Vector2(68, 37)
const DOOR := Rect2(91, 72, 19, 30)
const COUNT_AT := Vector2(24, 383)  # The foot of the camel next to their number.
const HAND_AT := Vector2(90, 222)
const ZOOMS: Array[float] = [PX, 11.0 / 3.0, 10.0 / 3.0, 3.0, 8.0 / 3.0, 7.0 / 3.0, 2.0]

const SWIPE := 9.0  # Art pixels a finger has to go for a turn.
const SIDE := 0  # Views in the sheets.
const DOWN := 1
const UP := 2
const SAD := 4  # The fifth picture of each view.
const CALM := 0
const HAPPY := 1
const DIZZY := 2
const GATE_FRAMES := 17
const GATE_TIME := 0.6
const RUGS := 6
## Where the load stands on a camel, for each view.
const LOAD_AT: Array[Vector2] = [Vector2(15, 14), Vector2(17, 9), Vector2(17, 14)]
const HOP_TIME := 0.4  # A new camel hops in.
const BURST_TIME := 0.5
const PARTY_TIME := 2.2
const CONFETTI: Array[Color] = [Color("#FF6FA5"), Color("#FFD84A"), Color("#3CCFBE"), Color("#7B50C8"), Color.WHITE]
const BURST: Array[Color] = [Color("#FFE26E"), Color.WHITE, Color("#3CCFBE")]
const BAR_COLOR := Color("#FF8278")
const POINTS_COLOR := Color("#FFE26E")
const INK := Color("#5E3A20")
const STAR := Color("#FFD84A")
const SHADE := Color(0.51, 0.31, 0.16, 0.34)
const TOP_SKY := Color("#5CB8EE")
const SAND := Color("#F6DD9F")
const KEYS := {KEY_UP: Vector2i.UP, KEY_DOWN: Vector2i.DOWN, KEY_LEFT: Vector2i.LEFT, KEY_RIGHT: Vector2i.RIGHT}

var caravan := CatCaravan.new()
var _zoom := PX
var _up := 0  # The row of caravan_field.png at the top of the screen, less than 0 when there's room above it.
var _finger := -1
var _from := Vector2.ZERO  # Where its swipe began.
var _turned := false  # The player knows how: the hand goes away.
var _door := 0.0  # 0 closed, 1 open.
var _since_find := 9.0
var _since_open := 9.0
var _since_level := 9.0
var _since_bump := 9.0
var _bump_way := Vector2i.UP
var _bursts: Array[Dictionary] = []  # {"at", "age"}
var _bar: Dictionary
var _count_label: Label


func _mode() -> int:
	return GameMode.Mode.CARAVAN


func current_score() -> int:
	return caravan.score


func _over_key() -> String:
	return "caravan.over"


func _over_lines() -> Array[String]:
	return [Loc.t("jumble.reached", [caravan.level]), Loc.t("caravan.found", [UITheme.format_number(caravan.found_in_all)]), Loc.t("caravan.longest", [caravan.longest])]


func _new_run(seed_value: int) -> void:
	caravan = CatCaravan.new(seed_value)
	_bursts.clear()
	_finger = -1
	_turned = false
	_door = 0.0
	_since_find = 9.0
	_since_open = 9.0
	_since_level = 9.0
	_since_bump = 9.0


func _announce() -> void:
	_float_text(Loc.t("rhythm.ready"), Vector2(90, _row(180)), 60, Color.WHITE, 1.0)


func _process(delta: float) -> void:
	super(delta)
	(_bar["text"] as Label).text = "%s   %d/%d" % [Loc.t("jumble.level", [caravan.level]), caravan.found, caravan.goal()]
	_set_bar(_bar, float(caravan.found) / caravan.goal(), BAR_COLOR)
	_count_label.text = "x %d" % caravan.camels()
	_since_find += delta
	_since_open += delta
	_since_level += delta
	_since_bump += delta
	_door = move_toward(_door, 1.0 if caravan.is_open() else 0.0, delta / GATE_TIME)
	for b in _bursts:
		b["age"] += delta
	_bursts = _bursts.filter(func(b: Dictionary) -> bool: return b["age"] < BURST_TIME)


func _play(delta: float) -> void:
	clock += delta
	for e in caravan.tick(delta):
		_show(e)
	if caravan.is_over() and is_running():
		_finger = -1
		_end_run()


func _show(e: Dictionary) -> void:
	match e["type"]:
		"find":
			_since_find = 0.0
			var at := _foot_of(Vector2(e["at"]))
			_bursts.append({"at": at - Vector2(0, 10), "age": 0.0})
			_float_text("+%d" % e["points"], Vector2(clampf(at.x, 20.0, 160.0), _row(at.y - 46.0)), 54, POINTS_COLOR, 0.6)
			AudioManager.play_pop(0.9 + 0.05 * mini(caravan.found, 12))
		"open":
			_since_open = 0.0
			_float_text(Loc.t("caravan.open"), Vector2(90, _row(190)), 72, POINTS_COLOR, 1.3)
			AudioManager.play_unlock()
		"home":
			_float_text("+%d" % e["points"], Vector2(DOOR.end.x + 26.0, _row(DOOR.position.y + 14.0)), 44, POINTS_COLOR, 0.25)
			AudioManager.play_drop()
		"level":
			_since_level = 0.0
			_float_text(Loc.t("level.up", [caravan.level]), Vector2(90, _row(190)), 84, POINTS_COLOR, 1.2)
			AudioManager.play_wave_clear()
			_punch(_bar["back"])
		"bump":
			_since_bump = 0.0
			_bump_way = e["way"]
			AudioManager.play_concrete_crush()


# --- Touch -------------------------------------------------------------------------------------------

func _pointer(at: Vector2, finger: int, down: bool) -> void:
	if down and _finger < 0:
		_finger = finger
		_from = at
	elif not down and finger == _finger:
		_finger = -1


## A turn counts as soon as the finger went far enough, and it can go on into the next one without letting go.
func _pointer_moved(at: Vector2, finger: int) -> void:
	if finger != _finger:
		return
	var by := at - _from
	var most := maxf(absf(by.x), absf(by.y))
	if most < SWIPE:
		return
	_from = at
	if absf(by.x) > absf(by.y):
		_turn(Vector2i.RIGHT if by.x > 0.0 else Vector2i.LEFT)
	else:
		_turn(Vector2i.DOWN if by.y > 0.0 else Vector2i.UP)


func _turn(way: Vector2i) -> void:
	if caravan.turn(way):
		_turned = true
		AudioManager.play_paddle()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and KEYS.has(key.keycode) and is_running():
		_turn(KEYS[key.keycode])


## The how-to card opened while a finger was down: it doesn't count any more.
func open_tutorial() -> void:
	_finger = -1
	super()


# --- The screen --------------------------------------------------------------------------------------

func _build_more_hud() -> void:
	_bar = _make_bar(30)
	_count_label = _hud_label("x 1", 50, Color.WHITE, 14)
	_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER


func _place() -> void:
	var below := float(_foot) * PX
	var top := _home_button.position.y
	var back: Panel = _bar["back"]
	var free := top + 144.0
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
	_count_label.add_theme_font_size_override("font_size", int(13.0 * _zoom))
	_count_label.position = _to_screen(Vector2(COUNT_AT.x + 16.0, _row(COUNT_AT.y - 22.0)))
	_count_label.size = Vector2(60.0, 20.0) * _zoom


func _left() -> float:
	return roundf((size.x - float(ART_WIDTH) * _zoom) * 0.5)


func _to_art(at: Vector2) -> Vector2:
	return Vector2((at.x - _left()) / _zoom, at.y / _zoom)


func _to_screen(at: Vector2) -> Vector2:
	return Vector2(_left() + at.x * _zoom, at.y * _zoom)


## The row of the screen a row of the field is on.
func _row(field_row: float) -> float:
	return field_row - _up


## Where something in a square stands.
func _foot_of(cell: Vector2) -> Vector2:
	return CORNER + cell * SQUARE + Vector2(SQUARE * 0.5, FOOT)


# --- Painting ----------------------------------------------------------------------------------------

func _paint() -> void:
	# Everything below is in pixels of the field.
	var z := _zoom / PX
	_canvas.draw_set_transform(Vector2(_left(), -_up * _zoom), 0.0, Vector2(z, z))
	_paint_ground()
	_art(GATE, 64, 66, roundi(smoothstep(0.0, 1.0, _door) * (GATE_FRAMES - 1)), 0, GATE_AT.x, GATE_AT.y)
	if caravan.is_open() and not caravan.is_going_home():
		_paint_arrow()
	# What stands in the yard, from the back to the front.
	var things := []
	for cell: Vector2i in caravan.ruins:
		things.append([_foot_of(Vector2(cell)).y, things.size(), _paint_ruin.bind(cell, caravan.ruins[cell])])
	for cell: Vector2i in caravan.finds:
		things.append([_foot_of(Vector2(cell)).y, things.size(), _paint_find.bind(cell, caravan.finds[cell])])
	for n in range(caravan.camels()):
		var at := caravan.place(n)
		if at.y > -1.4 and at.y < CatCaravan.ROWS - 0.6:
			things.append([_foot_of(at).y + 0.3, things.size(), _paint_camel.bind(n)])
	things.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	for t: Array in things:
		(t[2] as Callable).call()
	for b in _bursts:
		_paint_burst(b)
	if _over:
		_paint_dizzy()
	_art(CAMELS, 34, 36, 0, 0, COUNT_AT.x - 17.0, COUNT_AT.y - 33.0)
	if caravan.level == 1 and not _turned and not _over:
		_paint_hand()
	if minf(_since_level, _since_open) < PARTY_TIME:
		_paint_confetti(minf(_since_level, _since_open))


func _paint_ground() -> void:
	var span := Vector2(-_left() / _zoom, (size.x - _left()) / _zoom)
	if _up < 0:  # More sky.
		_box(span.x, _up, span.y - span.x, -_up, TOP_SKY)
	_paint_field(-30.0, 0.0, 240.0, 1.0)
	# On both sides the desert goes on: only the empty edges of the picture, there and back.
	var left := -30.0
	var right := 210.0
	var turn := -1.0
	while left > span.x or right < span.y:
		left -= 24.0
		_paint_field(left, 0.0, 24.0, turn)
		_paint_field(right, 216.0, 24.0, turn)
		right += 24.0
		turn = -turn
	_box(span.x, FIELD_ROWS, span.y - span.x, 80, SAND)  # By the phone's bottom edge.


func _paint_field(x: float, from: float, wide: float, turn: float) -> void:
	_canvas.draw_texture_rect_region(FIELD, Rect2(x * PX, 0, wide * PX * turn, FIELD_ROWS * PX), Rect2(from, 0, wide, FIELD_ROWS))


func _shadow(x: float, y: float, half: float) -> void:
	x = roundf(x)
	y = roundf(y)
	_box(x - half + 2.0, y - 3.0, half * 2.0 - 4.0, 1, SHADE)
	_box(x - half, y - 2.0, half * 2.0, 4, SHADE)
	_box(x - half + 2.0, y + 2.0, half * 2.0 - 4.0, 1, SHADE)


## Shows where to go once the gate is open.
func _paint_arrow() -> void:
	var x := DOOR.get_center().x - 0.5
	var y := CORNER.y + 8.0 + roundf(2.0 * sin(_time * 9.0))
	for edge in [1.0, 0.0]:
		var color := INK if edge > 0.0 else POINTS_COLOR
		for i in range(7):
			_box(x - i - edge, y - 7.0 + i - edge, i * 2.0 + 1.0 + edge * 2.0, 1.0 + edge * 2.0, color)
		_box(x - 3.0 - edge, y - edge, 7.0 + edge * 2.0, 7.0 + edge * 2.0, color)


func _paint_ruin(cell: Vector2i, kind: int) -> void:
	var at := _foot_of(Vector2(cell))
	if kind == CatCaravan.HEAD:
		at.x += SQUARE * 0.5
	_shadow(at.x + 2.0, at.y, 19.0 if kind == CatCaravan.HEAD else 10.0)
	_art(RUINS, 40, 44, kind, 0, at.x - 20.0, at.y - 40.0)


func _paint_find(cell: Vector2i, kind: int) -> void:
	var at := _foot_of(Vector2(cell))
	_shadow(at.x, at.y, 7.0)
	_art(FINDS, 18, 18, kind, 0, at.x - 9.0, at.y - 19.0 + 1.5 * sin(_time * 4.0 + cell.x))
	var glint := fposmod(_time * 1.3 + cell.x * 0.37, 1.5)
	if glint < 0.4:
		var arm := 2.0 if glint > 0.1 and glint < 0.3 else 1.0
		_box(at.x + 6.0 - arm, at.y - 14.0, arm * 2.0 + 1.0, 1, Color.WHITE)
		_box(at.x + 6.0, at.y - 14.0 - arm, 1, arm * 2.0 + 1.0, Color.WHITE)


## One camel with what's on it: the cat on the first, a treasure on every other one.
func _paint_camel(n: int) -> void:
	var place := caravan.place(n)
	var way := caravan.way(n)
	var at := _foot_of(place)
	if n == 0 and _over:  # It bounces back a little.
		at += Vector2(_bump_way) * 7.0 * maxf(0.0, 1.0 - absf(_since_bump - 0.07) / 0.16)
	var view := SIDE if way.x != 0 else DOWN if way.y > 0 else UP
	var left := way.x < 0
	var walks := is_running() and caravan.wait <= 0.0
	var step := int(clock * (7.0 + caravan.speed()) + n * 2) % 4 if walks else 0
	var bob := step % 2
	if n == caravan.camels() - 1 and _since_find < HOP_TIME and n > 0:
		bob += roundi(7.0 * sin(PI * _since_find / HOP_TIME))
	if _over and n > 0:  # The bump goes through the whole caravan.
		var shake := (_since_bump - n * 0.05) / 0.25
		if shake > 0.0 and shake < 1.0:
			bob += roundi(3.0 * sin(PI * shake))
	var inside := place.y < 0.0
	var tint := Color.WHITE
	if inside:  # In the dark of the gate.
		tint = Color.WHITE.lerp(Color(0.25, 0.25, 0.25), clampf(-place.y, 0.0, 1.0))
	else:
		_shadow(at.x, at.y, 9.0)
	var corner := Vector2(at.x - 17.0, at.y - 33.0 - bob).round()
	var rug := 0 if n == 0 else 1 + caravan.carried[n - 1] % (RUGS - 1)
	_part(CAMELS, Rect2((view * 5 + (SAD if _over else step)) * 34, rug * 36, 34, 36), corner, left, tint, inside)
	var on: Vector2 = LOAD_AT[view]
	if left:
		on.x = 33.0 - on.x
	if n == 0:
		var mood := DIZZY if _over else HAPPY if _since_find < 0.6 or caravan.is_going_home() else CALM
		var cat := DOWN if _over and view == UP else view  # So its face can be seen.
		_part(RIDER, Rect2(cat * 20, mood * 22, 20, 22), corner + on - Vector2(10, 18 - bob % 2), left, tint, inside)
	else:
		_part(FINDS, Rect2(caravan.carried[n - 1] * 18, 18, 18, 18), corner + on - Vector2(9, 17), left, tint, inside)
	if view == DOWN:  # Its head is in front of all that.
		_part(CAMELS, Rect2((view * 5 + (SAD if _over else step)) * 34, rug * 36 + 8, 34, 12), corner + Vector2(0, 8), false, tint, inside)


## A piece of a sheet, mirrored or not. In the gate only what the door leaves to be seen.
func _part(sheet: Texture2D, region: Rect2, at: Vector2, mirrored: bool, tint: Color, inside: bool) -> void:
	at = at.round()
	if inside and at.y < DOOR.position.y:
		var cut := minf(DOOR.position.y - at.y, region.size.y)
		if cut >= region.size.y:
			return
		at.y += cut
		region.position.y += cut
		region.size.y -= cut
	var wide := region.size.x * (-1.0 if mirrored else 1.0)
	_canvas.draw_texture_rect_region(sheet, Rect2(at.x * PX, at.y * PX, wide * PX, region.size.y * PX), region, tint)


func _paint_burst(b: Dictionary) -> void:
	var age: float = b["age"]
	var at: Vector2 = b["at"]
	for i in range(12):
		var angle := i * 2.4 + at.x
		var speed := 22.0 + fposmod(i * 23.7 + at.y, 33.0)
		var big := 3 if age < 0.2 and i % 2 == 1 else 2
		_box(roundf(at.x + cos(angle) * speed * age), roundf(at.y + sin(angle) * speed * age + 60.0 * age * age), big, big, BURST[i % 3])


## Stars round the cat's head, and dust where it bumped.
func _paint_dizzy() -> void:
	var at := _foot_of(caravan.place(0))
	if _since_bump < 0.45:
		for i in range(9):
			var far := 6.0 + 34.0 * _since_bump
			var spot := (at + Vector2(cos(i * 0.7) * far, -10.0 + sin(i * 0.7) * far * 0.7)).round()
			_box(spot.x - 2.0, spot.y - 1.0, 5, 3, SHADE)
	for i in range(4):
		var angle := _since_bump * 5.0 + i * PI * 0.5
		var spot := (at + Vector2(13.0 * cos(angle), -41.0 + 4.0 * sin(angle))).round()
		_box(spot.x - 2.0, spot.y - 1.0, 5, 3, INK)
		_box(spot.x - 1.0, spot.y - 2.0, 3, 5, INK)
		_box(spot.x - 1.0, spot.y, 3, 1, STAR)
		_box(spot.x, spot.y - 1.0, 1, 3, STAR)


## Until the first turn a hand shows how to swipe.
func _paint_hand() -> void:
	var t := fposmod(_time, 1.6)
	if t > 1.3:
		return
	var x := HAND_AT.x - 22.0 + 44.0 * smoothstep(0.0, 1.0, (t - 0.25) / 0.7)
	for i in range(6):
		var back := x - 5.0 * i
		if back > HAND_AT.x - 24.0:
			var half := 2.0 if i < 3 else 1.0
			_box(roundf(back) - half, HAND_AT.y - half, half * 2.0, half * 2.0, Color(1, 1, 1, 0.8))
	_art(HAND, 30, 44, 0, 0, x - 11.0, HAND_AT.y)


func _paint_confetti(since: float) -> void:
	for i in range(46):
		var a := fposmod(i * 0.618034, 1.0)
		var b := fposmod(i * 0.754878, 1.0)
		var t := since - a * 0.5
		if t > 0.0 and t < 1.6:
			_box(roundf(4.0 + b * 172.0), roundf(50.0 + a * 50.0 + 85.0 * t + 9.0 * sin(t * 5.0 + i)), 3, 3, CONFETTI[i % CONFETTI.size()])


# --- How-to card -------------------------------------------------------------------------------------

func _tutorial_rows() -> Array:
	var sand := [FIELD, Rect2(60, 130, 64, 44), Vector2.ZERO]
	var camel := func(view: int, step: int, rug: int, x: int, y: int) -> Array:
		return [CAMELS, Rect2((view * 5 + step) * 34, rug * 36, 34, 36), Vector2(x, y)]
	var thing := func(kind: int, x: int, y: int) -> Array:  # On a camel at (x, y) seen from the side.
		return [FINDS, Rect2(kind * 18, 18, 18, 18), Vector2(x + 6, y - 3)]
	return [
		[_picture(64, 44, [sand, camel.call(SIDE, 1, 0, -4, 6), [RIDER, Rect2(0, 0, 20, 22), Vector2(1, 2)], [HAND, Rect2(0, 0, 30, 44), Vector2(36, 14)]]), "caravan.tut_1"],
		[_picture(64, 44, [sand, camel.call(SIDE, 2, 2, -11, 6), thing.call(1, -11, 6), camel.call(SIDE, 1, 0, 9, 6), [RIDER, Rect2(0, 22, 20, 22), Vector2(14, 2)], [FINDS, Rect2(72, 0, 18, 18), Vector2(45, 20)]]), "caravan.tut_2"],
		[_picture(64, 44, [sand, [RUINS, Rect2(80, 0, 40, 44), Vector2(30, 0)], camel.call(SIDE, SAD, 0, 2, 7), [RIDER, Rect2(0, 44, 20, 22), Vector2(7, 3)]]), "caravan.tut_3"],
	]
