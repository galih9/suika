extends FestivalGame

## Ski Race, a mini-game of the Winter Skiing Resort (rules in SkiRace). The player's cat stays near the
## top of the screen and the track goes by from bottom to top. Swipe left or right, tap a side of the
## screen or use the arrow keys (or A and D) to switch lanes. Coming in first opens a card with the
## button for the next level; any other place ends the run.
## Art: tools/ski_art/make_sheets.py, whose header lists every sheet.

const CATS_SHEET := preload("res://assets/ski/race_cats.png")
const HEADS := preload("res://assets/ski/race_heads.png")
const THINGS := preload("res://assets/ski/race_things.png")
const TRACK := preload("res://assets/ski/race_track.png")
const SNOW := preload("res://assets/ski/race_snow.png")
const PINE := preload("res://assets/merge/decor_snowy_pine.png")

const MIDDLE := 90.0
const LANE := 35.0
const TRACK_HALF := LANE * 2.0
const TILE := 256.0  # Height of TRACK and SNOW.
## Cells of CATS_SHEET, and the place of the skis in them.
const CELL := Vector2(46, 66)
const FEET := Vector2(23, 48)
const RUN := 0
const LEAN_LEFT := 2
const LEAN_RIGHT := 4
const BOOSTED := 6
const TUMBLING := 8
const CHEERING := 9
const HEAD := Vector2(28, 26)
const NAMES: Array[String] = ["", "Pepper", "Snowy", "Misty", "Patches", "Mocha"]
const SWIPE := 9.0  # How far a finger has to slide, in art pixels.
const CHEER_TIME := 1.7  # To look at the finish before the card.
const METRE := 10.0
## How the light is at each level: the last one stays. Snow falls from SNOW_FROM on.
const LIGHT: Array[Color] = [Color.WHITE, Color.WHITE, Color("#FFECE4"), Color("#CED6F4"), Color("#A2ABE2")]
const SNOW_FROM := 4
const FLAKES := 90
const FLAME: Array[Color] = [Color("#FFF7CC"), Color("#FFC23A"), Color("#F97A22"), Color("#E2434A")]
const NAVY := Color("#231240")
const MEDALS: Array[Color] = [Color("#FFCC33"), Color("#C3CEDC"), Color("#E0A06A"), Color("#DCE8F0")]

var race := SkiRace.new()
var best_level := 1
var _camera := 0.0  # What's at the top of the screen.
var _me_y := 130.0
var _shake := 0.0
var _cheer := -1.0  # Seconds since the player came in, below 0 before.
var _count := 0  # The number of the countdown that was shown last.
var _presses := {}  # Finger -> {"x", "swiped"}
var _scenery: Array = []  # [d, what, x, look], from the top down.
var _trails: Array = []  # For each cat pieces of its track in the snow: [x, width, from, to].
var _dice := RandomNumberGenerator.new()

var _air: Control  # What the light of the level doesn't color: falling snow, streaks and signs.
var _place_panel: Panel
var _place_label: Label
var _of_label: Label
var _bar: Panel
var _bar_fill: Panel
var _bar_heads: Array[TextureRect] = []
var _level_label: Label
var _won_layer: Control
var _won_card: PanelContainer
var _won_text: Label
var _won_points: Label
var _next_button: Button
var _won_list: VBoxContainer
var _over_list: VBoxContainer


func _mode() -> int:
	return GameMode.Mode.SKI


func current_score() -> int:
	return race.points


func _over_key() -> String:
	return "ski.over"


func _over_lines() -> Array[String]:
	return [Loc.t("ski.reached", [race.level]), Loc.t("ski.boosters", [race.bolts])]


func is_running() -> bool:
	return super() and not _won_layer.visible


func _announce() -> void:
	pass  # The countdown does that.


# --- The run -------------------------------------------------------------------------------------

func _new_run(seed_value: int) -> void:
	race = SkiRace.new(seed_value)
	_won_layer.visible = false
	_start_level()


func _start_level() -> void:
	_cheer = -1.0
	_count = 0
	_shake = 0.0
	_presses.clear()
	_trails.clear()
	for i in range(race.cats.size()):
		_trails.append([])
	for i in range(_bar_heads.size()):
		_bar_heads[i].visible = i < race.cats.size()
	_canvas.self_modulate = LIGHT[mini(race.level, LIGHT.size()) - 1]
	_level_label.text = Loc.t("ski.level", [race.level])
	_plant()
	_follow()


