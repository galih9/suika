extends FestivalGame

## Potion Sort, the Ancient Castle's mini-game (rules in PotionSort): tap a bottle, then the one to pour it into.
## The rules are always ahead of what's on the screen: a pour counts at once, and then it's shown. So the next
## bottle can be picked while the last one still pours.
## Art: tools/potion_art/make_sheets.py, whose header lists every sheet.

const GLASSES := {3: preload("res://assets/castle/potion_glass_3.png"), 4: preload("res://assets/castle/potion_glass_4.png"), 5: preload("res://assets/castle/potion_glass_5.png"), 6: preload("res://assets/castle/potion_glass_6.png")}
const LIQUIDS := {3: preload("res://assets/castle/potion_liquid_3.png"), 4: preload("res://assets/castle/potion_liquid_4.png"), 5: preload("res://assets/castle/potion_liquid_5.png"), 6: preload("res://assets/castle/potion_liquid_6.png")}
const CORK := preload("res://assets/castle/potion_cork.png")
const SHELF := preload("res://assets/castle/potion_shelf.png")
const WALL := preload("res://assets/castle/potion_wall.png")
const TORCH := preload("res://assets/castle/potion_torch.png")
const GLOW := preload("res://assets/castle/potion_glow.png")
const TABLE := preload("res://assets/castle/potion_table.png")
const CAT := preload("res://assets/castle/potion_cat.png")
const HOURGLASS := preload("res://assets/castle/potion_hourglass.png")
const BUBBLES := preload("res://assets/castle/potion_bubbles.png")

const COLORS: Array[Color] = [Color("#EE3E4C"), Color("#FFD23C"), Color("#4CC84E"), Color("#3A66F0"), Color("#9A48E0"), Color("#FF8A2A"), Color("#58DCEC"), Color("#FF86C8")]
const ZOOMS: Array[float] = [PX, 11.0 / 3.0, 10.0 / 3.0, 3.0, 8.0 / 3.0, 7.0 / 3.0, 2.0, 5.0 / 3.0]
const SHELF_ROWS := 12
const STAND := 3  # Bottles stand on this row of a shelf.
const AIR := 7  # Between a shelf and the bottles under it.
const TABLE_ROWS := 54  # Of the table, as much as has to be on the screen,
const CAT_ROWS := 22  # and what the wizard's hat needs above it.
const CAT_AT := Vector2(66, -36)  # On the table.
const HOURGLASS_AT := Vector2(39, 2)
const BUBBLES_AT := Vector2(145, 0)
const LIFT := 7.0  # How far the picked bottle is raised.
const ABOVE := 6.0  # A bottle pours from this far above the other one's mouth.

const FLY_TIME := 0.17
const POUR_TIME := 0.12  # And so much for every layer:
const LAYER_TIME := 0.1
const LEVEL_TIME := 0.8  # Until a new level can be played.
const PARTY_TIME := 2.2
const CORK_TIME := 0.22
const HURRY := 15.0  # Seconds left when the wizard starts to worry.
const NEVER := 1.0e9
const BAR_COLOR := Color("#4FB4FF")
const HURRY_COLOR := Color("#FF5A5A")
const CONFETTI: Array[Color] = [Color("#FF86C8"), Color("#FFD23C"), Color("#4CC84E"), Color("#58DCEC"), Color.WHITE, Color("#B98CFF")]

var run := PotionSort.new()
var picked := -1
var _zoom := PX
var _spots: Array[Vector2] = []  # The mouth of each bottle.
var _shelves: Array[Vector3] = []  # Left, top, width.
var _table_at := 0.0
var _pours: Array[Dictionary] = []  # {"from", "to", "color", "count", "at", "result"}
var _picked_at := 0.0
var _corks := {}  # Bottle -> when it got its cork.
var _shaken := {}  # Bottle -> when.
var _level_at := 0.0
var _clear_at := NEVER
var _over_at := NEVER
var _glad_until := 0.0
var _said_stuck := false
var _last_tick := 0
var _bar: Dictionary
var _undo_button: Button
var _restart_button: Button


func _mode() -> int:
	return GameMode.Mode.POTIONS


