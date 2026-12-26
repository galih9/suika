extends "res://tools/generate_festival_games_assets.gd"

## Generates the pixel art of the Cat Harvest Market's mini-games. Run from the project folder:
##   godot --headless --path . --script res://tools/generate_harvest_games_assets.gd
## Files are drawn only when missing, so hand touch-ups stay. To draw some again:
##   ... -- --only=guards.png,rats.png
## Output, in assets/harvest/ (shown at 4x). Backgrounds are 240 wide: a phone shows the middle 180.
##
## Protect the Fruit
##   guards.png     48x56 frames, 7 columns x 9 rows: the three cats of GUARDS, each at level 1, 2 and 3.
##                  Feet at (24, 52). 0-1 standing, 2 about to throw, 3 thrown, 4 bothered by a rat,
##                  5-6 running home.
##   hay.png        40x48, 4 columns x 3 levels: the hay bales that block the way, whole to nearly eaten.
##                  All helpers stand on (20, 44).
##   jukebox.png    40x48, 4 columns x 3 levels: the jukebox that speeds up its neighbours, playing.
##   fish_bowl.png  40x48, 6 columns x 3 levels: the bowl that earns gold. 0-3 the fish swims, 4-5 it
##                  jumps up with a coin.
##   shots.png      20x20, 4 columns (turning) x 9 rows: apple, pumpkin and honey, each at level 1 to 3.
##   rats.png       40x48 frames, 10 columns x 4 rows: Street, Runner and Pot Rat, and Pot Rat without
##                  its pot. Feet at (20, 44). 0-3 walking, 4-5 bothering a cat, 6 beaten, 7
##                  falling over, 8 lying down before it disappears, 9 making off with a fruit, hugged to its tummy at (20, 36).
##   king.png       64x72, the same 10 columns. Feet at (32, 66), its fruit at (32, 52).
##   pot.png        24x20, 4 columns: the pot flying off.
##   market_fx.png  32x32, 4 columns x 7 rows: apple, pumpkin and honey bursting, a puff of dust, the
##                  stars of a merge, a gold coin turning, and the scratch of a rat.
##   honey.png      64x72, 4 columns x 4 rows, for a rat that honey slows down (the game also tints it yellow):
##                  the puddle under it and the drops running off it, then both for King Rat. Feet at (32, 66).
##   arena.png      240x400, 2 columns: the market green, and the same place without the cells, to go on
##                  with on both sides of it on wide screens (mirrored). The gate row starts at (40, 102), the 5x5 cells of 32x38 at
##                  (40, 128), the row of fruit boxes at y 318 and the tray at y 346.
##   crate.png      32x28, 2 columns: the inside of a fruit box, and its front. One box below each of the five
##                  columns at y 318, with two fruits between the two layers, their middles at (9, 9) and
##                  (23, 9).
##   fruits.png     16x16, ten fruits, two for each box.
##   card.png       28x46, 3 columns: a cat in the tray, picked, too expensive.
##   tray.png       26x28, six pictures for the cards: the three cats, hay, jukebox, fish bowl.
##   menu.png       140x56, 3 rows: the games' pictures in the market's menu. The second one, Whack-a-Rat,
##                  is put together from the sheets of generate_rat_whack_assets.gd, and the third, Slide &
##                  Sip, from those of sip_art/make_sheets.py, so run these first.
##   marks.png      40x40, 3 columns: a free cell, a cell to merge in, a cell that can't be used.

const HARVEST := "res://assets/harvest/"
## The cats that throw, in the order of the first three CATS.
const GUARDS: Array[String] = ["apple", "pumpkin", "honey"]
const RED := [Color("#A82028"), Color("#E63B3B"), Color("#FF8478")]
const AMBER := [Color("#C4541A"), Color("#F58A24"), Color("#FFC05A")]
const HONEY := [Color("#C47A10"), Color("#FFB820"), Color("#FFE68A")]
const CREAM := [Color("#C8B89A"), Color("#FFF3DC"), WHITE]
const LEAF := [Color("#3F7A34"), Color("#6CB044"), Color("#A8DC68")]
const STRAW := [Color("#C98A1C"), Color("#F2BE3C"), Color("#FFE07E")]
const FALL := [Color("#E8532E"), Color("#FFB52E"), Color("#6CB044")]
const WOOD := [Color("#6B4028"), Color("#9A6238"), Color("#C48A50"), Color("#E4B478")]
const PINK := Color("#F29AAE")
const PINK_D := Color("#CC6F88")
## The rats: dark, middle and light fur, and the tummy.
const FURS := [
	[Color("#6E6A78"), Color("#918D9C"), Color("#B0ACBA"), Color("#D6D2DC")],
	[Color("#A06C40"), Color("#C99058"), Color("#E4B27C"), Color("#F6DDB8")],
	[Color("#5E4A44"), Color("#7E665C"), Color("#9C8276"), Color("#CDB8A8")],
	[Color("#5E4A44"), Color("#7E665C"), Color("#9C8276"), Color("#CDB8A8")],
	[Color("#4E4468"), Color("#6C6088"), Color("#8C80A8"), Color("#C4BAD6")],
]


## While this is on, _layer() draws no outlines of its own, see _whole().
var _fused := false


func _draw_all() -> void:
	_dir = HARVEST
	_save("guards.png", _sheet.bind(48, 56, 7, 9, _guard))
	_save("hay.png", _sheet.bind(40, 48, 4, 3, _hay))
	_save("jukebox.png", _sheet.bind(40, 48, 4, 3, _jukebox))
	_save("fish_bowl.png", _sheet.bind(40, 48, 6, 3, _fish_bowl))
	_save("shots.png", _sheet.bind(20, 20, 4, 9, _shot))
	_save("rats.png", _sheet.bind(40, 48, 10, 4, _rat))
	_save("king.png", _sheet.bind(64, 72, 10, 1, _king))
	_save("pot.png", _sheet.bind(24, 20, 4, 1, _flying_pot))
	_save("market_fx.png", _sheet.bind(32, 32, 4, 7, _market_fx))
	_save("honey.png", _sheet.bind(64, 72, 4, 4, _honey_on_rat))
	_save("arena.png", _sheet.bind(240, 400, 2, 1, _arena))
	_save("crate.png", _sheet.bind(32, 28, 2, 1, _crate))
	_save("fruits.png", _sheet.bind(16, 16, 10, 1, _fruit))
	_save("card.png", _sheet.bind(28, 46, 3, 1, _card))
	_save("tray.png", _sheet.bind(26, 28, 6, 1, _tray_picture))
	_save("marks.png", _sheet.bind(40, 40, 3, 1, _mark))
	_save("menu.png", _sheet.bind(140, 56, 1, 3, _menu_picture))


func _layer(part: Callable, line: Color = LINE) -> void:
	if _fused:
		part.call()
	else:
		super(part, line)


## Everything `part` draws gets one outline around it all. For characters: a limb with an outline of its
## own looks like a loose piece, which kiki doesn't like.
func _whole(part: Callable) -> void:
	_layer(func() -> void:
		_fused = true
		part.call()
		_fused = false)


# --- The cats -------------------------------------------------------------------------------------

func _guard(col: int, row: int) -> void:
	var level := row % 3
	var c: Dictionary = CATS[row / 3]
	if col >= 5:
		_run_home(c, level, col - 5)
		return
	match GUARDS[row / 3]:
		"apple":
			_apple_cat(c, level, col)
		"pumpkin":
			_pumpkin_cat(c, level, col)
		"honey":
			_honey_cat(c, level, col)


## Two feet, a body and a tail, standing at y. `feet` is how far each foot is off the ground.
func _trunk(c: Dictionary, y: int, back: bool, tail := 1.0, feet := [0, 0]) -> void:
	var fur := Color(c["fur"])
	var shade := Color(c["shade"])
	var tip := Color(c["mark"]) if c["style"] != "plain" else shade
	var tail_of := func() -> void:
		_stroke([[24 + tail * 4.0, y - 3], [24 + tail * 9.0, y - 3], [24 + tail * 11.0, y - 7], [24 + tail * 9.4, y - 10]], 2.6, fur)
		_stroke([[24 + tail * 10.6, y - 8.4], [24 + tail * 9.4, y - 10]], 2.6, tip)
	if not back:
		_layer(tail_of)
	for s in [-1, 1]:
		var lift := int(feet[0 if s < 0 else 1])
		_layer(func() -> void: _ellipse(24.0 + s * 3.4, float(y) - 1.0 - lift, 3.0, 1.9, Color(c["belly"])))
	_layer(func() -> void:
		_ellipse(24.0, y - 7.0, 6.2, 6.4, shade)
		_ellipse(23.6, y - 7.3, 5.6, 5.9, fur)
		if not back:
			_ellipse(24.0, y - 6.2, 3.6, 4.4, Color(c["belly"])))
	if back:
		_layer(tail_of)