func _play(delta: float) -> void:
	_go(delta)
	if race.time < 0.0:
		var number := ceili(-race.time / SkiRace.COUNTDOWN * 3.0)
		if number != _count:
			_count = number
			_float_text(str(number), Vector2(MIDDLE, _me_y + 80.0), 170, Color.WHITE, 0.55)
			AudioManager.play_pop(0.9)
	if _cheer >= 0.0:
		_cheer += delta
		if _cheer >= CHEER_TIME:
			_open_won_card()


## The race goes on, also behind the summary for a moment.
func _go(delta: float) -> void:
	var step := minf(delta, 0.1)
	for e in race.tick(step):
		_show(e)
	_shake = maxf(_shake - step, 0.0)
	_follow()
	_draw_trails()


func _process(delta: float) -> void:
	super(delta)
	if _over and race.is_finished() and race.time < race.finish_time(0) + 4.0:
		_go(delta)
	_update_hud()
	_air.queue_redraw()


func _show(e: Dictionary) -> void:
	var at := Vector2(_lane_x(race.cats[0]["x"]), _me_y + 30.0)  # Below the skis, clear of the bar.
	match String(e["type"]):
		"go":
			_float_text(Loc.t("ski.go"), Vector2(MIDDLE, _me_y + 80.0), 130, UITheme.GOLD, 0.7)
			AudioManager.play_wave_clear()
		"boost":
			if e["cat"] == 0:
				_float_text(Loc.t("ski.boost"), at, 50, UITheme.GOLD)
				AudioManager.play_pop(1.5)
		"tumble":
			if e["cat"] == 0:
				_float_text(Loc.t("ski.ouch"), at, 50, Color("#FF8A94"))
				_shake = 0.35
				AudioManager.play_concrete_crush()
		"slip":
			if e["cat"] == 0:
				_float_text(Loc.t("ski.slip"), at, 50, Color("#9ADCF9"))
				AudioManager.play_squeak(1.2)
		"finish":
			if e["place"] == 1:
				_cheer = 0.0
				_float_text(_ordinal(1) + "!", Vector2(MIDDLE, _me_y + 70.0), 120, UITheme.GOLD, 1.4)
				AudioManager.play_unlock()
			else:
				_end_run()


func _ordinal(place: int) -> String:
	return Loc.t("ski.place_%d" % place) if place <= 3 else Loc.t("ski.place_n", [place])


# --- Steering ------------------------------------------------------------------------------------

func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo or not is_running():
		return
	if key.keycode == KEY_LEFT or key.keycode == KEY_A:
		steer(-1)
	elif key.keycode == KEY_RIGHT or key.keycode == KEY_D:
		steer(1)


## A swipe counts as soon as the finger has slid far enough, and may go on into the next lane. A press
## that never slides is a tap on that side of the screen.
func _pointer(at: Vector2, finger: int, down: bool) -> void:
	if down:
		_presses[finger] = {"x": at.x, "swiped": false}
	elif _presses.has(finger):
		if not _presses[finger]["swiped"]:
			steer(-1 if at.x < MIDDLE else 1)
		_presses.erase(finger)


func _pointer_moved(at: Vector2, finger: int) -> void:
	if not _presses.has(finger):
		return
	var press: Dictionary = _presses[finger]
	var slid: float = at.x - press["x"]
	# Once it has switched, the next lane takes a longer slide, so one flick is one lane.
	if absf(slid) >= (SWIPE * 3.0 if press["swiped"] else SWIPE):
		press["swiped"] = true
		press["x"] = at.x
		steer(signi(roundi(slid)))


## Off to the next lane, to the left (-1) or right (1).
func steer(way: int) -> void:
	if not is_running() or not race.steer(way):
		return
	AudioManager.play_whoosh()
	if race.pushed:
		AudioManager.play_pop(0.7)


# --- The slope -----------------------------------------------------------------------------------

func _lane_x(lane: float) -> float:
	return MIDDLE + (lane - 1.5) * LANE


func _follow() -> void:
	_camera = race.cats[0]["d"] - _me_y


## The forest, the flags and the spectators along the track.
func _plant() -> void:
	_scenery.clear()
	_dice.seed = race.level * 7 + 3
	for side: float in [-1.0, 1.0]:
		var edge := MIDDLE + side * (TRACK_HALF + 4.0)
		var d := -300.0
		while d < race.length + 600.0:
			var what := _dice.randf()
			if absf(d) < 95.0 or absf(d - race.length) < 110.0:
				what = 1.0  # Everybody wants to see the start and the finish.
			if what < 0.72:
				_scenery.append([d, "pine", edge + side * _dice.randf_range(13.0, 20.0), 0])
				d += _dice.randf_range(24.0, 36.0)
			elif what < 0.8:
				_scenery.append([d, "snowman", edge + side * 12.0, 0])
				d += 42.0
			else:
				for i in range(3):
					_scenery.append([d, "fan", edge + side * (10.0 + 4.0 * float(i % 2)), _dice.randi() % 6])
					d += 20.0
				d += 14.0
		var flag := 0
		d = -300.0
		while d < race.length + 600.0:
			_scenery.append([d, "flag", MIDDLE + side * (TRACK_HALF + 1.5), flag % 2])
			d += 52.0
			flag += 1
	_scenery.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])


