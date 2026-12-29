extends FestivalGame

## Ghost Light, the Haunted Cat Manor's mini-game (rules in GhostLight). The finger moves the lantern's
## light through a dark room. The light is a little above the finger, so the finger doesn't cover it.
## Art: tools/ghost_art/make_sheets.py, whose header lists every sheet.

const ROOM := preload("res://assets/manor/ghost_rooms.png")
const GHOSTS := preload("res://assets/manor/ghost_ghosts.png")
const GUESTS := preload("res://assets/manor/ghost_guests.png")
const KEEPER := preload("res://assets/manor/ghost_keeper.png")
const HEARTS := preload("res://assets/summer/coco_hearts.png")

const ROOM_ROWS := 400
const FIRST_ROW := 96  # What has to be on the screen: from the highest ghosts
const LAST_ROW := 382  # to the feet of the cat with the lantern.
const GUEST_FEET := 330
const KEEPER_AT := Vector2(66, 326)
const FLAME := Vector2(9, 45)
const ZOOMS: Array[float] = [PX, 11.0 / 3.0, 10.0 / 3.0, 3.0, 8.0 / 3.0, 7.0 / 3.0, 2.0, 5.0 / 3.0]

const FINGER := 26.0  # The light is this far above a finger; a mouse points at it.
const LIGHT_SPEED := 900.0
const RINGS: Array[Vector2] = [Vector2(35, 0.35), Vector2(32, 0.45), Vector2(28, 1.0)]  # Radius, and how much of the lit room shows.
const START_TIME := 1.5  # The room's name is up for so long before the first ghost.
const PARTY_TIME := 2.3
const FADE_TIME := 0.35
const SCARED_TIME := 1.6
const BLINK_EVERY := 2.4  # In the dark a ghost's eyes shine once in a while.
const BLINK_TIME := 0.75
const NEAR := 62.0  # A ghost this close to a guest makes it nervous.
const FAINT := 0.13
const ROOM_NAMES: Array[String] = ["ghost.library", "ghost.dining", "ghost.music"]
const BAR_COLOR := Color("#7FB8F0")
const GLOW := Color(1.0, 0.82, 0.45)
const NIGHT := Color(0.66, 0.69, 0.92)
const SPARKS: Array[Color] = [Color("#FFFFFF"), Color("#CFE8FF"), Color("#FFE9A0")]
const CONFETTI: Array[Color] = [Color("#FF6FA5"), Color("#FFC533"), Color("#54C975"), Color("#5088F4"), Color.WHITE, Color("#45CFC4")]
const NEVER := 1.0e9

var run := GhostLight.new()
var light := Vector2(90, 220)
var _goal := Vector2(90, 220)  # Where the light is going.
var _finger := -1
var _with_mouse := false
var _zoom := PX
var _up := 0  # The row of the room at the top of the screen, less than 0 when there's room above it.
var _room_at := 0.0  # When this room opened, in seconds of _time,
var _clear_at := NEVER  # was done,
var _over_at := NEVER  # and when the last guest was scared.
var _scared := [-9.0, -9.0, -9.0]
var _last_scare := -9.0
var _last_catch := -9.0
var _taken: Array[Dictionary] = []  # Caught ghosts on their way into the lantern: {"ghost", "at"}
var _boos: Array[Dictionary] = []  # {"ghost", "at"}
var _hum := 0.0
var _bar: Dictionary
var _hearts_panel: Panel
var _hearts: Array[TextureRect] = []


func _mode() -> int:
	return GameMode.Mode.GHOST


func current_score() -> int:
	return run.score


func _over_key() -> String:
	return "ghost.over"


func _over_lines() -> Array[String]:
	return [Loc.t("ghost.rooms", [run.level]), Loc.t("ghost.caught", [UITheme.format_number(run.caught)])]


func _new_run(seed_value: int) -> void:
	run = GhostLight.new(seed_value)
	_over_at = NEVER
	_last_scare = -9.0
	_last_catch = -9.0
	_scared = [-9.0, -9.0, -9.0]
	light = Vector2(90, 220)
	_goal = light
	_open_room()


