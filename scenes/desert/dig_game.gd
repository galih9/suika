extends FestivalGame

## Treasure Dig, the Desert Cat Empire's digging game (rules in TreasureDig). A tap digs a square of sand
## or puts a flag on it, whichever button is on; holding a square puts a flag on it either way.
## Art: tools/dig_art/make_sheets.py, whose header lists every sheet.

const FIELD := preload("res://assets/desert/dig_field.png")
const FRAME := preload("res://assets/desert/dig_frame.png")
const SAND := preload("res://assets/desert/dig_sand.png")
const TREASURES := preload("res://assets/desert/dig_treasures.png")
const SCORPION := preload("res://assets/desert/dig_scorpion.png")
const FLAG := preload("res://assets/desert/dig_flag.png")
const SHOVEL := preload("res://assets/desert/dig_shovel.png")
const CATS_SHEET := preload("res://assets/desert/dig_cats.png")
const TRAY := preload("res://assets/desert/dig_tray.png")
const BUTTONS := preload("res://assets/desert/dig_buttons.png")
const HEARTS := preload("res://assets/summer/coco_hearts.png")

## Rows of dig_field.png, and places on it: 0 to 180 across the middle of the screen.
const FIELD_ROWS := 400
const FIRST_ROW := 83  # What has to be on the screen: from the cats' hats
const LAST_ROW := 376  # to under the tray.
const FRAME_AT := Vector2(2, 129)
const PIT := Vector2(10, 137)  # The first square.
const SIDE := 23
const CATS_ROW := 79
const CAT_PLACES: Array[Vector2i] = [Vector2i(1, 0), Vector2i(2, 86), Vector2i(0, 43)]  # Which cat, and where.
const TRAY_AT := Vector2(4, 333)
const SLOTS: Array[Vector2] = [Vector2(54, 353), Vector2(32, 353), Vector2(82, 353), Vector2(15, 353), Vector2(105, 353)]
const BUTTONS_AT: Array[Vector2] = [Vector2(122, 333), Vector2(150, 333)]
const BUTTON_SIZE := Vector2(26, 40)
const ZOOMS: Array[float] = [PX, 11.0 / 3.0, 10.0 / 3.0, 3.0, 8.0 / 3.0, 7.0 / 3.0, 2.0, 5.0 / 3.0]

const HOLD_TIME := 0.35  # Held this long, a square gets a flag.
const SLIP := 14.0  # A finger that moves further than this doesn't mean the square any more.
const DIG_TIME := 0.2  # Until the sand is gone,
const STEP_TIME := 0.07  # and from there to the squares around it.
const LIFT_AT := 0.3  # A found treasure waits, comes up, flies
const FLY_AT := 0.6
const ARRIVES_AT := 1.05  # and is on the tray.
const NEXT_TREASURE := 0.85
const PARTY_TIME := 2.9
const FALL_TIME := 0.32
const LEVEL_TIME := 1.0  # Until fresh sand can be dug.
const SAD_TIME := 1.4
const NAMES: Array[String] = ["dig.mask", "dig.vase", "dig.collar", "dig.ruby", "dig.scarab"]
const NUMBER_COLORS: Array[Color] = [Color.WHITE, Color("#78E2FF"), Color("#96EE6E"), Color("#FF9696"), Color("#E2B0FF"), Color("#FFC45A"), Color.WHITE, Color.WHITE, Color.WHITE]
const SAND_COLORS: Array[Color] = [Color("#E0AC5E"), Color("#FADD9E"), Color("#C98E45")]
const CONFETTI: Array[Color] = [Color("#FF6FA5"), Color("#FFC533"), Color("#54C975"), Color("#5088F4"), Color.WHITE, Color("#45CFC4")]
const BAR_COLOR := Color("#F5AA30")
const SHADE := Color(0.29, 0.14, 0.07, 0.36)
const PLATE := Color(0.29, 0.14, 0.07, 0.82)
const RAY := Color("#FFF0A0")
const INK := Color("#42220F")
const WOOD_INK := Color("#5C3414")
const VIOLET := Color("#5A3496")
const NEVER := 1.0e9