func current_score() -> int:
	return run.score


func _over_key() -> String:
	return "sort.over"


func _over_lines() -> Array[String]:
	return [Loc.t("jumble.reached", [run.level]), Loc.t("sort.bottles", [UITheme.format_number(run.finished)])]


func _new_run(seed_value: int) -> void:
	run = PotionSort.new(seed_value)
	_over_at = NEVER
	_fresh_level()


func _fresh_level() -> void:
	picked = -1
	_pours.clear()
	_corks.clear()
	_shaken.clear()
	_clear_at = NEVER
	_level_at = _time
	_glad_until = 0.0
	_said_stuck = false
	_last_tick = 0


func _announce() -> void:
	_float_text(Loc.t("sort.start"), Vector2(90, _spots[0].y - 4.0), 46, Color.WHITE, 1.4)


func _process(delta: float) -> void:
	super(delta)
	var left := ceili(run.time_left)
	(_bar["text"] as Label).text = "%s   %d:%02d" % [Loc.t("jumble.level", [run.level]), left / 60, left % 60]
	_set_bar(_bar, run.time_left / run.time_all, HURRY_COLOR if _hurries() else BAR_COLOR)
	var can := is_running() and run.can_undo()
	for b: Button in [_undo_button, _restart_button]:
		b.modulate.a = 1.0 if can else 0.45
	if can and _said_stuck:
		var k := 1.0 + 0.1 * absf(sin(_time * 5.0))
		_undo_button.scale = Vector2(k, k)
	else:
		_undo_button.scale = Vector2.ONE


func _hurries() -> bool:
	return run.time_left <= HURRY and not run.is_cleared()


func _play(delta: float) -> void:
	clock += delta
	for i in range(_pours.size() - 1, -1, -1):
		var p := _pours[i]
		if not p["landed"] and _time >= float(p["at"]) + FLY_TIME + _pour_time(p):
			p["landed"] = true
			_landed(p)
		if _time >= float(p["at"]) + FLY_TIME * 2.0 + _pour_time(p):
			_pours.remove_at(i)
	if _over_at < NEVER:
		if _time >= _over_at:
			_end_run()
		return
	if _time >= _clear_at + PARTY_TIME:
		run.next_level()
		_fresh_level()
		_layout()
		_float_text(Loc.t("jumble.level", [run.level]), Vector2(90, _spots[0].y + 20.0), 84, UITheme.GOLD, 1.2)
		AudioManager.play_whoosh()
	if _time < _level_at + LEVEL_TIME:
		return
	if run.step(delta):
		picked = -1
		_over_at = _time + 0.3
		return
	if _hurries() and ceili(run.time_left) != _last_tick and run.time_left <= 10.0:
		_last_tick = ceili(run.time_left)
		AudioManager.play_pop(0.7)
	if not _said_stuck and _pours.is_empty() and run.is_stuck():
		_said_stuck = true
		AudioManager.play_heart_loss()
		_float_text(Loc.t("sort.stuck"), Vector2(90, _table_at - 20.0), 42, Color("#FFC0A8"), 1.8)


## The potion of a pour is in its new bottle.
func _landed(p: Dictionary) -> void:
	var result: Dictionary = p["result"]
	if not result["done"]:
		return
	var b: int = p["to"]
	_corks[b] = _time
	_glad_until = _time + 1.1
	AudioManager.play_unlock()
	_float_text("+%d" % result["points"], _spots[b] + Vector2(0, -6), 44, UITheme.GOLD)
	if result["clear"]:
		_clear_at = _time + 0.45
		var points := run.take_clear_points()
		var id := _run_id
		get_tree().create_timer(0.45).timeout.connect(func() -> void:
			if _run_id == id and is_inside_tree():
				_celebrate(points)
		)


func _celebrate(points: int) -> void:
	AudioManager.play_wave_clear()
	_float_text(Loc.t("sort.clear", [points]), Vector2(90, (_spots[0].y + _table_at) * 0.5), 64, UITheme.GOLD, 1.5)
	_punch(_bar["back"])


# --- Touch -------------------------------------------------------------------------------------------