func _open_room() -> void:
	_taken.clear()
	_boos.clear()
	_clear_at = NEVER
	_room_at = _time
	_finger = -1


func _announce() -> void:
	_room_at = _time
	_float_text(Loc.t(ROOM_NAMES[run.room()]), Vector2(90, _row(180)), 60, UITheme.GOLD, 1.2)
	_float_text(Loc.t("ghost.start") if run.level == 1 else Loc.t("ghost.count", [GhostLight.ghosts_in(run.level)]), Vector2(90, _row(204)), 40, Color.WHITE, 1.2)


func _process(delta: float) -> void:
	super(delta)
	var all := GhostLight.ghosts_in(run.level)
	(_bar["text"] as Label).text = "%s   %d/%d" % [Loc.t("ghost.room", [run.level]), run.gone, all]
	_set_bar(_bar, float(run.gone) / all, BAR_COLOR)
	for i in range(GhostLight.HEARTS):
		(_hearts[i].texture as AtlasTexture).region = Rect2(0 if i < run.hearts else 17, 0, 17, 16)


func _play(delta: float) -> void:
	clock += delta
	light = light.move_toward(_goal, LIGHT_SPEED * delta)
	if _time >= _over_at:
		_end_run()
		return
	if _time >= _clear_at + PARTY_TIME:
		run.next_room()
		_open_room()
		_announce()
		AudioManager.play_whoosh()
	if not is_ready():
		return
	for e in run.step(delta, light):
		_happened(e)
	_hum -= delta
	if _hum <= 0.0 and run.ghosts.any(func(g: Dictionary) -> bool: return g["in_light"]):
		_hum = 0.22
		var most := 0.0
		for g in run.ghosts:
			most = maxf(most, float(g["lit"]) if g["in_light"] else 0.0)
		AudioManager.play_pop(0.8 + 0.7 * most)


## Whether ghosts are about right now.
func is_ready() -> bool:
	return _over_at == NEVER and _clear_at == NEVER and _time >= _room_at + START_TIME


func _happened(e: Dictionary) -> void:
	match e["type"]:
		"dart":
			AudioManager.play_whoosh()
		"caught":
			var g: Dictionary = e["ghost"]
			_taken.append({"ghost": g, "at": _time})
			_last_catch = _time
			AudioManager.play_squeak(1.35 if int(g["kind"]) == GhostLight.SHY else 0.75 if int(g["kind"]) == GhostLight.BIG else 1.05)
			var at: Vector2 = g["at"]
			_float_text("+%d" % e["points"], Vector2(at.x, _row(at.y - 26.0)), 50, UITheme.GOLD if int(e["points"]) > GhostLight.POINTS[g["kind"]] else Color.WHITE, 0.7)
		"boo":
			_boos.append({"ghost": e["ghost"], "at": _time})
			_scared[e["guest"]] = _time
			_last_scare = _time
			AudioManager.play_heart_loss()
			var at: Vector2 = GhostLight.GUESTS[e["guest"]]
			if run.is_over():
				_over_at = _time + 0.9
			_float_text(Loc.t("ghost.boo"), Vector2(at.x, _row(at.y - 52.0)), 64, Color("#FFA096"), 0.9)
			if run.hearts >= 0 and run.hearts < _hearts.size():
				_punch(_hearts[run.hearts])
		"clear":
			_clear_at = _time + 0.4
			AudioManager.play_wave_clear()
			_float_text(Loc.t("ghost.clear"), Vector2(90, _row(176)), 60, UITheme.GOLD, 1.7)
			_float_text("+%d" % e["points"], Vector2(90, _row(202)), 50, Color.WHITE, 1.7)
			_punch(_bar["back"])


# --- Touch -------------------------------------------------------------------------------------------

func _on_pad_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		_with_mouse = false
	elif event.device != InputEvent.DEVICE_ID_EMULATION:
		_with_mouse = true
	super(event)


func _pointer(at: Vector2, finger: int, down: bool) -> void:
	if down and _finger < 0:
		_finger = finger
		_aim(at)
	elif not down and finger == _finger:
		_finger = -1  # The light stays where it is.


