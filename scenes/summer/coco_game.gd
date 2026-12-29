extends FestivalGame

## Lucky Coco, the shell game of the Summer Melon Island (rules in LuckyCoco). A cat shows the fruit under
## one of the coconut shells and shuffles them; a tap picks the shell to look under.
## Art: tools/coco_art/make_sheets.py, whose header lists every sheet.

const BACK := preload("res://assets/summer/coco_back.png")
const TABLE := preload("res://assets/summer/coco_table.png")
const SHELLS := preload("res://assets/summer/coco_shells.png")
const FRUITS := preload("res://assets/summer/coco_fruits.png")
const CATS_BEHIND := preload("res://assets/summer/coco_cats.png")
const HEARTS := preload("res://assets/summer/coco_hearts.png")
const HAND := preload("res://assets/summer/coco_hand.png")

## Rows of coco_back.png, how wide it is, and where the middle of the screen starts in it.
const ROWS := 390
const BACK_WIDTH := 560
const BACK_LEFT := 190
const SKY := Color("#5CBFEC")
const SAND := Color("#F2D48E")
const TOP_ROW := 98  # The cat's hat: everything from here...
const LAST_ROW := 358  # ...to the sign's lower edge has to be on the screen, under the buttons.
const HUD_ROOM := 176.0  # What the buttons, the bar and the hearts take below the ad, in screen pixels.
const ZOOM_SMALL := 3.0  # For short and wide screens, where that doesn't fit at PX.
const SIGN := Rect2(24, 329, 132, 24)
const CAT_X: Array[int] = [67, 24, 110]  # The one who shuffles, and the two who watch.
const CAT_Y := 97
const LAVA := Rect2(78, 53, 24, 9)
const SHADOW := Color(0.47, 0.11, 0.24, 0.34)
const BAR_COLOR := Color("#F0A040")
const CONFETTI: Array[Color] = [Color("#FF6FA5"), Color("#FFC533"), Color("#54C975"), Color.WHITE, Color("#9C6BEA")]
const LIFT_ROWS := 27.0
const HAPPY_TIME := 1.3

var coco := LuckyCoco.new()
var _zoom := PX
var _up := 0  # The row of coco_back.png at the top of the screen, less than 0 when there's room above it.
var _bar: Dictionary
var _sign: Label
var _mood := 0  # The cats: 0 watching, 2 happy, 3 sad.
var _mood_time := 9.0
var _bursts: Array[Dictionary] = []  # {"at", "age", "found"}
var _trail: Array[Vector2] = []  # Where every shell was a moment ago.


func _mode() -> int:
	return GameMode.Mode.COCO


func current_score() -> int:
	return coco.score


func _over_key() -> String:
	return "coco.over"


func _over_lines() -> Array[String]:
	return [Loc.t("coco.round", [coco.round_number])]


func _new_run(seed_value: int) -> void:
	coco = LuckyCoco.new(seed_value)
	_mood = 0
	_mood_time = 9.0
	_bursts.clear()
	_trail.clear()


func _announce() -> void:
	_float_text(Loc.t("rhythm.ready"), Vector2(90, _row(200)), 60, Color.WHITE, 0.8)


func _process(delta: float) -> void:
	super(delta)
	var count := coco.shells.size()
	(_bar["text"] as Label).text = Loc.t("coco.round", [coco.round_number])
	# It fills up until the next shell comes.
	var part := float((coco.round_number - 1) % LuckyCoco.ROUNDS_A_SHELL) / LuckyCoco.ROUNDS_A_SHELL
	_set_bar(_bar, 1.0 if count == LuckyCoco.SHELLS_MOST else part, BAR_COLOR)
	var text := Loc.t(sign_key())
	if _sign.text != text:
		_sign.text = text
		_fit_sign()


func sign_key() -> String:
	match coco.phase:
		LuckyCoco.SHOW:
			return "coco.watch"
		LuckyCoco.MIX:
			return "coco.follow"
		LuckyCoco.ASK, LuckyCoco.OPEN:
			return "coco.where"
	return "coco.new_shell" if coco.fresh and coco.phase == LuckyCoco.SET else "rhythm.ready"