## Whether bottles can be picked right now.
func is_ready() -> bool:
	return is_running() and _over_at == NEVER and not run.is_cleared() and _time >= _level_at + LEVEL_TIME


func bottle_at(at: Vector2) -> int:
	var tall: int = _sizes()["tall"]
	var best := -1
	var nearest := 17.0
	for i in range(_spots.size()):
		if at.y < _spots[i].y - AIR or at.y > _spots[i].y + tall + SHELF_ROWS - STAND:
			continue
		var off := absf(at.x - _spots[i].x)
		if off < nearest:
			nearest = off
			best = i
	return best


func _pointer(at: Vector2, _finger: int, down: bool) -> void:
	if down and is_ready():
		_tap(bottle_at(at))


func _tap(b: int) -> void:
	if b < 0 or b == picked:
		if picked >= 0:
			AudioManager.play_drop()
		picked = -1
		return
	if picked >= 0 and run.amount(picked, b) > 0:
		_start_pour(picked, b)
		return
	# It can't go there: this bottle is picked instead, if it can be.
	if run.bottles[b].is_empty() or run.is_done(b):
		_shaken[b] = _time
		AudioManager.play_squeak(0.8)
		picked = -1
		return
	_hurry(b, true)
	picked = b
	_picked_at = _time
	AudioManager.play_pop(1.2)


## Somebody quick wants a bottle that's still busy: what it pours, and if `both` what's poured into it, is done at once.
func _hurry(b: int, both: bool) -> void:
	for i in range(_pours.size() - 1, -1, -1):
		var p := _pours[i]
		if p["from"] != b and not (both and p["to"] == b):
			continue
		if not p["landed"]:
			p["landed"] = true
			p["at"] = _time - FLY_TIME - _pour_time(p)  # The other bottle goes back.
			_landed(p)
		if p["from"] == b:
			_pours.remove_at(i)


func _start_pour(from: int, to: int) -> void:
	_hurry(from, true)
	_hurry(to, false)
	var result := run.pour(from, to)
	if result.is_empty():
		return
	_pours.append({"from": from, "to": to, "color": result["color"], "count": result["count"], "at": _time, "result": result, "landed": false})
	picked = -1
	_said_stuck = false
	AudioManager.play_splash()


func _is_pouring(b: int) -> bool:
	return _pours.any(func(p: Dictionary) -> bool: return p["from"] == b)


func _on_undo_pressed() -> void:
	_take_back(run.undo)


func _on_restart_pressed() -> void:
	_take_back(run.start_over)


func _take_back(how: Callable) -> void:
	if not is_ready() or not how.call():
		AudioManager.play_click()
		return
	_pours.clear()
	picked = -1
	_said_stuck = false
	for b: int in _corks.keys():
		if not run.is_done(b):
			_corks.erase(b)
	AudioManager.play_whoosh()


# --- The screen --------------------------------------------------------------------------------------

func _build_more_hud() -> void:
	_bar = _make_bar(28)
	_restart_button = UITheme.make_icon_button("restart")
	_restart_button.pressed.connect(_on_restart_pressed)
	add_child(_restart_button)
	_undo_button = UITheme.make_icon_button("undo")
	_undo_button.pressed.connect(_on_undo_pressed)
	add_child(_undo_button)


func _sizes() -> Dictionary:
	return PotionBottles.ALL[run.layers]