func _pointer_moved(at: Vector2, finger: int) -> void:
	if finger == _finger or _with_mouse:
		_aim(at)


func _aim(at: Vector2) -> void:
	var to := at + Vector2(0, _up) - Vector2(0, 0.0 if _with_mouse else FINGER)
	_goal = Vector2(clampf(to.x, 0.0, 180.0), clampf(to.y, 90.0, 320.0))


## The how-to card opened while a finger was down: it doesn't count any more.
func open_tutorial() -> void:
	_finger = -1
	super()


# --- The screen --------------------------------------------------------------------------------------

func _build_more_hud() -> void:
	_bar = _make_bar(28)
	_hearts_panel = Panel.new()
	_hearts_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hearts_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color.WHITE, Color("#8FA8D8"), 26, 4))
	add_child(_hearts_panel)
	for i in range(GhostLight.HEARTS):
		var heart := TextureRect.new()
		var at := AtlasTexture.new()
		at.atlas = HEARTS
		at.region = Rect2(0, 0, 17, 16)
		heart.texture = at
		heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		heart.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
		heart.size = Vector2(51.0, 48.0)
		heart.position = Vector2(17.0 + i * 62.0, 4.0)
		_hearts_panel.add_child(heart)
		_hearts.append(heart)


func _place() -> void:
	var below := float(_foot) * PX
	var top := _home_button.position.y
	var back: Panel = _bar["back"]
	var free := top + 158.0
	_hearts_panel.size = Vector2(212.0, 56.0)
	if _wide:
		var x := size.x - 24.0 - SIDE_W
		back.position = Vector2(x, top + 84.0)
		back.size = Vector2(SIDE_W, 48.0)
		_hearts_panel.position = Vector2(x + 114.0, top + 146.0)
		_challenge_label.position.y = top + 212.0
		free = top
	else:
		_score_label.position = Vector2(size.x - 24.0 - 380.0, top - 4.0)
		_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_leaderboard_button.place(top, size.x)  # The score is out of its way here.
		_hearts_panel.position = Vector2(size.x - 24.0 - 212.0, top + 90.0)
		back.position = Vector2(24.0, top + 94.0)
		back.size = Vector2(_hearts_panel.position.x - 12.0 - 24.0, 48.0)
		if not _challenge.is_empty():
			_challenge_label.position.y = top + 150.0
			free += 34.0
	_zoom = ZOOMS[-1]
	for z in ZOOMS:
		if (size.y - below - free) / z >= LAST_ROW - FIRST_ROW:
			_zoom = z
			break
	# On tall screens there's more ceiling above and more floor below.
	var rows := floori((size.y - below) / _zoom)
	var spare := floori((size.y - below - free) / _zoom) - (LAST_ROW - FIRST_ROW)
	_up = LAST_ROW - rows + clampi(spare / 3, 0, ROOM_ROWS - LAST_ROW)


func _left() -> float:
	return roundf((size.x - float(ART_WIDTH) * _zoom) * 0.5)


func _to_art(at: Vector2) -> Vector2:
	return Vector2((at.x - _left()) / _zoom, at.y / _zoom)


func _to_screen(at: Vector2) -> Vector2:
	return Vector2(_left() + at.x * _zoom, at.y * _zoom)


## The row of the screen a row of the room is on.
func _row(room_row: float) -> float:
	return room_row - _up


# --- Painting ----------------------------------------------------------------------------------------

## How bright the whole room is: the lamps go on when all its ghosts are caught.
func _lamps() -> float:
	return smoothstep(0.0, 0.5, _time - _clear_at) * (1.0 - smoothstep(PARTY_TIME - 0.3, PARTY_TIME, _time - _clear_at))


