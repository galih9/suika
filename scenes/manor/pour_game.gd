extends FestivalGame

## Purrfect Pour, the Midnight Pub's mini-game (rules in PurrfectPour): hold anywhere to pour, let go at the cat's line.
## The cats are stills, one for each mood, and the pointing hand is a picture of its own that goes to the line.
## Art: tools/pour_art/make_sheets.py, whose header lists every sheet.

const CATS_SHEET := preload("res://assets/manor/pour_cats.png")
const HANDS := preload("res://assets/manor/pour_hands.png")
const FACES := preload("res://assets/manor/pour_faces.png")
const TAP := preload("res://assets/manor/pour_tap.png")
const GLASS := preload("res://assets/manor/pour_glass.png")
const EDGES := preload("res://assets/manor/pour_edges.png")
const FOAMS: Array[Texture2D] = [  # One for each of PurrfectPour.GLASSES.
	preload("res://assets/manor/pour_foam_pint.png"), preload("res://assets/manor/pour_foam_tumbler.png"), preload("res://assets/manor/pour_foam_thin.png"),
	preload("res://assets/manor/pour_foam_tiny.png"),
]
const PUDDLE := preload("res://assets/manor/pour_puddle.png")
const WALL := preload("res://assets/manor/pour_wall.png")
const DRINKS := preload("res://assets/manor/pour_drinks.png")
const DISPENSER := preload("res://assets/manor/pour_dispenser.png")
const BAR := preload("res://assets/manor/pour_bar.png")
const HEARTS := preload("res://assets/summer/coco_hearts.png")

## Columns of pour_cats.png.
enum {BORED, CURIOUS, EAGER, HAPPY, BLISS, CROSS, IMPATIENT, SOAKED}

const ROWS := 320  # Of the picture. What has to be on the screen: from the patience bar
const FIRST_ROW := 100  # to the bottom.
const BAR_ROW := 254
const CAT_AT := Vector2(-25, 104)
const GLASS_AT := Vector2(86, 172)
const TAP_AT := Vector2(104, 116)  # A second tap could go on the same panel.
const PANEL_AT := Vector2(146, 198)  # Its lowest piece; the rest goes up from there to the top of the screen.
const PANEL_ROWS := 40
const ICON_AT := Vector2(153, 120)  # Next to the tap. Other drinks fit above it, 27 rows apart.
const SPOUT := 118  # The column under the spout,
const SPOUT_ROW := 150  # and the row where the soda comes out.
const SPILL_AT := Vector2(52, 158)
const SPILL_FPS := 20.0
const SPILL_FRAMES := 80
const EDGE_FIRST := 12
const HAND_ROW := 16  # This row of a hand goes on the line.
const HEART_PX := 3.0  # The hearts are in the corner of the screen, not in the picture.
const HEART_STEP := 54.0
const SCORE_FONT := 44
const PATIENCE_AT := Vector2(14, 104)
const ZOOMS: Array[float] = [PX, 11.0 / 3.0, 10.0 / 3.0, 3.0, 8.0 / 3.0, 7.0 / 3.0, 2.0, 5.0 / 3.0]
const WALL_COLOR := Color("#38222E")
const BAR_FRONT := Color("#7A452C")
const SODA: Array[Color] = [Color("#1F5FB8"), Color("#2E86E0"), Color("#55B4F6")]
const INK := Color("#1C1220")
const SUN := Color("#F2B441")
const RAY := Color("#FFD877")
const WORDS := {
	PurrfectPour.PURRFECT: "pour.purrfect", PurrfectPour.GREAT: "pour.great", PurrfectPour.CLOSE: "pour.close",
	PurrfectPour.LITTLE: "pour.little", PurrfectPour.HIGH: "pour.high", PurrfectPour.SPILL: "pour.spill", PurrfectPour.LATE: "pour.late",
}