## The head, 20x16, its middle at (24, y).
func _small_head(c: Dictionary, y: int, mood: int, back: bool) -> void:
	var fur := Color(c["fur"])
	var shade := Color(c["shade"])
	var mark := Color(c["mark"])
	_layer(func() -> void:
		for s: float in [-1.0, 1.0]:
			var ear := [[-9.4, -1], [-9, -8.6], [-7.8, -9.8], [-6.6, -9.4], [-1.6, -5.4]]
			var inner := [[-7.8, -4], [-7.6, -7.8], [-3.8, -5.4]]
			if mood in [SHOCK, SAD, ANGRY]:
				ear = [[-8.6, 1], [-11.4, -4.6], [-11, -6.2], [-9.4, -6.6], [-2.4, -5.4]]
				inner = [[-8.2, -2], [-10, -5], [-4.8, -4.6]]
			_poly(ear.map(func(p: Array) -> Array: return [24.0 - s * float(p[0]), y + float(p[1])]), fur if s > 0.0 else shade)
			if not back:
				_poly(inner.map(func(p: Array) -> Array: return [24.0 - s * float(p[0]), y + float(p[1])]), PINK)
		_ellipse(24.0, y, 9.8, 7.2, shade)
		_ellipse(23.6, y - 0.5, 9.2, 6.5, fur)
		_ellipse(21.0, y - 4.0, 4.4, 1.6, Color(c["light"]))
		if c["style"] == "tabby":
			_rect(23, y - 6, 24, y - (1 if back else 4), mark)
			_rect(20, y - 6, 20, y - (2 if back else 4), mark)
			_rect(27, y - 6, 27, y - (2 if back else 4), mark)
			_rect(15, y + 1, 16, y + 1, mark)
			_rect(31, y + 1, 32, y + 1, mark)
		if not back:
			_ellipse(24.0, y + 3.4, 4.2, 2.6, Color(c["belly"])))
	if not back:
		_small_face(c, y, mood)


func _small_face(c: Dictionary, y: int, mood: int) -> void:
	var ink := Color("#1E1E26")
	for ex: int in [18, 27]:
		_rect(ex, y - 2, ex + 2, y + 2, ink)
		_put(ex + 1, y + 1, Color(c["eyes"]))
		_put(ex, y - 1, WHITE)
		if mood == SAD:
			_rect(ex + 1, y + 3, ex + 1, y + 5, Color("#8CD8FF"))
	_put(16, y + 2, CHEEK)
	_put(31, y + 2, CHEEK)
	_rect(23, y + 2, 24, y + 2, Color("#F27A94"))
	if mood == SAD:
		_rect(23, y + 4, 24, y + 5, ink)
	else:
		_dots([[22, y + 3], [23, y + 4], [24, y + 4], [25, y + 3]], ink)


## What shows a cat's level: a wreath of autumn leaves at level 2, a golden crown at level 3.
func _rank(level: int, y: int) -> void:
	if level == 1:
		_layer(func() -> void:
			for i in range(8):
				var a := PI * (1.0 + float(i) / 7.0)
				_ellipse(24.0 + cos(a) * 8.0, y + 0.6 + sin(a) * 6.6, 1.6, 1.4, FALL[i % 3]))
	elif level == 2:
		_crown(24, y - 5)


## A crown standing on (x, y), 10 wide.
func _crown(x: int, y: int) -> void:
	_layer(func() -> void:
		_poly([[x - 5, y + 1], [x - 5.6, y - 5], [x - 2.6, y - 2.6], [x, y - 7], [x + 2.6, y - 2.6], [x + 5.6, y - 5], [x + 5, y + 1]], GOLD)
		_rect(x - 5, y, x + 4, y, Color("#D8921E")))
	_put(x - 1, y - 4, GLOW)
	_rect(x - 1, y - 2, x, y - 1, Color("#F2545B"))


## Leaves in a sagging row from x0 to x1.
func _garland(x0: float, x1: float, y: float, sag := 1.6) -> void:
	_layer(func() -> void:
		var n := roundi((x1 - x0) / 3.0)
		for i in range(n + 1):
			var t := float(i) / float(n)
			_ellipse(lerpf(x0, x1, t), y + sin(t * PI) * sag, 1.7, 1.5, FALL[i % 3]))


## A short, soft arm or leg, part of the body around it.
func _limb(c: Dictionary, points: Array) -> void:
	_stroke(points, 4.4, Color(c["fur"]) if float(points[0][0]) < 24.0 else Color(c["shade"]))


func _apple_cat(c: Dictionary, level: int, col: int) -> void:
	var fy := 52
	var hy := 34 + (1 if col in [1, 2] else 0) - (2 if col == 3 else 0) + (2 if col == 4 else 0)
	var mood := ANGRY if col == 4 else CALM
	_whole(func() -> void:
		_trunk(c, fy, true, -1.0)
		_limb(c, [[19, fy - 10], [17.4, fy - 6]])
		_limb(c, [[29, fy - 10], [30.6, fy - 6]] if col < 2 or col == 4 else ([[29, hy + 6], [32.6, hy + 4]] if col == 2 else [[30, hy + 5], [33, hy - 3]]))
		_small_head(c, hy, mood, true))
	_rank(level, hy)
	var tones: Array = [RED, LEAF, HONEY][level]
	var by := hy + 7
	_layer(func() -> void:
		for p in [[21.5, by], [26.5, by], [24, by - 1]]:
			_ellipse(p[0], p[1], 2.4, 2.2, tones[1])
			_put(int(p[0]) - 1, int(p[1]) - 1, tones[2]))
	_layer(func() -> void: _poly([[18, by + 1], [30, by + 1], [28.4, by + 9], [19.6, by + 9]], WOOD[2]))
	for y in range(by + 3, by + 9):
		for x in range(18, 30):
			if _at(x, y).is_equal_approx(WOOD[2]) and (x / 2 + (y - by) / 2) % 2 == 0:
				_put(x, y, WOOD[1])
	_rect(18, by + 1, 29, by + 2, WOOD[3])
	if col == 2:
		_ball(35, hy + 2, 3.6, tones, true)


## An apple, or anything round with a shine; `leaf` puts a stalk and a leaf on it.
func _ball(x: float, y: float, r: float, tones: Array, leaf: bool) -> void:
	_layer(func() -> void:
		_ellipse(x, y, r, r * 0.94, tones[0])
		_ellipse(x - 0.4, y - 0.4, r - 0.7, r * 0.94 - 0.8, tones[1])
		_ellipse(x - r * 0.35, y - r * 0.35, r * 0.34, r * 0.28, tones[2])
		if leaf:
			_rect(int(x), int(y - r) - 1, int(x), int(y - r) + 1, WOOD[0])
			_rect(int(x) + 1, int(y - r) - 1, int(x) + 2, int(y - r) - 1, LEAF[1]))


func _gourd(x: float, y: float, r: float, tones: Array) -> void:
	_layer(func() -> void:
		_rect(int(x) - 1, int(y - r * 0.8) - 2, int(x), int(y - r * 0.8) + 1, LEAF[0])
		for s: float in [-1.0, 1.0]:
			_ellipse(x + s * r * 0.5, y, r * 0.6, r * 0.74, tones[1] if s < 0.0 else tones[0])
		_ellipse(x, y, r * 0.52, r * 0.8, tones[1])
		_ellipse(x - r * 0.62, y - r * 0.28, r * 0.17, r * 0.26, tones[2])
		_ellipse(x - 0.6, y - r * 0.36, r * 0.2, r * 0.3, tones[2]))
	for s in [-1, 1]:
		_rect(roundi(x + s * r * 0.5 - 0.5), roundi(y - r * 0.4), roundi(x + s * r * 0.5 - 0.5), roundi(y + r * 0.4), tones[0])


func _pumpkin_tones(level: int) -> Array:
	return [AMBER, CREAM, HONEY][level]


func _pumpkin_cat(c: Dictionary, level: int, col: int) -> void:
	var fy := 52
	var hy := 36 + (1 if col in [1, 2] else 0) - (2 if col == 3 else 0) + (2 if col == 4 else 0)
	var mood := ANGRY if col == 4 else CALM
	_whole(func() -> void:
		_trunk(c, fy, true, 1.0)
		_limb(c, [[17, hy + 4], [15, hy - 4 if col != 3 else hy - 7]])
		_limb(c, [[31, hy + 4], [33, hy - 4 if col != 3 else hy - 7]])
		_small_head(c, hy, mood, true))
	_rank(level, hy)
	_layer(func() -> void: _poly([[19, hy + 6], [29, hy + 6], [31, fy - 2], [27.5, fy - 4], [24, fy - 1], [20.5, fy - 4], [17, fy - 2]], AMBER[1]))
	_rect(19, hy + 7, 28, hy + 7, AMBER[2])
	if col != 3:
		_gourd(24.0, hy - 10.0, 8.0, _pumpkin_tones(level))


