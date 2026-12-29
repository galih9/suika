extends FestivalGame

## Build the Igloo, a mini-game of the Winter Skiing Resort (rules in IglooStack). Four buttons move, turn
## and drop the blocks, and a tap on the hold card puts one aside. Full rows turn to ice and fly up to
## the cats, who build an igloo out of them.
## Art: tools/igloo_art/make_sheets.py, whose header lists every sheet.

const FIELD := preload("res://assets/ski/igloo_field.png")
const SIDE := preload("res://assets/ski/igloo_side.png")
const FRAME := preload("res://assets/ski/igloo_frame.png")
const BLOCKS := preload("res://assets/ski/igloo_blocks.png")
const SMALL := preload("res://assets/ski/igloo_small.png")
const STAGES := preload("res://assets/ski/igloo_stages.png")
const HUT := preload("res://assets/ski/igloo_hut.png")
const BRICK := preload("res://assets/ski/igloo_brick.png")
const BUILDERS := preload("res://assets/ski/igloo_cats.png")

## Places on igloo_field.png: 0 to 180 across the middle of the screen.
const FIELD_ROWS := 400
const BOARD := Vector2i(8, 124)  # The corner of the cell (0, 0).
const CELL := 12
const FRAME_ROW := 112
const FIRST_ROW := 38  # The flag of the igloo: this has to be on the screen under the bar,
const LAST_ROW := 386  # and so do the buttons, down to here.
const IGLOO := Vector2(90, 92)  # The middle of its floor.
const LIT := 9  # The last column of igloo_stages.png.
const HUTS: Array[Vector2] = [Vector2(42, 72), Vector2(135, 69), Vector2(54, 66), Vector2(124, 65)]
const CATS_AT: Array[Vector2] = [Vector2(3, 51), Vector2(129, 51), Vector2(133, 226)]
const NEXT_CARD := Rect2(140, 126, 37, 65)
const HOLD_CARD := Rect2(140, 202, 37, 30)
const NEXT_ROWS: Array[int] = [144, 163, 179]
const BUTTONS := {
	"left": Rect2(6, 352, 40, 31), "right": Rect2(49, 352, 40, 31), "turn": Rect2(92, 352, 40, 31), "drop": Rect2(135, 352, 40, 31),
}
const BUTTON_ICONS := {"left": "arrow_left", "right": "arrow_right", "turn": "turn", "drop": "drop"}
## The bigger the better, whatever fits. Thirds of a unit are whole pixels on most phones.
const ZOOMS: Array[float] = [4.0, 11.0 / 3.0, 10.0 / 3.0, 3.0, 8.0 / 3.0, 7.0 / 3.0, 2.0]

const REPEAT_AFTER := 0.2  # Holding left or right down goes on moving...
const REPEAT_EVERY := 0.055  # ...this often.
const PRESS_TIME := 0.1  # A button stays down for at least this long.

const SWEEP := 0.03  # The cold runs along a row, seconds from cell to cell.
const FROST := 0.14  # And each cell takes this long to freeze.
const FLY_TIME := 0.5  # A block's way up to the igloo.
const FLY_ROW := 0.12  # One row after the other,
const FLY_CELL := 0.012  # and one block after the other.
const DOWN_TIME := 0.2  # What's left comes down.
const TRAIL_TIME := 0.16
const PUFF_TIME := 0.22
const DONE_TIME := 1.75  # The finished igloo is looked at,
const MOVE_TIME := 0.6  # and then moves back to the village.
const CHEER_TIME := 2.0  # Seconds the cats cheer after a full row.

const BAR_COLOR := Color("#7ACCFA")
const COLD := Color("#BEECFF")
const COLD_DARK := Color("#1C3478")
const DEEP_SKY := Color("#6DB4E6")
const TINTS: Array[Color] = [
	Color("#FFA6C8"), Color("#FFDF7A"), Color("#C4A0FA"), Color("#97E8A4"), Color("#FF9F94"), Color("#8FB6FF"), Color("#FFBC80"),
]