var run := PurrfectPour.new()
var _finger := -1
var _zoom := PX
var _up := 0  # The row of the picture at the top of the screen; less than 0 when there's more wall above it.
var _pull := 0.0  # How far the tap is open.
var _hand := 0.0  # How far the pointing hand is up.
var _lost_at := -9.0
var _gurgle := 0.0
var _hint: Label


func _mode() -> int:
	return GameMode.Mode.POUR


func current_score() -> int:
	return run.score


func _over_key() -> String:
	return "pour.over"


func _over_lines() -> Array[String]:
	return [Loc.t("pour.cats", [UITheme.format_number(run.served)]), Loc.t("pour.purrfects", [UITheme.format_number(run.purrfects)])]


func _new_run(seed_value: int) -> void:
	run = PurrfectPour.new(seed_value)
	_finger = -1
	_pull = 0.0
	_hand = 0.0
	_lost_at = -9.0


func _announce() -> void:
	pass  # The first cat comes in at once, and the hint says what to do.


func _process(delta: float) -> void:
	super(delta)
	_hint.visible = is_running() and run.served < 2 and (run.state == PurrfectPour.WAITING or run.state == PurrfectPour.POURING and run.since < 0.5)


func _play(delta: float) -> void:
	clock += delta
	for e in run.step(delta):
		_happened(e)
	var flowing := run.state == PurrfectPour.POURING or (run.spill >= 0.0 and run.spill < PurrfectPour.SPILL_TIME)
	_pull = move_toward(_pull, 1.0 if flowing else 0.0, delta * 7.0)
	var points := run.state in [PurrfectPour.WAITING, PurrfectPour.POURING] or (run.state == PurrfectPour.COMING and run.since > 0.25) or (run.state == PurrfectPour.SETTLING and run.foam > 1.0)
	_hand = move_toward(_hand, 1.0 if points else 0.0, delta * 4.0)
	if run.state == PurrfectPour.POURING:
		_gurgle -= delta
		if _gurgle <= 0.0:  # The fuller the glass, the higher it sounds.
			_gurgle = 0.11
			AudioManager.play_pop(0.55 + 0.75 * (PurrfectPour.FLOOR - run.top()) / (PurrfectPour.FLOOR - run.brim()))


func _happened(e: Dictionary) -> void:
	match e["type"]:
		"spill":
			_finger = -1
			AudioManager.play_splash()
		"late":
			_finger = -1
			_fail()
		"served":
			if e["points"] == 0:
				if run.result == PurrfectPour.SPILL:
					_fail()
				else:
					AudioManager.play_squeak(0.7)
					_say(Color("#FF9A92"))
				return
			if run.result == PurrfectPour.PURRFECT:
				AudioManager.play_wave_clear()
				var at := _face_top()
				_float_text(Loc.t(WORDS[run.result]), Vector2(90, _row(maxf(at + 6.0, _up + 57.0))), 80, Color.WHITE, 1.0)
				_float_text("+%d" % e["points"], Vector2(90, _row(maxf(at + 36.0, _up + 79.0))), 64, Color("#FFF3A8"), 1.0)
			else:
				AudioManager.play_squeak(1.2)
				_say(UITheme.GOLD)
				_float_text("+%d" % e["points"], Vector2(58, _row(94)), 56, Color.WHITE, 1.2)
		"left":
			AudioManager.play_whoosh()
		"over":
			_end_run()


func _fail() -> void:
	_lost_at = _time
	AudioManager.play_heart_loss()
	_say(Color("#FF9A92"))


func _say(color: Color) -> void:
	_float_text(Loc.t(WORDS[run.result]), Vector2(58, _row(74)), 60, color, 1.2)


# --- Touch -------------------------------------------------------------------------------------------

func _pointer(_at: Vector2, finger: int, down: bool) -> void:
	if down and _finger < 0:
		if run.press():
			_finger = finger
			_gurgle = 0.0
	elif not down and finger == _finger:
		_let_go()


func _let_go() -> void:
	_finger = -1
	run.release()


