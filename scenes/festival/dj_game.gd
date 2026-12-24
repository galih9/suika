extends FestivalGame

## DJ Cats: beats come down four lanes from the crowd to the DJ's desk, in time with the song (rules in
## RhythmRun). A combo brings more cats, every missed beat sends one off in a huff, and the party's over
## when nobody is left. Keys: D F J K.

const FIELD := preload("res://assets/festival/field.png")
const LANES := preload("res://assets/festival/lanes.png")
const STAGE_EDGE := preload("res://assets/festival/stage_edge.png")
const BEATS := preload("res://assets/festival/beats.png")
const DESK := preload("res://assets/festival/desk.png")
const PADS := preload("res://assets/festival/pads.png")
const PAWS := preload("res://assets/festival/paws.png")

const KEYS := [KEY_D, KEY_F, KEY_J, KEY_K]
const LIFE := {"start": 8.0, "most": 13.0, "hit": 0.0, "miss": 1.0, "combo": 8}
const TRAVEL := 1.7  # Seconds of song a beat is on its way.
const PRESS_TIME := 0.12
const ANGRY_TIME := 0.7
const LEAVE_TIME := 1.6
const ARRIVE_TIME := 0.8
## Places in the crowd, the far ones first: x, y (feet) and which cat.
const PLACES := [[24, 124, 3], [68, 124, 2], [112, 124, 0], [156, 124, 1], [2, 146, 1], [46, 146, 0], [90, 146, 4], [134, 146, 3], [178, 146, 2], [24, 168, 2], [68, 168, 1], [112, 168, 3], [156, 168, 4]]
## The order they fill up in: the middle of each row first.
const FILL := [10, 11, 6, 9, 12, 5, 7, 1, 2, 4, 8, 0, 3]
enum {AWAY, ARRIVING, HERE, ANGRY, LEAVING}

var run: RhythmRun
var _top := 0  # How far the crowd is moved down.
var _desk_y := 288
var _crowd: Array[Dictionary] = []  # For each place: {"state", "age"}
var _pressed: Array[float] = [9.0, 9.0, 9.0, 9.0]  # Seconds since each lane was pressed...
var _hit: Array[float] = [9.0, 9.0, 9.0, 9.0]  # ...and since a beat was hit there.
var _sulk := 0.0  # The crowd stops dancing for a moment after a miss.
var _paw := 0  # The DJ's fur.
var _pill: Panel
var _face: TextureRect
var _crowd_label: Label
var _combo_label: Label


func _mode() -> int:
	return GameMode.Mode.DJ


func current_score() -> int:
	return run.score if run != null else 0


func song_speed() -> float:
	return run.speed()


func _over_key() -> String:
	return "dj.over"


func _over_lines() -> Array[String]:
	return [Loc.t("rhythm.hits", [UITheme.format_number(run.hits)]), Loc.t("rhythm.best_combo", [run.best_combo])]


func _new_run(_seed_value: int) -> void:
	run = RhythmRun.new(mode, 4, LIFE)
	run.clock = clock
	_crowd.clear()
	for i in range(PLACES.size()):
		_crowd.append({"state": HERE if FILL.find(i) < int(LIFE["start"]) else AWAY, "age": 0.0})
	_pressed.fill(9.0)
	_hit.fill(9.0)
	_sulk = 0.0
	_paw = randi() % CATS
	_show_crowd()


func _build_more_hud() -> void:
	_pill = Panel.new()
	_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pill.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#24143C"), Color.WHITE, 24, 4))
	add_child(_pill)
	_face = _face_rect()
	_crowd_label = _hud_label("", 36, Color.WHITE, 0)
	_combo_label = _hud_label("", 44, UITheme.GOLD, 16)


func _place() -> void:
	var x := _gauge_at.x - 100.0
	var y := _gauge_at.y - 30.0
	_pill.position = Vector2(x, y)
	_pill.size = Vector2(200.0, 60.0)
	_face.position = Vector2(x + 12.0, y - 7.0)
	_crowd_label.position = Vector2(x + 70.0, y + 5.0)
	_crowd_label.size = Vector2(126.0, 50.0)
	var spare := maxi(_tall - _foot - 360, 0)
	_top = clampi(_inset + maxi(spare - _inset, 0) / 3, 0, spare)
	_desk_y = _tall - _foot - 72
	_combo_label.position = _to_screen(Vector2(0, 147 + _top))
	_combo_label.size = Vector2(ART_WIDTH * PX, 60.0)


func _play(delta: float) -> void:
	_sulk = maxf(_sulk - delta, 0.0)
	for i in range(4):
		_pressed[i] += delta
		_hit[i] += delta
	var events := run.tick(_song_time(delta))
	clock = run.clock
	for e in events:
		match String(e["type"]):
			"faster":
				AudioManager.set_music_speed(run.speed())
				_float_text(Loc.t("basket.faster"), Vector2(90, 215 + _top), 56, UITheme.ORANGE, 1.2)
			"miss":
				_miss(int(e["note"]["lane"]))
	if run.is_over():
		_end_run()