func _honey_cat(c: Dictionary, level: int, col: int) -> void:
	var fy := 52
	var hy := 34 + (1 if col in [1, 2] else 0) - (2 if col == 3 else 0) + (2 if col == 4 else 0)
	var mood := ANGRY if col == 4 else CALM
	var hand := Vector2(36, hy + 6) if col != 3 else Vector2(33, hy - 4)
	_layer(func() -> void:
		_stroke([[hand.x, hand.y + 1], [hand.x, hand.y - 6]], 1.4, WOOD[2])
		_ellipse(hand.x, hand.y - 8.0, 2.4, 2.8, WOOD[2]))
	if col != 3:
		_layer(func() -> void:
			_ellipse(hand.x, hand.y - 9.0, 3.5, 3.0, HONEY[1])
			_rect(35, int(hand.y) - 8, 35, int(hand.y) - 4, HONEY[1]))
		_put(35, int(hand.y) - 10, HONEY[2])
	_whole(func() -> void:
		_trunk(c, fy, true, -1.0)
		for y in range(hy + 5, fy - 2):
			for x in range(17, 31):
				var p := _at(x, y)
				if p.is_equal_approx(Color(c["fur"])) or p.is_equal_approx(Color(c["shade"])):
					_put(x, y, Color("#3A2E3A") if ((y - hy) / 2) % 2 == 1 else (HONEY[1] if x < 28 else HONEY[0]))
		_limb(c, [[29, fy - 10], [hand.x - 1.0, hand.y]])
		_small_head(c, hy, mood, true))
	for s: float in [-1.0, 1.0]:
		_stroke([[24 + s * 2.4, hy - 7], [24 + s * 4.0, hy - 11]], 1.0, LINE)
	_rank(level, hy)
	for s: float in [-1.0, 1.0]:
		_layer(func() -> void: _ellipse(24.0 + s * 3.6, hy + 9.0 - col % 2, 3.0, 2.4, Color("#E6F6FF")), Color("#7FA6BE"))


func _run_home(c: Dictionary, level: int, step: int) -> void:
	var fy := 52 - step
	_whole(func() -> void:
		_trunk(c, fy, false, 1.0 if step == 0 else -1.0, [0, 3] if step == 0 else [3, 0])
		_limb(c, [[19, fy - 10], [14.4, 36 if step == 0 else 39]])
		_limb(c, [[29, fy - 10], [33.6, 39 if step == 0 else 36]])
		_small_head(c, 34 - step, SAD, false))
	_rank(level, 34 - step)


# --- The helpers ----------------------------------------------------------------------------------

## One bale seen from the front and a little from above, standing on y.
func _bale(x0: int, x1: int, y: int, h: int, rope: Color) -> void:
	_layer(func() -> void:
		_slab(x0, y - h, x1, y, STRAW[1])
		_slab(x0, y - h, x1, y - h + 3, STRAW[2])
		_rect(x0 + 1, y - 1, x1 - 1, y, STRAW[0]))
	var rng := RandomNumberGenerator.new()
	rng.seed = x0 * 31 + y
	for i in range((x1 - x0) * h / 11):  # Straws.
		var x := rng.randi_range(x0 + 1, x1 - 2)
		var yy := rng.randi_range(y - h + 5, y - 2)
		_rect(x, yy, x + 1, yy, STRAW[0] if i % 2 else STRAW[2])
	for t in [0.26, 0.74]:
		var rx := roundi(lerpf(x0, x1, t))
		_rect(rx, y - h, rx, y, rope)
	for p in [[x0 - 1, y - h + 6], [x1 + 1, y - 3], [x1 + 1, y - h + 5]]:
		_put(p[0], p[1], STRAW[1])


## Bitten off from the top: everything above a ragged line goes.
func _gnaw(line: int) -> void:
	for x in range(40):
		var cut: int = line + [0, 1, 3, 2, 0, -1, 1, 2][(x / 2) % 8]
		for y in range(0, cut):
			_put(x, y, CLEAR)
		if _at(x, cut).a > 0.5:
			_put(x, cut, LINE)


## Stacked bales of hay. They only stand in the way; the rats eat them down.
func _hay(col: int, level: int) -> void:
	var rope: Color = [RED[1], RED[1], Color("#D8921E")][level]
	if level == 0:
		_bale(6, 33, 43, 13, rope)
		_bale(10, 29, 30, 11, rope)
	else:
		_bale(4, 19, 43, 12, rope)
		_bale(20, 35, 43, 12, rope)
		_bale(9, 30, 31, 11, rope)
	if level == 1 and col < 2:
		_garland(10.0, 30.0, 22.0)
	elif level == 2 and col == 0:
		_crown(20, 19)
	if level > 0:
		_garland(5.0, 35.0, 33.0)
	if col > 0:
		_gnaw([0, 24, 30, 37][col])
		_layer(func() -> void:  # What fell down.
			for i in range(col * 2 + 1):
				var x := 4.0 + float((i * 11) % 32)
				_stroke([[x, 43.0 + i % 2], [x + 3.0, 42.0 + i % 2]], 1.0, STRAW[2]), STRAW[0].darkened(0.35))


## A jukebox. The lights in its arch run round, the record turns.
func _jukebox(col: int, level: int) -> void:
	var tubes := [Color("#FF5C9A"), Color("#FFC22E"), Color("#52D266"), Color("#48A8F8")]
	_layer(func() -> void:
		_rect(9, 41, 12, 44, WOOD[0])
		_rect(27, 41, 30, 44, WOOD[0]))
	_layer(func() -> void:
		_ellipse(20.0, 23.0, 12.0, 12.0, WOOD[1])
		_rect(8, 23, 31, 42, WOOD[1])
		_rect(28, 23, 31, 42, WOOD[0]))
	# The arch of light.
	for y in range(12, 42):
		for x in range(8, 32):
			var v := Vector2(float(x) + 0.5 - 20.0, minf(float(y) + 0.5 - 23.0, 0.0))
			var r := v.length() if y < 23 else absf(v.x)
			if r > 8.2 and r < 10.6:
				var along := (atan2(v.y, v.x) + PI) * 10.0 if y < 23 else (0.0 if v.x < 0.0 else 31.4) + (float(y) - 23.0) * (-1.0 if v.x < 0.0 else 1.0)
				_put(x, y, tubes[posmod(floori(along / 5.0) + col, 4)])
			elif r >= 7.2 and r <= 8.2:
				_put(x, y, GOLD)
	# The window with the record.
	_ellipse(20.0, 23.0, 7.2, 7.2, Color("#3A2458"))
	_ellipse(20.0, 23.4, 5.6, 5.4, Color("#17121F"))
	_ellipse(20.0, 23.4, 2.2, 2.1, RED[1])
	var glint := Vector2.from_angle(TAU * float(col) / 4.0 + 0.6)
	_dots([[int(20 + glint.x * 4.2), int(23.4 + glint.y * 4.0)], [int(20 - glint.x * 4.2), int(23.4 - glint.y * 4.0)]], Color("#A89CC0"))
	_put(19, 23, WHITE)
	# Buttons, then the cloth of the speaker with a paw on it.
	_rect(13, 31, 26, 32, GOLD)
	for i in range(4):
		_rect(14 + i * 3, 31, 15 + i * 3, 31, tubes[i])
	_rect(13, 33, 26, 40, RED[0])
	for x in range(13, 27, 2):
		_rect(x, 33, x, 40, RED[1])
	_rect(18, 37, 21, 39, GOLD)
	_dots([[17, 36], [19, 35], [20, 35], [22, 36]], GOLD)
	if level == 1:
		_garland(9.0, 31.0, 32.0, 1.0)
		_layer(func() -> void:
			for i in range(8):
				var a := PI * (1.12 + 0.76 * float(i) / 7.0)
				_ellipse(20.0 + cos(a) * 11.6, 23.0 + sin(a) * 11.6, 1.7, 1.5, FALL[i % 3]))
	elif level == 2:
		_crown(20, 10)


## A goldfish bowl with coins at the bottom. 0-3 the fish swims round, 4-5 it jumps up with a coin.
func _fish_bowl(col: int, level: int) -> void:
	var jump := col >= 4
	_layer(func() -> void:  # The stand.
		_ellipse(20.0, 42.0, 9.0, 2.4, WOOD[1])
		_ellipse(20.0, 41.2, 9.0, 2.0, WOOD[3]))
	_layer(func() -> void:
		_ellipse(20.0, 31.0, 13.0, 11.0, Color("#BFEAFF"))
		_rect(12, 19, 27, 22, Color("#D8F4FF")), Color("#3F7FA8"))
	# Water, a wave on top.
	for y in range(25, 42):
		for x in range(7, 33):
			if Vector2((float(x) + 0.5 - 20.0) / 11.8, (float(y) + 0.5 - 31.0) / 9.8).length() <= 1.0 and y >= 25 + (1 if (x + col * 2) % 8 < 4 else 0):
				_put(x, y, Color("#5CC0F0") if y < 35 else Color("#3FA2DC"))
	# Coins and a water plant.
	for i in range([3, 6, 9][level]):
		var x: int = [16, 22, 27, 13, 19, 25, 17, 23, 20][i]
		var y: int = [39, 39, 37, 37, 37, 38, 35, 35, 34][i]
		_ellipse(x, y, 2.2, 1.4, Color("#D8921E"))
		_ellipse(x, y - 0.5, 2.0, 1.1, GOLD)
	for i in range(7):
		_rect(11 + (1 if (i + col) % 4 < 2 else 0), 36 - i, 12 + (1 if (i + col) % 4 < 2 else 0), 36 - i, LEAF[1])
	var fish: Array = AMBER if level < 2 else HONEY
	if jump:
		_goldfish(20.0, 15.0 if col == 4 else 12.0, 1.0, fish, true)
		_coin(20.0, 7.0 if col == 4 else 4.6, 3.4)
		_dots([[14, 20], [26, 19], [12, 17], [28, 16], [17, 22], [24, 22]], Color("#8CD8FF"))
	else:
		var at: Array = [[17.0, 29.0, -1.0], [22.0, 28.5, 1.0], [24.0, 29.5, 1.0], [18.0, 30.0, -1.0]][col]
		_goldfish(at[0], at[1], at[2], fish, false)
	if level > 0:
		_goldfish([24.0, 19.0, 16.0, 22.0, 18.0, 22.0][col], 35.5, [-1.0, -1.0, 1.0, 1.0, 1.0, 1.0][col], RED, false, 0.6)
	# The shine of the glass, and its rim.
	_rect(10, 27, 10, 32, WHITE)
	_rect(11, 25, 11, 26, WHITE)
	_put(28, 36, Color("#D8F4FF"))
	_rect(12, 19, 27, 19, WHITE)
	if level == 1:
		_garland(11.0, 29.0, 21.0, 1.4)
	elif level == 2:
		_garland(11.0, 29.0, 21.0, 1.4)
		if not jump:
			_crown(20, 17)