## Space and Enter pour, too.
func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and not key.echo and key.keycode in [KEY_SPACE, KEY_ENTER] and is_running():
		_pointer(Vector2.ZERO, 99, key.pressed)


## The how-to card opened while the tap was running: it closes.
func open_tutorial() -> void:
	_let_go()
	super()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		_let_go()


# --- The screen --------------------------------------------------------------------------------------

func _build_more_hud() -> void:
	_hint = _hud_label(Loc.t("pour.hint"), 40, Color("#FFF3D8"), 14)
	_hint.visible = false


func _place() -> void:
	var below := float(_foot) * PX
	var top := _home_button.position.y
	_leaderboard_button.place(top, size.x)
	var free := top + 96.0
	if not _challenge.is_empty():
		_challenge_label.position = Vector2(40.0, top + 92.0)
		_challenge_label.size = Vector2(size.x - 80.0, 36.0)
		free += 40.0
	_zoom = ZOOMS[-1]
	for z in ZOOMS:
		if (size.y - below - free) / z >= ROWS - FIRST_ROW:
			_zoom = z
			break
	_up = ROWS - floori((size.y - below) / _zoom)
	var hearts := hearts_rect()
	var from := _leaderboard_button.position.x + LeaderboardButton.SIDE + 4.0
	_score_label.add_theme_font_size_override("font_size", SCORE_FONT)
	_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_score_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_score_label.position = Vector2(from, hearts.get_center().y - 40.0)
	_score_label.size = Vector2(hearts.position.x - 12.0 - from, 80.0)
	_hint.size = Vector2(size.x, 60.0)
	_hint.position = Vector2(0.0, _to_screen(Vector2(0, _row(289))).y - 30.0)


## Where the hearts are on the screen: in the top right corner, in line with the buttons.
func hearts_rect() -> Rect2:
	var wide := HEART_STEP * (PurrfectPour.HEARTS - 1) + 17.0 * HEART_PX
	return Rect2(size.x - 24.0 - wide, _home_button.position.y + (LeaderboardButton.SIDE - 16.0 * HEART_PX) * 0.5, wide, 16.0 * HEART_PX)


func _left() -> float:
	return roundf((size.x - float(ART_WIDTH) * _zoom) * 0.5)


func _to_art(at: Vector2) -> Vector2:
	return Vector2((at.x - _left()) / _zoom, at.y / _zoom)


func _to_screen(at: Vector2) -> Vector2:
	return Vector2(_left() + at.x * _zoom, at.y * _zoom)


## The row of the screen a row of the picture is on.
func _row(row: float) -> float:
	return row - _up


# --- Painting ----------------------------------------------------------------------------------------

## The picture's first and last column that can be seen.
func _columns() -> Vector2:
	return Vector2(floorf(-_left() / _zoom), ceilf((size.x - _left()) / _zoom))


func mood() -> int:
	match run.state:
		PurrfectPour.WAITING, PurrfectPour.POURING:
			if run.state == PurrfectPour.POURING and run.near() >= 0.3:
				return CURIOUS if run.near() < 0.68 else EAGER
			return IMPATIENT if run.patience < run.patience_all * 0.3 else BORED
		PurrfectPour.SPILLING:
			return EAGER if run.since < 0.25 else SOAKED
		PurrfectPour.SETTLING:
			return EAGER if run.near() >= 0.68 else CURIOUS
		PurrfectPour.SHOWING, PurrfectPour.LEAVING, PurrfectPour.OVER:
			match run.result:
				PurrfectPour.PURRFECT:
					return BLISS  # It keeps that face until it's gone.
				PurrfectPour.GREAT, PurrfectPour.CLOSE:
					return HAPPY
				PurrfectPour.SPILL:
					return SOAKED
			return CROSS
	return BORED