func _process(delta: float) -> void:
	super(delta)
	_move_crowd(delta)


# --- The beats -----------------------------------------------------------------------------------

func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and KEYS.has(key.keycode) and is_running():
		press(KEYS.find(key.keycode))


func _pointer(at: Vector2, _finger: int, down: bool) -> void:
	if down and at.y > float(164 + _top):
		press(clampi(floori((at.x - 10.0) / 40.0), 0, 3))


func press(lane: int) -> void:
	_pressed[lane] = 0.0
	var e := run.press(lane)
	_show_combo()
	if e["type"] != "hit":
		AudioManager.play_drop()
		return
	_hit[lane] = 0.0
	AudioManager.play_pop(1.0 + 0.12 * float(lane))
	var perfect: bool = e["perfect"]
	_float_text(Loc.t("rhythm.perfect" if perfect else "rhythm.good"), Vector2(30 + 40 * lane, _desk_y - 44), 34, UITheme.GOLD if perfect else Color.WHITE, 0.3)
	if e["gained"]:
		_welcome()


func _miss(lane: int) -> void:
	_sulk = 1.0
	AudioManager.play_heart_loss()
	_float_text(Loc.t("rhythm.miss"), Vector2(30 + 40 * lane, _desk_y - 44), 44, UITheme.DANGER_RED, 0.5)
	var here := range(_crowd.size()).filter(func(i: int) -> bool: return _crowd[i]["state"] == HERE)
	if here.is_empty():
		here = range(_crowd.size()).filter(func(i: int) -> bool: return _crowd[i]["state"] == ARRIVING)
	if not here.is_empty():
		_crowd[here.pick_random()] = {"state": ANGRY, "age": 0.0}
	_show_combo()
	_show_crowd()


func _show_combo() -> void:
	_combo_label.visible = run.combo >= 5
	_combo_label.text = Loc.t("rhythm.combo", [run.combo])
	if run.combo > 0 and run.combo % 10 == 0:
		_punch(_combo_label)


# --- The crowd -----------------------------------------------------------------------------------

func _welcome() -> void:
	for i: int in FILL:
		if _crowd[i]["state"] == AWAY:
			_crowd[i] = {"state": ARRIVING, "age": 0.0}
			break
	_show_crowd()
	_punch(_crowd_label)


func _show_crowd() -> void:
	_crowd_label.text = "x %d" % int(run.life)
	_set_face(_face, FX_ANGRY if _sulk > 0.0 else (FX_BORED if run.life < 5.0 else FX_HAPPY))
	_show_combo()


func _move_crowd(delta: float) -> void:
	if is_tutorial_open():
		return
	for c in _crowd:
		c["age"] += delta
		if c["state"] == ARRIVING and c["age"] >= ARRIVE_TIME:
			c["state"] = HERE
		elif c["state"] == ANGRY and c["age"] >= ANGRY_TIME:
			c["state"] = LEAVING
			c["age"] = 0.0
		elif c["state"] == LEAVING and c["age"] >= LEAVE_TIME:
			c["state"] = AWAY
	# Places were taken when these came, so they follow now.
	if not _over and _crowd.filter(func(c: Dictionary) -> bool: return c["state"] == HERE or c["state"] == ARRIVING).size() < int(run.life):
		_welcome()
	_set_face(_face, FX_ANGRY if _sulk > 0.0 else (FX_BORED if run.life < 5.0 else FX_HAPPY))


# --- Painting ------------------------------------------------------------------------------------