## A goldfish swimming to side `s`, or leaping with its nose up.
func _goldfish(x: float, y: float, s: float, tones: Array, leap: bool, k := 1.0) -> void:
	_layer(func() -> void:
		if leap:
			_ellipse(x, y, 2.8, 4.2, tones[1])
			_poly([[x, y + 2], [x - 4, y + 8], [x, y + 6], [x + 4, y + 8]], tones[0])
			_poly([[x + 2, y - 1], [x + 5, y + 2], [x + 2, y + 2]], tones[0])
			_poly([[x - 2, y - 1], [x - 5, y + 2], [x - 2, y + 2]], tones[0])
		else:
			_ellipse(x, y, 4.4 * k, 3.0 * k, tones[1])
			_poly([[x - s * 3.0 * k, y], [x - s * 7.6 * k, y - 3.4 * k], [x - s * 6.4 * k, y], [x - s * 7.6 * k, y + 3.4 * k]], tones[0]), tones[0].darkened(0.5))
	if leap:
		_dots([[int(x) - 2, int(y) - 2], [int(x) + 1, int(y) - 2]], LINE)
	else:
		_put(floori(x + s * 2.4 * k), floori(y - 0.8), LINE)
		_put(floori(x - s * 0.4), floori(y - 1.6 * k), tones[2])


func _coin(x: float, y: float, r: float, squash := 1.0) -> void:
	_layer(func() -> void:
		_ellipse(x, y, r * squash, r, Color("#E0961C"))
		_ellipse(x - 0.4, y - 0.4, maxf(r * squash - 0.9, 0.6), r - 0.9, GOLD))
	if squash > 0.6:
		_rect(roundi(x) - 1, roundi(y) - 2, roundi(x) - 1, roundi(y) + 1, GLOW)
		_rect(roundi(x), roundi(y) - 1, roundi(x) + 1, roundi(y), Color("#C47A10"))


## The picture on a card in the tray: a cat's face with what it throws, or the helper itself.
func _tray_picture(col: int, _row: int) -> void:
	var small := _img
	_canvas(48, 48)
	match col:
		0, 1, 2:
			_small_head(CATS[col], 24, CALM, false)
			small.blit_rect(_img, Rect2i(13, 13, 22, 20), Vector2i(1, 5))
			_img = small
			if col == 0:
				_ball(21.0, 21.5, 4.0, RED, true)
			elif col == 1:
				_gourd(21.0, 22.0, 5.0, AMBER)
			else:
				_layer(func() -> void:
					_slab(17, 18, 24, 25, HONEY[1])
					_rect(17, 16, 24, 17, WOOD[2])
					_rect(18, 18, 19, 20, HONEY[2]))
			return
		3:  # A small stack of its own: the big one doesn't fit.
			_bale(1, 24, 26, 11, RED[1])
			_bale(5, 20, 15, 9, RED[1])
			small.blit_rect(_img, Rect2i(0, 0, 26, 28), Vector2i.ZERO)
		4:
			_jukebox(0, 0)
			small.blit_rect(_img, Rect2i(7, 10, 26, 28), Vector2i.ZERO)
		5:
			_fish_bowl(1, 0)
			small.blit_rect(_img, Rect2i(7, 17, 26, 28), Vector2i.ZERO)
	_img = small


# --- What they throw ------------------------------------------------------------------------------

func _shot(col: int, row: int) -> void:
	var level := row % 3
	var way := Vector2.from_angle(TAU * float(col) / 4.0 - PI * 0.5)
	match row / 3:
		0:
			var tones: Array = [RED, LEAF, HONEY][level]
			_ball(10.0, 10.0, 4.6 + level * 0.8, tones, false)
			var p := Vector2(10, 10) + way * (5.2 + level * 0.8)
			_ellipse(p.x, p.y, 1.4, 1.4, WOOD[0])
		1:
			var tones := _pumpkin_tones(level)
			var r := 7.0 + level
			_layer(func() -> void:
				_ellipse(10.0, 10.0, r, r * 0.9, tones[0])
				_ellipse(9.6, 9.6, r - 0.8, r * 0.9 - 0.8, tones[1]))
			for k in [-1, 0, 1]:
				var side := way.orthogonal() * float(k) * r * 0.5
				_stroke([[10 + side.x - way.x * r * 0.6, 10 + side.y - way.y * r * 0.6], [10 + side.x + way.x * r * 0.6, 10 + side.y + way.y * r * 0.6]], 1.0, tones[0])
			_ellipse(10.0 + way.x * r * 0.8, 10.0 + way.y * r * 0.8, 1.8, 1.8, LEAF[0])
		2:
			var r := 4.4 + level * 0.9
			var wob := 0.7 if col % 2 == 0 else -0.4
			_layer(func() -> void:
				_ellipse(10.0, 8.0, r - wob * 0.5, r + wob, HONEY[1])
				_poly([[10.0 - r * 0.6, 10], [10.0 + r * 0.6, 10], [10, 17 + wob]], HONEY[1])
				_ellipse(10.0 + r * 0.4, 9.0, r * 0.4, r * 0.5, HONEY[0]))
			_ellipse(8.4, 6.6, 1.4, 1.4, HONEY[2])


# --- The rats -------------------------------------------------------------------------------------

func _rat(col: int, row: int) -> void:
	_rat_body(col, row, 20.0, 44.0, 0.82)
	_fall(col, 20, 44)


func _king(col: int, _row: int) -> void:
	_rat_body(col, 4, 32.0, 66.0, 1.5)
	_fall(col, 32, 66)


## Tips the rat just drawn over to the left: halfway in column 7, flat on its side in column 8. Moves
## whole pixels, so the picture stays crisp.
func _fall(col: int, x: int, y: int) -> void:
	if col != 7 and col != 8:
		return
	var from := _img
	var used := from.get_used_rect()
	_canvas(from.get_width(), from.get_height())
	for sy in range(used.position.y, used.end.y):
		for sx in range(used.position.x, used.end.x):
			var c := from.get_pixel(sx, sy)
			if col == 7:
				_put(sx + x / 4 - roundi((y - sy) * 0.42), sy, c)
			else:  # A quarter turn, back on the ground and in the middle.
				_put(sy - used.position.y + x - used.size.y / 2, y + 1 - (sx - used.position.x), c)


## Any rat, feet at (x, y), `k` times the size. kind: Street, Runner, Pot, Pot without the pot, King.
func _rat_body(col: int, kind: int, x: float, y: float, k: float) -> void:
	var f: Array = FURS[kind]
	var beaten := col in [6, 7, 8]
	var step: int = [0, 1, 0, -1, 1, -1, 0, 0, 0, 0][col]  # Which foot is up.
	var lift := absf(float(step)) * (2.0 if kind == 1 else 1.0) + (1.0 if col == 9 else 0.0)
	var fat := 1.25 if kind == 4 else (0.84 if kind == 1 else 1.0)
	var foot := y - 1.4 * k
	var by := y - 10.0 * k - lift  # The middle of the body.
	var hy := by - 12.0 * k + (1.0 if col in [1, 3] else 0.0)  # And of the head.
	if beaten:
		by += 2.0
		hy += 4.0
	var sway := float(step) * 0.8
	# The tail.
	var tail := func() -> void:
		var s := 1.0 if kind != 0 else -1.0
		_stroke([[x + s * 5 * k, y - 5 * k], [x + s * 12 * k, y - 3 * k], [x + s * 15 * k, y - (8 + step * 2) * k], [x + s * 13 * k, y - (13 + step * 2) * k]], 2.0 * k, PINK)
	if kind == 4:
		_cape(x, by, y, k, step)
	if kind == 0:  # A sack for the loot, over the shoulder.
		_layer(func() -> void:
			_ellipse(x + 8.0, by - 1.6, 5.8, 6.2, Color("#A8804E"))
			_ellipse(x + 7.4, by - 2.2, 5.0, 5.4, Color("#CDA468"))
			_rect(int(x) + 4, int(by) - 9, int(x) + 6, int(by) - 6, Color("#CDA468")))
		_rect(int(x) + 9, int(by) - 2, int(x) + 11, int(by), Color("#E8574A"))
	var hands := _rat_hands(col, kind, by, hy, k * (1.0 if kind != 4 else 1.05), step)
	_whole(func() -> void:
		tail.call()
		for s: float in [-1.0, 1.0]:
			var up := 3.0 * k if float(step) == s else 0.0
			_ellipse(x + s * 4.6 * k * fat, foot - up, 3.6 * k, 1.9 * k, PINK)
		_ellipse(x, by + 1.0, 8.0 * k * fat, 8.4 * k, f[0])
		_ellipse(x - 0.6, by + 0.6, 7.2 * k * fat, 7.8 * k, f[1])
		_ellipse(x, by + 2.0 * k, 4.8 * k * fat, 5.6 * k, f[3])
		if kind == 1:  # A runner's vest.
			_rect(int(x) - 3, int(by) - 3, int(x) + 2, int(by) + 3, Color("#48A8F8"))
			_rect(int(x) - 1, int(by) - 2, int(x), int(by) + 2, WHITE)
		_rat_arms(x, by, hands, k, fat, f)
		_rat_head(kind, x + sway, hy, k))
	_rat_face(col, kind, x + sway, hy, k)
	if kind == 4 and col < 6:  # A big fork for a sceptre.
		var hx := x + float(hands[1][0])
		var top := by + float(hands[1][1])
		_layer(func() -> void:
			_rect(int(hx), int(top) - 16, int(hx) + 1, int(top) + 14, GOLD)
			_rect(int(hx) - 3, int(top) - 18, int(hx) + 4, int(top) - 16, GOLD)
			for t in [-3, 0, 3]:
				_rect(int(hx) + t, int(top) - 24, int(hx) + t + 1, int(top) - 18, GOLD))
		_ellipse(hx, top, 3.0, 3.0, PINK)
	if kind == 2 and col < 6:
		var hx := x + float(hands[1][0])
		var top := by + float(hands[1][1])
		_layer(func() -> void:
			_stroke([[hx, top + 2], [hx + 1, top - 7]], 1.6, WOOD[2])
			_ellipse(hx + 1.0, top - 9.0, 2.7, 2.5, WOOD[2]))
		_ellipse(hx + 1.0, top - 9.3, 1.5, 1.3, WOOD[1])