var pit := TreasureDig.new()
var flagging := false  # Which button is on.
var _zoom := PX
var _up := 0  # The row of dig_field.png at the top of the screen, less than 0 when there's room above it.
var _finger := -1
var _pressed := -1  # The square under it,
var _pressed_at := Vector2.ZERO
var _held := 0.0
## When things happened or will, in seconds of _time. The rules are always ahead of what's on the screen.
var _opens := {}  # Square -> when its sand is gone
var _stings := {}
var _flags := {}
var _digs: Array[Dictionary] = []  # {"square", "at"}
var _found := {}  # Kind -> when
var _level_at := 0.0
var _clear_at := NEVER
var _over_at := NEVER
var _last_sting := -9.0
var _shake := Vector2.ZERO
var _calls: Array[Dictionary] = []  # {"at", "what"}: sounds and words that wait for their moment.
var _bar: Dictionary
var _count_panel: Panel
var _count_label: Label
var _hearts_panel: Panel
var _hearts: Array[TextureRect] = []
var _button_labels: Array[Label] = []


func _mode() -> int:
	return GameMode.Mode.DIG


func current_score() -> int:
	return pit.score


func _over_key() -> String:
	return "dig.over"


func _over_lines() -> Array[String]:
	return [Loc.t("jumble.reached", [pit.level]), Loc.t("dig.found", [UITheme.format_number(pit.found)])]


func _new_run(seed_value: int) -> void:
	pit = TreasureDig.new(seed_value)
	flagging = false
	_over_at = NEVER
	_last_sting = -9.0
	_calls.clear()
	_fresh_sand()


func _fresh_sand() -> void:
	_let_go()
	_opens.clear()
	_stings.clear()
	_flags.clear()
	_digs.clear()
	_found.clear()
	_clear_at = NEVER
	_level_at = _time


func _announce() -> void:
	_float_text(Loc.t("dig.start"), Vector2(90, _row(190)), 50, Color.WHITE, 1.4)


func _process(delta: float) -> void:
	super(delta)
	var n := 0
	for kind: int in _found:
		n += int(_time >= float(_found[kind]) + ARRIVES_AT)
	(_bar["text"] as Label).text = "%s   %d/%d" % [Loc.t("jumble.level", [pit.level]), n, TreasureDig.SIZES.size()]
	_set_bar(_bar, float(n) / TreasureDig.SIZES.size(), BAR_COLOR)
	_count_label.text = str(pit.scorpions_left())
	for i in range(TreasureDig.HEARTS):
		((_hearts[i].texture) as AtlasTexture).region = Rect2(0 if i < pit.hearts or _time < _last_sting else 17, 0, 17, 16)
	for i in range(_calls.size() - 1, -1, -1):
		if _time >= float(_calls[i]["at"]):
			var what: Callable = _calls[i]["what"]
			_calls.remove_at(i)
			what.call()


func _play(delta: float) -> void:
	clock += delta
	if _pressed >= 0:
		_held += delta
		if _held >= HOLD_TIME:
			_flag(_pressed)
			_let_go()
	if _time >= _clear_at + PARTY_TIME:
		pit.next_level()
		_fresh_sand()
		_float_text(Loc.t("jumble.level", [pit.level]), Vector2(90, _row(200)), 84, UITheme.GOLD, 1.3)
		_float_text(Loc.t("dig.scorpions", [pit.scorpions_in_level()]), Vector2(90, _row(224)), 46, Color.WHITE, 1.3)
		AudioManager.play_whoosh()
	if _over_at < NEVER and _time >= _over_at:
		_end_run()


# --- What happened -----------------------------------------------------------------------------------

## Whether the sand can be dug right now.
func is_ready() -> bool:
	return _over_at == NEVER and not pit.is_done() and _time >= _level_at + LEVEL_TIME