var stack := IglooStack.new()
var _zoom := PX
var _up := 0  # The row of igloo_field.png at the top of the screen, less than 0 when there's room above it.
var _bar: Dictionary
var _next_label: Label
var _hold_label: Label
var _cards := {}  # Name -> Panel
var _fingers := {}  # Finger -> the button it's on
var _pressed := {}  # Button -> seconds since
var _repeat := 0.0
## What the igloo looks like, which follows the rules once the blocks have arrived.
var _built := 0
var _village := 0
var _flying: Array[Dictionary] = []  # {"from", "row": its place among the rows that fly, "stage", "age"}
var _puffs: Array[Dictionary] = []  # {"at", "age"}
var _trail := {}  # {"cells", "from", "kind", "age"}
var _falling_down := {}  # {"rows", "age"}: the pile, after the rows below it have gone.
var _done_for := -1.0  # Seconds since the igloo was finished, -1 when it isn't.
var _done_wait := 0.0  # Until its last blocks are there.
var _cheer := 0.0
var _flakes: Array[Vector3] = []


func _mode() -> int:
	return GameMode.Mode.IGLOO


func current_score() -> int:
	return stack.score


func _over_key() -> String:
	return "igloo.over"


func _over_lines() -> Array[String]:
	return [Loc.t("igloo.built", [UITheme.format_number(stack.igloos)])]


func _new_run(seed_value: int) -> void:
	stack = IglooStack.new(seed_value)
	_fingers.clear()
	_pressed.clear()
	_built = 0
	_village = 0
	_flying.clear()
	_puffs.clear()
	_trail = {}
	_falling_down = {}
	_done_for = -1.0
	_done_wait = 0.0
	_cheer = 0.0
	if _flakes.is_empty():
		var rng := RandomNumberGenerator.new()
		rng.seed = 5
		for i in range(60):
			_flakes.append(Vector3(rng.randf_range(-30.0, 210.0), rng.randf_range(0.0, 200.0), rng.randf_range(7.0, 15.0)))


func _announce() -> void:
	_float_text(Loc.t("rhythm.ready"), Vector2(68, _row(210)), 60, Color.WHITE, 1.2)


func _process(delta: float) -> void:
	super(delta)
	if _over:
		_move_effects(delta)
	var rows := _built if _done_for < DONE_TIME else 0
	(_bar["text"] as Label).text = "%s   %d/%d" % [Loc.t("igloo.bar", [_village + 1]), rows, IglooStack.ROWS_PER_IGLOO]
	_set_bar(_bar, float(rows) / IglooStack.ROWS_PER_IGLOO, BAR_COLOR)
	for button: String in BUTTONS:
		if _pressed.has(button):
			_pressed[button] += delta
			if _pressed[button] > PRESS_TIME and not _fingers.values().has(button):
				_pressed.erase(button)
	if _pressed.has("hold"):
		_pressed["hold"] += delta
		if _pressed["hold"] > PRESS_TIME:
			_pressed.erase("hold")
	for card: String in _cards:
		_show_card(card)


func _play(delta: float) -> void:
	clock += delta
	_hold_down(delta)
	_show(stack.tick(delta))
	_move_effects(delta)
	if stack.is_over():
		_fingers.clear()
		_trail = {}
		_end_run()


# --- What happened -----------------------------------------------------------------------------------

func _show(events: Array[Dictionary]) -> void:
	for e in events:
		match e["type"]:
			"land":
				var lowest := {}
				for c: Vector2i in e["cells"]:
					lowest[c.x] = maxi(c.y, lowest.get(c.x, -1))
				for x: int in lowest:
					_puffs.append({"at": Vector2i(x, lowest[x]), "age": 0.0})
				AudioManager.play_drop()
			"rows":
				var rows: Array = e["rows"]
				_cheer = CHEER_TIME
				var at := Vector2(68, _row(BOARD.y + maxi(int(rows[0]) - 4, 2) * CELL))
				_float_text(Loc.t("igloo.rows_%d" % rows.size()), at, 58, COLD, 0.9)
				_float_text("+%d" % e["points"], at + Vector2(0, 15), 46, Color.WHITE, 0.9)
				AudioManager.play_merge(rows.size() * 2)
			"gone":
				var rows: Array = e["rows"]
				for i in range(rows.size()):
					for x in range(IglooStack.COLS):
						# The lowest row goes first.
						_flying.append({"from": Vector2i(x, rows[rows.size() - 1 - i]), "row": i, "stage": mini(int(e["from"]) + i + 1, IglooStack.ROWS_PER_IGLOO), "age": 0.0})
				_falling_down = {"rows": rows, "age": 0.0}
				AudioManager.play_whoosh()
			"igloo":
				_done_wait = FLY_TIME + FLY_ROW * 3.0


