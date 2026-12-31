extends FestivalGame

## Cat Band: notes slide down three strings towards the player, who stands in the crowd, in time with the
## song (rules in RhythmRun). Red is the guitar, yellow the drums and blue the bass. A missed note makes
## the crowd boo and throw fruit at that cat; when its mood is gone, so is the band. Keys: A S D or
## the arrows left, down and right.

const STAGE := preload("res://assets/festival/stage.png")
const BAND := preload("res://assets/festival/band.png")
const FANS := preload("res://assets/festival/fans.png")
const NECK := preload("res://assets/festival/neck.png")
const NOTES := preload("res://assets/festival/notes.png")
const TARGETS := preload("res://assets/festival/targets.png")
const SPLATS := preload("res://assets/festival/splats.png")
const BUBBLE := preload("res://assets/festival/bubble.png")
const FRUITS := preload("res://assets/match3/fruits.png")

const KEYS := {KEY_A: 0, KEY_S: 1, KEY_D: 2, KEY_LEFT: 0, KEY_DOWN: 1, KEY_RIGHT: 2}
const LIFE := {"start": 12.0, "most": 20.0, "hit": 0.4, "miss": 2.0, "combo": 0}
const TRAVEL := 2.2  # Seconds of song a note is on its way.
const PRESS_TIME := 0.12
const AIM_TIME := 0.3
const FLY_TIME := 0.55
const HURT_TIME := 0.7
const MAX_SPLATS := 7
const SOLO_COMBO := 15
## The band, by string: where their feet are.
const PLACES := [Vector2(42, 167), Vector2(90, 154), Vector2(139, 167)]
## The crowd's heads, the nearest last: x, y (from the top of the neck) and which cat.
const CROWD := [[40, 74, 3], [140, 74, 2], [6, 84, 1], [176, 84, 0], [20, 124, 4], [161, 124, 3], [6, 172, 2], [174, 172, 1]]
## More of the crowd, on wide screens: they only cheer.
const MORE_CROWD := [[-38, 78, 0], [218, 78, 1], [-82, 88, 4], [262, 88, 3], [-126, 80, 2], [306, 80, 0], [-22, 126, 1], [202, 126, 4], [-64, 134, 3], [244, 134, 2], [-108, 128, 0], [288, 128, 1], [-40, 174, 4], [220, 174, 0], [-86, 178, 1], [266, 178, 3]]
const SPEAKERS := Rect2(3, 105, 32, 68)  # In stage.png.
## Which fruit of fruits.png goes with each row of splats.png.
const FRUIT_FOR := [2, 7, 5, 6]

var run: RhythmRun
var _neck_y := 178
var _up := 0  # How far the stage is moved.
var _pressed: Array[float] = [9.0, 9.0, 9.0]
var _hit: Array[float] = [9.0, 9.0, 9.0]
var _hurt: Array[float] = [9.0, 9.0, 9.0]  # Seconds since a fruit landed on each cat.
var _throws: Array[Dictionary] = []  # {"fan", "at" (which cat), "fruit", "age"}
var _splats: Array[Dictionary] = []  # {"at", "fruit", "age"}
var _face: TextureRect
var _mood: Dictionary
var _combo_label: Label


func _mode() -> int:
	return GameMode.Mode.BAND


func current_score() -> int:
	return run.score if run != null else 0


func song_speed() -> float:
	return run.speed()


func _over_key() -> String:
	return "band.over"


func _over_lines() -> Array[String]:
	return [Loc.t("rhythm.hits", [UITheme.format_number(run.hits)]), Loc.t("rhythm.best_combo", [run.best_combo])]


func _new_run(_seed_value: int) -> void:
	run = RhythmRun.new(mode, 3, LIFE)
	run.clock = clock
	for list: Array[float] in [_pressed, _hit, _hurt]:
		list.fill(9.0)
	_throws.clear()
	_splats.clear()
	_show_combo()


func _build_more_hud() -> void:
	_mood = _make_bar(20)
	_face = _face_rect()
	_combo_label = _hud_label("", 44, UITheme.GOLD, 16)