func _rat_hands(col: int, kind: int, by: float, hy: float, k: float, step: int) -> Array:
	match col:
		4, 5:  # Batting with both paws in turn.
			return [[(-12 if step > 0 else -9) * k, (-6 if step > 0 else 0) * k], [(9 if step > 0 else 12) * k, (0 if step > 0 else -6) * k]]
		6, 7, 8:
			return [[-12 * k, -6 * k], [12 * k, -6 * k]]
		9:
			return [[-9 * k, 0.0], [9 * k, 0.0]]
	if kind == 1:
		return [[-8, -2 + step * 2], [8, -2 - step * 2]]
	if kind == 0:
		return [[-7, 2 + step], [5, -6]]
	return [[-10 * k, (2 + step) * k], [11 * k, (-1 - step) * k]]


## Short arms with pink paws, part of the body.
func _rat_arms(x: float, by: float, hands: Array, k: float, fat: float, f: Array) -> void:
	for i in [0, 1]:
		var s := -1.0 if i == 0 else 1.0
		var hand := Vector2(x + float(hands[i][0]), by + float(hands[i][1]))
		var elbow := x + s * maxf(absf(float(hands[i][0])) - 1.0, 5.0 * k * fat)
		_stroke([[x + s * 5.0 * k * fat, by - 3.0 * k], [elbow, by - 2.0 * k], [hand.x, hand.y]], 3.8 * k, f[1] if i == 0 else f[0])
		_ellipse(hand.x, hand.y, 2.0 * k, 1.9 * k, PINK)


func _rat_head(kind: int, x: float, y: float, k: float) -> void:
	var f: Array = FURS[kind]
	for s: float in [-1.0, 1.0]:
		_ellipse(x + s * 9.0 * k, y - 5.6 * k, 5.4 * k, 5.4 * k, f[0] if s > 0.0 else f[1])
		_ellipse(x + s * 9.0 * k, y - 5.0 * k, 3.4 * k, 3.4 * k, PINK)
	_ellipse(x, y, 9.6 * k, 8.0 * k, f[0])
	_ellipse(x - 0.6, y - 0.6, 8.8 * k, 7.2 * k, f[1])
	_ellipse(x - 2.0 * k, y - 4.0 * k, 4.4 * k, 1.8 * k, f[2])
	_ellipse(x, y + 5.0 * k, 5.2 * k, 4.0 * k, f[2])


## A rat's face and what it wears on its head.
func _rat_face(col: int, kind: int, x: float, y: float, k: float) -> void:
	var f: Array = FURS[kind]
	var ink := Color("#1E1E26")
	var hurt := col in [6, 7, 8]
	var ix := roundi(x)
	var iy := roundi(y)
	var m := 1 if k < 1.2 else 2
	var tooth_y := iy + roundi(8.0 * k)
	_rect(ix - 2, tooth_y, ix + 1, tooth_y + 1 + m, ink)  # Two big front teeth.
	_rect(ix - 1 - (m - 1), tooth_y, ix - 1, tooth_y + m, WHITE)
	_rect(ix, tooth_y, ix + m - 1, tooth_y + m, Color("#E8E4DA"))
	_ellipse(x, y + 3.6 * k, 2.4 * k, 1.7 * k, Color("#E8607E"))
	_put(ix - 1, iy + roundi(3.0 * k), WHITE)
	for s in [-1, 1]:
		for w in [0, 1]:
			_stroke([[x + s * 6.0 * k, y + (5.0 + w * 2.0) * k], [x + s * 10.5 * k, y + (4.4 + w * 3.4) * k]], 0.9, f[0].darkened(0.35))
	for s: int in [-1, 1]:
		var ex := ix + s * roundi(4.4 * k) - (1 if s > 0 else 2)
		var ew := 2 if k < 1.2 else 4
		var ey := iy - roundi(1.6 * k)
		if hurt:  # Crosses for eyes.
			for d in range(ew + 1):
				_dots([[ex + d, ey - 1 + d], [ex + d, ey - 1 + ew - d]], ink)
			continue
		_slab(ex - 1, ey - 2, ex + ew + 1, ey + ew, ink)
		_rect(ex, ey - 1, ex + ew, ey + ew - 1, Color("#FFF3B8"))
		_rect(ex + (1 if s < 0 else 0), ey, ex + ew - (0 if s < 0 else 1), ey + ew - 1, ink)
		for d in range(ew + 3 if k > 1.0 else ew + 2):  # A cheeky brow, down towards the nose.
			var bx := ex - 1 + d if s < 0 else ex + ew + 1 - d
			_rect(bx, ey - 4 + d / 2, bx, ey - 3 + d / 2, f[0].darkened(0.45))
	match kind:
		1:  # A headband, its ends flying.
			_rect(ix - 7, iy - 5, ix + 6, iy - 4, RED[1])
			_rect(ix - 7, iy - 3, ix + 6, iy - 3, RED[0])
			_layer(func() -> void:
				var up := 2.0 if col % 2 == 0 else -1.0
				_stroke([[x + 7, y - 4], [x + 11, y - 6 - up], [x + 14, y - 4 - up]], 1.7, RED[1])
				_stroke([[x + 7, y - 3], [x + 10, y - 1 - up], [x + 13, y + 1 - up]], 1.7, RED[0]))
		2:
			_cooking_pot(x, y - 5.0, 0.0)
		4:
			_layer(func() -> void:
				_poly([[x - 9, y - 8], [x - 11, y - 20], [x - 5, y - 14], [x, y - 22], [x + 5, y - 14], [x + 11, y - 20], [x + 9, y - 8]], GOLD)
				_poly([[x + 4, y - 8], [x + 5, y - 14], [x + 11, y - 20], [x + 9, y - 8]], Color("#E8AC2C"))
				_rect(ix - 9, iy - 10, ix + 8, iy - 8, Color("#D8921E"))
				for p in [[-11, -20], [0, -22], [11, -20]]:
					_ellipse(x + p[0], y + p[1], 1.7, 1.7, RED[1]))
			_rect(ix - 1, iy - 13, ix, iy - 11, Color("#48A8F8"))
			_rect(ix - 6, iy - 12, ix - 5, iy - 11, RED[1])
			_rect(ix + 4, iy - 12, ix + 5, iy - 11, RED[1])


## A pot worn upside down, down to the eyes.
func _cooking_pot(x: float, y: float, turn: float) -> void:
	var steel := [Color("#56677C"), Color("#8496AC"), Color("#B8C6D6"), Color("#E6EEF6")]
	var at := func(px: float, py: float) -> Array:
		var p := Vector2(px, py).rotated(turn) * 0.82
		return [x + p.x, y + p.y]
	_layer(func() -> void:
		_stroke([at.call(-13.5, 0.0), at.call(13.5, 0.0)], 3.0, steel[0])
		_poly([at.call(-10.5, 3.0), at.call(-9.5, -9.0), at.call(-7.0, -11.0), at.call(7.0, -11.0), at.call(9.5, -9.0), at.call(10.5, 3.0)], steel[1])
		_poly([at.call(4.0, 3.0), at.call(4.0, -11.0), at.call(7.0, -11.0), at.call(9.5, -9.0), at.call(10.5, 3.0)], steel[0])
		_poly([at.call(-8.0, 0.0), at.call(-7.0, -8.0), at.call(-4.0, -8.0), at.call(-5.0, 0.0)], steel[2])
		_stroke([at.call(-10.5, 2.4), at.call(10.5, 2.4)], 2.2, steel[2]))
	var shine: Array = at.call(-6.0, -7.0)
	_put(int(shine[0]), int(shine[1]), steel[3])