func _paint() -> void:
	# Everything below is in pixels of the picture.
	var z := _zoom / PX
	_canvas.draw_set_transform(Vector2(_left(), -_up * _zoom), 0.0, Vector2(z, z))
	if run.is_face():
		_paint_face()
		_paint_hearts()
		return
	var span := _columns()
	_box(span.x, _up - 1, span.y - span.x, BAR_ROW - _up + 2, WALL_COLOR)
	_canvas.draw_texture_rect_region(WALL, Rect2(-30 * PX, 0, 240 * PX, BAR_ROW * PX), Rect2(0, 0, 240, BAR_ROW))

	# 0 when the cat and the glass aren't there, 1 when they are.
	var here := 1.0
	if run.state == PurrfectPour.COMING:
		here = smoothstep(0.0, 1.0, run.since / PurrfectPour.COME_TIME)
	elif run.state == PurrfectPour.LEAVING:
		here = 1.0 - smoothstep(0.0, 1.0, run.since / PurrfectPour.LEAVE_TIME)
	_art(CATS_SHEET, 148, 176, mood(), run.cat, CAT_AT.x, CAT_AT.y + roundf((1.0 - here) * 150.0))
	if _hand > 0.0:
		var up := smoothstep(0.0, 1.0, _hand)
		var impatient := run.patience < run.patience_all * 0.3
		var tapping := 2.0 if run.state == PurrfectPour.WAITING and fmod(_time, 0.35 if impatient else 0.7) < 0.06 else 0.0
		_art(HANDS, 148, 176, run.cat, 0, CAT_AT.x + roundf(PurrfectPour.half_width(PurrfectPour.PINT, run.line) - PurrfectPour.half_width(run.glass, run.line)), GLASS_AT.y + run.line - HAND_ROW + (1.0 - up) * 120.0 + tapping)
	_paint_bar(span)
	_paint_panel()

	# Served glasses go to the left, the others back to where they came from.
	var away := (span.y - GLASS_AT.x + 8.0) * (1.0 - here)
	if run.state == PurrfectPour.LEAVING and run.points > 0:
		away = (span.x - GLASS_AT.x - 72.0) * (1.0 - here)
	var spilled := clampi(int(run.spill * SPILL_FPS), 0, SPILL_FRAMES - 1) if run.spill >= 0.0 else -1
	if spilled >= 0:
		_canvas.draw_texture_rect_region(PUDDLE, Rect2(SPILL_AT.x * PX, (SPILL_AT.y + 104) * PX, 132 * PX, 66 * PX), Rect2(spilled % 10 * 132, spilled / 10 * 66, 132, 66), Color(1, 1, 1, here))
	_paint_glass(roundf(GLASS_AT.x + away))
	if _pull > 0.5:
		_paint_stream()
	if spilled >= 0:
		_art(FOAMS[run.glass], 132, 170, spilled % 10, spilled / 10, SPILL_AT.x + away, SPILL_AT.y)
	_art(TAP, 48, 40, 0, 0, TAP_AT.x, TAP_AT.y)
	if run.state == PurrfectPour.WAITING or run.state == PurrfectPour.POURING:
		_paint_patience()
	_paint_hearts()


## The dispenser: a panel from above the screen down to the bar.
func _paint_panel() -> void:
	_art(DISPENSER, 40, 64, 0, 0, PANEL_AT.x, PANEL_AT.y)
	var row := PANEL_AT.y
	while row > _up:
		row -= PANEL_ROWS
		_canvas.draw_texture_rect_region(DISPENSER, Rect2(PANEL_AT.x * PX, row * PX, 40 * PX, PANEL_ROWS * PX), Rect2(0, 0, 40, PANEL_ROWS))
	_art(DRINKS, 24, 24, 0, 0, ICON_AT.x, ICON_AT.y)


func _paint_bar(span: Vector2) -> void:
	_box(span.x, ROWS - 1, span.y - span.x, 200, BAR_FRONT)
	_canvas.draw_texture_rect_region(BAR, Rect2(-30 * PX, BAR_ROW * PX, 240 * PX, 66 * PX), Rect2(0, 0, 240, 66))
	var left := -30.0
	var right := 210.0
	while left > span.x or right < span.y:
		left -= 240.0
		_canvas.draw_texture_rect_region(BAR, Rect2(left * PX, BAR_ROW * PX, 240 * PX, 66 * PX), Rect2(0, 0, 240, 66))
		_canvas.draw_texture_rect_region(BAR, Rect2(right * PX, BAR_ROW * PX, 240 * PX, 66 * PX), Rect2(0, 0, 240, 66))
		right += 240.0