## The tracks of the skis: pieces with the same x are one long piece.
func _draw_trails() -> void:
	for i in range(race.cats.size()):
		var c := race.cats[i]
		if c["tumble"] > SkiRace.TUMBLE_TIME * 0.45:
			continue  # In the air.
		var trail: Array = _trails[i]
		var x := roundf(_lane_x(c["x"]))
		if not trail.is_empty() and trail[-1][0] == x and float(c["d"]) - float(trail[-1][3]) < 24.0:
			trail[-1][3] = c["d"]
		else:
			var before: float = trail[-1][3] if not trail.is_empty() else c["d"]
			if float(c["d"]) - before > 24.0:
				before = c["d"]
			var wide := clampf(absf(x - float(trail[-1][0])), 2.0, 6.0) if not trail.is_empty() else 2.0
			trail.append([x, wide, before, c["d"]])
		while not trail.is_empty() and trail[0][3] < _camera - 20.0:
			trail.pop_front()


func _paint_all() -> void:
	var off := Vector2.ZERO
	if _shake > 0.0:
		off = Vector2(sin(_shake * 90.0), cos(_shake * 70.0)) * 16.0 * _shake / 0.35
	_canvas.draw_rect(Rect2(Vector2.ZERO, size), Color("#EEF5FE"))
	_canvas.draw_set_transform(Vector2(_left(), 0.0) + off.round())
	_paint()
	_canvas.draw_set_transform(Vector2.ZERO)


## A thing of THINGS with its top left at (x, y). Whole screen pixels, so what goes by goes by smoothly.
func _put(what: String, x: float, y: float) -> void:
	var region: Rect2 = SkiThings.AT[what]
	_canvas.draw_texture_rect_region(THINGS, Rect2((Vector2(roundf(x), y) * PX).round(), region.size * PX), region)


func _shade(what: String, x: float, y: float) -> void:
	var region: Rect2 = SkiThings.AT["shadow_" + what]
	_put("shadow_" + what, x - floorf(region.size.x * 0.5), y - floorf(region.size.y * 0.5))


func _paint() -> void:
	var tall := float(_tall)
	_paint_ground(tall)
	for trail: Array in _trails:
		for piece: Array in trail:
			var y: float = piece[2] - _camera - 2.0
			var high: float = float(piece[3]) - float(piece[2]) + 1.0
			for side: float in [-6.0, 6.0]:
				_strip(piece[0] + side - 1.0, y, piece[1] + 1.0, high, Color("#D5E4F7"))
				_strip(piece[0] + side - 1.0, y, piece[1], high, Color("#B0CBEC"))
	if race.length - _camera < tall + 20.0:
		_put("line", MIDDLE - TRACK_HALF, race.length - _camera)

	var list := []  # [how near, what, where...], painted from far to near after the shadows.
	_add_scenery(list, tall)
	_add_things(list, tall)
	for i in range(race.cats.size()):
		var y: float = race.cats[i]["d"] - _camera
		if y > -30.0 and y < tall + 70.0:
			_shade("jump" if _hop(i) > 4.0 else "cat", _lane_x(race.cats[i]["x"]) + 2.0, y - 1.0)
			list.append([y + 6.0, "cat", i, y])
	for gate: Array in [[-48.0, "start", "ski.start"], [race.length + 12.0, "finish", "ski.finish"]]:
		var y: float = gate[0] - _camera
		if y > -5.0 and y < tall + 45.0:
			list.append([y, "gate", gate[1], y, gate[2]])
	list.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for item: Array in list:
		match item[1]:
			"cat":
				_paint_cat(item[2], item[3])
			"gate":
				_paint_gate(item[2], item[3], Loc.t(item[4]))
			"pine":
				_canvas.draw_texture_rect(PINE, Rect2((Vector2(roundf(item[2]), item[3]) * PX).round(), Vector2(32, 60) * PX), false)
			_:
				_put(item[1], item[2], item[3])
	for i in range(race.cats.size()):
		_paint_spray(i, tall)