func _paint() -> void:
	# Everything below is in pixels of the room.
	var shaken := _time - _last_scare
	var shake := Vector2(roundf(3.0 * sin(shaken * 70.0) * (1.0 - shaken / 0.35)) * PX, 0) if shaken < 0.35 else Vector2.ZERO
	var z := _zoom / PX
	_canvas.draw_set_transform(Vector2(_left(), -_up * _zoom) + shake, 0.0, Vector2(z, z))
	_paint_room(1, 1.0)
	_paint_light()
	if _lamps() > 0.0:
		_paint_room(0, _lamps())
	for i in range(GhostLight.GUESTS.size()):
		_paint_guest(i)
	for g in run.ghosts:
		_paint_ghost(g)
	for t in _taken:
		_paint_taken(t)
	for b in _boos:
		_paint_boo(b)
	_paint_keeper()
	if _time > _clear_at:
		_paint_confetti()
	var dim := 1.0 - (_time - _room_at) / FADE_TIME
	if dim > 0.0:
		_box(-600, _up - 4, 1400, 600, Color(DARK, dim))


## The room, lit (0) or dark (1). On both sides it goes on, mirrored each time so it has no seam.
func _paint_room(column: int, alpha: float) -> void:
	var span := Vector2(-_left() / _zoom, (size.x - _left()) / _zoom)
	var tint := Color(1, 1, 1, alpha)
	var from := Rect2(column * 240, run.room() * ROOM_ROWS, 240, ROOM_ROWS)
	_canvas.draw_texture_rect_region(ROOM, Rect2(-30 * PX, 0, 240 * PX, ROOM_ROWS * PX), from, tint)
	if _up < 0:  # More ceiling.
		_canvas.draw_texture_rect_region(ROOM, Rect2(-30 * PX, _up * PX, 240 * PX, -_up * PX), Rect2(from.position + Vector2(0, 2), Vector2(240, 1)), tint)
	var left := -30.0
	var right := 210.0
	var turn := -1.0
	while left > span.x - 4.0 or right < span.y + 4.0:
		left -= 240.0
		for x: float in [left, right]:
			_canvas.draw_texture_rect_region(ROOM, Rect2(x * PX, 0, 240 * PX * turn, ROOM_ROWS * PX), from, tint)
			if _up < 0:
				_canvas.draw_texture_rect_region(ROOM, Rect2(x * PX, _up * PX, 240 * PX * turn, -_up * PX), Rect2(from.position + Vector2(0, 2), Vector2(240, 1)), tint)
		right += 240.0
		turn = -turn


## The round of light, row by row from the lit picture, and the beam that leads to it.
func _paint_light() -> void:
	var at := light.round()
	var flame := KEEPER_AT + FLAME
	var way := (at - flame).normalized()
	var across := way.orthogonal()
	var far := maxf(at.distance_to(flame) - 26.0, 0.0)
	if far > 0.0:
		for k in range(2):
			var wide := 22.0 - 8.0 * k
			_canvas.draw_colored_polygon(PackedVector2Array([(flame + across * 2.0) * PX, (flame - across * 2.0) * PX, (flame + way * far - across * wide) * PX, (flame + way * far + across * wide) * PX]), Color(GLOW, 0.05))
	var flicker := 1.0 if fmod(_time, 1.7) < 0.12 else 0.0
	for ring in RINGS:
		var r := ring.x - flicker
		for y in range(-int(r), int(r) + 1):
			var half := floorf(sqrt(r * r - y * y))
			var x0 := maxf(at.x - half, -30.0)
			var x1 := minf(at.x + half + 1.0, 210.0)
			var row := int(at.y) + y
			if x1 > x0 and row >= 0 and row < ROOM_ROWS:
				_canvas.draw_texture_rect_region(ROOM, Rect2(x0 * PX, row * PX, (x1 - x0) * PX, PX), Rect2(x0 + 30.0, run.room() * ROOM_ROWS + row, x1 - x0, 1), Color(1, 1, 1, ring.y))


## 0 in the dark to 1 in the light.
func _shine(at: Vector2) -> float:
	return maxf(clampf((38.0 - at.distance_to(light)) / 9.0, 0.0, 1.0), _lamps())