## What's left after an igloo is done counts for the next one.
func _move_effects(delta: float) -> void:
	_cheer = maxf(_cheer - delta, 0.0)
	for f in _flying:
		var before := _way(f)
		f["age"] += delta
		if before < 1.0 and _way(f) >= 1.0 and int(f["from"].x) == IglooStack.COLS - 1:
			if _done_for < 0.0:
				_built = maxi(_built, f["stage"])
			AudioManager.play_pop(0.9 + 0.08 * float(f["stage"]))
	_flying = _flying.filter(func(f: Dictionary) -> bool: return _way(f) < 1.0)
	for p in _puffs:
		p["age"] += delta
	_puffs = _puffs.filter(func(p: Dictionary) -> bool: return p["age"] < PUFF_TIME)
	if not _trail.is_empty():
		_trail["age"] += delta
		if _trail["age"] > TRAIL_TIME:
			_trail = {}
	if not _falling_down.is_empty():
		_falling_down["age"] += delta
		if _falling_down["age"] > DOWN_TIME:
			_falling_down = {}
	if _done_wait > 0.0:
		_done_wait -= delta
		if _done_wait <= 0.0:
			_built = IglooStack.ROWS_PER_IGLOO
			_done_for = 0.0
			_float_text(Loc.t("igloo.done"), Vector2(68, _row(172)), 64, UITheme.GOLD, 1.3)
			_float_text("+%d" % IglooStack.IGLOO_POINTS, Vector2(68, _row(190)), 50, Color.WHITE, 1.3)
			AudioManager.play_wave_clear()
			_punch(_bar["back"])
	elif _done_for >= 0.0:
		_done_for += delta
		if _done_for >= DONE_TIME + MOVE_TIME:
			_done_for = -1.0
			_village = stack.igloos
			_built = stack.igloo_rows()


## How far a frozen block has come, 0 (or less, it's waiting) to 1.
func _way(f: Dictionary) -> float:
	return (float(f["age"]) - FLY_ROW * int(f["row"]) - FLY_CELL * int(f["from"].x)) / FLY_TIME


# --- Touch -------------------------------------------------------------------------------------------

func _pointer(at: Vector2, finger: int, down: bool) -> void:
	if not down:
		_fingers.erase(finger)
		return
	var spot := at + Vector2(0, _up)
	for button: String in BUTTONS:
		if (BUTTONS[button] as Rect2).grow(1.5).has_point(spot):
			_fingers[finger] = button
			_press(button)
			return
	if HOLD_CARD.grow_individual(3, 8, 3, 6).has_point(spot):
		_press("hold")


func _press(button: String) -> void:
	_pressed[button] = 0.0
	_repeat = REPEAT_AFTER
	match button:
		"left", "right":
			if stack.move(-1 if button == "left" else 1):
				AudioManager.play_pop(1.5)
		"turn":
			if stack.rotate():
				AudioManager.play_pop(1.8)
		"drop":
			_drop()
		"hold":
			if stack.hold():
				AudioManager.play_pop(1.1)


func _drop() -> void:
	if not stack.is_falling():
		return
	var end := stack.landing()
	if end.y - stack.at.y > 1:
		_trail = {"cells": stack.cells(end), "from": stack.at.y - end.y, "kind": stack.kind, "age": 0.0}
	_show(stack.drop())


## The newest finger on left or right goes on moving the piece.
func _hold_down(delta: float) -> void:
	var way := 0
	for button: String in _fingers.values():
		if button == "left" or button == "right":
			way = -1 if button == "left" else 1
	if way == 0:
		return
	_repeat -= delta
	while _repeat <= 0.0:
		_repeat += REPEAT_EVERY
		if not stack.move(way):
			_repeat = 0.0
			return


