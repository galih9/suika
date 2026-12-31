extends FestivalGame

## Haunted Labyrinth, the Haunted Cat Manor's maze (rules in HauntedLabyrinth). A swipe anywhere turns the
## cat, the arrow keys do, too. Art: tools/labyrinth_art/make_sheets.py, whose header lists every sheet.

const WALLS := preload("res://assets/manor/labyrinth_walls.png")
const FLOORS := preload("res://assets/manor/labyrinth_floors.png")
const CRYPT := preload("res://assets/manor/labyrinth_crypt.png")
const BACKS := preload("res://assets/manor/labyrinth_backs.png")
const CAT := preload("res://assets/manor/labyrinth_cat.png")
const GHOSTS := preload("res://assets/manor/labyrinth_ghosts.png")
const SMALL := preload("res://assets/manor/labyrinth_small.png")
const FRUITS := preload("res://assets/harvest/fruits.png")
const HEARTS := preload("res://assets/summer/coco_hearts.png")
const HAND := preload("res://assets/summer/coco_hand.png")

## The picture everything is painted in: what's behind the maze, the maze, and what's in front of it.
const MAZE_ROW := 130
const MAZE_ROWS := HauntedLabyrinth.ROWS * 12
const FRONT_ROW := MAZE_ROW + MAZE_ROWS
const FRONT_ROWS := 100
const NEEDED := MAZE_ROWS + 8  # Rows that have to be on the screen below the bar.
const SQUARE := 12.0
const ZOOMS: Array[float] = [PX, 11.0 / 3.0, 10.0 / 3.0, 3.0, 8.0 / 3.0, 7.0 / 3.0, 2.0, 5.0 / 3.0]

const SWIPE := 8.0  # Art pixels a finger has to go for a turn.
const KEYS := {KEY_UP: Vector2i.UP, KEY_DOWN: Vector2i.DOWN, KEY_LEFT: Vector2i.LEFT, KEY_RIGHT: Vector2i.RIGHT}
const PLACE_NAMES: Array[String] = ["maze.garden", "maze.cellar", "maze.library"]
const TREAT_FRUITS: Array[int] = [1, 4, 6, 3, 8]
const SCARED_COLUMN := 6
const OVER_COLUMN := 8
const EYES_COLUMN := 10
const NEARLY := 1.8  # Seconds before they stop being scared the ghosts blink.
const PARTY_TIME := 2.2
const FADE_TIME := 0.35
const BAR_COLOR := Color("#F08CB0")
const GLOW := Color(1.0, 0.82, 0.45)
const SHADE := Color(0.05, 0.03, 0.12, 0.35)
const INK := Color("#1C1828")
const GHOST_COLORS: Array[Color] = [Color("#B4D4F6"), Color("#8EE4CE"), Color("#C4B0F8"), Color("#FFB6CC"), Color("#FFD676")]
const CONFETTI: Array[Color] = [Color("#FF6FA5"), Color("#FFC533"), Color("#54C975"), Color("#5088F4"), Color.WHITE, Color("#45CFC4")]

var run := HauntedLabyrinth.new()
var _zoom := PX
var _up := 0  # The row of the picture at the top of the screen, less than 0 when there's room above it.
var _finger := -1
var _from := Vector2.ZERO  # Where its swipe began.
var _turned := false  # The player knows how: the hand goes away.
var _maze_at := 0.0  # When this maze opened, in seconds of _time.
var _since_caught := 9.0
var _since_clear := 9.0
var _bites := 0
var _bursts: Array[Dictionary] = []  # {"at", "age", "color"}
var _bar: Dictionary
var _hearts_panel: Panel
var _hearts: Array[TextureRect] = []


func _mode() -> int:
	return GameMode.Mode.MAZE


func current_score() -> int:
	return run.score


func _over_key() -> String:
	return "maze.over"


func _over_lines() -> Array[String]:
	return [Loc.t("maze.reached", [run.level]), Loc.t("maze.candies", [UITheme.format_number(run.eaten_in_all)]), Loc.t("ghost.caught", [run.ghosts_caught])]