func _place() -> void:
	var back: Panel = _mood["back"]
	back.size = Vector2(180.0 if _compact else 240.0, 42.0)
	back.position = _gauge_at + Vector2(134.0 - back.size.x if _compact else -72.0, -21.0)
	_face.position = back.position + Vector2(-78.0, -17.0)
	_neck_y = _tall - _foot - 182
	_up = maxi(_neck_y - 178, -30)
	_combo_label.position = _to_screen(Vector2(0, _neck_y - 15))
	_combo_label.size = Vector2(ART_WIDTH * PX, 60.0)


func _play(delta: float) -> void:
	for i in range(3):
		_pressed[i] += delta
		_hit[i] += delta
	var events := run.tick(_song_time(delta))
	clock = run.clock
	for e in events:
		match String(e["type"]):
			"faster":
				AudioManager.set_music_speed(run.speed())
				_float_text(Loc.t("basket.faster"), Vector2(90, _neck_y + 40), 56, UITheme.ORANGE, 1.2)
			"miss":
				_miss(int(e["note"]["lane"]))
	if run.is_over():
		_end_run()


func _process(delta: float) -> void:
	super(delta)
	if not is_tutorial_open():
		_move_fruit(delta)
	var mood := run.life / float(LIFE["most"])
	_set_bar(_mood, mood, UITheme.GREEN if mood > 0.55 else (UITheme.ORANGE if mood > 0.25 else UITheme.DANGER_RED))
	_set_face(_face, FX_HAPPY if mood > 0.55 else (FX_BORED if mood > 0.25 else FX_ANGRY))


# --- The notes -----------------------------------------------------------------------------------

func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and KEYS.has(key.keycode) and is_running():
		press(KEYS[key.keycode])


func _pointer(at: Vector2, _finger: int, down: bool) -> void:
	if down and at.y > float(_neck_y):
		press(clampi(floori(at.x / 60.0), 0, 2))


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
	_float_text(Loc.t("rhythm.perfect" if perfect else "rhythm.good"), Vector2(_target_x(lane), _neck_y + 122), 36, UITheme.GOLD if perfect else Color.WHITE, 0.3)


func _miss(lane: int) -> void:
	_float_text(Loc.t("rhythm.miss"), Vector2(_target_x(lane), _neck_y + 122), 44, UITheme.DANGER_RED, 0.5)
	AudioManager.play_heart_loss()
	_show_combo()
	var busy := _throws.map(func(t: Dictionary) -> int: return t["fan"])
	var free := range(CROWD.size()).filter(func(i: int) -> bool: return not busy.has(i))
	if free.is_empty():
		return
	var fan: int = free.pick_random()
	_throws.append({"fan": fan, "at": lane, "fruit": randi() % FRUIT_FOR.size(), "age": 0.0})
	var others := free.filter(func(i: int) -> bool: return i != fan)
	_boo(fan if others.is_empty() else others.pick_random())


func _show_combo() -> void:
	_combo_label.visible = run.combo >= 5
	_combo_label.text = Loc.t("rhythm.combo", [run.combo])
	if run.combo > 0 and run.combo % 10 == 0:
		_punch(_combo_label)


func _target_x(lane: int) -> float:
	return 90.0 + float(lane - 1) * 43.0


# --- Boos and fruit ------------------------------------------------------------------------------