## The glass: rows of the empty one, then foam, then soda, and the bubbles where they meet.
func _paint_glass(x: float) -> void:
	var y := GLASS_AT.y
	var soda := clampi(roundi(run.level), EDGE_FIRST, int(PurrfectPour.FLOOR))
	var froth := clampi(roundi(run.level) - roundi(run.foam), EDGE_FIRST, soda)
	var kind := run.glass
	_art(GLASS, 64, 106, 0, kind, x, y)
	if soda > froth:
		_rows(GLASS, 2, kind * 106 + froth, soda - froth, x, y + froth)
	if soda < int(PurrfectPour.FLOOR):
		_rows(GLASS, 1, kind * 106 + soda, int(PurrfectPour.FLOOR) - soda, x, y + soda)
	if soda > froth:
		if soda > int(run.brim()) + 8:
			_rows(EDGES, kind * 3 + 1, (soda - EDGE_FIRST) * 6, 6, x, y + soda - 2)
		_rows(EDGES, kind * 3, (froth - EDGE_FIRST) * 6, 6, x, y + froth - 3)
	if run.state != PurrfectPour.LEAVING:
		_rows(EDGES, kind * 3 + 2, (run.line - EDGE_FIRST) * 6, 6, x, y + run.line - 3)


func _rows(sheet: Texture2D, column: int, from: int, rows: int, x: float, y: float) -> void:
	_canvas.draw_texture_rect_region(sheet, Rect2(x * PX, y * PX, 64 * PX, rows * PX), Rect2(column * 64, from, 64, rows))


func _paint_stream() -> void:
	var bottom := GLASS_AT.y + roundf(run.top())
	var tall := bottom - SPOUT_ROW
	_box(SPOUT - 3, SPOUT_ROW, 6, tall, SODA[1])
	_box(SPOUT - 3, SPOUT_ROW, 1, tall, SODA[2])
	_box(SPOUT + 2, SPOUT_ROW, 1, tall, SODA[0])
	var t := int(_time * 20.0)
	for j in range(4):  # It splashes where it lands.
		_box(SPOUT + roundf(((t * 5 + j * 7) % 11 - 5) * 1.3), bottom - 2 - (j * 3 + t) % 5, 2, 2, Color.WHITE)


## The game's own hearts, painted last. A lost one hops, flickers and goes grey.
func _paint_hearts() -> void:
	_canvas.draw_set_transform(Vector2.ZERO)
	var at := hearts_rect().position
	var lost := _time - _lost_at
	for i in range(PurrfectPour.HEARTS):
		var going := i == run.hearts and lost < 0.7
		var full := i < run.hearts or (going and fmod(lost, 0.2) < 0.1)
		var hop := HEART_PX * roundf(5.0 * sin(PI * lost / 0.4)) if going and lost < 0.4 else 0.0
		_canvas.draw_texture_rect_region(HEARTS, Rect2(at.x + i * HEART_STEP, at.y - hop, 17.0 * HEART_PX, 16.0 * HEART_PX), Rect2(0 if full else 17, 0, 17, 16))


func _paint_patience() -> void:
	var much := run.patience / run.patience_all
	var at := PATIENCE_AT
	var colors: Array[Color] = [Color("#5CC46A"), Color("#A4E88C")]
	if much <= 0.3:
		colors = [Color("#E0483E"), Color("#FF8E78")]
		at.x += int(_time * 10.0) % 2  # It trembles near the end.
	elif much <= 0.6:
		colors = [Color("#F0AE2C"), Color("#FFD978")]
	_pill(at.x, at.y, 60, 10, INK)
	_pill(at.x + 1, at.y + 1, 58, 8, Color("#FFF3D8"))
	_pill(at.x + 2, at.y + 2, 56, 6, Color("#5A4660"))
	var wide := roundf(56.0 * much)
	if wide >= 3.0:
		_pill(at.x + 2, at.y + 2, wide, 6, colors[0])
		_box(at.x + 3, at.y + 3, wide - 2, 1, colors[1])