func _strip(x: float, y: float, w: float, h: float, color: Color) -> void:
	_canvas.draw_rect(Rect2((Vector2(x, y) * PX).round(), (Vector2(w, h) * PX).ceil()), color)


func _paint_ground(tall: float) -> void:
	var span := _span()
	var top := -fposmod(_camera, TILE)
	while top < tall:
		var x := floorf(span.x / 128.0) * 128.0
		while x < span.y:
			_canvas.draw_texture_rect(SNOW, Rect2((Vector2(x, top) * PX).round(), Vector2(128, TILE) * PX), false)
			x += 128.0
		_canvas.draw_texture_rect(TRACK, Rect2((Vector2(MIDDLE - 82.0, top) * PX).round(), Vector2(164, TILE) * PX), false)
		top += TILE


func _add_scenery(list: Array, tall: float) -> void:
	var first := _scenery.bsearch_custom(_camera - 10.0, func(a: Array, d: float) -> bool: return a[0] < d)
	for i in range(first, _scenery.size()):
		var y: float = _scenery[i][0] - _camera
		if y > tall + 65.0:
			break
		var x: float = _scenery[i][2]
		var look: int = _scenery[i][3]
		match _scenery[i][1]:
			"pine":
				_add_pine(list, x, y)
			"snowman":
				_shade("snowman", x + 2.0, y - 2.0)
				list.append([y, "snowman", x - 14.0, y - 38.0])
			"fan":
				var up := int(_time * 4.0 + look) % 2
				_shade("fan", x + 1.0, y - 2.0)
				list.append([y, "fan_%d%d" % [look, up], x - 13.0, y - 30.0 - 2.0 * up])
			"flag":
				var left := x < MIDDLE
				list.append([y, "flag_%s%d%d" % ["r" if look == 0 else "b", 0 if left else 1, int(_time * 6.0) % 2], x - (4.0 if left else 13.0), y - 26.0])
	if not _wide and size.x <= ART_WIDTH * PX + 1.0:
		return
	# The rest of the forest on wide screens. Where every tree stands follows from its number.
	var span := _span()
	var out := int(maxf(-span.x, span.y - ART_WIDTH) / 25.0) + 2
	for row in range(floori((_camera - 10.0) / 34.0), ceili((_camera + tall + 65.0) / 34.0)):
		for column in range(1, out):
			for side: int in [-1, 1]:
				var number := hash(Vector3i(row, column, side))
				if number % 7 == 0:
					continue
				var x := MIDDLE + side * (TRACK_HALF + 21.0 + 25.0 * column + float(number / 7 % 9))
				if x > span.x - 20.0 and x < span.y + 20.0:
					_add_pine(list, x, row * 34.0 + float(number / 63 % 26) - _camera)


func _add_pine(list: Array, x: float, y: float) -> void:
	_shade("pine", x + 3.0, y - 3.0)
	list.append([y, "pine", x - 16.0, y - 60.0])


func _add_things(list: Array, tall: float) -> void:
	for o in race.things:
		var y: float = o["d"] - _camera
		if y > tall + 90.0:
			break
		if y < -30.0 or o.has("taken"):
			continue
		var x := _lane_x(o["lane"])
		match o["kind"]:
			SkiRace.Thing.ROCK:
				_shade("rock", x + 3.0, y + 8.0)
				list.append([y, "rock_%d" % o["look"], x - 18.0, y - 20.0])
			SkiRace.Thing.LOG:
				x += LANE * 0.5
				_shade("log", x + 2.0, y + 8.0)
				list.append([y, "log", x - 35.0, y - 14.0])
			SkiRace.Thing.ICE:
				list.append([-1000.0, "ice", x - 17.0, y - 23.0])  # Flat on the ground.
			SkiRace.Thing.BALL:
				_shade("ball", x + 3.0, y + 13.0)
				list.append([y, "ball_%d" % (int(_time * 8.0) % 2), x - 17.0, y - 18.0])
			SkiRace.Thing.BOLT:
				var bob := roundf(2.0 * sin(_time * 6.0))
				_shade("bolt", x, y + 13.0)
				list.append([y, "bolt_%d" % (int(_time * 3.0) % 2), x - 14.0, y - 19.0 - bob])


# --- The cats ------------------------------------------------------------------------------------

## How far a tumble is, from 0 to 1, or -1.
func _tumble(cat: int) -> float:
	var left: float = race.cats[cat]["tumble"]
	return 1.0 - left / SkiRace.TUMBLE_TIME if left > 0.0 else -1.0