func _dig(s: int) -> void:
	if pit.is_shut(s) and pit.has_flag(s):
		_flags[s] = _time  # It hops: take it away first.
		AudioManager.play_squeak(0.8)
		return
	var events := pit.dig(s)
	if events.is_empty():
		return
	_digs = _digs.filter(func(d: Dictionary) -> bool: return _time - float(d["at"]) < 1.0)
	_digs.append({"square": s, "at": _time})
	AudioManager.play_scratch()
	var last := _time + DIG_TIME
	var clear := 0
	for e in events:
		match e["type"]:
			"open":
				for o: Array in e["squares"]:
					_opens[o[0]] = _time + DIG_TIME + STEP_TIME * int(o[1])
					last = maxf(last, _opens[o[0]])
			"treasure":
				_find(e["kind"], e["points"], last + 0.1)
				last += NEXT_TREASURE
			"clear":
				clear = e["points"]
				_clear_at = last - NEXT_TREASURE + ARRIVES_AT + 0.3
				_wait(_clear_at, _celebrate.bind(clear))
			"sting":
				_stings[s] = last
				_last_sting = last
				_wait(last, _sting.bind(s))
				if pit.is_over():
					_over_at = last + 0.5


func _wait(at: float, what: Callable) -> void:
	_calls.append({"at": at, "what": what})


func _find(kind: int, points: int, at: float) -> void:
	_found[kind] = at
	_wait(at + LIFT_AT, func() -> void:
		AudioManager.play_unlock()
		_name_treasure(kind, points)
	)
	_wait(at + ARRIVES_AT, AudioManager.play_drop)


## Its name and points on a dark plate next to it, so the numbers of the squares don't get in the way.
func _name_treasure(kind: int, points: int) -> void:
	var middle := treasure_middle(kind)
	var half := TreasureDig.SIZES[kind].y * SIDE * 0.5
	var y := middle.y - half - 26.0 if middle.y > PIT.y + 60.0 else middle.y + half + 18.0
	var lbl := UITheme.make_label("%s\n+%d" % [Loc.t(NAMES[kind]), points], 38, Color.WHITE, true, 10, UITheme.OUTLINE_DARK)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_stylebox_override("normal", UITheme.make_panel_style(PLATE, Color(0, 0, 0, 0), 22, 0))
	_fx.add_child(lbl)
	lbl.size = lbl.get_combined_minimum_size()
	lbl.position = _to_screen(Vector2(middle.x, _row(y))) - lbl.size * 0.5
	lbl.position.x = clampf(lbl.position.x, 12.0, maxf(size.x - lbl.size.x - 12.0, 12.0))
	_pop(lbl)
	var tw := lbl.create_tween()
	tw.tween_interval(0.8)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.2)
	tw.tween_callback(lbl.queue_free)


func _sting(s: int) -> void:
	AudioManager.play_heart_loss()
	var at := middle_of(s)
	if not pit.is_over():  # Otherwise bigger words are about to come.
		_float_text(Loc.t("dig.ouch"), Vector2(at.x, _row(at.y - 32.0 if at.y > PIT.y + 60.0 else at.y + 30.0)), 64, Color("#FFA096"), 0.9)
	if pit.hearts < _hearts.size():
		_punch(_hearts[pit.hearts])


func _celebrate(points: int) -> void:
	AudioManager.play_wave_clear()
	_float_text(Loc.t("dig.clear", [points]), Vector2(90, _row(215)), 64, UITheme.GOLD, 1.9)
	_punch(_bar["back"])


func _flag(s: int) -> void:
	if not is_ready() or not pit.flag(s):
		return
	if pit.has_flag(s):
		_flags[s] = _time
		AudioManager.play_squeak(1.2)
	else:
		_flags.erase(s)
		AudioManager.play_whoosh()


# --- Touch -------------------------------------------------------------------------------------------

static func middle_of(s: int) -> Vector2:
	return PIT + (Vector2(TreasureDig.place(s)) + Vector2(0.5, 0.5)) * SIDE


func treasure_middle(kind: int) -> Vector2:
	var first: int = pit.treasures[kind]["squares"][0]
	return PIT + (Vector2(TreasureDig.place(first)) + Vector2(TreasureDig.SIZES[kind]) * 0.5) * SIDE