## The arrow keys, for playing on a computer.
func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or not is_running():
		return
	match key.keycode:
		KEY_LEFT: _press("left")
		KEY_RIGHT: _press("right")
		KEY_UP when not key.echo: _press("turn")
		KEY_DOWN, KEY_SPACE when not key.echo: _press("drop")
		KEY_C when not key.echo: _press("hold")
		_: return
	get_viewport().set_input_as_handled()


## The how-to card opened while a finger was down: it doesn't count any more.
func open_tutorial() -> void:
	_fingers.clear()
	super()


# --- The screen --------------------------------------------------------------------------------------

func _build_more_hud() -> void:
	_bar = _make_bar(28)
	for button: String in BUTTONS:
		var panel := _make_card(button)
		panel.add_child(PixelIcons.make_rect(BUTTON_ICONS[button], 60.0, UITheme.TEXT_DARK))
	_make_card("hold")
	_make_card("next")
	_next_label = _hud_label(Loc.t("game.next"), 22, Color.WHITE, 9)
	_hold_label = _hud_label(Loc.t("igloo.hold"), 22, Color.WHITE, 9)
	for label: Label in [_next_label, _hold_label]:
		label.size = Vector2(160.0, 30.0)
	# The pieces are painted on top of the cards.
	var pieces := _layer()
	pieces.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pieces.draw.connect(_paint_pieces.bind(pieces))
	_canvas.draw.connect(pieces.queue_redraw)


func _make_card(what: String) -> Panel:
	var panel := Panel.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	_cards[what] = panel
	return panel


func _card_rect(what: String) -> Rect2:
	if what == "next":
		return NEXT_CARD
	return HOLD_CARD if what == "hold" else BUTTONS[what]


## A card goes down under the finger.
func _show_card(what: String) -> void:
	var panel: Panel = _cards[what]
	var down := _pressed.has(what)
	if not panel.has_meta("down") or panel.get_meta("down") != down:
		panel.set_meta("down", down)
		panel.add_theme_stylebox_override("panel", UITheme.make_chunky_style(Color("#D6E8FA") if down else UITheme.CARD_WHITE, Color("#9EBEE2"), 20, down))
	var sink := 6.0 if down else 0.0
	var rect := _card_rect(what)
	var at := _to_screen(rect.position - Vector2(0, _up))
	panel.position = at + Vector2(0, sink)
	panel.size = rect.size * _zoom - Vector2(0, sink)
	if panel.get_child_count() > 0:
		var icon: Control = panel.get_child(0)
		icon.size = Vector2.ONE * minf(minf(panel.size.x, rect.size.y * _zoom) * 0.62, 72.0)
		icon.position = Vector2((panel.size.x - icon.size.x) * 0.5, (rect.size.y * _zoom - 9.0 - icon.size.y) * 0.5)


func _place() -> void:
	var below := float(_foot) * PX
	var top := _home_button.position.y
	var back: Panel = _bar["back"]
	var free := top + 142.0
	if _wide:
		back.position = Vector2(size.x - 24.0 - SIDE_W, top + 84.0)
		back.size = Vector2(SIDE_W, 44.0)
		_challenge_label.position.y = top + 140.0
		free = top
	else:
		_score_label.position = Vector2(size.x - 24.0 - 380.0, top - 4.0)
		_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_leaderboard_button.place(top, size.x)  # The score is out of its way here.
		back.position = Vector2(24.0, top + 92.0)
		back.size = Vector2(size.x - 48.0, 44.0)
		if not _challenge.is_empty():
			_challenge_label.position.y = top + 142.0
			free += 36.0
	_zoom = ZOOMS[-1]
	for z in ZOOMS:
		if (size.y - below - free) / z >= LAST_ROW - FIRST_ROW:
			_zoom = z
			break
	# Room that's left goes above the scene and below the buttons.
	var last := mini(LAST_ROW + floori(((size.y - below - free) / _zoom - (LAST_ROW - FIRST_ROW)) * 0.3), FIELD_ROWS)
	_up = last - floori((size.y - below) / _zoom)
	for card: String in _cards:
		_show_card(card)
	_next_label.position = _to_screen(Vector2(NEXT_CARD.get_center().x, _row(NEXT_CARD.position.y + 1.0))) - _next_label.size * 0.5
	_hold_label.position = _to_screen(Vector2(HOLD_CARD.get_center().x, _row(HOLD_CARD.position.y + 1.0))) - _hold_label.size * 0.5