func _new_run(seed_value: int) -> void:
	run = HauntedLabyrinth.new(seed_value)
	_bursts.clear()
	_finger = -1
	_turned = false
	_since_caught = 9.0
	_since_clear = 9.0
	_maze_at = _time


func _announce() -> void:
	_maze_at = _time
	_float_text(Loc.t(PLACE_NAMES[place()]), Vector2(90, _row(MAZE_ROW + 66)), 60, UITheme.GOLD, 1.0)
	_float_text(Loc.t("maze.start") if run.level == 1 else Loc.t("maze.maze", [run.level]), Vector2(90, _row(MAZE_ROW + 160)), 44, Color.WHITE, 1.0)


## Garden, cellar or library.
func place() -> int:
	return (run.level - 1) % PLACE_NAMES.size()


func _process(delta: float) -> void:
	super(delta)
	(_bar["text"] as Label).text = "%s   %d/%d" % [Loc.t("maze.maze", [run.level]), run.eaten, run.all]
	_set_bar(_bar, float(run.eaten) / run.all, BAR_COLOR)
	for i in range(HauntedLabyrinth.HEARTS):
		(_hearts[i].texture as AtlasTexture).region = Rect2(0 if i < run.hearts else 17, 0, 17, 16)
	_since_caught += delta
	_since_clear += delta
	for b in _bursts:
		b["age"] += delta
	_bursts = _bursts.filter(func(b: Dictionary) -> bool: return b["age"] < 0.5)


func _play(delta: float) -> void:
	clock += delta
	# Bit by bit, so that nobody runs through anybody when a picture took long.
	var left := minf(delta, 0.25)
	while left > 0.0 and not run.is_over():
		for e in run.step(minf(left, 0.03)):
			_show(e)
		left -= 0.03
	if run.is_over() and _since_caught > 1.0:
		_finger = -1
		_end_run()


func _show(e: Dictionary) -> void:
	var at := _middle(e["at"]) if e.has("at") else Vector2.ZERO
	match e["type"]:
		"candy":
			_bites += 1
			AudioManager.play_throw(1.5 if _bites % 2 == 0 else 1.75)
		"lantern":
			_burst(at, UITheme.GOLD)
			AudioManager.play_unlock()
		"ghost":
			_burst(at, GHOST_COLORS[int(e["kind"])])
			_points(at, e["points"])
			AudioManager.play_squeak(1.3)
		"treat_out":
			AudioManager.play_pop(1.2)
		"treat":
			_burst(at, Color.WHITE)
			_points(at, e["points"])
			AudioManager.play_pop(0.8)
		"rank":
			_float_text(Loc.t("maze.rank", [run.rank() + 1]), Vector2(90, _row(MAZE_ROW - 8)), 42, Color("#CFE0FF"), 1.5)
			AudioManager.play_whoosh()
		"caught":
			_since_caught = 0.0
			_float_text(Loc.t("ghost.boo"), Vector2(at.x, _row(at.y - 22.0)), 72, Color("#FFA096"), 0.9)
			AudioManager.play_heart_loss()
			if run.hearts < _hearts.size():
				_punch(_hearts[run.hearts])
		"clear":
			_since_clear = 0.0
			_float_text(Loc.t("maze.clear"), Vector2(90, _row(MAZE_ROW + 66)), 72, UITheme.GOLD, 1.5)
			_float_text("+%d" % e["points"], Vector2(90, _row(MAZE_ROW + 160)), 54, Color.WHITE, 1.5)
			AudioManager.play_wave_clear()
			_punch(_bar["back"])
		"level":
			_announce()
			AudioManager.play_whoosh()


func _points(at: Vector2, points: int) -> void:
	_float_text("+%d" % points, Vector2(clampf(at.x, 16.0, 164.0), _row(at.y - 14.0)), 48, UITheme.GOLD, 0.7)