func _place() -> void:
	var below := float(_foot) * PX
	var top := _home_button.position.y
	var back: Panel = _bar["back"]
	var free := top + 152.0
	if _wide:
		back.position = Vector2(size.x - 24.0 - SIDE_W, top + 84.0)
		back.size = Vector2(SIDE_W, 50.0)
		_challenge_label.position.y = top + 146.0
		free = top
	else:
		_score_label.position = Vector2(size.x - 24.0 - 380.0, top - 4.0)
		_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_leaderboard_button.place(top, size.x)  # The score is out of its way here.
		back.position = Vector2(24.0, top + 92.0)
		back.size = Vector2(size.x - 48.0, 50.0)
		if not _challenge.is_empty():
			_challenge_label.position.y = top + 148.0
			free += 36.0
	var n := run.bottles.size()
	var tall: int = _sizes()["tall"]
	var lines := ceili(n / 8.0) if _wide else (2 if n <= 10 else 3)
	var line_rows := AIR + tall + SHELF_ROWS - STAND
	var needs := lines * line_rows + CAT_ROWS + TABLE_ROWS
	_zoom = ZOOMS[-1]
	for z in ZOOMS:
		if (size.y - below - free) / z >= needs:
			_zoom = z
			break
	_table_at = floorf((size.y - below) / _zoom) - TABLE_ROWS
	var first := ceilf(free / _zoom)
	var spare := maxf(_table_at - CAT_ROWS - first - lines * line_rows, 0.0)
	# What's left over goes between the shelves, above and below.
	var gap := minf(floorf(spare / (lines + 1)), 14.0)
	first += floorf((spare - gap * (lines - 1)) * 0.5)
	_spots.clear()
	_shelves.clear()
	var done := 0
	for line in range(lines):
		var here := ceili(float(n - done) / (lines - line))
		var step := minf(176.0 / here, 34.0) if not _wide else 26.0
		var y := first + line * (line_rows + gap) + AIR
		for i in range(here):
			_spots.append(Vector2(roundf(90.0 + (i - (here - 1) * 0.5) * step), y))
		var width := minf(roundf(here * step * 0.5) * 2.0 + 4.0, 212.0 if _wide else 176.0)
		_shelves.append(Vector3(90.0 - width * 0.5, y + tall - STAND, width))
		done += here
	var side := _undo_button.size
	var y := size.y - below - side.y - 12.0
	var middle := size.x * 0.5
	var reach := minf(middle - 24.0, 90.0 * _zoom - 12.0)
	_restart_button.position = Vector2(middle - reach, y)
	_undo_button.position = Vector2(middle + reach - side.x, y)
	_undo_button.pivot_offset = side * 0.5


func _left() -> float:
	return roundf((size.x - float(ART_WIDTH) * _zoom) * 0.5)


func _to_art(at: Vector2) -> Vector2:
	return Vector2((at.x - _left()) / _zoom, at.y / _zoom)


func _to_screen(at: Vector2) -> Vector2:
	return Vector2(_left() + at.x * _zoom, at.y * _zoom)


# --- Painting ----------------------------------------------------------------------------------------

func _paint() -> void:
	var z := _zoom / PX
	_canvas.draw_set_transform(Vector2(_left(), 0.0), 0.0, Vector2(z, z))
	_paint_room()
	for s in _shelves:
		_paint_shelf(s)
	_paint_desk()
	for b in range(run.bottles.size()):
		if not _is_pouring(b) and b != picked:
			_paint_standing(b)
	if picked >= 0:
		_paint_standing(picked)
	for p in _pours:
		_paint_pour(p)
	for b: int in _corks:
		_paint_sparks(b, _time - float(_corks[b]))
	if _time > _clear_at:
		_paint_confetti()


## From the left to the right edge of the screen.
func _edges() -> Vector2:
	return Vector2(-_left() / _zoom, (size.x - _left()) / _zoom)


func _paint_room() -> void:
	var edges := _edges()
	var x := floorf(edges.x / 96.0) * 96.0
	while x < edges.y:
		var y := fposmod(_table_at, 64.0) - 64.0
		while y < _table_at + 32.0:
			_art(WALL, 96, 64, 0, 0, x, y)
			y += 64.0
		x += 96.0
	var places: Array[Vector2] = [Vector2(2, _table_at - 24.0), Vector2(154, _table_at - 24.0)]
	var far := 60.0
	while _wide and far < edges.y - 180.0:
		for y: float in [_table_at - 44.0, _table_at - 124.0]:
			places.append(Vector2(-far, y))
			places.append(Vector2(156.0 + far, y))
		far += 90.0
	for i in range(places.size()):
		var beat := 0.8 + 0.2 * sin(_time * 5.0 + i * 2.0)
		_art(GLOW, 96, 96, 0, 0, places[i].x - 36.0, places[i].y - 34.0, Color(1, 1, 1, beat))
		_art(TORCH, 24, 40, int(_time * 8.0 + i * 1.7) % 4, 0, places[i].x, places[i].y)