## How high a cat is above the snow.
func _hop(cat: int) -> float:
	var t := _tumble(cat)
	if t >= 0.0 and t < 0.55:
		return sin(t / 0.55 * PI) * 26.0
	if race.cats[cat]["finish"] >= 0.0 and race.order()[0] == cat:
		return absf(sin(_time * 9.0)) * 3.0
	return 0.0


func _paint_cat(cat: int, y: float) -> void:
	var c := race.cats[cat]
	var step := int(_time * 7.0 + cat) % 2 if c["v"] > 12.0 else 0
	var turn: float = c["lane"] - c["x"]
	var frame := RUN + step
	var quarter := 0
	var t := _tumble(cat)
	if c["finish"] >= 0.0 and c["v"] < 80.0:
		frame = CHEERING + int(_time * 5.0 + cat) % 2
	elif t >= 0.0:
		frame = TUMBLING
		quarter = int(t / 0.55 * 4.0) % 4 if t < 0.55 else 0
	elif c["slip"] > 0.0:
		frame = TUMBLING if step == 0 else (LEAN_LEFT if turn < 0.0 else LEAN_RIGHT)
	elif absf(turn) > 0.12:
		frame = (LEAN_LEFT if turn < 0.0 else LEAN_RIGHT) + step
	elif c["boost"] > 0.0:
		frame = BOOSTED + step
	var region := Rect2(Vector2(frame, cat) * CELL, CELL)
	var at := (Vector2(roundf(_lane_x(c["x"])), y - _hop(cat)) * PX).round()
	if quarter == 0:
		_canvas.draw_texture_rect_region(CATS_SHEET, Rect2(at - FEET * PX, CELL * PX), region)
		return
	# Head over heels, in quarters, so its pixels stay straight.
	var middle := Vector2(0.0, -15.0) * PX
	var base := Vector2(_left(), 0.0)
	_canvas.draw_set_transform(base + at + middle, quarter * PI * 0.5)
	_canvas.draw_texture_rect_region(CATS_SHEET, Rect2(-CELL * 0.5 * PX, CELL * PX), region)
	_canvas.draw_set_transform(base)


## Snow from the skis, the fire of a booster, and what flies about when a cat tumbles.
func _paint_spray(cat: int, tall: float) -> void:
	var c := race.cats[cat]
	var y: float = c["d"] - _camera
	if y < -20.0 or y > tall + 90.0:
		return
	var x := roundf(_lane_x(c["x"]))
	_dice.seed = int(_time * 20.0) * 7 + cat
	var t := _tumble(cat)
	var turn := signf(roundf((float(c["lane"]) - float(c["x"])) * 4.0))
	if t >= 0.0 and t < 0.6:
		for i in range(22):
			var way := Vector2.from_angle(_dice.randf() * TAU) * (t / 0.6 * 30.0 * _dice.randf_range(0.5, 1.0))
			_dot(x + way.x, y + way.y * 0.6, 3.0 if i % 2 == 0 else 2.0, Color.WHITE if i % 3 > 0 else Color("#B0CBEC"))
	elif t >= 0.0:
		for i in range(3):
			var turned := _time * 7.0 + float(i) * TAU / 3.0
			_dot(x + cos(turned) * 14.0, y - 46.0 + sin(turned) * 4.0, 3.0, UITheme.GOLD)
	elif c["v"] > 12.0:
		for i in range(9 if turn != 0.0 or c["boost"] > 0.0 else 5):
			var side := -turn if turn != 0.0 else (1.0 if i % 2 == 0 else -1.0)
			_dot(x + side * (8.0 + _dice.randf() * 9.0), y + 8.0 - _dice.randf() * 26.0, 1.0 if i % 3 > 0 else 2.0, Color.WHITE if i % 5 < 3 else Color("#AAC8EC"))
	if c["boost"] > 0.0 and t < 0.0:
		var high := 52.0 * minf(1.0, c["boost"] + 0.35)
		for i in range(44):
			var up := _dice.randf()
			var wide := 13.0 * (1.0 - up) + 2.0
			_dot(x + _dice.randf_range(-wide, wide), y - 40.0 - up * high, 4.0 if up < 0.4 else 3.0 if up < 0.75 else 2.0, FLAME[mini(int(up * 4.2), 3)])


func _dot(x: float, y: float, side: float, color: Color) -> void:
	_strip(roundf(x), roundf(y), side, side, color)