func _burst(at: Vector2, color: Color) -> void:
	_bursts.append({"at": at, "age": 0.0, "color": color})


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
	if maxf(absf(by.x), absf(by.y)) < SWIPE:
		return
	_from = at
	if absf(by.x) > absf(by.y):
		_turn(Vector2i.RIGHT if by.x > 0.0 else Vector2i.LEFT)
	else:
		_turn(Vector2i.DOWN if by.y > 0.0 else Vector2i.UP)


func _turn(way: Vector2i) -> void:
	if run.turn(way):
		_turned = true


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
	_bar = _make_bar(28)
	_hearts_panel = Panel.new()
	_hearts_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hearts_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color.WHITE, Color("#8FA8D8"), 26, 4))
	add_child(_hearts_panel)
	for i in range(HauntedLabyrinth.HEARTS):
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
	var free := top + 156.0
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
			_challenge_label.position.y = top + 148.0
			free += 36.0
	_zoom = ZOOMS[-1]
	for z in ZOOMS:
		if (size.y - below - free) / z >= NEEDED:
			_zoom = z
			break
	# On tall screens there's more to see behind the maze, and room for the thumb in front of it.
	var spare := maxi(floori((size.y - below - free) / _zoom) - NEEDED, 0)
	_up = MAZE_ROW - 6 - ceili(free / _zoom) - spare / 2


func _left() -> float:
	return roundf((size.x - float(ART_WIDTH) * _zoom) * 0.5)


func _to_art(at: Vector2) -> Vector2:
	return Vector2((at.x - _left()) / _zoom, at.y / _zoom)


func _to_screen(at: Vector2) -> Vector2:
	return Vector2(_left() + at.x * _zoom, at.y * _zoom)


## The row of the screen a row of the picture is on.
func _row(picture_row: float) -> float:
	return picture_row - _up


## The middle of a square in the picture.
func _middle(cell: Vector2) -> Vector2:
	return Vector2(cell.x * SQUARE + 6.0, MAZE_ROW + cell.y * SQUARE + 6.0)


# --- Painting ----------------------------------------------------------------------------------------

func _paint() -> void:
	# Everything below is in pixels of the picture.
	var shake := Vector2(roundf(3.0 * sin(_since_caught * 70.0) * (1.0 - _since_caught / 0.35)) * PX, 0) if _since_caught < 0.35 else Vector2.ZERO
	var z := _zoom / PX
	_canvas.draw_set_transform(Vector2(_left(), -_up * _zoom) + shake, 0.0, Vector2(z, z))
	_paint_around()
	_paint_maze()
	var things := [[_middle(Vector2(HauntedLabyrinth.DOOR)).y + 5.0, _paint_crypt]]
	if run.treat >= 0:
		things.append([_middle(Vector2(HauntedLabyrinth.GATE)).y, _paint_treat])
	for g in run.ghosts:
		if g["state"] != HauntedLabyrinth.HOME:
			things.append([_middle(run.place(g)).y + 0.1, _paint_ghost.bind(g)])
	things.append([_middle(run.place(run.cat)).y + 0.2, _paint_cat])
	things.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for t: Array in things:
		(t[1] as Callable).call()
	for b in _bursts:
		_paint_burst(b)
	if run.level == 1 and not _turned and not _over:
		_paint_hand()
	if _since_clear < PARTY_TIME:
		_paint_confetti()
	var dim := 1.0 - (_time - _maze_at) / FADE_TIME
	if dim > 0.0:
		_box(-600, _up - 4, 1400, 700, Color(DARK, dim))


func _piece(sheet: Texture2D, from: Rect2, x: float, y: float, turn := 1.0, tint := Color.WHITE) -> void:
	_canvas.draw_texture_rect_region(sheet, Rect2(x * PX, y * PX, from.size.x * PX * turn, from.size.y * PX), from, tint)