func _flying_pot(col: int, _row: int) -> void:
	_cooking_pot(12.0, 12.0 if col % 2 == 1 else 13.0, TAU * float(col) / 4.0)


func _cape(x: float, by: float, y: float, k: float, step: int) -> void:
	_layer(func() -> void:
		_poly([[x - 8 * k, by - 8 * k], [x + 8 * k, by - 8 * k], [x + (14 + step) * k, y - 2 * k], [x - (14 - step) * k, y - 2 * k]], Color("#B8283E"))
		_poly([[x + 3 * k, by - 8 * k], [x + 8 * k, by - 8 * k], [x + (14 + step) * k, y - 2 * k], [x + 6 * k, y - 2 * k]], Color("#8E1C34"))
		_stroke([[x - (14 - step) * k, y - 2.6 * k], [x + (14 + step) * k, y - 2.6 * k]], 3.0 * k, WHITE))
	for i in range(6):
		_put(roundi(x + (-11.0 + i * 4.6 + step) * k), roundi(y - 2.6 * k), Color("#3A2E3A"))


## Honey on a rat: a puddle it stands in, and drops running off it. Rows 2 and 3 are for King Rat.
func _honey_on_rat(col: int, row: int) -> void:
	var k := 0.82 if row < 2 else 1.5
	if row % 2 == 0:
		var wide: float = (12.0 + [0.0, 0.8, 1.4, 0.8][col]) * k
		_layer(func() -> void:
			_ellipse(32.0, 66.0, wide, 3.6 * k, HONEY[1])
			_ellipse(32.0 - 10.0 * k, 67.0, 4.0 * k, 2.0 * k, HONEY[1])
			_ellipse(32.0 + 11.0 * k, 65.4, 3.6 * k, 1.9 * k, HONEY[1]), HONEY[0].darkened(0.4))
		_ellipse(32.0 - 8.0 * k, 65.2, 3.0 * k, 0.9, HONEY[2])
		return
	# Threads down from the ears, the arms and the chin, each at its own pace.
	for drop in [[-9.5, -21.0, 0], [9.0, -19.0, 2], [-5.0, -10.0, 1], [5.5, -9.0, 3]]:
		var step := posmod(col + int(drop[2]), 4)
		var x := roundi(32.0 + float(drop[0]) * k)
		var y := roundi(66.0 + float(drop[1]) * k)
		var long: int = roundi([2.0, 4.0, 6.0, 7.0][step] * k)
		var thick := 1 if row < 2 else 2
		_layer(func() -> void:
			_ellipse(x + 0.5 * thick, y, 1.6 * thick, 1.4 * thick, HONEY[1])
			if step < 3:
				_rect(x, y, x + thick - 1, y + long, HONEY[1])
			_ellipse(x + 0.5 * thick, y + long + (2 if step == 3 else 0), 1.3 * thick, 1.6 * thick, HONEY[1]), HONEY[0].darkened(0.4))
		_put(x, y - 1, HONEY[2])


# --- Effects --------------------------------------------------------------------------------------

func _market_fx(col: int, row: int) -> void:
	if row == 6:
		_scratch(col)
		return
	var t := float(col) / 3.0
	match row:
		0, 1, 2:
			var tones: Array = [RED, AMBER, HONEY][row]
			var inner: Color = [Color("#FFF0C8"), Color("#FFD98A"), HONEY[2]][row]
			var reach := (5.0 + 8.0 * t) * (1.2 if row == 1 else 0.9)
			var drop := 6.0 * t * t
			_layer(func() -> void:
				if col < 3:
					_ellipse(16.0, 16.0, 6.0 - 3.0 * t + (3.0 if row == 1 and col == 1 else 0.0), 5.0 - 2.4 * t + (2.0 if row == 1 and col == 1 else 0.0), tones[1])
					_ellipse(16.0, 16.0, 3.4 - 1.6 * t, 3.0 - 1.6 * t, inner)
				for i in range(8):
					var v := Vector2.from_angle(TAU * float(i) / 8.0 + 0.3)
					var far := reach * (1.0 if i % 2 == 0 else 0.7)
					var r := (2.6 if i % 2 == 0 else 1.8) * (1.0 - 0.5 * t)
					_ellipse(16.0 + v.x * far, 16.0 + v.y * far * 0.9 + drop, r, r, tones[i % 3]), tones[0].darkened(0.4))
			if row == 2 and col == 3:  # The honey stays on the ground.
				_layer(func() -> void: _ellipse(16.0, 24.0, 11.0, 4.0, HONEY[1]), HONEY[0].darkened(0.4))
				_ellipse(12.0, 23.0, 3.0, 1.0, HONEY[2])
		3:
			for i in range(6):
				var v := Vector2.from_angle(TAU * float(i) / 6.0 + 0.5) * (4.0 + 7.0 * t)
				var r := 4.6 - 3.4 * t
				_ellipse(16.0 + v.x, 18.0 + v.y * 0.7 - 3.0 * t, r, r, Color("#FFF6E4") if i % 2 == 0 else Color("#E8D4B4"))
		4:
			for i in range(8):
				var v := Vector2.from_angle(TAU * float(i) / 8.0) * (4.0 + 10.0 * t)
				var tone: Color = [GOLD, WHITE, Color("#FF9A5A")][i % 3]
				var s := 2 if col < 2 else 1
				_rect(roundi(16 + v.x) - s, roundi(16 + v.y), roundi(16 + v.x) + s, roundi(16 + v.y), tone)
				_rect(roundi(16 + v.x), roundi(16 + v.y) - s, roundi(16 + v.x), roundi(16 + v.y) + s, tone)
		5:
			_coin(16.0, 16.0, 6.0, [1.0, 0.7, 0.25, 0.7][col])


## Three claws raking down to the left: they start, are all there, and wear off from the top.
func _scratch(col: int) -> void:
	var from: float = [0.0, 0.0, 0.35, 0.7][col]
	var to: float = [0.45, 1.0, 1.0, 1.0][col]
	_layer(func() -> void:
		for i in range(3):
			var x := 14.0 + i * 6.5
			var y := 5.0 + absf(i - 1.0) * 2.0
			for n in range(19):
				var t := n / 18.0
				if t < from or t > to:
					continue
				# Thickest in the middle, bent a little.
				var wide := roundi(2.4 * sin(PI * clampf(t, 0.08, 0.92))) if col < 3 else 0
				var px := roundi(x - 9.0 * t - 2.0 * sin(PI * t))
				_rect(px, roundi(y + n), px + wide, roundi(y + n), WHITE if t > 0.25 else Color("#FFE9B0")))


# --- The green ------------------------------------------------------------------------------------

const GX := 40
const GATE_Y := 102
const GRID_Y := 128
const CELL_H := 38  # A little taller than wide, so a cat doesn't hide what the one behind it is doing.
const BOX_Y := 318
const TRAY_Y := 346


func _arena(col: int, _row: int) -> void:
	var field := col == 0
	# An autumn afternoon.
	var sky := [Color("#6FC0EE"), Color("#8CD0F2"), Color("#AEDFF4"), Color("#D2ECEE"), Color("#F6EFD2"), Color("#FFE2AE")]
	for y in range(100):
		var b := clampi(y / 17, 0, 5)
		_rect(0, y, 239, y, sky[b])
		if y % 17 >= 15 and b < 5:
			for x in range(y % 2, 240, 2):
				_put(x, y, sky[b + 1])
	for p in [[58, 18, 1.0], [150, 10, 1.2], [205, 28, 0.8], [104, 36, 0.7]]:
		for e in [[-9, 1, 8, 4], [0, -2, 9, 6], [9, 1, 7, 4]]:
			_ellipse(p[0] + e[0] * p[2], p[1] + e[1], e[2] * p[2], e[3] * p[2], WHITE)
		_rect(int(p[0] - 14 * p[2]), int(p[1]) + 4, int(p[0] + 14 * p[2]), int(p[1]) + 6, sky[clampi(int(p[1] + 5) / 17, 0, 5)])
	# Hills, then a row of maples and the market's roofs.
	for x in range(240):
		_rect(x, 56 + roundi(5.0 * sin(x * 0.03 + 0.6)), x, 102, Color("#D9A24A"))
		_rect(x, 65 + roundi(4.0 * sin(x * 0.045 + 2.6)), x, 102, Color("#C0843A"))
	for p in [[12, 62, 17, 0], [44, 68, 13, 1], [196, 68, 14, 2], [228, 62, 18, 0], [80, 72, 10, 2], [160, 72, 11, 1]]:
		_maple(p[0], p[1], p[2], p[3])
	_tent(104, 88, 36, 30, RED[1], Color("#FFF3DC"))
	_tent(58, 90, 28, 22, Color("#F0A020"), Color("#FFF3DC"))
	_tent(158, 90, 28, 22, Color("#6CB044"), Color("#FFF3DC"))
	# The lawn.
	var lawn := [Color("#A3C04E"), Color("#93B244")]
	_rect(0, 90, 239, 399, Color("#86A33E"))
	for r in range(-1, 5 if field else -1):
		for c in range(5):
			var tone: Color = lawn[posmod(r + c, 2)]
			if r < 0:
				tone = Color("#C9A768") if c % 2 == 0 else Color("#BF9C5E")
			_rect(GX + c * 32, maxi(GRID_Y + r * CELL_H, GATE_Y), GX + c * 32 + 31, GRID_Y + r * CELL_H + CELL_H - 1, tone)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in range(190):  # Tufts of grass.
		var x := rng.randi_range(1, 236)
		var y := rng.randi_range(GRID_Y + 2, BOX_Y - 4)
		var under := _at(x, y)
		_dots([[x, y], [x + 1, y + 1], [x + 2, y]], under.darkened(0.1) if i % 3 else under.lightened(0.16))
	for i in range(60 if field else 0):  # Trodden earth where the rats come in.
		var x := rng.randi_range(GX, 198)
		var y := rng.randi_range(GATE_Y + 6, GRID_Y - 2)
		_rect(x, y, x + 1, y, Color("#A88448"))
	for c in range(160 if field else 0):  # The grass starts ragged.
		_rect(GX + c, GRID_Y - [0, 1, 2, 1, 0, 3, 1][(c * 5 + c / 7) % 7], GX + c, GRID_Y, lawn[posmod(c / 32, 2)])
	for i in range(34):  # Fallen leaves, more of them at the sides.
		var x := rng.randi_range(2, 235)
		if i % 3 and field:
			x = rng.randi_range(2, 36) if i % 2 else rng.randi_range(203, 235)
		_fallen_leaf(x, rng.randi_range(GRID_Y, BOX_Y - 6), i)
	_sides(field)
	_fence(field)
	_box_row(field)
	_tray()