func _paint_gate(which: String, y: float, word: String) -> void:
	var region: Rect2 = SkiThings.AT[which]
	var x := MIDDLE - region.size.x * 0.5
	_put(which, x, y - 40.0)
	var font := UITheme.get_font(true)
	var font_size := 58
	var wide := font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	if wide > 400.0:
		font_size = int(font_size * 400.0 / wide)
		wide = 400.0
	var at := Vector2(MIDDLE * PX - wide * 0.5, (y - 25.5) * PX + (font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5).round()
	_canvas.draw_string_outline(font, at, word, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 12, Color("#33222E"))
	_canvas.draw_string(font, at, word, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color("#FFF6EA"))


# --- In front of it all --------------------------------------------------------------------------

func _paint_air() -> void:
	var tall := float(_tall)
	var span := _span()
	var me := race.cats[0]
	_air.draw_set_transform(Vector2(_left(), 0.0))
	if me["boost"] > 0.0 and not _over:
		_dice.seed = int(_time * 20.0)
		for i in range(12):
			var x := _dice.randf_range(0.0, 40.0)
			x = span.x + x if i % 2 == 0 else span.y - x
			_air.draw_rect(Rect2(Vector2(roundf(x), roundf(_dice.randf() * tall)) * PX, Vector2(1.0, _dice.randf_range(14.0, 40.0)) * PX), Color.WHITE)
	if race.level >= SNOW_FROM:
		_dice.seed = 1
		var wide := span.y - span.x
		for i in range(roundi(FLAKES * wide / ART_WIDTH)):
			var big: float = [1.0, 1.0, 2.0, 2.0, 3.0][i % 5]
			var y := fposmod(_dice.randf() * tall + _time * (40.0 + 30.0 * big) - _camera * 0.6, tall)
			var x := span.x + fposmod(_dice.randf() * wide + 8.0 * sin(_time * 1.5 + i) - _time * 14.0 * big, wide)
			_air.draw_rect(Rect2(Vector2(floorf(x), floorf(y)) * PX, Vector2(big, big) * PX), Color.WHITE)
	if not race.is_finished() and _tumble(0) < 0.0:
		var at := Vector2(roundf(_lane_x(me["x"])), _me_y - 52.0 + roundf(1.5 * sin(_time * 7.0))) * PX
		_air.draw_colored_polygon(PackedVector2Array([at + Vector2(-26, -22), at + Vector2(26, -22), at + Vector2(0, 10)]), Color("#33222E"))
		_air.draw_colored_polygon(PackedVector2Array([at + Vector2(-17, -17), at + Vector2(17, -17), at + Vector2(0, 3)]), UITheme.GOLD)
	_paint_signs(tall)
	_air.draw_set_transform(Vector2.ZERO)


## The cats that are further down than the screen shows, with how far ahead they are.
func _paint_signs(tall: float) -> void:
	if race.is_finished():
		return
	var used := {}
	var nearest := race.order()
	nearest.reverse()
	for cat in nearest:
		var ahead: float = race.cats[cat]["d"] - race.cats[0]["d"]
		if _me_y + ahead < tall - _foot + 34.0:
			continue
		if used.size() == SkiRace.LANES:
			break  # No room for a fifth sign.
		var lane: int = race.cats[cat]["lane"]
		while used.has(lane):
			lane = (lane + 1) % SkiRace.LANES
		used[lane] = true
		var at := Vector2(_lane_x(lane) * PX, (tall - _foot - 3.0) * PX)
		_air.draw_style_box(UITheme.make_panel_style(Color(1, 1, 1, 0.92), Color.WHITE, 24, 0), Rect2(at + Vector2(-50, -104), Vector2(100, 104)))
		_air.draw_texture_rect_region(HEADS, Rect2(at + Vector2(-28, -98), HEAD * 2.0), Rect2(HEAD.x * cat, 0, HEAD.x, HEAD.y))
		_air.draw_string(UITheme.get_font(true), at + Vector2(-50, -20), "%d m" % roundi(ahead / METRE), HORIZONTAL_ALIGNMENT_CENTER, 100, 25, UITheme.TEXT_DARK)
		_air.draw_colored_polygon(PackedVector2Array([at + Vector2(-10, -13), at + Vector2(10, -13), at + Vector2(0, -3)]), UITheme.DANGER_RED)


# --- Score, place and bar ------------------------------------------------------------------------

func _build_more_hud() -> void:
	_air = _layer()
	_air.draw.connect(_paint_air)
	move_child(_air, _canvas.get_index() + 1)
	_place_panel = Panel.new()
	_place_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(NAVY, 0.82), Color(NAVY, 0.0), 26, 0))
	add_child(_place_panel)
	_place_label = _hud_label("", 56, Color.WHITE, 12)
	_place_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_of_label = _hud_label("", 28, Color.WHITE, 8)
	_of_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_bar = Panel.new()
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.add_theme_stylebox_override("panel", UITheme.make_panel_style(NAVY, Color.WHITE, 19, 6))
	add_child(_bar)
	_bar_fill = Panel.new()
	_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar_fill.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.BLUE, UITheme.BLUE, 13, 0))
	_bar.add_child(_bar_fill)
	for i in range(SkiRace.MOST_CATS):
		var head := _head(i, 3.0 if i == 0 else 2.0)
		_bar_heads.append(head)
	for i in range(SkiRace.MOST_CATS - 1, -1, -1):
		_bar.add_child(_bar_heads[i])  # The player's on top.
	_level_label = _hud_label("", 30, Color.WHITE, 10)
	_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT


func _head(cat: int, zoom: float) -> TextureRect:
	var at := AtlasTexture.new()
	at.atlas = HEADS
	at.region = Rect2(HEAD.x * cat, 0, HEAD.x, HEAD.y)
	var r := TextureRect.new()
	r.texture = at
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.custom_minimum_size = HEAD * zoom
	r.size = HEAD * zoom
	return r


func _place() -> void:
	var top := _home_button.position.y
	var right := size.x - 24.0
	var left := right - SIDE_W if _wide else 24.0
	_place_panel.size = Vector2(196.0, 80.0)
	_place_panel.position = Vector2(right - 196.0, top - 4.0)
	_place_label.position = _place_panel.position + Vector2(-40.0, 2.0)
	_place_label.size = Vector2(166.0, 72.0)
	_of_label.position = _place_panel.position + Vector2(136.0, 24.0)
	_of_label.size = Vector2(56.0, 40.0)
	_leaderboard_button.place(top, INF)
	_bar.position = Vector2(left, top + 94.0)
	_bar.size = Vector2(right - left, 38.0)
	_level_label.position = Vector2(left + 8.0, top + 140.0)
	_level_label.size = Vector2(300.0, 40.0)
	_score_label.add_theme_font_size_override("font_size", 40)
	_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_score_label.position = Vector2(right - 308.0, top + 134.0)
	_score_label.size = Vector2(300.0, 52.0)
	_challenge_label.position = Vector2(left, top + 184.0)
	_challenge_label.size = Vector2(right - left, 36.0)
	var room := float(_tall - _inset)
	_me_y = _inset + roundf(clampf(room * 0.36, 108.0, 136.0))
	_follow()


func _update_hud() -> void:
	var order := race.order()
	var place := order.find(0) + 1
	_place_label.text = _ordinal(place)
	_place_label.add_theme_color_override("font_color", UITheme.GOLD if place == 1 else Color.WHITE)
	_of_label.text = "/%d" % race.cats.size()
	var room := _bar.size.x - 84.0
	for i in range(race.cats.size()):
		var at := 42.0 + room * clampf(race.cats[i]["d"] / race.length, 0.0, 1.0)
		_bar_heads[i].position = Vector2(at, 14.0) - _bar_heads[i].size * 0.5
	_bar_fill.position = Vector2(6.0, 6.0)
	_bar_fill.size = Vector2(maxf(_bar_heads[0].position.x + 42.0 - 6.0, 26.0), 26.0)


# --- The cards -----------------------------------------------------------------------------------

func _build_over_card() -> void:
	super()
	_over_list = _make_list()
	var col := _over_card.get_child(0)
	col.add_child(_over_list)
	col.move_child(_over_list, 1)
	_build_won_card()


func _build_won_card() -> void:
	_won_layer = _overlay()
	_won_card = _card(_won_layer, 580.0)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	_won_card.add_child(col)
	var title := UITheme.make_label(Loc.t("ski.won"), 52, Color.WHITE, true, 16, UITheme.ORANGE_SHADOW)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(title)
	_won_text = UITheme.make_label("", 28, UITheme.TEXT_MUTED, true)
	_won_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_won_text)
	_won_list = _make_list()
	col.add_child(_won_list)
	_won_points = UITheme.make_label("", 32, UITheme.GOLD_SHADOW, true)
	_won_points.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_won_points)
	_next_button = Button.new()
	_next_button.custom_minimum_size = Vector2(0.0, 92.0)
	UITheme.style_primary_button(_next_button)
	_next_button.pressed.connect(_on_next_pressed)
	col.add_child(_next_button)
	var stop := Button.new()
	stop.custom_minimum_size = Vector2(0.0, 76.0)
	UITheme.style_secondary_button(stop)
	UITheme.set_button_content(stop, "close", Loc.t("ski.stop"), 28, UITheme.TEXT_DARK, Color(0, 0, 0, 0), 26.0)
	stop.pressed.connect(_on_stop_pressed)
	col.add_child(stop)