func _left() -> float:
	return roundf((size.x - float(ART_WIDTH) * _zoom) * 0.5)


func _to_art(at: Vector2) -> Vector2:
	return Vector2((at.x - _left()) / _zoom, at.y / _zoom)


func _to_screen(at: Vector2) -> Vector2:
	return Vector2(_left() + at.x * _zoom, at.y * _zoom)


func _row(field_row: float) -> float:
	return field_row - float(_up)


# --- Painting ----------------------------------------------------------------------------------------

func _paint() -> void:
	# Everything below is in pixels of the field.
	var z := _zoom / PX
	_canvas.draw_set_transform(Vector2(_left(), -_up * _zoom), 0.0, Vector2(z, z))
	_paint_ground()
	_paint_village()
	_paint_igloo()
	_paint_cats()
	_paint_snow()
	_canvas.draw_texture_rect(FRAME, Rect2(0, FRAME_ROW * PX, 140 * PX, 240 * PX), false)
	_paint_board()
	if stack.is_falling():
		_paint_piece()
	_paint_puffs()
	for f in _flying:
		_paint_flying(f)


func _paint_ground() -> void:
	var span := Vector2(-_left() / _zoom, (size.x - _left()) / _zoom)
	if _up < 0:  # More sky.
		_box(span.x, _up, span.y - span.x, -_up, DEEP_SKY)
	_paint_field(FIELD, -30.0, 1.0)
	# On both sides the woods go on, mirrored each time so there is no seam.
	var left := -30.0
	var right := 210.0
	var turned := -1.0
	while left > span.x or right < span.y:
		left -= 240.0
		for x: float in [left, right]:
			_paint_field(SIDE, x, turned)
		right += 240.0
		turned = -turned
	_box(span.x, FIELD_ROWS, span.y - span.x, 40, Color("#D8E7F6"))  # By the phone's bottom edge.


func _paint_field(place: Texture2D, x: float, turned: float) -> void:
	_canvas.draw_texture_rect_region(place, Rect2(x * PX, 0, 240 * PX * turned, FIELD_ROWS * PX), Rect2(0, 0, 240, FIELD_ROWS))


## The finished igloos of this run, the first few of them.
func _paint_village() -> void:
	for i in range(mini(_village, HUTS.size()) - 1, -1, -1):
		var hut := HUT.get_size()
		_art(HUT, int(hut.x), int(hut.y), 0, 0, HUTS[i].x - hut.x * 0.5, HUTS[i].y - hut.y * 0.72)


func _paint_igloo() -> void:
	if _done_for < DONE_TIME:
		var hit := 1 if _flying.any(func(f: Dictionary) -> bool: return _way(f) > 0.88) else 0
		_art(STAGES, 96, 82, LIT if _done_for >= 0.0 else _built, 0, IGLOO.x - 48, IGLOO.y - 54 + hit)
		if _done_for > 0.35:
			if int(_done_for * 2.2) % 3 != 2:  # Somebody lives here already.
				for x: int in [86, 92]:
					_box(x, 106, 2, 2, Color("#5A2C1E"))
			_paint_confetti(_done_for - 0.1)
		return
	# Off to the village it goes, and the next plot is there.
	_art(STAGES, 96, 82, 0, 0, IGLOO.x - 48, IGLOO.y - 54)
	var k := clampf((_done_for - DONE_TIME) / MOVE_TIME, 0.0, 1.0)
	var q := 1.0 - (1.0 - k) * (1.0 - k)
	var home := HUTS[mini(_village, HUTS.size() - 1)]
	var big := lerpf(1.0, 0.3, q)
	var at := IGLOO.lerp(home, q) - Vector2(48, 54) * big - Vector2(0, 16.0 * sin(PI * k))
	_canvas.draw_texture_rect_region(STAGES, Rect2(at * PX, Vector2(96, 82) * big * PX), Rect2(96 * LIT, 0, 96, 82))