func _pill(x: float, y: float, w: float, h: float, color: Color) -> void:
	_box(x + 1, y, w - 2, h, color)
	_box(x, y + 1, w, h - 2, color)


## The row where the big face's picture starts: in the middle, but never so high that its lower edge shows.
func _face_top() -> float:
	var bottom := _up + ceilf(size.y / _zoom)
	return maxf(roundf((_up + bottom) * 0.5) - 104.0, bottom - 286.0)


## A Purrfect pour: the cat's face fills the screen for a moment.
func _paint_face() -> void:
	var span := _columns()
	var bottom := _up + ceilf(size.y / _zoom)
	_box(span.x, _up - 1, span.y - span.x, bottom - _up + 2, SUN)
	var top := _face_top()
	var middle := Vector2(90, top + 120.0)
	var far := maxf(span.y - span.x, bottom - _up) * 1.2
	for i in range(16):
		var a := i * PI / 8.0 + run.since * 0.24
		_canvas.draw_colored_polygon(PackedVector2Array([middle * PX, (middle + Vector2.from_angle(a) * far) * PX, (middle + Vector2.from_angle(a + PI / 16.0) * far) * PX]), RAY)
	_art(FACES, 240, 286, run.cat, 0, 90 - 100, top + roundf(maxf(0.0, 0.4 - run.since) * 180.0))
	for i in range(5):
		var star: Vector3 = [Vector3(22, 62, 7), Vector3(158, 48, 9), Vector3(150, 158, 6), Vector3(18, 170, 8), Vector3(168, 104, 6)][i]
		var r := roundf(star.z * (0.6 + 0.4 * sin(run.since * 10.0 + i * 2.0)))
		for k in range(int(r) + 1):  # A star of four points.
			var w := maxf(roundf((r - k) * 0.3 if k > 0 else r), 0.0)
			_box(star.x - w, top + star.y - k, w * 2 + 1, 1, Color.WHITE)
			_box(star.x - w, top + star.y + k, w * 2 + 1, 1, Color.WHITE)


# --- How-to card -------------------------------------------------------------------------------------

func _tutorial_rows() -> Array:
	var wall := [WALL, Rect2(40, 120, 64, 56), Vector2.ZERO]
	var glass := func(line: int, soda: int, froth: int, x: int, y: int) -> Array:
		var out: Array = [[GLASS, Rect2(0, 0, 64, 106), Vector2(x, y)]]
		if froth < soda:
			out.append([GLASS, Rect2(128, froth, 64, soda - froth), Vector2(x, y + froth)])
		out.append([GLASS, Rect2(64, soda, 64, 94 - soda), Vector2(x, y + soda)])
		out.append([EDGES, Rect2(128, (line - EDGE_FIRST) * 6, 64, 6), Vector2(x, y + line - 3)])
		return out
	return [
		[_picture(64, 56, [wall] + glass.call(40, 58, 40, 12, -6) + [[HANDS, Rect2(0, 0, 148, 176), Vector2(-100, 18)]]), "pour.tut_1"],
		[_picture(64, 56, [wall] + glass.call(40, 40, 40, 0, -6) + [[HEARTS, Rect2(0, 0, 17, 16), Vector2(46, 39)]]), "pour.tut_2"],
		[_picture(64, 56, [wall, [CATS_SHEET, Rect2(IMPATIENT * 148 + 40, 3 * 176 + 42, 64, 56), Vector2.ZERO], [HEARTS, Rect2(17, 0, 17, 16), Vector2(46, 39)]]), "pour.tut_3"],
	]