func _boo(fan: int) -> void:
	var bubble := TextureRect.new()
	bubble.texture = BUBBLE
	bubble.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bubble.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.size = Vector2(40, 26) * PX
	var word := UITheme.make_label(Loc.t("band.boo"), 38, UITheme.DANGER_RED, true)
	word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	word.size = Vector2(40, 20) * PX
	bubble.add_child(word)
	_fx.add_child(bubble)
	var spot: Array = CROWD[fan]
	var x := clampf(float(spot[0]) - 20.0, 2.0, ART_WIDTH - 42.0)
	bubble.position = _to_screen(Vector2(x, _neck_y + int(spot[1]) - 84))
	var tw := bubble.create_tween()
	tw.tween_property(bubble, "position:y", bubble.position.y - 16.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(bubble, "modulate:a", 0.0, 0.2)
	tw.tween_callback(bubble.queue_free)


func _move_fruit(delta: float) -> void:
	for i in range(3):
		_hurt[i] += delta
	for s in _splats:
		s["age"] += delta
	for t in _throws.duplicate():
		t["age"] += delta
		if t["age"] < AIM_TIME + FLY_TIME:
			continue
		_throws.erase(t)
		_hurt[t["at"]] = 0.0
		AudioManager.play_splash()
		_splats.append({"at": _chest(t["at"]) + Vector2(randf_range(-22.0, 22.0), randf_range(-14.0, 20.0)), "fruit": t["fruit"], "age": 0.0})
		if _splats.size() > MAX_SPLATS:
			_splats.pop_front()


## Where fruit hits a cat, before the stage's own shift.
func _chest(member: int) -> Vector2:
	return (PLACES[member] as Vector2) - Vector2(0, 40)


# --- Painting ------------------------------------------------------------------------------------

func _paint() -> void:
	var beat := int(_beats())
	var blink := beat % 2
	var edge := _span().x if _wide else -60.0
	var across := _span().y - edge if _wide else 300.0
	_box(edge, 0, across, _tall, Color("#2A1A48"))
	_backdrop(STAGE, 208, blink, _up, maxi(-_up, 0))
	_paint_wings(blink)
	for y in range(208 + _up, _tall, 24):
		_box(edge, y, across, 1, Color("#342258"))
	for s in _splats:  # On the stage behind them.
		_art(SPLATS, 32, 32, 0 if s["age"] < 0.12 else (1 if s["age"] < 2.0 else 2), s["fruit"], s["at"].x - 16, s["at"].y + _up - 16)
	for member: int in [1, 0, 2]:
		var at: Vector2 = PLACES[member]
		var pose := (beat + member) % 2
		if _hurt[member] < HURT_TIME:
			pose = 3
		elif _over:
			pose = 4
		elif run.combo >= SOLO_COMBO:
			pose = 2 if (beat / 2 + member) % 3 == 0 else pose
		_art(SHEETS["shadow"], 40, 8, 0, 0, at.x - 20 + (6 if member == 0 else (-5 if member == 2 else 0)), at.y + _up - 7)
		_art(BAND, 96, 80, pose, member, at.x - 48, at.y + _up - 76)
	if run.combo >= 5 and not _over:
		_paint_notes([FX_NOTE, FX_NOTE + 1], [36, 72, 102, 134], 84.0 + _up)
	_paint_crowd(beat)
	_paint_neck()
	for t in _throws:
		var k := (float(t["age"]) - AIM_TIME) / FLY_TIME
		if k <= 0.0:
			continue
		var from := _fruit_in_hand(t["fan"])
		var to := _chest(t["at"]) + Vector2(0, _up)
		var at := from.lerp(to, k) - Vector2(0, sin(k * PI) * 38.0)
		_fruit(t["fruit"], at, int(float(t["age"]) / 0.1) % 4)


## The stage goes on past its picture on wide screens: sky, the front of the stage and more speakers.
func _paint_wings(blink: int) -> void:
	if not _wide:
		return
	if _up > 0:
		_stretch_sides(STAGE, blink * 208, 1, 0, _up)
	_stretch_sides(STAGE, blink * 208, 172, _up)
	_sides(STAGE, blink * 208 + 172, 36, 172 + _up)
	var region := Rect2(SPEAKERS.position + Vector2(0, blink * 208), SPEAKERS.size)
	for i in range(4):
		for x: float in [-30.0 - 37.0 * float(i + 1), 210.0 + 5.0 + 37.0 * float(i)]:
			_canvas.draw_texture_rect_region(STAGE, Rect2(Vector2(x, SPEAKERS.position.y + _up) * PX, SPEAKERS.size * PX), region)


func _paint_crowd(beat: int) -> void:
	var gloomy := run.life < float(LIFE["most"]) * 0.3
	if _wide:
		for i in range(MORE_CROWD.size()):
			var more: Array = MORE_CROWD[i]
			var mood := 3 if _over or (gloomy and (beat + i) % 4 == 0) else (2 if run.combo >= 10 and (beat + i) % 4 > 1 else (beat + i) % 2)
			_art(FANS, 64, 72, mood, more[2], int(more[0]) - 32, _neck_y + int(more[1]) - 68)
	for i in range(CROWD.size()):
		var spot: Array = CROWD[i]
		var pose := (beat + i) % 2
		if run.combo >= 10 and (beat + i) % 4 > 1:
			pose = 2
		if _over or (gloomy and (beat + i) % 4 == 0):
			pose = 3
		var thrown := _throws.filter(func(t: Dictionary) -> bool: return t["fan"] == i)
		if not thrown.is_empty():
			pose = 4 if thrown[0]["age"] < AIM_TIME else 5
		_art(FANS, 64, 72, pose, spot[2], int(spot[0]) - 32, _neck_y + int(spot[1]) - 68)
		if pose == 4:
			_fruit(thrown[0]["fruit"], _fruit_in_hand(i), 0)


func _fruit_in_hand(fan: int) -> Vector2:
	var spot: Array = CROWD[fan]
	return Vector2(int(spot[0]) + 21, _neck_y + int(spot[1]) - 43)


## A fruit with its middle at `at`, turned by quarters.
func _fruit(kind: int, at: Vector2, quarters: int) -> void:
	var middle := at.round() * PX
	_canvas.draw_set_transform(Vector2(_left(), 0.0) + middle, PI * 0.5 * float(quarters))
	_canvas.draw_texture_rect_region(FRUITS, Rect2(-12 * PX, -12 * PX, 24 * PX, 24 * PX), Rect2(24 * int(FRUIT_FOR[kind]), 0, 24, 24))
	_canvas.draw_set_transform(Vector2(_left(), 0.0))


## How far down the neck something is: k is 0 at its far end and 1 at the targets.
static func _down(k: float) -> float:
	return 150.0 * pow(maxf(k, 0.0), 1.6)


static func _half_width(y: float) -> float:
	return lerpf(34.0, 80.0, y / 184.0)


func _paint_neck() -> void:
	_art(NECK, 180, 184, 0, 0, 0, _neck_y)
	for i in range(6):
		var y := _down(fposmod(float(i) * 1.12 / 6.0 + run.clock / TRAVEL, 1.12))
		var half := roundf(_half_width(y))
		_box(90.0 - half, _neck_y + roundf(y), half * 2.0, 1.0, Color("#C9A98A", 0.55))
	for i in range(3):
		var col := 2 if _hit[i] < PRESS_TIME else (1 if _pressed[i] < PRESS_TIME else 0)
		_art(TARGETS, 48, 32, col, i, _target_x(i) - 24, _neck_y + 135)
	if not _over:
		for j in range(run.notes.size() - 1, -1, -1):  # The nearest ones on top.
			var n := run.notes[j]
			if n["state"] == RhythmRun.HIT:
				continue
			var k := 1.0 - (float(n["time"]) - run.clock) / TRAVEL
			var y := _down(k)
			if k < 0.02 or y > 176.0:
				continue
			var x := 90.0 + float(int(n["lane"]) - 1) * 0.6 * _half_width(y)
			_art(NOTES, 40, 28, clampi(int(y / 30.0), 0, 4), n["lane"], x - 20.0, _neck_y + y - 12.0, Color.WHITE if n["state"] == RhythmRun.WAITING else Color(0.6, 0.55, 0.65, 0.7))
	for i in range(3):
		if _hit[i] < PRESS_TIME * 1.5:
			_small(FX_SPARK, _target_x(i) - 26, _neck_y + 118)
			_small(FX_SPARK, _target_x(i) + 4, _neck_y + 122)


func _tutorial_rows() -> Array:
	return [
		[_picture(64, 58, [[NOTES, Rect2(160, 28, 40, 28), Vector2(12, 0)], [TARGETS, Rect2(96, 32, 48, 32), Vector2(8, 26)]]), "band.tut_1"],
		[_picture(64, 62, [[BAND, Rect2(192 + 16, 14, 64, 62), Vector2(0, 0)]]), "band.tut_2"],
		[_picture(64, 62, [[FANS, Rect2(256, 0, 64, 62), Vector2(0, 0)], [FRUITS, Rect2(48, 0, 24, 24), Vector2(39, 11)]]), "band.tut_3"],
	]