func _paint_confetti(age: float) -> void:
	if age > 1.6:
		return
	for i in range(26):
		var turned := lerpf(-2.7, -0.45, fposmod(float(i) * 0.618, 1.0))
		var speed := lerpf(50.0, 105.0, fposmod(float(i) * 0.377, 1.0))
		var at := Vector2(90, 66) + Vector2(cos(turned), sin(turned)) * speed * age + Vector2(0, 75.0 * age * age)
		if at.y < FRAME_ROW:
			_box(roundf(at.x), roundf(at.y), 2, 2, TINTS[i % TINTS.size()])


func _paint_cats() -> void:
	for i in range(CATS_AT.size()):
		var at := CATS_AT[i]
		var pose := 0
		var hop := 0
		if _over:
			pose = 3
		elif _done_for >= 0.0 or _cheer > 0.0:
			pose = 2
			hop = roundi(absf(sin((_time + i * 0.3) * 8.0)) * (5.0 if _done_for >= 0.0 else 3.0))
		else:
			hop = 1 if sin(_time * 3.2 + i * 1.6) > 0.3 else 0
		_oval(at + Vector2(24, 53), Vector2(12, 3), Color(0.27, 0.43, 0.67, 0.27))
		var turned := i != 0  # They look at the igloo and the board.
		_canvas.draw_texture_rect_region(BUILDERS, Rect2(at.x * PX, (at.y - hop) * PX, 48 * PX * (-1.0 if turned else 1.0), 56 * PX), Rect2(pose * 48, i * 56, 48, 56))
		if i < 2 and pose == 0:  # A block each, ready to be put in place.
			_canvas.draw_texture_rect(BRICK, Rect2((at.x + (7.0 if turned else 31.0)) * PX, (at.y + 24.0 - hop) * PX, 11 * PX, 9 * PX), false)


func _paint_snow() -> void:
	for i in range(_flakes.size()):
		var f := _flakes[i]
		var y := fposmod(f.y + f.z * _time, float(LAST_ROW)) if i % 2 == 0 else fposmod(f.y + f.z * _time, float(FRAME_ROW))
		var s := 2 if i % 5 == 0 else 1
		_box(roundf(f.x + 3.0 * sin(_time * 0.9 + i)), roundf(y), s, s, Color(1, 1, 1, 0.92))


## A block of ice: `row` is the piece's kind, or KINDS for a frozen one.
func _paint_block(row: int, links: int, x: float, y: float, look: int, alpha := 1.0) -> void:
	var col := links
	if row == IglooStack.SQUARE:
		col = {3: 16, 6: 17, 12: 18, 9: 19}.get(links, links)  # No notch in the middle of the square one.
	_canvas.draw_texture_rect_region(BLOCKS, Rect2((BOARD.x + x * CELL) * PX, (BOARD.y + y * CELL) * PX, CELL * PX, CELL * PX), Rect2(col * CELL, (look % 3 * 8 + row) * CELL, CELL, CELL), Color(1, 1, 1, alpha))


func _paint_board() -> void:
	var fall := 0.0
	var gone: Array = []
	if not _falling_down.is_empty():
		gone = _falling_down["rows"]
		var k := clampf(float(_falling_down["age"]) / DOWN_TIME, 0.0, 1.0)
		fall = 1.0 - k * k
	for c: Vector2i in stack.board:
		if c.y < 0 and not _over:
			continue
		var what: Dictionary = stack.board[c]
		var y := float(c.y)
		if not gone.is_empty():
			# Go back up through the rows that were taken out, to where this block was.
			var was := c.y - gone.size()
			for r: int in gone:
				if r <= was:
					was += 1
			y = lerpf(float(c.y), float(was), fall)
		var look := absi(c.x * 3 + c.y)
		_paint_block(what["kind"], what["links"], c.x, y, look)
		if stack.freezing.has(c.y):
			var cold := clampf((stack.frozen_for - c.x * SWEEP) / FROST, 0.0, 1.0)
			if cold > 0.0:
				_paint_block(IglooStack.KINDS, 0, c.x, y, look, cold)
	for row in stack.freezing:
		_paint_glint(row)