## The left part of the sheet and the right part of it, so it can have any width.
func _paint_shelf(s: Vector3) -> void:
	var half := s.z * 0.5
	_canvas.draw_texture_rect_region(SHELF, Rect2(s.x * PX, s.y * PX, half * PX, SHELF_ROWS * PX), Rect2(0, 0, half, SHELF_ROWS))
	_canvas.draw_texture_rect_region(SHELF, Rect2((s.x + half) * PX, s.y * PX, half * PX, SHELF_ROWS * PX), Rect2(176.0 - half, 0, half, SHELF_ROWS))


func _paint_desk() -> void:
	var edges := _edges()
	for side: Vector2 in [Vector2(edges.x - 1.0, -30.0), Vector2(210.0, edges.y + 1.0)]:
		if side.y > side.x:
			_canvas.draw_texture_rect_region(TABLE, Rect2(side.x * PX, _table_at * PX, (side.y - side.x) * PX, 80 * PX), Rect2(8, 0, 1, 80))
	var hop := 0.0
	var pose := 0
	if _over or _over_at < NEVER:
		pose = 3
	elif _time > _clear_at or _time < _glad_until:
		pose = 2
		hop = roundf(4.0 * absf(sin(_time * 8.0)))
	elif _hurries():
		pose = 4
		hop = float(int(_time * 6.0) % 2)
	elif fmod(_time, 3.3) < 0.15:
		pose = 1
	_art(CAT, 48, 72, pose, 0, CAT_AT.x, _table_at + CAT_AT.y - hop)
	_art(TABLE, 240, 80, 0, 0, -30, _table_at)
	_box(edges.x - 1.0, _table_at + 80.0, edges.y - edges.x + 2.0, 60, Color("#5A3026"))  # By the phone's bottom edge.
	_art(HOURGLASS, 20, 30, clampi(roundi(10.0 * (1.0 - run.time_left / run.time_all)), 0, 10), 0, HOURGLASS_AT.x, _table_at + HOURGLASS_AT.y)
	_art(BUBBLES, 30, 14, int(_time * 5.0) % 4, 0, BUBBLES_AT.x, _table_at + BUBBLES_AT.y)


func _pour_time(p: Dictionary) -> float:
	return POUR_TIME + LAYER_TIME * int(p["count"])


## How much of a pour is in the new bottle, 0 to 1.
func _poured(p: Dictionary) -> float:
	return clampf((_time - float(p["at"]) - FLY_TIME) / _pour_time(p), 0.0, 1.0)


## What a bottle looks like now: [color, pixels] from the bottom up, without what hasn't arrived yet and with what
## hasn't left yet.
func _contents(b: int) -> Array:
	var unit: float = _sizes()["layer"]
	var out := []
	for color in run.bottles[b]:
		if not out.is_empty() and out[-1][0] == color:
			out[-1][1] += unit
		else:
			out.append([color, unit])
	for p in _pours:
		var rest := (1.0 - _poured(p)) * int(p["count"]) * unit
		if p["to"] == b and not out.is_empty():
			out[-1][1] = maxf(out[-1][1] - rest, 0.0)
		elif p["from"] == b and rest > 0.0:
			if not out.is_empty() and out[-1][0] == p["color"]:
				out[-1][1] += rest
			else:
				out.append([p["color"], rest])
	return out