## What's behind and in front of the maze, on both sides again and again, mirrored so there's no seam.
func _paint_around() -> void:
	var span := Vector2(-_left() / _zoom, (size.x - _left()) / _zoom)
	var last := _up + size.y / _zoom
	var column := place() * 240.0
	var xs := {-30.0: 1.0}
	var left := -30.0
	var right := 210.0
	var turn := -1.0
	while left > span.x - 4.0 or right < span.y + 4.0:
		left -= 240.0
		xs[left] = turn
		xs[right] = turn
		right += 240.0
		turn = -turn
	for x: float in xs:
		if _up < 0:
			_canvas.draw_texture_rect_region(BACKS, Rect2(x * PX, _up * PX, 240 * PX * float(xs[x]), -_up * PX), Rect2(column, 0, 240, 1))
		_piece(BACKS, Rect2(column, 0, 240, MAZE_ROW), x, 0, xs[x])
		var y := FRONT_ROW - 3 * FRONT_ROWS if _wide else FRONT_ROW
		while y < last:
			var from := maxi(MAZE_ROW - y, 0)
			_piece(BACKS, Rect2(column, MAZE_ROW + from, 240, FRONT_ROWS - from), x, y + from, xs[x])
			y += FRONT_ROWS


func _paint_maze() -> void:
	for y in range(HauntedLabyrinth.ROWS):
		for x in range(HauntedLabyrinth.COLUMNS):
			var look := (x * 7 + y * 5) % 11
			_piece(FLOORS, Rect2((look if look < 4 else 0) * 12, place() * 12, 12, 12), x * SQUARE, MAZE_ROW + y * SQUARE)
	# The two ends of the tunnel, for screens that show more than the maze.
	for i in range(4):
		var y := MAZE_ROW + HauntedLabyrinth.TUNNEL * SQUARE
		_box(-3.0 * (i + 1), y, 3, 12, INK)
		_box(180.0 + 3.0 * i, y, 3, 12, INK)
	for y in range(HauntedLabyrinth.ROWS):
		for x in range(HauntedLabyrinth.COLUMNS):
			var cell := Vector2i(x, y)
			if is_wall(cell):
				var sides := 0
				for i in range(4):
					sides |= int(is_wall(cell + HauntedLabyrinth.WAYS[i])) << i
				_piece(WALLS, Rect2(sides * 12, (place() * 2 + (x + y) % 2) * 16, 12, 16), x * SQUARE, MAZE_ROW + y * SQUARE - 4.0)
	for cell: Vector2i in run.candies:
		_piece(SMALL, Rect2(int(run.candies[cell]) * 14, 0, 14, 16), cell.x * SQUARE - 1.0, MAZE_ROW + cell.y * SQUARE - 2.0)
	for cell: Vector2i in run.lanterns:
		var at := _middle(Vector2(cell))
		var lit := fmod(_time, 0.8) < 0.5
		for i in range(2):
			_canvas.draw_circle(at * PX, (13.0 - 4.0 * i + sin(_time * 5.0)) * PX, Color(GLOW, 0.13))
		_piece(SMALL, Rect2(56 if lit else 42, 0, 14, 16), at.x - 7.0, at.y - 10.0)