## The cold light that runs along a full row, and the sparks behind it.
func _paint_glint(row: int) -> void:
	var y := BOARD.y + row * CELL
	var head := stack.frozen_for / (SWEEP * IglooStack.COLS + FROST) * IglooStack.COLS * CELL
	for i in range(-3, 4):
		var x := roundf(head) + i
		if x >= 0 and x < IglooStack.COLS * CELL:
			_box(BOARD.x + x, y, 1, CELL, Color(1, 1, 1, 0.86 - absi(i) * 0.22))
	for i in range(12):
		var at := Vector2i(posmod(i * 47 + row * 31, 116) + 2, posmod(i * 29 + row * 7, 10) + 1)
		var age := stack.frozen_for - at.x / 120.0 * 0.34 - 0.06 - 0.02 * (i % 4)
		if age > 0.0 and age < 0.2:
			var r := 2 if age > 0.06 and age < 0.14 else 1
			_box(BOARD.x + at.x - r, y + at.y, r * 2 + 1, 1, Color.WHITE)
			_box(BOARD.x + at.x, y + at.y - r, 1, r * 2 + 1, Color.WHITE)


func _paint_piece() -> void:
	var cells := stack.cells()
	var tint := TINTS[stack.kind]
	# Where it will land.
	for c in stack.cells(stack.landing()):
		if c.y < 0:
			continue
		var x := BOARD.x + c.x * CELL
		var y := BOARD.y + c.y * CELL
		_box(x, y, CELL, CELL, Color(tint, 0.18))
		var links := IglooStack.links_in(cells, c - stack.landing() + stack.at)
		if not links & 1:
			_box(x, y, CELL, 1, Color(tint, 0.85))
		if not links & 2:
			_box(x + CELL - 1, y, 1, CELL, Color(tint, 0.85))
		if not links & 4:
			_box(x, y + CELL - 1, CELL, 1, Color(tint, 0.85))
		if not links & 8:
			_box(x, y, 1, CELL, Color(tint, 0.85))
	for i in range(cells.size()):
		if cells[i].y >= 0:
			_paint_block(stack.kind, IglooStack.links_in(cells, cells[i]), cells[i].x, cells[i].y, i)


func _paint_puffs() -> void:
	if not _trail.is_empty():  # The streak of a quick drop.
		var fade := 1.0 - float(_trail["age"]) / TRAIL_TIME
		var tops := {}
		for c: Vector2i in _trail["cells"]:
			tops[c.x] = mini(c.y, tops.get(c.x, IglooStack.ROWS))
		for x: int in tops:
			var from := maxi(int(tops[x]) + int(_trail["from"]), 0)
			var steps := (int(tops[x]) - from) * 2
			for i in range(steps):
				_box(BOARD.x + x * CELL, BOARD.y + from * CELL + i * 6, CELL, 6, Color(TINTS[_trail["kind"]], 0.45 * fade * (i + 1) / steps))
	for p in _puffs:
		var k := float(p["age"]) / PUFF_TIME
		var at: Vector2i = p["at"]
		for i in range(3):
			var s := 2 if k < 0.55 else 1
			_box(BOARD.x + at.x * CELL + 2 + i * 4 + roundf((i - 1) * 2.6 * k), BOARD.y + (at.y + 1) * CELL - 2 - roundf(2.2 * k * (1 + i % 2)), s, s, Color(0.92, 0.96, 1.0, 1.0 - k))


func _paint_flying(f: Dictionary) -> void:
	var way := _way(f)
	var from: Vector2i = f["from"]
	if way <= 0.0:
		_paint_block(IglooStack.KINDS, 0, from.x, from.y, absi(from.x * 3 + from.y))
		return
	# To its place on the edge of the wall, which is higher and narrower for every row.
	var stage: int = f["stage"]
	var angle := minf(stage * 0.224, 1.4)
	var ring := Vector2(38.0 * cos(angle), 45.0 * sin(angle)) if stage < IglooStack.ROWS_PER_IGLOO else Vector2(9, -14)
	var around := (from.x / 9.0 - 0.5) * 1.9
	var end := IGLOO + Vector2(ring.x * sin(around) - 5.0, -ring.y + ring.x * 0.3 * cos(around) - 6.0)
	var k := way * way * (3.0 - 2.0 * way)
	var at := (Vector2(BOARD) + Vector2(from) * CELL).lerp(end, k) - Vector2(0, 22.0 * sin(PI * way))
	if way < 0.45:
		_art(BLOCKS, CELL, CELL, 0, IglooStack.KINDS, at.x, at.y)
	else:
		_canvas.draw_texture_rect(BRICK, Rect2(at.round() * PX, Vector2(11, 9) * PX), false)
	_box(roundf(at.x + 5), roundf(at.y + 13 + 4.0 * way), 1, 1, Color(1, 1, 1, 0.7))