func _paint_guest(i: int) -> void:
	var at: Vector2 = GhostLight.GUESTS[i]
	var scared: float = _time - float(_scared[i])
	var frame := 1 if fmod(_time + i * 1.3, 3.1) < 0.16 else 0
	var x := at.x - 24.0
	var y := GUEST_FEET - 62.0
	var nervous := false
	for g in run.ghosts:
		nervous = nervous or (int(g["guest"]) == i and (g["at"] as Vector2).distance_to(at) < NEAR and float(g["age"]) > 1.0)
	if scared < SCARED_TIME or run.is_over():
		frame = 3
		if scared < 0.4:
			y -= roundf(14.0 * sin(PI * scared / 0.4))
	elif _time > _clear_at:
		frame = 2
		y -= roundf(5.0 * absf(sin(_time * 8.0 + i * 1.1)))
	elif nervous:
		x += roundf(sin(_time * 40.0) * 0.8)
	_art(GUESTS, 48, 64, frame, i, x, y, NIGHT.lerp(Color.WHITE, _shine(at + Vector2(0, 8))))
	if nervous and scared >= SCARED_TIME and fmod(_time, 0.5) < 0.34:
		var top := y - (6.0 if i < 2 else -4.0)
		_box(at.x - 2, top - 9, 5, 9, Color("#5A1620"))
		_box(at.x - 1, top - 8, 3, 5, Color("#FF6A5A"))
		_box(at.x - 2, top - 1, 5, 5, Color("#5A1620"))
		_box(at.x - 1, top, 3, 3, Color("#FF6A5A"))


func _ghost_at(g: Dictionary) -> Vector2:
	return (g["at"] as Vector2) + Vector2(0, 2.0 * sin(_time * 2.6 + int(g["id"]) * 1.7))


func _paint_ghost(g: Dictionary) -> void:
	var at := _ghost_at(g)
	var kind := int(g["kind"])
	var age := float(g["age"])
	var out := clampf(age / GhostLight.APPEAR_TIME, 0.0, 1.0)
	var shown := maxf(_shine(g["at"]), FAINT)
	var frame := int(_time * 5.0 + int(g["id"])) % 4
	var trail := float(g["dart"]) > 0.0
	if g["in_light"]:
		frame = 4
		at.x += roundf(sin(_time * 45.0) * (0.6 + 1.2 * float(g["lit"])))
	if trail:
		shown = 0.55
	_art(GHOSTS, 56, 56, frame, kind, at.x - 28.0, at.y - 27.0 + 10.0 * (1.0 - out), Color(1, 1, 1, shown * out))
	if is_blinking(g) and not g["in_light"]:
		_art(GHOSTS, 56, 56, 6, kind, at.x - 28.0, at.y - 27.0 + 10.0 * (1.0 - out), Color(1, 1, 1, out))
	if float(g["lit"]) > 0.02:
		_paint_ring(at + Vector2(0, -2), float(g["lit"]), 25.0 if kind == GhostLight.BIG else 21.0 if kind == GhostLight.PLAIN else 18.0, shown)


## Its eyes shine when it comes out, once in a while after that, and all the time close to a guest.
func is_blinking(g: Dictionary) -> bool:
	return fmod(float(g["age"]), BLINK_EVERY) < BLINK_TIME or (g["at"] as Vector2).distance_to(GhostLight.GUESTS[int(g["guest"])]) < NEAR * 0.8


## How far it's caught: dots around it that fill up.
func _paint_ring(at: Vector2, much: float, r: float, alpha: float) -> void:
	const DOTS := 28
	for i in range(DOTS):
		var on := float(i) / DOTS < much
		var to := at + Vector2.from_angle(-PI * 0.5 + TAU * i / DOTS) * r
		_box(roundf(to.x) - 1.0, roundf(to.y) - 1.0, 2, 2, Color(Color("#FFE27A"), maxf(alpha, 0.5)) if on else Color(1, 1, 1, 0.22 * alpha))