## The square at a place of the field, or -1.
static func square_at(at: Vector2) -> int:
	var to := ((at - PIT) / SIDE).floor()
	if to.x < 0 or to.y < 0 or to.x >= TreasureDig.COLUMNS or to.y >= TreasureDig.ROWS:
		return -1
	return TreasureDig.square(int(to.x), int(to.y))


func _pointer(at: Vector2, finger: int, down: bool) -> void:
	var on := at + Vector2(0, _up)
	if down:
		for i in range(2):
			if Rect2(BUTTONS_AT[i], BUTTON_SIZE).grow(1.0).has_point(on):
				if flagging != (i == 1):
					flagging = i == 1
					AudioManager.play_click()
				return
		if _finger < 0 and is_ready():
			_pressed = square_at(on)
			_pressed_at = on
			_held = 0.0
			_finger = finger if _pressed >= 0 else -1
	elif finger == _finger:
		var s := _pressed
		_let_go()
		if s < 0 or not is_ready():
			return
		if flagging:
			_flag(s)
		else:
			_dig(s)


func _pointer_moved(at: Vector2, finger: int) -> void:
	if finger == _finger and (at + Vector2(0, _up)).distance_to(_pressed_at) > SLIP:
		_pressed = -1


func _let_go() -> void:
	_finger = -1
	_pressed = -1
	_held = 0.0


## The how-to card opened while a finger was down: it doesn't count any more.
func open_tutorial() -> void:
	_let_go()
	super()


# --- The screen --------------------------------------------------------------------------------------

func _build_more_hud() -> void:
	_bar = _make_bar(28)
	_count_panel = _pill()
	var icon := _piece(_count_panel, SCORPION, Rect2(0, 0, 27, 29), 2.0)
	icon.position = Vector2(8.0, -4.0)
	_count_label = UITheme.make_label("8", 36, VIOLET, true)
	_count_label.position = Vector2(64.0, 2.0)
	_count_label.size = Vector2(56.0, 52.0)
	_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_count_panel.add_child(_count_label)
	_hearts_panel = _pill()
	for i in range(TreasureDig.HEARTS):
		var heart := _piece(_hearts_panel, HEARTS, Rect2(0, 0, 17, 16), 3.0)
		heart.position = Vector2(17.0 + i * 62.0, 4.0)
		_hearts.append(heart)
	for key: String in ["dig.dig", "dig.flag"]:
		var lbl := UITheme.make_label(Loc.t(key), 24, WOOD_INK, true)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(lbl)
		_button_labels.append(lbl)


func _pill() -> Panel:
	var p := Panel.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color.WHITE, Color("#DEAA60"), 26, 4))
	add_child(p)
	return p


func _piece(to: Control, sheet: Texture2D, region: Rect2, big: float) -> TextureRect:
	var t := TextureRect.new()
	var at := AtlasTexture.new()
	at.atlas = sheet
	at.region = region
	t.texture = at
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.size = region.size * big
	to.add_child(t)
	return t


func _place() -> void:
	var below := float(_foot) * PX
	var top := _home_button.position.y
	var back: Panel = _bar["back"]
	var free := top + 158.0
	_count_panel.size = Vector2(128.0, 56.0)
	_hearts_panel.size = Vector2(212.0, 56.0)
	if _wide:
		var x := size.x - 24.0 - SIDE_W
		back.position = Vector2(x, top + 84.0)
		back.size = Vector2(SIDE_W, 48.0)
		_count_panel.position = Vector2(x + 44.0, top + 146.0)
		_hearts_panel.position = Vector2(x + 184.0, top + 146.0)
		_challenge_label.position.y = top + 212.0
		free = top
	else:
		_score_label.position = Vector2(size.x - 24.0 - 380.0, top - 4.0)
		_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_leaderboard_button.place(top, size.x)  # The score is out of its way here.
		_hearts_panel.position = Vector2(size.x - 24.0 - 212.0, top + 90.0)
		_count_panel.position = Vector2(_hearts_panel.position.x - 12.0 - 128.0, top + 90.0)
		back.position = Vector2(24.0, top + 94.0)
		back.size = Vector2(_count_panel.position.x - 12.0 - 24.0, 48.0)
		if not _challenge.is_empty():
			_challenge_label.position.y = top + 150.0
			free += 34.0
	_zoom = ZOOMS[-1]
	for z in ZOOMS:
		if (size.y - below - free) / z >= LAST_ROW - FIRST_ROW:
			_zoom = z
			break
	# On tall screens the room that's left is shared out: more sky above, more sand below.
	var rows := floori((size.y - below) / _zoom)
	_up = LAST_ROW - rows
	var spare := floori((size.y - below - free) / _zoom) - (LAST_ROW - FIRST_ROW)
	_up += clampi(spare / 3, 0, FIELD_ROWS - LAST_ROW)
	for i in range(2):
		_place_on_button(_button_labels[i], BUTTONS_AT[i])