func _maple(x: int, y: int, r: int, i: int) -> void:
	var tones: Array = [[Color("#A8322A"), Color("#D9432A"), Color("#F47A3C")], [Color("#C4541A"), Color("#F0852A"), Color("#FFB850")], [Color("#C98420"), Color("#F5B52E"), Color("#FFE07A")]][i]
	_layer(func() -> void: _stroke([[x, y + r + 12], [x - 1, y + r - 2]], r * 0.32, WOOD[0]))
	_layer(func() -> void:
		var clumps := [[-0.7, 0.35, 0.5], [0.7, 0.35, 0.5], [0, 0.4, 0.55], [-0.5, -0.2, 0.5], [0.5, -0.2, 0.5], [0, -0.55, 0.5]]
		for c in clumps:
			_ellipse(x + c[0] * r, y + c[1] * r, c[2] * r, c[2] * r * 0.9, tones[0])
		for c in clumps:
			_ellipse(x + c[0] * r - 1.0, y + c[1] * r - 1.6, c[2] * r * 0.8, c[2] * r * 0.66, tones[1])
		for c in clumps:
			_ellipse(x + c[0] * r - 2.0, y + c[1] * r - 3.0, c[2] * r * 0.4, c[2] * r * 0.3, tones[2]), tones[0].darkened(0.4))


func _fallen_leaf(x: int, y: int, i: int) -> void:
	var tone: Color = [Color("#E0502C"), Color("#F39A2E"), Color("#FFD04A"), Color("#B8382C")][i % 4]
	_dots([[x + 1, y], [x, y + 1], [x + 1, y + 1], [x + 2, y + 1], [x + 1, y + 2]], tone)
	_put(x + 3, y + 2 if i % 2 else y, tone.darkened(0.3))


## Hay, pumpkins and flowers along both edges, a phone shows only ten pixels of them.
func _sides(field: bool) -> void:
	for side in [0, 1]:
		var at := func(px: float) -> float: return px if side == 0 else 239.0 - px
		if field:
			_rect(0 if side == 0 else 202, GRID_Y - 2, 37 if side == 0 else 239, GRID_Y - 1, Color("#7A9638"))
		for i in range(5):
			var y := GRID_Y + 26 + i * CELL_H
			match (i + side * 2) % 4:
				0:
					_gourd(at.call(33.0), y, 7.0, AMBER)
					_gourd(at.call(21.0), y + 3.0, 6.0, CREAM)
				1:
					_layer(func() -> void:
						for k in range(5):
							var v := Vector2.from_angle(TAU * k / 5.0) * 2.8
							_ellipse(at.call(33.0) + v.x, y - 4 + v.y, 2.2, 2.2, Color("#FFB52E")))
					_ellipse(at.call(33.0), y - 4.0, 1.8, 1.8, WOOD[0])
					_rect(int(at.call(33.0)), y, int(at.call(33.0)), y + 6, LEAF[0])
				2:
					var x0 := 12 if side == 0 else 201
					_layer(func() -> void:
						_slab(x0, y - 7, x0 + 26, y + 6, HONEY[1])
						_rect(x0 + 1, y + 2, x0 + 25, y + 6, HONEY[0]))
					for k in range(6):
						_rect(x0 + 2 + k * 4, y - 5 + k % 2, x0 + 4 + k * 4, y - 5 + k % 2, HONEY[2])
					_rect(x0 + 8, y - 7, x0 + 9, y + 6, RED[0])
					_rect(x0 + 18, y - 7, x0 + 19, y + 6, RED[0])
				3:
					_ball(at.call(34.0), y + 1.0, 4.6, RED, true)
					_ball(at.call(26.0), y + 3.0, 4.6, RED, true)


## The market's fence. The rats have gnawed a hole in it at the top of every column.
func _fence(gnawed: bool) -> void:
	for x in range(0, 240, 8):
		var column := posmod(x - GX, 32)
		var hole := gnawed and x >= GX and x < GX + 160 and column in [8, 16]
		var h := GATE_Y - 20 + (2 if (x / 8) % 2 == 0 else 0)
		_layer(func() -> void:
			_rect(x, h, x + 6, GATE_Y + 5 if not hole else GATE_Y - 15, WOOD[2])
			_poly([[x, h], [x + 3.5, h - 4], [x + 7, h]], WOOD[2])
			_rect(x + 5, h, x + 6, GATE_Y + 5 if not hole else GATE_Y - 15, WOOD[1])
			_rect(x, h, x, GATE_Y + 5 if not hole else GATE_Y - 15, WOOD[3])
			if hole:  # Gnawed edges.
				_rect(x + 1, GATE_Y - 14, x + 2, GATE_Y - 13, WOOD[1])
				_rect(x + 4, GATE_Y - 14, x + 5, GATE_Y - 12, WOOD[1]))
	for c in range(5 if gnawed else 0):
		var x := GX + c * 32
		_layer(func() -> void:  # The dark behind the hole.
			_ellipse(x + 15.5, GATE_Y + 3.0, 8.6, 14.0, Color("#3A2430"))
			_ellipse(x + 15.5, GATE_Y + 5.0, 6.6, 12.0, Color("#241520")))
		_rect(x + 6, GATE_Y + 6, x + 25, GATE_Y + 18, Color("#C9A768") if c % 2 == 0 else Color("#BF9C5E"))
	_rect(0, GATE_Y + 6, 239, GATE_Y + 7, Color(0.2, 0.12, 0.1, 0.3))
	# Bunting along the top.
	for x in range(0, 240):
		var sag := roundi(3.0 * sin(PI * float(posmod(x, 40)) / 40.0))
		_put(x, GATE_Y - 26 + sag, WOOD[0])
		if x % 10 == 5:
			var tone: Color = [RED[1], GOLD, LEAF[1], Color("#48A8F8")][(x / 10) % 4]
			for k in range(5):
				_rect(x - 2 + k / 2, GATE_Y - 25 + sag + k, x + 2 - k / 2, GATE_Y - 25 + sag + k, tone)


## The grass the fruit boxes stand on, and their shadows.
func _box_row(boxes: bool) -> void:
	_rect(0, BOX_Y, 239, TRAY_Y, Color("#86A33E"))
	for c in range(5 if boxes else 0):
		_rect(GX + c * 32 + 1, BOX_Y + 24, GX + c * 32 + 31, BOX_Y + 25, Color("#6C8632"))


## A wooden box full of straw. The fruits go behind the front, so they sit in it.
func _crate(col: int, _row: int) -> void:
	if col == 0:
		_layer(func() -> void:
			_rect(2, 7, 29, 20, WOOD[1])
			_rect(2, 7, 29, 8, WOOD[3]))
		_rect(3, 9, 28, 20, WOOD[0])
		for x in range(3, 29):  # Straw, up to a ragged line.
			var top: int = 11 + [1, 0, 1, 2, 0, 1, 0][(x * 3) % 7]
			_rect(x, top, x, 20, STRAW[1] if x % 3 else STRAW[0])
			_put(x, top, STRAW[2])
		return
	_layer(func() -> void: _rect(2, 14, 29, 23, WOOD[2]))
	for y in [14, 19]:  # Two boards.
		_rect(2, y, 29, y, WOOD[3])
		_rect(2, y + 4, 29, y + 4, WOOD[1])
	_rect(2, 18, 29, 18, WOOD[0])
	for x in [2, 26]:  # The corner posts, with nails.
		_rect(x, 13, x + 3, 23, WOOD[3])
		_rect(x + 3, 14, x + 3, 23, WOOD[1])
		_dots([[x + 1, 16], [x + 1, 21]], WOOD[0])
	for p in [[9, 16], [20, 21], [10, 22]]:
		_rect(p[0], p[1], p[0] + 2, p[1], WOOD[1])
	for x in [8, 13, 22]:  # Straw over the edge.
		_rect(x, 13, x + 1, 14, STRAW[2])
	# A label with a paw.
	_rect(11, 15, 20, 22, CREAM[1])
	_rect(11, 22, 20, 22, CREAM[0])
	_rect(14, 19, 17, 20, RED[1])
	_rect(15, 18, 16, 18, RED[1])
	_dots([[13, 18], [14, 16], [17, 16], [18, 18]], RED[1])