func _play(delta: float) -> void:
	clock += delta
	_mood_time += delta
	for b in _bursts:
		b["age"] += delta
	_bursts = _bursts.filter(func(b: Dictionary) -> bool: return b["age"] < 1.0)
	_trail.assign(coco.shells.map(func(s: Dictionary) -> Vector2: return s["at"]))
	for e in coco.tick(delta):
		_show(e)
	if coco.phase == LuckyCoco.SET:
		_mood = 0


func _show(e: Dictionary) -> void:
	match e["type"]:
		"new_shell":
			AudioManager.play_unlock()
			_float_text(Loc.t("coco.new_shell"), Vector2(90, _row(178)), 52, UITheme.GOLD, 0.9)
		"swap":
			AudioManager.play_throw(randf_range(0.75, 0.95))
		"found":
			_mood = 2
			_mood_time = 0.0
			AudioManager.play_merge(mini(2 + int(e["streak"]), 8))
			var at: Vector2 = coco.shells[e["shell"]]["at"]
			_bursts.append({"at": at, "age": 0.0, "found": true})
			var word := Loc.t("coco.found") if int(e["streak"]) < 2 else Loc.t("coco.in_a_row", [e["streak"]])
			var y := _row(maxf(at.y - 84.0, 150.0))
			_float_text(word, Vector2(at.x, y), 48, Color.WHITE if int(e["streak"]) < 2 else UITheme.GOLD, 1.0)
			_float_text("+%d" % e["points"], Vector2(at.x, y + 15.0), 42, Color.WHITE, 1.0)
		"empty":
			_mood = 3
			_mood_time = 0.0
			AudioManager.play_heart_loss()
			var at: Vector2 = coco.shells[e["shell"]]["at"]
			_bursts.append({"at": at, "age": 0.0, "found": false})
			_float_text(Loc.t("coco.empty"), Vector2(at.x, _row(maxf(at.y - 76.0, 156.0))), 48, UITheme.DANGER_RED, 1.0)
		"over":
			_end_run()


# --- Touch -------------------------------------------------------------------------------------------

func _pointer(at: Vector2, _finger: int, down: bool) -> void:
	if down and coco.pick(shell_at(at + Vector2(0, _up))):
		AudioManager.play_pop(0.8)


## The shell that was tapped, -1 for none: the nearest one whose picture is near enough.
func shell_at(at: Vector2) -> int:
	var best := -1
	var nearest := INF
	for i in range(coco.shells.size()):
		var off := at - (coco.shells[i]["at"] as Vector2) + Vector2(0, 16)
		if absf(off.x) < 27.0 and absf(off.y) < 26.0 and off.length_squared() < nearest:
			nearest = off.length_squared()
			best = i
	return best


# --- The screen --------------------------------------------------------------------------------------

func _build_more_hud() -> void:
	_bar = _make_bar(30)
	_sign = UITheme.make_label("", 40, Color("#4A2516"), true)
	_sign.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sign.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_sign.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_sign)


func _place() -> void:
	var above := float(_inset) * PX
	var hud := 20.0 if _wide else HUD_ROOM  # On a wide screen the buttons are beside the table.
	_zoom = PX
	if (size.y - above - hud) / PX < LAST_ROW - TOP_ROW:
		_zoom = ZOOM_SMALL
	var most := TOP_ROW - ceili((above + hud) / _zoom)  # Any further up and the hat is under the buttons.
	_up = maxi(mini(ROWS - floori(size.y / _zoom), most), LAST_ROW - floori((size.y - float(_foot) * PX) / _zoom))
	var top := _home_button.position.y
	var back: Panel = _bar["back"]
	if _wide:
		back.position = Vector2(size.x - 24.0 - SIDE_W, top + 84.0)
		back.size = Vector2(SIDE_W, 48.0)
		_challenge_label.position.y = top + 200.0
	else:
		_score_label.position = Vector2(size.x - 24.0 - 380.0, top - 4.0)
		_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_leaderboard_button.place(top, size.x)  # The score is out of its way here.
		back.position = Vector2(24.0, top + 92.0)
		back.size = Vector2(size.x - 48.0, 48.0)
		_challenge_label.position = Vector2(30.0, top + 148.0)
		_challenge_label.size = Vector2(size.x - 300.0, 36.0)
	_sign.position = _to_screen(SIGN.position - Vector2(0, _up))
	_sign.size = SIGN.size * _zoom
	_fit_sign()