## The word on a button, as large as fits.
func _place_on_button(lbl: Label, at: Vector2) -> void:
	var room := (BUTTON_SIZE.x - 3.0) * _zoom
	var font_size := int(8.0 * _zoom)
	var needs := lbl.get_theme_font("font").get_string_size(lbl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	font_size = int(font_size * minf(room / maxf(needs, 1.0), 1.0))
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.position = _to_screen(Vector2(at.x, _row(at.y + 26.5)))
	lbl.size = Vector2(BUTTON_SIZE.x, 10.0) * _zoom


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
	var shaken := _time - _last_sting
	_shake = Vector2(roundf(3.0 * sin(shaken * 70.0) * (1.0 - shaken / 0.35)) * PX, 0) if shaken > 0.0 and shaken < 0.35 else Vector2.ZERO
	_set_field_transform()
	_paint_ground()
	_paint_cats()
	_art(FRAME, 177, 202, 0, 0, FRAME_AT.x, FRAME_AT.y)
	for kind in range(pit.treasures.size()):
		if _is_lying(kind):
			var at := treasure_middle(kind)
			_art(TREASURES, 48, 48, kind, 0, at.x - 24.0, at.y - 24.0)
	_paint_shade()
	for s in range(TreasureDig.SQUARES):
		_paint_sand(s)
	_canvas.draw_set_transform(Vector2.ZERO)
	_paint_numbers()
	_set_field_transform()
	_paint_scorpions()
	for d in _digs:
		_paint_dig(d)
	_paint_dust()
	_paint_tray()
	for kind: int in _found:
		_paint_found(kind)
	if _time > _clear_at:
		_paint_confetti()


func _set_field_transform() -> void:
	var z := _zoom / PX
	_canvas.draw_set_transform(Vector2(_left(), -_up * _zoom) + _shake, 0.0, Vector2(z, z))


func _paint_ground() -> void:
	var span := Vector2(-_left() / _zoom, (size.x - _left()) / _zoom)
	if _up < 0:  # More sky.
		_box(span.x - 4.0, _up, span.y - span.x + 8.0, -_up, Color("#6CC4EE"))
	_paint_field(-30.0, 1.0)
	# On both sides the desert goes on, mirrored each time so it has no seam.
	var left := -30.0
	var right := 210.0
	var turn := -1.0
	while left > span.x - 4.0 or right < span.y + 4.0:
		left -= 240.0
		_paint_field(left, turn)
		_paint_field(right, turn)
		right += 240.0
		turn = -turn
	_box(span.x - 4.0, FIELD_ROWS, span.y - span.x + 8.0, 80, Color("#F0C87E"))  # By the phone's bottom edge.


func _paint_field(x: float, turn: float) -> void:
	_canvas.draw_texture_rect_region(FIELD, Rect2(x * PX, 0, 240 * PX * turn, FIELD_ROWS * PX), Rect2(0, 0, 240, FIELD_ROWS))


func _paint_cats() -> void:
	var sad := _over or (_time > _last_sting and _time < _last_sting + SAD_TIME)
	var glad := _time > _clear_at
	for kind: int in _found:
		var since := _time - float(_found[kind]) - LIFT_AT
		glad = glad or (since > 0.0 and since < 1.0)
	for c in CAT_PLACES:
		var frame := 1 if fmod(_time + c.x * 1.3, 3.1) < 0.16 else 0
		var hop := 0.0
		if sad:
			frame = 3
		elif glad:
			frame = 2
			hop = roundf(5.0 * absf(sin(_time * 8.0 + c.x * 1.1)))
		_art(CATS_SHEET, 48, 56, frame, c.x, c.y, CATS_ROW - hop)


## Whether a square still has its sand on the screen.
func _has_sand(s: int) -> bool:
	return _time < float(_opens.get(s, _stings.get(s, NEVER)))


func _is_lying(kind: int) -> bool:
	if _time >= float(_found.get(kind, NEVER)) + LIFT_AT:
		return false
	return (pit.treasures[kind]["squares"] as Array).any(func(s: int) -> bool: return not _has_sand(s))


## The sand throws a shadow on the ground next to it and in front of it.
func _paint_shade() -> void:
	for s in range(TreasureDig.SQUARES):
		if _has_sand(s):
			continue
		var c := TreasureDig.place(s)
		var at := PIT + Vector2(c) * SIDE
		if c.y == 0:
			_box(at.x, at.y, SIDE, 4, SHADE)
		elif _has_sand(s - TreasureDig.COLUMNS):
			_box(at.x + 1, at.y + 4, SIDE - 2, 4, SHADE)
		if c.x == 0 or _has_sand(s - 1):
			_box(at.x, at.y + 4, 2, SIDE - 4, Color(SHADE, 0.25))


func _paint_sand(s: int) -> void:
	var c := TreasureDig.place(s)
	var at := PIT + Vector2(c) * SIDE
	var look := (c.x * 3 + c.y * 5) % 5
	var gone := _time - float(_opens.get(s, _stings.get(s, NEVER)))
	if gone >= 0.0:
		if gone < 0.13:
			_art(SAND, SIDE, SIDE + 5, look, 0, at.x, at.y + 3, Color(1, 1, 1, 1.0 - gone / 0.15))
		return
	var fallen := (_time - _level_at - 0.02 * c.x - 0.05 * (TreasureDig.ROWS - 1 - c.y)) / FALL_TIME
	if fallen <= 0.0:
		return
	if fallen < 1.0:
		_art(SAND, SIDE, SIDE + 5, look, 0, at.x, at.y - 60.0 * (1.0 - fallen) * (1.0 - fallen), Color(1, 1, 1, minf(fallen * 1.6, 1.0)))
		return
	var down := 1.0 if s == _pressed or _digs.any(func(d: Dictionary) -> bool: return d["square"] == s) else 0.0
	_art(SAND, SIDE, SIDE + 5, look, 0, at.x, at.y + down)
	if s == _pressed:
		_box(at.x + 2, at.y + 3, SIDE - 4, SIDE - 5, Color(1, 1, 1, 0.25))
	if pit.has_flag(s) and not _shows_scorpion(s):
		var k := clampf((_time - float(_flags.get(s, -9.0))) / 0.18, 0.0, 1.0)
		_art(FLAG, 21, 25, int(_time * 5.0 + c.x) % 3, 0, at.x + 2, at.y - 4 - roundf(16.0 * (1.0 - k) * (1.0 - k)))


## In screen pixels, so the letters are as sharp as the others.
func _paint_numbers() -> void:
	var font := UITheme.get_font(true)
	for s: int in _opens:
		var since := _time - float(_opens[s]) - 0.05
		var n := pit.numbers[s]
		if since < 0.0 or n == 0 or _is_lifting(s):
			continue
		var k := clampf(since / 0.15, 0.0, 1.0) - 1.0
		var font_size := maxi(int(13.4 * _zoom * (1.0 + 2.2 * k * k * k + 1.2 * k * k)), 6)
		var at := middle_of(s) + Vector2(0, 1.5)
		var wide := font.get_string_size(str(n), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var to := _to_screen(Vector2(at.x, _row(at.y))) + _shake * _zoom / PX + Vector2(-wide * 0.5, (font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5)
		_canvas.draw_string_outline(font, to, str(n), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, int(3.4 * _zoom), INK)
		_canvas.draw_string(font, to, str(n), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, NUMBER_COLORS[n])


## The numbers on a treasure make room while it comes up.
func _is_lifting(s: int) -> bool:
	for kind: int in _found:
		var since := _time - float(_found[kind]) - LIFT_AT
		if since > -0.1 and since < 0.6 and int(pit.treasures[kind]["bits"]) >> s & 1:
			return true
	return false


## When a scorpion comes out: dug up, or at the end of the level or the run.
func _comes_out(s: int) -> float:
	if _stings.has(s):
		return _stings[s]
	var end := minf(_clear_at, _over_at)
	return end + 0.2 + 0.013 * s if end < NEVER else NEVER


func _shows_scorpion(s: int) -> bool:
	return pit.scorpions >> s & 1 == 1 and _time >= _comes_out(s)


func _paint_scorpions() -> void:
	var party := _time > _clear_at + 0.2 or _time > _over_at + 0.2
	for s in range(TreasureDig.SQUARES):
		if not _shows_scorpion(s):
			continue
		var since := _time - _comes_out(s)
		var at := middle_of(s)
		var jump := 16.0 * sin(PI * since / 0.38) if since < 0.38 else (3.0 * absf(sin(_time * 7.0 + s)) if party else 0.0)
		var frame := int(_time * (9.0 if since < 1.2 else 3.0) + s) % 2 + (2 if party else 0)
		var rows := 29.0 if since > 0.1 else maxf(3.0, roundf(290.0 * since))
		_canvas.draw_texture_rect_region(SCORPION, Rect2(roundf(at.x - 13.5) * PX, roundf(at.y - 17.0 - jump) * PX, 27 * PX, rows * PX), Rect2(frame * 27, 0, 27, rows))


## The shovel goes in and throws the sand up.
func _paint_dig(d: Dictionary) -> void:
	var since := _time - float(d["at"])
	var at := middle_of(d["square"])
	if since < 0.42:
		var frame := 0 if since < 0.2 else 1 if since < 0.3 else 2
		var up := 9.0 * (1.0 - minf(since / 0.12, 1.0)) if since < 0.2 else 64.0 * (since - 0.2)
		_art(SHOVEL, 40, 40, frame, 0, at.x - 22.0, at.y - 30.0 - up)
	for i in range(18):
		var a := fposmod(i * 0.618034 + float(d["square"]) * 0.37, 1.0)
		var b := fposmod(i * 0.754878, 1.0)
		var t := since - 0.16 - b * 0.1
		if t <= 0.0 or t > 0.5:
			continue
		var turn := -2.8 + a * 2.45
		var speed := 35.0 + 55.0 * b
		var big := 3 if i % 4 == 0 else 2 if i % 2 == 0 else 1
		_box(roundf(at.x + cos(turn) * speed * t), roundf(at.y + sin(turn) * speed * t + 190.0 * t * t), big, big, SAND_COLORS[i % 3])


func _paint_dust() -> void:
	for s: int in _opens:
		var since := _time - float(_opens[s])
		if since <= 0.0 or since > 0.3:
			continue
		var at := middle_of(s)
		for i in range(5):
			var a := fposmod(i * 0.618034 + s * 0.31, 1.0) - 0.5
			var b := fposmod(i * 0.754878 + s * 0.17, 1.0) - 0.5
			_box(roundf(at.x + a * 20.0), roundf(at.y + b * 16.0 - 22.0 * since + 90.0 * since * since), 2, 2, SAND_COLORS[i % 2])


func _paint_tray() -> void:
	_art(TRAY, 116, 40, 0, 0, TRAY_AT.x, TRAY_AT.y)
	for kind in range(SLOTS.size()):
		var since := _time - float(_found.get(kind, NEVER)) - ARRIVES_AT
		var hop := 4.0 * sin(PI * since / 0.25) if since > 0.0 and since < 0.25 else 0.0
		_art(TREASURES, 48, 48, kind, 1 if since >= 0.0 else 2, SLOTS[kind].x - 24.0, SLOTS[kind].y - 24.0 - hop)
		if since > 0.0 and since < 0.4:
			for i in range(8):
				var out := Vector2.from_angle(i * PI / 4.0) * (6.0 + 34.0 * since)
				_box(roundf(SLOTS[kind].x + out.x), roundf(SLOTS[kind].y + out.y), 2, 2, RAY)
	for i in range(2):
		_art(BUTTONS, 26, 40, 1 if flagging == (i == 1) else 0, i, BUTTONS_AT[i].x, BUTTONS_AT[i].y)


## A treasure comes up out of the ground, shines, and flies to its place on the tray.
func _paint_found(kind: int) -> void:
	var since := _time - float(_found[kind])
	if since < LIFT_AT or since >= ARRIVES_AT:
		return
	var up := smoothstep(0.0, 1.0, (since - LIFT_AT) / 0.22)
	var gone := smoothstep(0.0, 1.0, (since - FLY_AT) / (ARRIVES_AT - FLY_AT))
	var at := (treasure_middle(kind) - Vector2(0, 12.0 * up)).lerp(SLOTS[kind], gone) - Vector2(0, 20.0 * sin(PI * gone))
	if gone < 0.4:
		var reach := (17.0 if TreasureDig.SIZES[kind] == Vector2i.ONE else 27.0) * up
		for i in range(30):
			var out := Vector2.from_angle((i % 10) * PI / 5.0 + _time * 1.5) * reach * (0.7 + 0.15 * (i / 10))
			_box(roundf(at.x + out.x), roundf(at.y + out.y), 2, 2, RAY)
	var big := 48.0 * lerpf(1.0 + 0.15 * up, 0.5, gone)
	_canvas.draw_texture_rect_region(TREASURES, Rect2(roundf(at.x - big * 0.5) * PX, roundf(at.y - big * 0.5) * PX, roundf(big) * PX, roundf(big) * PX), Rect2(kind * 48, 0, 48, 48))


func _paint_confetti() -> void:
	for i in range(64):
		var a := fposmod(i * 0.618034, 1.0)
		var b := fposmod(i * 0.754878, 1.0)
		var t := _time - _clear_at - a * 0.7
		if t > 0.0:
			_box(roundf(4.0 + b * 172.0 + 6.0 * sin(t * 4.0 + i)), roundf(70.0 - a * 30.0 + (55.0 + 40.0 * b) * t), 2, 2, CONFETTI[i % CONFETTI.size()])


# --- How-to card -------------------------------------------------------------------------------------

func _tutorial_rows() -> Array:
	var ground := [FRAME, Rect2(8, 8, 64, 44), Vector2.ZERO]
	var sand := func(look: int, x: int, y: int) -> Array:
		return [SAND, Rect2(look * SIDE, 0, SIDE, SIDE + 5), Vector2(x, y)]
	var numbers := _picture(64, 44, [ground, sand.call(0, -3, -4), sand.call(1, 20, -4), sand.call(2, 43, -4), sand.call(3, -3, 19), [SHOVEL, Rect2(0, 0, 40, 40), Vector2(30, 2)]])
	_put_number(numbers, 2, Vector2(31, 31))
	var flags := _picture(64, 44, [ground, sand.call(4, -3, 19), sand.call(1, 20, 19), sand.call(0, 43, -4), [SCORPION, Rect2(0, 0, 27, 29), Vector2(38, 14)], [FLAG, Rect2(0, 0, 21, 25), Vector2(22, 14)]])
	_put_number(flags, 1, Vector2(9, 11))
	return [
		[numbers, "dig.tut_1"],
		[flags, "dig.tut_2"],
		[_picture(64, 44, [ground, [TREASURES, Rect2(0, 0, 48, 48), Vector2(8, -2)], sand.call(2, -13, 22), sand.call(3, 54, -4)]), "dig.tut_3"],
	]


func _put_number(picture: Control, n: int, at: Vector2) -> void:
	var lbl := UITheme.make_label(str(n), 42, NUMBER_COLORS[n], true, 12, INK)
	picture.add_child(lbl)
	lbl.size = lbl.get_combined_minimum_size()
	lbl.position = at * 3.0 - lbl.size * 0.5