## An oval out of whole pixels.
func _oval(at: Vector2, half: Vector2, color: Color) -> void:
	for y in range(floori(at.y - half.y), ceili(at.y + half.y)):
		var off := (y + 0.5 - at.y) / half.y
		var w := roundf(half.x * sqrt(maxf(1.0 - off * off, 0.0)))
		if w > 0.0:
			_box(roundf(at.x) - w, y, w * 2.0, 1, color)


## The next three on their card, the first one bigger, and the one that's put aside.
func _paint_pieces(on: Control) -> void:
	for i in range(IglooStack.NEXT):
		_paint_small(on, stack.queue[i], 0 if i == 0 else 1, Vector2(NEXT_CARD.get_center().x, NEXT_ROWS[i]))
	var spot := HOLD_CARD.get_center() + Vector2(0, 2.0 if _pressed.has("hold") else 0.5)
	if stack.held >= 0:
		_paint_small(on, stack.held, 0, spot, Color.WHITE if stack.can_hold else Color(1, 1, 1, 0.45))
	else:
		on.draw_rect(Rect2(_to_screen(spot - Vector2(3, _up)), Vector2(6, 2) * _zoom), Color("#AABED7"))


func _paint_small(on: Control, what: int, row: int, middle: Vector2, tint := Color.WHITE) -> void:
	on.draw_texture_rect_region(SMALL, Rect2(_to_screen(middle - Vector2(16, 8 + _up)), Vector2(32, 16) * _zoom), Rect2(what * 32, row * 16, 32, 16), tint)


# --- How-to card -------------------------------------------------------------------------------------

func _tutorial_rows() -> Array:
	var dark := [FRAME, Rect2(12, 60, 64, 48), Vector2.ZERO]
	var block := func(row: int, links: int, x: int, y: int) -> Array:
		return [BLOCKS, Rect2(links * CELL, row * CELL, CELL, CELL), Vector2(x * CELL + 2, y * CELL)]
	var row_card: Array = [dark]
	for x in range(5):
		row_card.append(block.call(IglooStack.KINDS, 0, x, 3))
	for b: Array in [[2, 2, 1, 1], [2, 14, 2, 1], [2, 8, 3, 1], [2, 1, 2, 2], [6, 2, 0, 2], [6, 8, 1, 2]]:
		row_card.append(block.call(b[0], b[1], b[2], b[3]))
	var tower: Array = [dark]
	for b: Array in [[4, 2, 0, 0], [4, 12, 1, 0], [4, 3, 1, 1], [4, 8, 2, 1], [0, 4, 3, 0], [0, 5, 3, 1], [0, 5, 3, 2], [0, 1, 3, 3], [5, 6, 0, 2], [5, 8, 1, 2], [5, 1, 0, 3], [3, 2, 1, 3], [3, 8, 2, 3]]:
		tower.append(block.call(b[0], b[1], b[2], b[3]))
	return [
		[_picture(64, 48, row_card), "igloo.tut_1"],
		[_picture(64, 48, [[FIELD, Rect2(88, 52, 64, 48), Vector2.ZERO], [STAGES, Rect2(96 * 4 + 16, 12, 64, 58), Vector2(0, -4)], [BRICK, Rect2(0, 0, 11, 9), Vector2(4, 2)], [BRICK, Rect2(0, 0, 11, 9), Vector2(48, 6)]]), "igloo.tut_2"],
		[_picture(64, 48, tower), "igloo.tut_3"],
	]