## As big as the words fit on the sign.
func _fit_sign() -> void:
	var font := _sign.get_theme_font("font")
	var font_size := roundi(11.0 * _zoom)
	while font_size > 16 and font.get_string_size(_sign.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > (SIGN.size.x - 14.0) * _zoom:
		font_size -= 1
	_sign.add_theme_font_size_override("font_size", font_size)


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
	_paint_beach()
	for i in range(3):
		_paint_cat(i)
	_canvas.draw_texture_rect(TABLE, Rect2(0, 0, ART_WIDTH * PX, ROWS * PX), false)
	_paint_shells()
	for b in _bursts:
		_paint_burst(b)
	_canvas.draw_set_transform(Vector2.ZERO)
	_paint_hearts()


func _paint_beach() -> void:
	var from := -_left() / _zoom
	var to := (size.x - _left()) / _zoom
	if _up < 0:  # More sky.
		_box(from, _up, to - from, -_up, SKY)
	var x := float(-BACK_LEFT)
	var turn := 1.0
	_canvas.draw_texture_rect(BACK, Rect2(x * PX, 0, BACK_WIDTH * PX, ROWS * PX), false)
	# On very wide screens the beach goes on, mirrored so it has no seam.
	var left := x
	var right := x + BACK_WIDTH
	while left > from or right < to:
		turn = -turn
		left -= BACK_WIDTH
		_canvas.draw_texture_rect_region(BACK, Rect2(left * PX, 0, BACK_WIDTH * PX * turn, ROWS * PX), Rect2(0, 0, BACK_WIDTH, ROWS))
		_canvas.draw_texture_rect_region(BACK, Rect2(right * PX, 0, BACK_WIDTH * PX * turn, ROWS * PX), Rect2(0, 0, BACK_WIDTH, ROWS))
		right += BACK_WIDTH
	var below := _up + size.y / _zoom - ROWS
	if below > 0.0:
		_box(from, ROWS, to - from, below, SAND)
	for i in range(7):  # The lava glitters.
		var k := fposmod(_time * 0.7 + i * 0.37, 1.0)
		if k < 0.7:
			_box(LAVA.position.x + (i * 7) % int(LAVA.size.x), LAVA.position.y + (i * 5) % int(LAVA.size.y) - roundf(k * 3.0), 1, 1, Color("#FFF2A8") if k < 0.5 else Color("#FFC24A"))


func _paint_cat(i: int) -> void:
	var hop := 0.0
	if _mood == 2 and _mood_time < HAPPY_TIME:
		hop = roundf(absf(sin((_mood_time + i * 0.17) * 8.0)) * 5.0)
	elif _mood == 0 and sin(_time * 2.6 + i * 1.9) > 0.5:
		hop = -1.0
	var sway := roundf(sin(_time * 16.0) * 1.4) if i == 0 and coco.phase == LuckyCoco.MIX and is_running() else 0.0
	var frame := _mood if _mood > 0 else (1 if sin(_time * 3.0 + i) > 0.93 else 0)
	_art(CATS_BEHIND, 48, 64, frame, i, CAT_X[i] + sway, CAT_Y - hop)


func _paint_shells() -> void:
	var order := range(coco.shells.size())
	order.sort_custom(func(a: int, b: int) -> bool: return coco.shells[a]["at"].y < coco.shells[b]["at"].y)
	for i: int in order:
		if float(coco.shells[i]["drop"]) > 0.0:
			_paint_oval((coco.shells[i]["at"] as Vector2) - Vector2(0, 2), 19, 5)
	for i: int in order:
		var s := coco.shells[i]
		var drop := float(s["drop"])
		if drop <= 0.0:
			continue
		var at := (s["at"] as Vector2).round()
		var lift := smoothstep(0.0, 1.0, float(s["lift"]))
		if i == coco.fruit and float(s["lift"]) > 0.02:
			var hop := roundf(absf(sin(_mood_time * 9.0)) * 4.0) if _mood == 2 and _mood_time < HAPPY_TIME else 0.0
			_art(FRUITS, 28, 28, coco.kind, 0, at.x - 14, at.y - 26 - hop)
		if coco.phase == LuckyCoco.MIX and i < _trail.size():
			_paint_trail(at, at - _trail[i], i)
		var frame := 0 if lift < 0.12 else (1 if lift < 0.45 else (2 if lift < 0.8 else 3))
		var nod := roundf(maxf(sin(_time * 5.0 - at.x * 0.05), 0.0) * 1.4) if coco.phase == LuckyCoco.ASK else 0.0
		_art(SHELLS, 48, 44, frame, 0, at.x - 24, at.y - 40 - lift * LIFT_ROWS - nod - (1.0 - drop * drop) * 170.0)


func _paint_oval(at: Vector2, half: int, rows: int) -> void:
	for line in range(-rows, rows + 1):
		var w := roundf(half * sqrt(1.0 - pow(line / (rows + 0.5), 2.0)))
		_box(roundf(at.x) - w, roundf(at.y) + line, w * 2.0, 1, SHADOW)


## Small streaks behind a shell that moves fast.
func _paint_trail(at: Vector2, went: Vector2, i: int) -> void:
	if went.length() < 0.8:
		return
	var way := went.normalized()
	for n in range(4):
		var dot := at - Vector2(way.x * (21 + n * 3), 1.0 + way.y * (8 + n * 3) + (n + i) % 2 * 3)
		_box(roundf(dot.x), roundf(dot.y), 2, 1, Color(1, 1, 1, 0.75))


func _paint_burst(b: Dictionary) -> void:
	var at: Vector2 = b["at"]
	var age := float(b["age"])
	if b["found"]:
		for n in range(26):
			if age < 0.6 + n % 5 * 0.08:
				var out := Vector2.from_angle(n * 2.4) * (26.0 + (n * 13) % 38) * age
				_box(roundf(at.x + out.x * 1.5), roundf(at.y - 22.0 + out.y - 26.0 * age + 70.0 * age * age), 2, 2, CONFETTI[n % CONFETTI.size()])
	elif age < 0.7:
		for n in range(8):
			var way := Vector2.from_angle(n * TAU / 8.0)
			_box(roundf(at.x + way.x * (8.0 + 30.0 * age)), roundf(at.y - 4.0 + way.y * (3.0 + 12.0 * age) - 6.0 * age), 2, 2, Color("#FFF3EC"))


## Under the bar's right end, whatever the zoom.
func _paint_hearts() -> void:
	const BIG := 3.0
	var back: Panel = _bar["back"]
	for i in range(LuckyCoco.LIVES):
		var x := back.position.x + back.size.x - (LuckyCoco.LIVES - i) * 18.0 * BIG
		_canvas.draw_texture_rect_region(HEARTS, Rect2(x, back.position.y + back.size.y + 8.0, 17 * BIG, 16 * BIG), Rect2(0 if i < coco.lives else 17, 0, 17, 16))


# --- How-to card -------------------------------------------------------------------------------------

func _tutorial_rows() -> Array:
	var cloth := [TABLE, Rect2(50, 180, 64, 48), Vector2.ZERO]
	var down := Rect2(0, 0, 48, 44)
	return [
		[_picture(64, 48, [cloth, [FRUITS, Rect2(28, 0, 28, 28), Vector2(18, 21)], [SHELLS, Rect2(144, 0, 48, 44), Vector2(8, -13)]]), "coco.tut_1"],
		[_picture(64, 48, [cloth, [SHELLS, down, Vector2(-7, -3)], [SHELLS, down, Vector2(22, 5)]]), "coco.tut_2"],
		[_picture(64, 48, [cloth, [SHELLS, down, Vector2(2, -2)], [HAND, Rect2(0, 0, 30, 44), Vector2(27, 14)]]), "coco.tut_3"],
	]