func _make_list() -> VBoxContainer:
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 5)
	return list


## Who came in when.
func _fill_list(list: VBoxContainer) -> void:
	for old in list.get_children():
		list.remove_child(old)
		old.queue_free()
	# By time, because those still on their way only have an estimate. The player's place stays the same.
	var order := race.order()
	order.sort_custom(func(a: int, b: int) -> bool: return race.finish_time(a) < race.finish_time(b))
	for i in range(order.size()):
		var cat := order[i]
		var panel := PanelContainer.new()
		var style := UITheme.make_panel_style(Color("#FFF0C2") if cat == 0 else Color("#EEF6FB"), Color.TRANSPARENT, 20, 0)
		style.content_margin_left = 12.0
		style.content_margin_right = 20.0
		style.content_margin_top = 0.0
		style.content_margin_bottom = 0.0
		panel.add_theme_stylebox_override("panel", style)
		list.add_child(panel)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		panel.add_child(row)
		var medal := PanelContainer.new()
		medal.custom_minimum_size = Vector2(38.0, 38.0)
		medal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		medal.add_theme_stylebox_override("panel", UITheme.make_panel_style(MEDALS[mini(i, 3)], Color.TRANSPARENT, 19, 0))
		row.add_child(medal)
		var number := UITheme.make_label(str(i + 1), 24, UITheme.TEXT_DARK, true)
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		medal.add_child(number)
		row.add_child(_head(cat, 2.0))
		var cat_name := UITheme.make_label(Loc.t("ski.you") if cat == 0 else NAMES[cat], 28, UITheme.TEXT_DARK, true)
		cat_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(cat_name)
		var seconds := race.finish_time(cat)
		row.add_child(UITheme.make_label("%d:%04.1f" % [int(seconds) / 60, fmod(seconds, 60.0)], 26, UITheme.TEXT_MUTED, true))


func _open_won_card() -> void:
	_cheer = -1.0
	_fill_list(_won_list)
	_won_text.text = Loc.t("ski.cleared", [race.level])
	_won_points.text = Loc.t("ski.score", [UITheme.format_number(race.points)])
	UITheme.set_button_content(_next_button, "play", Loc.t("ski.level", [race.level + 1]), 34, Color.WHITE, UITheme.GREEN_SHADOW.darkened(0.2), 32.0)
	_won_layer.visible = true
	_pop(_won_card)


func _on_next_pressed() -> void:
	AudioManager.play_click()
	_won_layer.visible = false
	race.next_level()
	_start_level()


## Enough for now: the points of this run are paid out.
func _on_stop_pressed() -> void:
	AudioManager.play_click()
	_won_layer.visible = false
	var instant := has_meta("instant")
	set_meta("instant", true)
	_end_run()
	if not instant:
		remove_meta("instant")


func _end_run() -> void:
	_fill_list(_over_list)
	super()


# --- How-to card ---------------------------------------------------------------------------------

func _tutorial_rows() -> Array:
	var snow := [TRACK, Rect2(16, 20, 66, 44), Vector2.ZERO]
	var thing := func(what: String, at: Vector2) -> Array: return [THINGS, SkiThings.AT[what], at]
	var cat := func(row: int, frame: int, at: Vector2) -> Array: return [CATS_SHEET, Rect2(Vector2(frame, row) * CELL, CELL), at]
	var head := func(row: int, at: Vector2) -> Array: return [HEADS, Rect2(HEAD.x * row, 0, HEAD.x, HEAD.y), at]
	return [
		[_picture(64, 44, [snow, cat.call(1, LEAN_RIGHT, Vector2(26, -4)), cat.call(0, LEAN_LEFT, Vector2(-6, -4))]), "ski.tut_1"],
		[_picture(64, 44, [snow, thing.call("bolt_0", Vector2(2, 8)), cat.call(0, BOOSTED, Vector2(24, -4))]), "ski.tut_2"],
		[_picture(64, 44, [snow, thing.call("ball_0", Vector2(31, 2)), thing.call("rock_0", Vector2(-2, 10))]), "ski.tut_3"],
		[_picture(64, 44, [snow, thing.call("line", Vector2(-20, 30)), head.call(2, Vector2(-2, 10)), head.call(3, Vector2(38, 10)), head.call(0, Vector2(18, 4))]), "ski.tut_4"],
	]