## A bottle with its mouth at a place. Returns the row its potion comes up to.
func _paint_bottle(at: Vector2, frame: int, flip: bool, contents: Array, tint := Color.WHITE) -> float:
	var s := _sizes()
	var cell := float(PotionBottles.CELL)
	var from := Vector2(frame % PotionBottles.PER_ROW, frame / PotionBottles.PER_ROW) * cell
	var corner := (at - Vector2(PotionBottles.MOUTH)).round()
	var turn := -1.0 if flip else 1.0
	var areas: Array = s["areas"][frame]
	var first: int = s["first"][frame]
	var row := areas.size()
	var total := 0.0
	var got := 0.0
	for c: Array in contents:
		total += float(c[1])
		var low := row
		while row > 0 and got + int(areas[row - 1]) * 0.5 < total:
			row -= 1
			got += int(areas[row])
		if low > row:
			_canvas.draw_texture_rect_region(LIQUIDS[run.layers], Rect2(corner.x * PX, (corner.y + first + row) * PX, cell * PX * turn, (low - row) * PX), Rect2(from.x, from.y + first + row, cell, low - row), COLORS[c[0]] * tint)
			if frame == 0 and row < low - 1:  # A bright line where it begins.
				_box(at.x - 7.0, corner.y + first + row, 14.0, 1.0, Color(1, 1, 1, 0.28 * tint.a))
	_canvas.draw_texture_rect_region(GLASSES[run.layers], Rect2(corner.x * PX, corner.y * PX, cell * PX * turn, cell * PX), Rect2(from, Vector2(cell, cell)), tint)
	return corner.y + first + row


func _paint_standing(b: int) -> void:
	var at := _spots[b]
	var tint := Color.WHITE
	var fallen := clampf((_time - _level_at - 0.025 * b) / 0.3, 0.0, 1.0)
	if fallen < 1.0:
		at.y -= 30.0 * (1.0 - fallen) * (1.0 - fallen)
		tint.a = fallen
	if b == picked:
		at.y -= LIFT * minf((_time - _picked_at) / 0.08, 1.0) + roundf(0.7 * sin(_time * 6.0))
	var shaken := _time - float(_shaken.get(b, -9.0))
	if shaken < 0.3:
		at.x += roundf(2.0 * sin(shaken * 60.0) * (1.0 - shaken / 0.3))
	_paint_bottle(at, 0, false, _contents(b), tint)
	if b == picked:
		for i in range(6):  # Magic dust.
			var t := fposmod(_time * 0.9 + i * 0.37, 1.0)
			_box(roundf(at.x - 12.0 + fposmod(i * 9.7, 24.0)), roundf(at.y + 50.0 - 44.0 * t), 1, 1, Color(0.8, 0.93, 1.0, 1.0 - t))
	if _corks.has(b):
		var k := clampf((_time - float(_corks[b])) / CORK_TIME, 0.0, 1.0)
		_art(CORK, 13, 10, 0, 0, at.x - 6.0, at.y - 6.0 - 14.0 * (1.0 - k) * (1.0 - k), Color(1, 1, 1, minf(k * 3.0, 1.0)))


## The first tilt at which a bottle holds no more than this.
func _tilt_for(pixels: float) -> int:
	var hold: Array = _sizes()["hold"]
	for f in range(hold.size()):
		if int(hold[f]) <= pixels + 0.5:
			return f
	return hold.size() - 1


func _paint_pour(p: Dictionary) -> void:
	var from := _spots[p["from"]]
	var to := _spots[p["to"]]
	# It pours from the side it comes from, or from where there's more room.
	var flip := from.x > to.x if absf(from.x - to.x) > 2.0 else to.x < 90.0
	var contents := _contents(p["from"])
	var held := 0.0
	for c: Array in contents:
		held += float(c[1])
	var tilt := _tilt_for(held)
	var since := _time - float(p["at"])
	var back := since - FLY_TIME - _pour_time(p)
	var k := smoothstep(0.0, 1.0, since / FLY_TIME) if back < 0.0 else 1.0 - smoothstep(0.0, 1.0, back / FLY_TIME)
	var frame := roundi(tilt * k)
	var lip: Vector2 = _sizes()["lips"][frame] - Vector2(PotionBottles.MOUTH)
	if flip:
		lip.x = -lip.x
	var over := to + Vector2(-2.0 if flip else 2.0, -ABOVE) - lip
	var at := (from - Vector2(0, LIFT * (1.0 if back < 0.0 else 0.0))).lerp(over, k)
	if since >= FLY_TIME and back < 0.0:
		var surface := _surface(p["to"])
		var mouth := (at + lip).round() - Vector2(-1.0 if flip else 1.0, 0.0)
		var color := COLORS[p["color"]]
		_box(mouth.x - 1.0, mouth.y - 2.0, 3, surface - mouth.y + 3.0, color)
		_box(mouth.x - 1.0, mouth.y - 2.0, 1, surface - mouth.y + 2.0, color.lightened(0.35))
		for i in range(5):
			var t := fposmod(_time * 4.0 + i * 0.31, 1.0)
			_box(roundf(mouth.x + (i - 2) * 2.6 * t), roundf(surface - 7.0 * t + 9.0 * t * t), 1, 1, color.lightened(0.3))
	_paint_bottle(at, frame, flip, contents)