## A caught ghost gets smaller and flies into the lantern.
func _paint_taken(t: Dictionary) -> void:
	var since := (_time - float(t["at"])) / 0.55
	if since >= 1.0:
		return
	var g: Dictionary = t["ghost"]
	var flame := KEEPER_AT + FLAME
	var go := since * since
	var at := (g["at"] as Vector2).lerp(flame, go) + Vector2(sin(since * 12.0) * 8.0 * (1.0 - since), 0)
	var big := roundf(56.0 * lerpf(1.12, 0.15, go))
	_canvas.draw_texture_rect_region(GHOSTS, Rect2(roundf(at.x - big * 0.5) * PX, roundf(at.y - big * 0.5) * PX, big * PX, big * PX), Rect2(4 * 56, int(g["kind"]) * 56, 56, 56))
	for i in range(14):
		var turn := i * TAU / 14.0 + 0.3
		var to := (g["at"] as Vector2) + Vector2.from_angle(turn) * (12.0 + 34.0 * since * (0.7 + 0.3 * fposmod(i * 0.618, 1.0)))
		_box(roundf(to.x), roundf(to.y), 2, 2, Color(SPARKS[i % 3], 1.0 - since))


func _paint_boo(b: Dictionary) -> void:
	var since := (_time - float(b["at"])) / 1.0
	if since >= 1.0:
		return
	var g: Dictionary = b["ghost"]
	var at := (GhostLight.GUESTS[int(g["guest"])] as Vector2) + Vector2(0, -26.0 - 26.0 * maxf(since - 0.5, 0.0))
	at.x = clampf(at.x + roundf(sin(_time * 50.0)), 28.0, 152.0)
	_art(GHOSTS, 56, 56, 5, int(g["kind"]), at.x - 28.0, at.y - 27.0, Color(1, 1, 1, minf((1.0 - since) * 2.5, 1.0)))


func _paint_keeper() -> void:
	var frame := 1 if fmod(_time + 0.7, 3.1) < 0.16 else 0
	var hop := 0.0
	if run.is_over() or _time - _last_scare < 0.8:
		frame = 3
	elif _time > _clear_at or _time - _last_catch < 0.6:
		frame = 2
		hop = roundf(4.0 * absf(sin(_time * 9.0)))
	var flame := KEEPER_AT + FLAME - Vector2(0, hop)
	var fed := clampf(1.0 - (_time - _last_catch - 0.5) / 0.3, 0.0, 1.0) if _time - _last_catch > 0.45 else 0.0
	for i in range(3):
		_canvas.draw_circle(flame * PX, (24.0 - 6.0 * i + 6.0 * fed + sin(_time * 7.0)) * PX, Color(GLOW, 0.07 + 0.08 * fed))
	_art(KEEPER, 48, 56, frame, 0, KEEPER_AT.x, KEEPER_AT.y - hop)


func _paint_confetti() -> void:
	for i in range(64):
		var a := fposmod(i * 0.618034, 1.0)
		var b := fposmod(i * 0.754878, 1.0)
		var t := _time - _clear_at - a * 0.7
		if t > 0.0:
			_box(roundf(4.0 + b * 172.0 + 6.0 * sin(t * 4.0 + i)), roundf(100.0 - a * 30.0 + (65.0 + 50.0 * b) * t), 2, 2, CONFETTI[i % CONFETTI.size()])


# --- How-to card -------------------------------------------------------------------------------------

func _tutorial_rows() -> Array:
	var lit := [ROOM, Rect2(88, 180, 64, 52), Vector2.ZERO]
	var dark := func(x: int, y: int) -> Array:
		return [ROOM, Rect2(x, y, 64, 52), Vector2.ZERO]
	var ghost := func(frame: int, kind: int, x: int, y: int) -> Array:
		return [GHOSTS, Rect2(frame * 56, kind * 56, 56, 56), Vector2(x, y)]
	return [
		[_picture(64, 52, [lit, ghost.call(4, 0, 4, -1)]), "ghost.tut_1"],
		[_picture(64, 52, [dark.call(240 + 30, 160), ghost.call(6, 0, -8, 2), ghost.call(6, 2, 16, 14)]), "ghost.tut_2"],
		[_picture(64, 52, [dark.call(240 + 60, 262), ghost.call(5, 0, 14, -4), [GUESTS, Rect2(3 * 48, 64, 48, 64), Vector2(-6, -6)]]), "ghost.tut_3"],
	]