func _paint() -> void:
	var beat := int(_beats())
	var blink := beat % 2
	_backdrop(FIELD, 176, blink, _top - 6, 6 if _top <= 0 else 0)
	if _top > 6:
		_stretch_sides(FIELD, blink * 176, 1, 0, _top - 6)
	_sides(FIELD, blink * 176, 176, _top - 6)
	# The ones going or coming are far off, behind the others.
	for i in range(PLACES.size()):
		var c := _crowd[i]
		var place: Array = PLACES[i]
		var out := 1.0 if int(place[0]) >= 90 else -1.0
		if c["state"] == LEAVING:
			var k: float = float(c["age"]) / LEAVE_TIME
			var x: float = place[0] + out * k * 50.0
			var y: float = lerpf(place[1], 112.0, minf(k * 1.4, 1.0)) + _top
			_cat(place[2], 9 + int(float(c["age"]) / 0.16) % 2, x, y, Color(1, 1, 1, clampf((1.0 - k) * 3.0, 0.0, 1.0)))
			_small(FX_SIGH, x + 10, y - 78, clampf((1.0 - k) * 3.0, 0.0, 1.0))
	for i in range(PLACES.size()):
		var c := _crowd[i]
		if c["state"] == AWAY or c["state"] == LEAVING:
			continue
		var place: Array = PLACES[i]
		var x: float = place[0]
		var y: float = place[1] + _top
		var dim: Color = [Color(0.78, 0.7, 0.88), Color(0.9, 0.86, 0.95), Color.WHITE][(int(place[1]) - 124) / 22]
		var pose := 11 + (beat + i) % 2
		if c["state"] == ANGRY:
			pose = 8
		elif c["state"] == ARRIVING:
			pose = 13
			var k: float = 1.0 - float(c["age"]) / ARRIVE_TIME
			x += (1.0 if x >= 90.0 else -1.0) * k * 60.0
			dim.a = clampf((1.0 - k) * 3.0, 0.0, 1.0)
		elif _sulk <= 0.0:
			if run.combo >= RhythmRun.COMBO_STEP:
				pose = [2, 7, 0, 7, 2, 1][(i + beat * 3) % 6]
				y -= 3.0 if (beat + i) % 2 == 0 else 0.0
			else:
				pose = (beat + i) % 2
		_cat(place[2], pose, x, y, dim)
		if c["state"] == ANGRY:
			_small(FX_ANGER, x + 6, y - 72 - blink)
	if run.combo >= RhythmRun.COMBO_STEP and not _over:
		_paint_notes([FX_HEART, FX_NOTE, FX_HEART, FX_NOTE + 1], [16, 52, 88, 124, 156], 92.0 + _top)
	var deck := 164 + _top
	for y in range(deck, _desk_y, 24):
		_art(LANES, 240, 24, 0, 0, -30, y)
		_sides(LANES, 0, 24, y, 36)
	if not _over:
		_paint_beats(deck)
	_art(STAGE_EDGE, 240, 16, 0, blink, -30, deck - 12)
	_sides(STAGE_EDGE, blink * 16, 16, deck - 12)
	var span := _span()
	_box(span.x if _wide else -30.0, _desk_y + 60, span.y - span.x if _wide else 240.0, _tall - _desk_y, Color("#24143C"))
	_art(DESK, 240, 72, 0, 0, -30, _desk_y)
	_stretch_sides(DESK, 0, 72, _desk_y)
	for i in range(4):
		var col := 2 if _hit[i] < PRESS_TIME else (1 if _pressed[i] < PRESS_TIME else 0)
		_art(PADS, 40, 24, col, i, 10 + i * 40, _desk_y + 6)
		if _hit[i] < PRESS_TIME * 1.5:
			_small(FX_SPARK, 6 + i * 40, _desk_y - 16)
			_small(FX_SPARK, 32 + i * 40, _desk_y - 10)
	for side in range(2):
		var x := 20 if side == 0 else 128
		var y := 38
		for i in [side * 2, side * 2 + 1]:
			if _pressed[i] < PRESS_TIME:
				x = 14 + i * 40
				y = 15
		_art(PAWS, 32, 80, _paw, 0, x, _desk_y + y)


func _paint_beats(deck: int) -> void:
	var goal := float(_desk_y - 34)
	var pace := (goal - float(deck - 32)) / TRAVEL
	for n in run.notes:
		var y := goal - (float(n["time"]) - run.clock) * pace
		var col := 0
		var tint := Color.WHITE
		if n["state"] != RhythmRun.WAITING:
			var age: float = run.clock - float(n["at"])
			y = goal
			col = 1 if n["state"] == RhythmRun.HIT else 2
			tint.a = clampf(1.0 - age / (0.15 if col == 1 else 0.5), 0.0, 1.0)
		var cut := maxf(roundf(deck - y), 0.0)  # They come up from under the edge of the stage.
		if cut >= 32.0 or tint.a <= 0.0:
			continue
		var x := 10 + int(n["lane"]) * 40
		_canvas.draw_texture_rect_region(BEATS, Rect2(x * PX, (roundf(y) + cut) * PX, 40 * PX, (32.0 - cut) * PX), Rect2(col * 40, int(n["lane"]) * 32 + cut, 40, 32.0 - cut), tint)


func _tutorial_rows() -> Array:
	return [
		[_picture(64, 62, [[BEATS, Rect2(0, 32, 40, 32), Vector2(12, 2)], [PADS, Rect2(80, 24, 40, 24), Vector2(12, 34)]]), "dj.tut_1"],
		[_picture(64, 62, [[SHEETS["cats"], Rect2(128, 0, 64, 62), Vector2(0, 2)]]), "dj.tut_2"],
		[_picture(64, 62, [[SHEETS["cats"], Rect2(512, 144, 64, 62), Vector2(0, 2)], [SHEETS["fx"], Rect2(0, 0, 24, 24), Vector2(40, 0)]]), "dj.tut_3"],
	]