## The row the potion in a standing bottle comes up to.
func _surface(b: int) -> float:
	var areas: Array = _sizes()["areas"][0]
	var total := 0.0
	for c: Array in _contents(b):
		total += float(c[1])
	var row := areas.size()
	var got := 0.0
	while row > 0 and got + int(areas[row - 1]) * 0.5 < total:
		row -= 1
		got += int(areas[row])
	return _spots[b].y - PotionBottles.MOUTH.y + int(_sizes()["first"][0]) + row


func _paint_sparks(b: int, since: float) -> void:
	if since > 0.7:
		return
	for i in range(14):
		var way := Vector2.from_angle(i * TAU / 14.0 + b)
		var out := way * (8.0 + 44.0 * since * (0.7 + 0.3 * (i % 3)))
		var big := 2 if i % 2 == 0 else 1
		_box(roundf(_spots[b].x + out.x * 0.7), roundf(_spots[b].y + 28.0 + out.y), big, big, Color("#FFF0A0", 1.0 - since / 0.7))


func _paint_confetti() -> void:
	for i in range(64):
		var a := fposmod(i * 0.618034, 1.0)
		var b := fposmod(i * 0.754878, 1.0)
		var t := _time - _clear_at - a * 0.6
		if t > 0.0:
			_box(roundf(4.0 + b * 172.0 + 6.0 * sin(t * 4.0 + i)), roundf(_spots[0].y - 30.0 - a * 20.0 + (65.0 + 50.0 * b) * t), 2, 2, CONFETTI[i % CONFETTI.size()])


# --- How-to card -------------------------------------------------------------------------------------

func _tutorial_rows() -> Array:
	return [
		[_lesson([[3, 1], [1]], 0), "sort.tut_1"],
		[_lesson([[1, 1, 1], [3, 3, 3]], -1), "sort.tut_2"],
		[_picture(64, 52, [[WALL, Rect2(0, 0, 64, 52), Vector2.ZERO], [CAT, Rect2(192, 12, 48, 50), Vector2(14, 2)], [HOURGLASS, Rect2(140, 0, 20, 30), Vector2(0, 20)]]), "sort.tut_3"],
	]


## Two bottles next to each other. The one at `lifted` is raised; -1 means both have their corks.
func _lesson(bottles: Array, lifted: int) -> Control:
	const ROWS := 52
	var pieces := [[WALL, Rect2(0, 0, 64, ROWS), Vector2.ZERO]]
	var pic := _picture(64, ROWS, pieces)
	var s: Dictionary = PotionBottles.ALL[3]
	var mouth := PotionBottles.MOUTH
	for i in range(2):
		var at := Vector2(20 + i * 25, 1 - (4 if i == lifted else 0) + 4)
		var rows := 13
		for n in range((bottles[i] as Array).size()):
			var low: int = mouth.y + int(s["tall"]) - 1 - n * rows
			var patch := _piece(pic, LIQUIDS[3], Rect2(mouth.x - 12, low - rows, 24, rows), at + Vector2(-12, low - rows - mouth.y))
			patch.modulate = COLORS[bottles[i][n]]
		_piece(pic, GLASSES[3], Rect2(mouth.x - 12, mouth.y, 24, int(s["tall"]) + 1), at - Vector2(12, 0))
		if lifted < 0:
			_piece(pic, CORK, Rect2(0, 0, 13, 10), at - Vector2(6, 6))
	return pic


func _piece(to: Control, sheet: Texture2D, region: Rect2, at: Vector2) -> TextureRect:
	var t := TextureRect.new()
	var part := AtlasTexture.new()
	part.atlas = sheet
	part.region = region
	t.texture = part
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.position = at * 3.0
	t.size = region.size * 3.0
	to.add_child(t)
	return t