func is_wall(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < HauntedLabyrinth.COLUMNS and cell.y < HauntedLabyrinth.ROWS and not run.is_free(cell) and not HauntedLabyrinth.CRYPT.has_point(cell)


func _paint_crypt() -> void:
	var open := run.ghosts.any(func(g: Dictionary) -> bool: return (g["state"] == HauntedLabyrinth.HOME and g["wait"] < 0.5 and run.wait <= 0.0) or g["cell"] == HauntedLabyrinth.DOOR and g["state"] != HauntedLabyrinth.HOME or g["state"] == HauntedLabyrinth.EYES and g["cell"] == HauntedLabyrinth.GATE)
	_piece(CRYPT, Rect2(36 if open else 0, 0, 36, 50), HauntedLabyrinth.CRYPT.position.x * SQUARE, MAZE_ROW + HauntedLabyrinth.CRYPT.position.y * SQUARE - 14.0)


func _paint_treat() -> void:
	if run.treat_left < 2.0 and fmod(_time, 0.3) < 0.12:
		return
	var at := _middle(Vector2(HauntedLabyrinth.GATE))
	_shadow(at.x, at.y + 5.0, 5.0, 1.0)
	_art(FRUITS, 16, 16, TREAT_FRUITS[run.treat], 0, at.x - 8.0, at.y - 11.0 + 1.5 * sin(_time * 4.0))


func _shadow(x: float, y: float, half: float, alpha: float) -> void:
	_box(roundf(x) - half, roundf(y) - 1.0, half * 2.0, 3, Color(SHADE, SHADE.a * alpha))


## Going out on one side of the tunnel and coming in on the other: seen at both, and less the farther out.
func _places(who: Dictionary) -> Array:
	var at := run.place(who)
	var out := [at]
	if at.x < 0.0:
		out.append(at + Vector2(HauntedLabyrinth.COLUMNS, 0))
	elif at.x > HauntedLabyrinth.COLUMNS - 1:
		out.append(at - Vector2(HauntedLabyrinth.COLUMNS, 0))
	return out.map(func(p: Vector2) -> Array: return [_middle(p), 1.0 - clampf(maxf(-p.x, p.x - HauntedLabyrinth.COLUMNS + 1) - 0.1, 0.0, 1.0)])


func _paint_cat() -> void:
	var way: Vector2i = run.cat["way"]
	var view := 0 if way.x != 0 else 1 if way.y > 0 else 2
	var frame := view * 4 + (int(clock * 13.0) % 4 if is_running() and run.wait <= 0.0 else 0)
	var hop := 0.0
	var caught := _since_caught < HauntedLabyrinth.CAUGHT_TIME or run.is_over()
	if caught:
		frame = 12 + int(_since_caught * 8.0) % 2
		hop = 12.0 * sin(PI * _since_caught / 0.45) if _since_caught < 0.45 else 0.0
	elif _since_clear < PARTY_TIME:
		frame = 4 + int(_time * 8.0) % 4
		hop = 5.0 * absf(sin(_time * 9.0))
	for p: Array in _places(run.cat):
		var at: Vector2 = p[0]
		if run.scared > 0.0:
			for i in range(3):
				_canvas.draw_circle(at * PX, (22.0 - 5.0 * i + sin(_time * 7.0)) * PX, Color(GLOW, 0.10))
		_shadow(at.x, at.y + 5.0, 6.0, p[1])
		var x := roundf(at.x) - 11.0
		var y := roundf(at.y - 16.0 - hop)
		_piece(CAT, Rect2(frame * 22, 0, 22, 24), x, y, -1.0 if way.x < 0 and not caught and frame < 4 else 1.0, Color(1, 1, 1, p[1]))
		if run.want != Vector2i.ZERO and is_running() and not caught:
			_paint_arrow(at + Vector2(run.want) * 13.0 - Vector2(0, 2), run.want)


## Where the cat is going to turn as soon as there's a way.
func _paint_arrow(at: Vector2, way: Vector2i) -> void:
	at = at.round()
	for ink in [true, false]:
		for i in range(3):
			for side in [-1, 1]:
				var spot := at - Vector2(way) * i + Vector2(Vector2i(way.y, way.x) * i * side)
				if ink:
					_box(spot.x - 1.0, spot.y - 1.0, 4, 4, INK)
				else:
					_box(spot.x, spot.y, 2, 2, Color.WHITE)


func _paint_ghost(g: Dictionary) -> void:
	if _since_clear < PARTY_TIME and _since_clear > 0.3:
		return  # The maze is empty: they've gone home.
	var way: Vector2i = g["way"]
	var view := 0 if way.x != 0 else 1 if way.y > 0 else 2
	var turn := -1.0 if way.x < 0 else 1.0
	var frame := int(_time * 6.0 + int(g["kind"])) % 2
	var column := view * 2 + frame
	var float_by := 1.5 * sin(_time * 5.0 + int(g["kind"]) * 1.7)
	match int(g["state"]):
		HauntedLabyrinth.EYES:
			column = EYES_COLUMN + view
		HauntedLabyrinth.SCARED:
			column = (OVER_COLUMN if run.scared < NEARLY and fmod(run.scared, 0.36) < 0.18 else SCARED_COLUMN) + frame
			turn = 1.0
	for p: Array in _places(g):
		var at: Vector2 = p[0]
		if column < EYES_COLUMN:
			_shadow(at.x, at.y + 5.0, 5.0, p[1])
		_piece(GHOSTS, Rect2(column * 24, int(g["kind"]) * 26, 24, 26), roundf(at.x) - 12.0, roundf(at.y - 20.0 + float_by), turn, Color(1, 1, 1, 0.94 * float(p[1])))


func _paint_burst(b: Dictionary) -> void:
	var age: float = b["age"]
	var at: Vector2 = b["at"]
	for i in range(12):
		var to := at + Vector2.from_angle(i * TAU / 12.0) * (6.0 + 44.0 * age * (0.6 + 0.4 * (i % 2)))
		var big := 2.0 if age < 0.3 else 1.0
		_box(roundf(to.x), roundf(to.y), big, big, Color(b["color"] if i % 3 else Color.WHITE, 1.0 - age * 1.6))


## Until the first turn a hand shows how to swipe.
func _paint_hand() -> void:
	var t := fposmod(_time, 1.6)
	if t > 1.3:
		return
	var way: Vector2 = [Vector2.RIGHT, Vector2.UP, Vector2.LEFT, Vector2.DOWN][int(_time / 1.6) % 4]
	var middle := Vector2(90, MAZE_ROW + 13.5 * SQUARE)
	var at := middle + way * (-16.0 + 32.0 * smoothstep(0.0, 1.0, (t - 0.25) / 0.7))
	for i in range(5):
		var back := at - way * 5.0 * i
		if (back - middle).dot(way) > -17.0:
			var half := 2.0 if i < 3 else 1.0
			_box(roundf(back.x) - half, roundf(back.y) - half, half * 2.0, half * 2.0, Color(1, 1, 1, 0.8))
	_art(HAND, 30, 44, 0, 0, at.x - 11.0, at.y)


func _paint_confetti() -> void:
	for i in range(64):
		var a := fposmod(i * 0.618034, 1.0)
		var b := fposmod(i * 0.754878, 1.0)
		var t := _since_clear - a * 0.6
		if t > 0.0 and t < 1.7:
			_box(roundf(4.0 + b * 172.0 + 6.0 * sin(t * 4.0 + i)), roundf(MAZE_ROW - 10.0 + a * 30.0 + (80.0 + 60.0 * b) * t), 2, 2, CONFETTI[i % CONFETTI.size()])


# --- How-to card -------------------------------------------------------------------------------------

func _tutorial_rows() -> Array:
	var floors := []
	for y in range(4):
		for x in range(6):
			floors.append([FLOORS, Rect2((x * 3 + y) % 4 * 12, 0, 12, 12), Vector2(x * 12 - 4, y * 12)])
	for x in range(6):  # Hedges behind and in front.
		floors.append([WALLS, Rect2(10 * 12, x % 2 * 16, 12, 16), Vector2(x * 12 - 4, -4)])
		floors.append([WALLS, Rect2(10 * 12, x % 2 * 16, 12, 16), Vector2(x * 12 - 4, 33)])
	var candy := func(k: int, x: int) -> Array:
		return [SMALL, Rect2(k * 14, 0, 14, 16), Vector2(x, 16)]
	var ghost := func(column: int, k: int, x: int) -> Array:
		return [GHOSTS, Rect2(column * 24, k * 26, 24, 26), Vector2(x, 6)]
	return [
		[_picture(64, 46, floors + [candy.call(1, 24), [CAT, Rect2(22, 0, 22, 24), Vector2(2, 9)], [HAND, Rect2(0, 0, 30, 44), Vector2(36, 14)]]), "maze.tut_1"],
		[_picture(64, 46, floors + [ghost.call(0, 0, -4), ghost.call(1, 3, 16), [CAT, Rect2(66, 0, 22, 24), Vector2(40, 9)]]), "maze.tut_2"],
		[_picture(64, 46, floors + [[CAT, Rect2(22, 0, 22, 24), Vector2(0, 9)], [SMALL, Rect2(56, 0, 14, 16), Vector2(22, 14)], ghost.call(SCARED_COLUMN, 0, 38)]), "maze.tut_3"],
	]