func _tray() -> void:
	_rect(0, TRAY_Y, 239, 399, WOOD[1])
	for y in range(TRAY_Y, 400):
		if (y - TRAY_Y) % 14 == 13:
			_rect(0, y, 239, y, WOOD[0])
		elif (y - TRAY_Y) % 14 == 0:
			_rect(0, y, 239, y, WOOD[2])
	for p in [[20, 354], [70, 367], [130, 381], [190, 356], [220, 390], [48, 392], [160, 366]]:
		_rect(p[0], p[1], p[0] + 11, p[1], Color("#8A5630"))
	_rect(0, TRAY_Y, 239, TRAY_Y + 2, WOOD[3])
	_rect(0, TRAY_Y + 3, 239, TRAY_Y + 3, WOOD[0])
	_rect(0, TRAY_Y - 1, 239, TRAY_Y - 1, LINE)


func _fruit(col: int, _row: int) -> void:
	match col:
		0:
			_ball(8.0, 9.0, 5.6, RED, true)
		1:
			_gourd(8.0, 9.0, 7.4, AMBER)
		2:
			_layer(func() -> void:
				for p in [[4, 5], [8, 5], [12, 5], [6, 8], [10, 8], [8, 11]]:
					_ellipse(p[0], p[1], 2.6, 2.5, Color("#8A4CC8"))
					_put(p[0] - 1, p[1] - 1, Color("#D0A4FF"))
				_rect(8, 1, 8, 3, LEAF[0]))
		3:
			_layer(func() -> void:
				_ellipse(8.0, 10.0, 5.0, 4.4, Color("#B4D040"))
				_ellipse(8.0, 6.0, 3.0, 4.0, Color("#B4D040"))
				_ellipse(6.4, 9.0, 1.6, 2.0, Color("#E4F08A"))
				_rect(8, 0, 8, 2, WOOD[0]))
		4:
			_ball(8.0, 9.0, 5.6, [Color("#D0701A"), Color("#FF9E2C"), Color("#FFD084")], true)
		5:
			_layer(func() -> void:
				_poly([[2.5, 5], [13.5, 5], [12, 10], [8, 14.5], [4, 10]], RED[1])
				_rect(4, 3, 11, 4, LEAF[1])
				_rect(7, 1, 8, 3, LEAF[0]))
			_dots([[5, 7], [9, 7], [7, 9], [10, 9], [8, 12]], HONEY[2])
		6:
			_layer(func() -> void:
				_stroke([[5, 9], [9, 2]], 1.0, LEAF[0])
				_stroke([[11, 10], [9, 2]], 1.0, LEAF[0])
				_ellipse(5.0, 10.5, 3.2, 3.0, RED[0])
				_ellipse(11.5, 11.0, 3.2, 3.0, RED[1]))
			_dots([[4, 9], [10, 10]], WHITE)
		7:
			_ball(8.0, 9.0, 5.8, [Color("#E0705E"), Color("#FFAE8C"), Color("#FFDCC0")], true)
		8:
			_layer(func() -> void:
				_ellipse(8.0, 8.6, 6.4, 5.6, Color("#3F9A44"))
				for x in [4, 8, 12]:
					_rect(x, 4, x, 13, Color("#2A6E34")))
			_rect(5, 5, 6, 6, Color("#A4F09A"))
		9:
			_layer(func() -> void:
				_ellipse(8.0, 10.0, 4.6, 5.0, HONEY[1])
				_poly([[4, 5], [5, 0], [7, 3], [8, -1], [9, 3], [11, 0], [12, 5]], LEAF[1]))
			_dots([[6, 8], [8, 10], [10, 8], [6, 12], [10, 12]], HONEY[0])


func _card(col: int, _row: int) -> void:
	var tones: Array = [
		[Color("#FFF3DC"), Color("#E8CFA4"), LINE],
		[Color("#FFFBEA"), Color("#FFD873"), Color("#E8532E")],
		[Color("#C8B8A4"), Color("#A8947C"), LINE],
	][col]
	_slab(0, 0, 27, 45, tones[2])
	_slab(1, 1, 26, 44, tones[1])
	_slab(1, 1, 26, 42, tones[0])
	_rect(3, 31, 24, 41, Color("#8A5630") if col < 2 else Color("#7A6654"))
	_rect(3, 31, 24, 31, WOOD[0])


func _mark(col: int, _row: int) -> void:
	var tone: Color = [WHITE, GOLD, Color("#F2545B")][col]
	_rect(4, 4, 35, 35, Color(tone, 0.3))
	for s in [4, 35]:
		_rect(4, s, 35, s, tone)
		_rect(s, 4, s, 35, tone)
	if col == 1:
		for s in [3, 36]:
			_rect(4, s, 35, s, Color("#E8921E"))
			_rect(s, 4, s, 35, Color("#E8921E"))


## Each game in one small picture.
func _menu_picture(_col: int, row: int) -> void:
	if row == 0:
		_guard_picture()
	elif row == 1:
		_whack_picture()
	else:
		_sip_picture()
	for c in [[0, 0], [139, 0], [0, 55], [139, 55]]:  # Rounded corners, so it sits on its card.
		var sx := 1 if int(c[0]) == 0 else -1
		var sy := 1 if int(c[1]) == 0 else -1
		for p in [[0, 0], [1, 0], [2, 0], [0, 1], [0, 2], [1, 1]]:
			_put(int(c[0]) + int(p[0]) * sx, int(c[1]) + int(p[1]) * sy, CLEAR)


## Three burrows: the King about to be hit by an apple, a runner and a friendly cat.
func _whack_picture() -> void:
	_blit("burrow_field.png", Rect2i(50, 87, 140, 26), Vector2i.ZERO)
	_blit("burrow_field.png", Rect2i(50, 332, 140, 30), Vector2i(0, 26))
	for i in range(3):
		var x: int = [-6, 42, 90][i]
		_blit("burrow.png", Rect2i(0, 0, 56, 36), Vector2i(x, 27))
		match i:
			0:
				_blit("rats.png", Rect2i(160, 48, 40, 41), Vector2i(x + 8, 6))
			1:
				_blit("king.png", Rect2i(256, 0, 64, 50), Vector2i(x - 4, -3))
			2:
				_blit("burrow_cats.png", Rect2i(0, 0, 48, 46), Vector2i(x + 4, 2))
		_blit("burrow.png", Rect2i(56, 0, 56, 36), Vector2i(x, 27))
	_blit("fruits.png", Rect2i(0, 0, 16, 16), Vector2i(36, 12))


## Drinks on the table, and a happy cat with one in its paw next to one that waits.
func _sip_picture() -> void:
	_blit("burrow_field.png", Rect2i(50, 87, 140, 30), Vector2i.ZERO)
	_blit("sip_table.png", Rect2i(20, 4, 140, 26), Vector2i(0, 30))
	_blit("sip_cats.png", Rect2i(40, 0, 40, 28), Vector2i(20, 6))
	_blit("sip_small.png", Rect2i(4 * 24, 0, 24, 26), Vector2i(41, -1))
	_blit("sip_cats.png", Rect2i(0, 64, 40, 28), Vector2i(84, 6))
	_blit("sip_orders.png", Rect2i(2 * 40, 0, 40, 46), Vector2i(-4, 9))
	_blit("sip_orders.png", Rect2i(6 * 40, 0, 40, 46), Vector2i(50, 9))
	_blit("sip_orders.png", Rect2i(3 * 40, 0, 40, 46), Vector2i(103, 9))


## A cat, hay in the way, and two rats after the fruit.
func _guard_picture() -> void:
	_blit("arena.png", Rect2i(50, 82, 140, 56), Vector2i.ZERO)
	_rect(0, 40, 139, 55, Color("#93B244"))
	for x in range(0, 140, 32):
		_rect(x, 40, x + 15, 55, Color("#A3C04E"))
	_blit("rats.png", Rect2i(40, 48, 40, 48), Vector2i(38, 1))
	_blit("king.png", Rect2i(64, 0, 64, 72), Vector2i(72, 0))
	_blit("rats.png", Rect2i(0, 0, 40, 48), Vector2i(112, 4))
	_blit("guards.png", Rect2i(144, 0, 48, 56), Vector2i(-8, 1))
	_blit("shots.png", Rect2i(20, 0, 20, 20), Vector2i(30, 2))
	_blit("fruits.png", Rect2i(0, 0, 16, 16), Vector2i(32, 40))
	_blit("fruits.png", Rect2i(16, 0, 16, 16), Vector2i(60, 40))
