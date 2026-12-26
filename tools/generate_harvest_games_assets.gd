extends "res://tools/generate_festival_games_assets.gd"

## Generates the pixel art of the Cat Harvest Market's mini-games. Run from the project folder:
##   godot --headless --path . --script res://tools/generate_harvest_games_assets.gd
## Files are drawn only when missing, so hand touch-ups stay. To draw some again:
##   ... -- --only=guards.png,rats.png
## Output, in assets/harvest/ (shown at 4x). Backgrounds are 240 wide: a phone shows the middle 180.
##
## Protect the Fruit
##   guards.png     48x56 frames, 7 columns x 18 rows: the six cats of GUARDS, each at level 1, 2 and 3.
##                  Feet at (24, 52). 0-1 standing, 2 about to act, 3 acting, 4 bothered by a rat,
##                  5-6 running home. The Pie Cat's 0-3 are its pie: whole, bitten, half, crumbs.
##   shots.png      20x20, 4 columns (turning) x 9 rows: apple, pumpkin and honey, each at level 1 to 3.
##   rats.png       40x48 frames, 10 columns x 4 rows: Street, Runner and Pot Rat, and Pot Rat without
##                  its pot. Feet at (20, 44). 0-3 walking, 4-5 bothering a cat, 6 hit, 7-8 running
##                  off, seen from behind, 9 making off with a fruit, which goes at (20, 8).
##   king.png       64x72, the same 10 columns. Feet at (32, 66), its fruit at (32, 8).
##   pot.png        24x20, 4 columns: the pot flying off.
##   market_fx.png  32x32, 4 columns x 6 rows: apple, pumpkin and honey bursting, a puff of dust, the
##                  stars of a merge, and a gold coin turning.
##   arena.png      240x400: the market green. The gate row starts at (40, 102), the 5x5 cells of 32x38 at
##                  (40, 128), the fruit table at y 318 and the tray at y 346.
##   fruits.png     16x16, ten fruits, for the table.
##   card.png       28x46, 3 columns: a cat in the tray, picked, too expensive.
##   faces.png      26x24, the six cats' faces for the tray, each with a sign of what it does.
##   marks.png      40x40, 3 columns: a free cell, a cell to merge in, a cell that can't be used.

const HARVEST := "res://assets/harvest/"
## The six cats: whose fur they have, and what they do.
const GUARDS: Array[String] = ["apple", "pumpkin", "honey", "pie", "drum", "fish"]
const SIAMESE := {"fur": "#F3E2C6", "shade": "#DCC29C", "light": "#FFF4E0", "mark": "#6B4636", "belly": "#FFF4E0", "wear": "#3FA2F8", "wear_d": "#2464BC", "eyes": "#5CB2F0", "eyes_d": "#2C74B8", "style": "siamese", "outfit": "collar"}
const RED := [Color("#A82028"), Color("#E63B3B"), Color("#FF8478")]
const AMBER := [Color("#C4541A"), Color("#F58A24"), Color("#FFC05A")]
const HONEY := [Color("#C47A10"), Color("#FFB820"), Color("#FFE68A")]
const CREAM := [Color("#C8B89A"), Color("#FFF3DC"), WHITE]
const LEAF := [Color("#3F7A34"), Color("#6CB044"), Color("#A8DC68")]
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


func _draw_all() -> void:
	_dir = HARVEST
	_save("guards.png", _sheet.bind(48, 56, 7, 18, _guard))
	_save("shots.png", _sheet.bind(20, 20, 4, 9, _shot))
	_save("rats.png", _sheet.bind(40, 48, 10, 4, _rat))
	_save("king.png", _sheet.bind(64, 72, 10, 1, _king))
	_save("pot.png", _sheet.bind(24, 20, 4, 1, _flying_pot))
	_save("market_fx.png", _sheet.bind(32, 32, 4, 6, _market_fx))
	_save("arena.png", _sheet.bind(240, 400, 1, 1, _arena))
	_save("fruits.png", _sheet.bind(16, 16, 10, 1, _fruit))
	_save("card.png", _sheet.bind(28, 46, 3, 1, _card))
	_save("faces.png", _sheet.bind(26, 24, 6, 1, _tray_face))
	_save("marks.png", _sheet.bind(40, 40, 3, 1, _mark))


# --- The cats -------------------------------------------------------------------------------------

func _coat(kind: int) -> Dictionary:
	return SIAMESE if kind == 5 else CATS[[0, 1, 2, 4, 3][kind]]


func _guard(col: int, row: int) -> void:
	var kind := row / 3
	var level := row % 3
	var c := _coat(kind)
	if col >= 5:
		_run_home(c, kind, level, col - 5)
		return
	var bob := 1 if col == 1 else 0
	match GUARDS[kind]:
		"apple":
			_apple_cat(c, level, col, bob)
		"pumpkin":
			_pumpkin_cat(c, level, col, bob)
		"honey":
			_honey_cat(c, level, col, bob)
		"pie":
			_pie_cat(c, level, col)
		"drum":
			_drum_cat(c, level, col, bob)
		"fish":
			_fish_cat(c, level, col, bob)


## Two feet, a body and a tail. `wide` is half the body's width.
func _trunk(c: Dictionary, y: int, back: bool, wide := 8.0, tail := 1.0, feet := [0, 0]) -> void:
	var fur := Color(c["fur"])
	var shade := Color(c["shade"])
	var tip := Color(c["mark"]) if c["style"] != "plain" else shade
	var tail_of := func() -> void:
		_stroke([[24 + tail * (wide - 2.0), y - 4], [24 + tail * (wide + 5.0), y - 4], [24 + tail * (wide + 7.0), y - 9], [24 + tail * (wide + 5.0), y - 13]], 3.2, fur)
		_stroke([[24 + tail * (wide + 6.4), y - 11], [24 + tail * (wide + 5.0), y - 13]], 3.2, tip)
	if not back:
		_layer(tail_of)
	for s in [-1, 1]:
		var lift := int(feet[0 if s < 0 else 1])
		_layer(func() -> void: _ellipse(24.0 + s * (wide - 3.5), float(y) - 1.4 - lift, 3.8, 2.4, Color(c["belly"]) if c["style"] != "siamese" else Color(c["mark"])))
	_layer(func() -> void:
		_ellipse(24.0, y - 9.0, wide, 8.4, shade)
		_ellipse(23.5, y - 9.4, wide - 0.8, 7.8, fur)
		if not back:
			_ellipse(24.0, y - 8.0, wide * 0.58, 6.0, Color(c["belly"]))
		if c["style"] == "calico":
			_ellipse(24.0 + wide * 0.6, y - 8.0, 2.6, 3.4, Color(c["mark"])))
	if back:
		_layer(tail_of)


## The head, 26x20, its middle at (24, y).
func _small_head(c: Dictionary, y: int, mood: int, back: bool) -> void:
	var fur := Color(c["fur"])
	var shade := Color(c["shade"])
	var mark := Color(c["mark"])
	var style := String(c["style"])
	_layer(func() -> void:
		var flat := mood in [SHOCK, SAD, ANGRY]
		for s: float in [-1.0, 1.0]:
			var ear := [[-12, -1], [-11.5, -11], [-10, -12.5], [-8.5, -12], [-2, -7]]
			var inner := [[-10, -5], [-9.8, -10], [-5, -7]]
			if flat:
				ear = [[-11, 1], [-14.5, -6], [-14, -8], [-12, -8.4], [-3, -7]]
				inner = [[-10.5, -2.5], [-12.8, -6.4], [-6, -6]]
			var paint := mark if style == "siamese" else (fur if s < 0.0 else shade)
			if style == "calico":
				paint = mark if (s < 0.0) != back else PATCH
			_poly(ear.map(func(p: Array) -> Array: return [24.0 - s * float(p[0]), y + float(p[1])]), paint)
			if not back:
				_poly(inner.map(func(p: Array) -> Array: return [24.0 - s * float(p[0]), y + float(p[1])]), PINK)
		_ellipse(24.0, y, 12.6, 9.2, shade)
		_ellipse(23.6, y - 0.6, 12.0, 8.4, fur)
		_ellipse(20.5, y - 5.0, 6.0, 2.2, Color(c["light"]))
		if style == "tabby":
			_rect(23, y - 8, 24, y - (1 if back else 5), mark)
			_rect(19, y - 8, 20, y - (3 if back else 6), mark)
			_rect(27, y - 8, 28, y - (3 if back else 6), mark)
			_rect(12, y + 1, 14, y + 1, mark)
			_rect(33, y + 1, 35, y + 1, mark)
		elif style == "calico":
			var ox := 32.0 if back else 15.0
			var px := 14.0 if back else 33.0
			for yy in range(y - 10, y + 2):
				for xx in range(10, 38):
					if _at(xx, yy).a < 0.5:
						continue
					if Vector2(xx - ox, (yy - y + 7) * 1.1).length() < 6.6:
						_put(xx, yy, mark)
					elif Vector2(xx - px, yy - y + 8).length() < 6.0:
						_put(xx, yy, PATCH)
		elif style == "siamese" and not back:
			_ellipse(24.0, y + 2.5, 8.6, 5.6, Color("#B08A68"))
			_ellipse(24.0, y + 3.5, 6.0, 4.6, mark)
		if not back and style != "siamese":
			_ellipse(24.0, y + 4.4, 5.4, 3.2, Color(c["belly"])))
	if not back:
		_small_face(c, y, mood)


func _small_face(c: Dictionary, y: int, mood: int) -> void:
	var ink := Color("#1E1E26")
	var lid := ink if Color(c["fur"]).get_luminance() > 0.35 else Color("#F5F1E8")
	for ex: int in [16, 28]:
		match mood:
			BLINK:
				_rect(ex, y + 1, ex + 3, y + 1, lid)
			JOY, SING:
				_dots([[ex, y + 1], [ex + 1, y], [ex + 2, y], [ex + 3, y + 1]], lid)
				_dots([[ex, y], [ex + 3, y], [ex + 1, y - 1], [ex + 2, y - 1]], lid)
			SHOCK:
				_slab(ex - 1, y - 3, ex + 4, y + 3, ink)
				_slab(ex, y - 2, ex + 3, y + 2, WHITE)
				_rect(ex + 1, y, ex + 2, y, ink)
			_:
				_slab(ex, y - 2, ex + 3, y + 3, ink)
				_rect(ex + 1, y + 1, ex + 2, y + 2, Color(c["eyes"]))
				_put(ex + 1, y - 1, WHITE)
				if mood == SAD:
					_rect(ex + 1, y + 4, ex + 1, y + 6, Color("#8CD8FF"))
	_rect(13, y + 3, 14, y + 4, CHEEK)
	_rect(33, y + 3, 34, y + 4, CHEEK)
	_rect(23, y + 2, 24, y + 2, Color("#F27A94"))
	var line := ink if c["style"] != "siamese" else Color("#F6D8C0")
	match mood:
		JOY, SING:
			_rect(22, y + 4, 25, y + 4, ink)
			_rect(22, y + 5, 25, y + 6, Color("#FF7F98"))
		SHOCK, SAD:
			_slab(22, y + 4, 25, y + 7, ink)
		_:
			_dots([[21, y + 4], [22, y + 5], [23, y + 4], [24, y + 4], [25, y + 5], [26, y + 4]], line)


## What shows a cat's level: a wreath of autumn leaves at level 2, a golden crown at level 3.
func _rank(level: int, y: int) -> void:
	if level == 1:
		_layer(func() -> void:
			for i in range(9):
				var a := PI * (1.0 + float(i) / 8.0)
				_ellipse(24.0 + cos(a) * 10.4, y + 1.0 + sin(a) * 8.6, 2.0, 1.7, [Color("#E8532E"), Color("#FFB52E"), LEAF[1]][i % 3]))
	elif level == 2:
		_layer(func() -> void:
			_poly([[18, y - 6], [17, y - 13], [20.5, y - 10], [24, y - 15], [27.5, y - 10], [31, y - 13], [30, y - 6]], GOLD)
			_rect(18, y - 7, 29, y - 6, Color("#D8921E")))
		_dots([[18, y - 10], [23, y - 11], [23, y - 12]], GLOW)
		_rect(23, y - 9, 24, y - 8, Color("#F2545B"))


func _limb(c: Dictionary, points: Array) -> void:
	_layer(func() -> void:
		_stroke(points, 3.8, Color(c["fur"]) if float(points[0][0]) < 24.0 else Color(c["shade"]))
		_ellipse(points[-1][0], points[-1][1], 2.6, 2.5, Color(c["mark"]) if c["style"] == "siamese" else (Color(c["belly"]) if c["style"] != "plain" else Color(c["fur"]))))


func _apple_cat(c: Dictionary, level: int, col: int, bob: int) -> void:
	var fy := 52
	var hy := 28 + bob + (2 if col == 2 else 0) - (2 if col == 3 else 0)
	if col == 4:
		hy += 2
	_trunk(c, fy, true, 8.0, -1.0)
	if col != 2:
		_limb(c, [[31, fy - 13], [34, fy - 6]] if col != 3 else [[30, hy + 8], [37, hy + 2], [36, hy - 9]])
	_limb(c, [[17, fy - 13], [14, fy - 6]] if col != 2 else [[17, fy - 13], [11, fy - 17], [10, fy - 22]])
	_small_head(c, hy, ANGRY if col >= 2 else CALM, true)
	_rank(level, hy)
	# The basket on its back, full of apples.
	var by := hy + 9
	var tones: Array = [RED, LEAF, HONEY][level]
	_layer(func() -> void:
		for p in [[19, by], [28, by], [24, by - 1]]:
			_ellipse(p[0], p[1], 3.2, 3.0, tones[1])
			_ellipse(p[0] - 0.8, p[1] - 0.8, 1.2, 1.0, tones[2]))
	_layer(func() -> void: _poly([[15, by + 2], [33, by + 2], [31, by + 13], [17, by + 13]], WOOD[2]))
	for y in range(by + 3, by + 13):
		for x in range(16, 32):
			if _at(x, y).is_equal_approx(WOOD[2]) and (x / 2 + (y - by) / 2) % 2 == 0:
				_put(x, y, WOOD[1])
	_rect(15, by + 2, 32, by + 3, WOOD[3])
	if col == 2:
		_limb(c, [[31, hy + 9], [38, hy + 9], [38, hy + 1]])
		_ball(38, hy - 4, 4.4, tones, true)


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


func _pumpkin_cat(c: Dictionary, level: int, col: int, bob: int) -> void:
	var fy := 52
	var hy := 32 + bob + (3 if col == 2 else 0) - (2 if col == 3 else 0)
	_trunk(c, fy, true, 8.0, 1.0)
	_small_head(c, hy, ANGRY if col == 4 else CALM, true)
	_rank(level, hy)
	# A little orange cape.
	_layer(func() -> void: _poly([[17, hy + 8], [31, hy + 8], [34, fy - 3], [29, fy - 5], [24, fy - 2], [19, fy - 5], [14, fy - 3]], AMBER[1]))
	_rect(17, hy + 9, 30, hy + 9, AMBER[2])
	_rect(23, hy + 11, 23, fy - 5, AMBER[0])
	if col == 3:
		_limb(c, [[15, hy + 9], [11, hy - 2], [13, hy - 11]])
		_limb(c, [[33, hy + 9], [37, hy - 2], [35, hy - 11]])
		return
	_limb(c, [[15, hy + 9], [9, hy], [14, hy - 8]])
	_limb(c, [[33, hy + 9], [39, hy], [34, hy - 8]])
	_gourd(24.0, hy - 12.0, 9.6, _pumpkin_tones(level))


func _honey_cat(c: Dictionary, level: int, col: int, bob: int) -> void:
	var fy := 52
	var hy := 28 + bob + (2 if col == 2 else 0) - (2 if col == 3 else 0)
	_trunk(c, fy, true, 8.4, -1.0)
	# A bee's striped jumper and wings.
	for y in range(hy + 7, fy - 1):
		for x in range(14, 34):
			var p := _at(x, y)
			if p.is_equal_approx(Color(c["fur"])) or p.is_equal_approx(Color(c["shade"])):
				if y < fy - 3:
					_put(x, y, Color("#3A2E3A") if ((y - hy) / 3) % 2 == 1 else (HONEY[1] if x < 30 else HONEY[0]))
	for s: float in [-1.0, 1.0]:  # Its feelers.
		_stroke([[24 + s * 3.0, hy - 7], [24 + s * 5.0, hy - 14]], 1.2, LINE)
		_ellipse(24.0 + s * 5.0, hy - 15.0, 1.8, 1.8, Color("#3A2E3A"))
	if col != 2 and col != 3:
		_limb(c, [[31, fy - 13], [35, fy - 17], [38, fy - 20]])
	_small_head(c, hy, ANGRY if col >= 2 else CALM, true)
	_rank(level, hy)
	var flap := 2.0 if col % 2 == 1 else 0.0
	for s: float in [-1.0, 1.0]:
		_layer(func() -> void: _ellipse(24.0 + s * 5.4, hy + 11.0 - flap * 0.5, 4.6, 3.6 + flap * 0.4, Color("#E6F6FF")), Color("#7FA6BE"))
	var hand := Vector2(38, fy - 20) if col != 3 else Vector2(35, hy - 11)
	if col == 2:
		hand = Vector2(39, hy + 6)
	if col == 2 or col == 3:
		_limb(c, [[31, hy + 9], [37, hy + 5 if col == 2 else hy], [hand.x, hand.y]])
	# The dipper, with honey on it until it's thrown.
	_layer(func() -> void:
		_stroke([[hand.x, hand.y + 3], [hand.x, hand.y - 5]], 1.6, WOOD[2])
		_ellipse(hand.x, hand.y - 8.0, 3.0, 3.6, WOOD[2]))
	for k in [-10, -8, -6]:
		_rect(int(hand.x) - 2, int(hand.y) + k, int(hand.x) + 1, int(hand.y) + k, WOOD[1])
	if col != 3:
		_layer(func() -> void:
			_ellipse(hand.x, hand.y - 9.0, 4.4, 3.8, HONEY[1])
			_rect(int(hand.x) - 3, int(hand.y) - 8, int(hand.x) - 2, int(hand.y) - 3, HONEY[1])
			_rect(int(hand.x) + 1, int(hand.y) - 8, int(hand.x) + 2, int(hand.y) - 5, HONEY[1]))
		_rect(int(hand.x) - 2, int(hand.y) - 11, int(hand.x) - 1, int(hand.y) - 10, HONEY[2])


## It sits with its back to the rats and eats. The pie shows how much more it can take.
func _pie_cat(c: Dictionary, level: int, col: int) -> void:
	var fy := 52
	var hy := 27 + (1 if col == 1 or col == 3 else 0)
	_trunk(c, fy, false, 14.0, 1.0)
	_small_head(c, hy, SAD if col == 4 else ([JOY, BLINK, JOY, SHOCK][col]), false)
	_rank(level, hy)
	_layer(func() -> void:  # A napkin.
		_poly([[16, hy + 8], [32, hy + 8], [24, hy + 15]], WHITE))
	_dots([[21, hy + 10], [25, hy + 11], [28, hy + 9]], RED[1])
	var y := 44.0
	_layer(func() -> void:  # The dish.
		_ellipse(24.0, y + 2.0, 12.5, 5.6, Color("#5C8CC0"))
		_ellipse(24.0, y + 1.0, 12.5, 5.2, Color("#9CC8EC")))
	var left: float = [12.0, 5.0, -2.0, -30.0, 12.0][col]  # The bitten side of the pie.
	_layer(func() -> void:
		for yy in range(int(y) - 6, int(y) + 6):
			for xx in range(12, 36):
				var v := Vector2((float(xx) + 0.5 - 24.0) / 11.0, (float(yy) + 0.5 - y) / 4.6)
				if v.length() > 1.0 or float(xx - 24) > left + (1.0 if yy % 4 < 2 else -1.0):
					continue
				var crust := v.length() > 0.78 or (xx + yy) % 5 == 0 or posmod(xx - yy, 5) == 0
				_put(xx, yy, Color("#E8A850") if crust else Color("#B8383A")))
	if col == 3:
		_dots([[17, 44], [22, 46], [28, 44], [31, 45], [25, 43]], Color("#E8A850"))
	_limb(c, [[13, hy + 11], [9, 40], [13, 44]])
	_limb(c, [[35, hy + 11], [39, 40], [35, 44]])


func _drum_cat(c: Dictionary, level: int, col: int, bob: int) -> void:
	var fy := 52
	var hy := 27 + bob + (1 if col == 2 else 0)
	_trunk(c, fy, false, 8.6, 1.0, [0, 2] if col == 3 else ([2, 0] if col == 2 else [0, 0]))
	# A band jacket with gold cords.
	for y in range(hy + 7, fy - 3):
		for x in range(14, 34):
			var p := _at(x, y)
			if p.a > 0.5 and not p.is_equal_approx(LINE) and p.get_luminance() > 0.3:
				_put(x, y, RED[1] if x < 29 else RED[0])
	_small_head(c, hy, SAD if col == 4 else (JOY if col >= 2 else CALM), false)
	_rank(level, hy)
	_rect(17, hy + 9, 19, hy + 9, GOLD)
	_rect(28, hy + 9, 30, hy + 9, GOLD)
	var y := 44
	_layer(func() -> void:
		_ellipse(24.0, y + 4.0, 10.0, 3.4, Color("#2464BC"))
		_rect(14, y - 3, 33, y + 4, Color("#3FA2F8"))
		_rect(29, y - 3, 33, y + 4, Color("#2464BC"))
		_ellipse(24.0, y - 3.0, 10.0, 3.0, WHITE))
	_rect(14, y - 1, 33, y - 1, GOLD)
	_rect(15, y + 4, 32, y + 4, GOLD)
	for x in range(16, 32):
		_put(x, y + (x % 6 if x % 6 < 3 else 6 - x % 6), Color("#FFF6D8"))
	var hands := [[12, 37, 36, 37], [12, 38, 36, 38], [11, 27, 35, 39], [13, 39, 37, 27], [10, 42, 38, 42]]
	var h: Array = hands[col]
	for s in [0, 1]:
		var hx := float(h[s * 2])
		var hhy := float(h[s * 2 + 1])
		var to_x := 24.0 + (-3.0 if s == 0 else 3.0)
		var tip := Vector2(to_x, 40.0) if hhy > 30.0 else Vector2(hx + (5.0 if s == 0 else -5.0), hhy - 7.0)
		_layer(func() -> void:
			_stroke([[hx, hhy], [tip.x, tip.y]], 1.8, WOOD[3])
			_ellipse(tip.x, tip.y, 1.6, 1.6, RED[1]))
		_limb(c, [[16.0 if s == 0 else 32.0, hy + 11.0], [hx, hhy]])


func _fish_cat(c: Dictionary, level: int, col: int, bob: int) -> void:
	var hy := 29 + bob
	for x in [9, 38]:
		_layer(func() -> void: _rect(x - 1, 22, x, 50, WOOD[1]))
	_layer(func() -> void:
		_ellipse(24.0, 43.0, 8.0, 8.0, Color(c["shade"]))
		_ellipse(23.4, 42.6, 7.4, 7.6, Color(c["fur"])))
	_small_head(c, hy, SAD if col == 4 else (JOY if col >= 2 else CALM), false)
	# The counter: a crate of ice with fish.
	_layer(func() -> void:
		_rect(7, 43, 40, 51, WOOD[2])
		_rect(7, 43, 40, 44, WOOD[3]))
	_rect(8, 48, 39, 48, WOOD[1])
	for x in [15, 24, 33]:
		_rect(x, 45, x, 51, WOOD[1])
	_layer(func() -> void:
		_slab(9, 40, 38, 43, Color("#D8F2FF"))
		for k in range(3):
			var fx := 13.0 + k * 10.0
			_ellipse(fx, 39.6, 4.0, 2.4, [Color("#5CA8E0"), Color("#F58A6A"), Color("#5CA8E0")][k])
			_poly([[fx + 3, 40], [fx + 7, 37], [fx + 7, 43]], [Color("#3F80BC"), Color("#D0603F"), Color("#3F80BC")][k])
			_put(int(fx) - 3, 39, LINE))
	# The awning, behind the ears, and a sign for its level.
	_layer(func() -> void:
		for x in range(4, 44):
			var band := (x - 4) / 5
			var tone := Color("#3FA2F8") if band % 2 == 0 else WHITE
			_rect(x, 13, x, 18, tone)
			_rect(x, 17, x, 18 + (1 if (x - 4) % 5 in [1, 2, 3] else 0), tone.darkened(0.14)))
	if level == 1:
		_layer(func() -> void:
			for i in range(11):
				_ellipse(6.0 + i * 3.6, 12.5 + (i % 2), 2.2, 1.8, [Color("#E8532E"), Color("#FFB52E"), LEAF[1]][i % 3]))
	elif level == 2:
		_layer(func() -> void:
			_poly([[18, 14], [17, 7], [20.5, 10], [24, 5], [27.5, 10], [31, 7], [30, 14]], GOLD)
			_rect(18, 13, 29, 14, Color("#D8921E")))
		_rect(23, 10, 24, 11, Color("#F2545B"))
	if col == 2 or col == 3:  # A coin held up: earned.
		_limb(c, [[35, 41], [41, 38], [41, 31 if col == 3 else 34]])
		_coin(41.0, 25.0 if col == 3 else 28.0, 4.6)


func _coin(x: float, y: float, r: float, squash := 1.0) -> void:
	_layer(func() -> void:
		_ellipse(x, y, r * squash, r, Color("#E0961C"))
		_ellipse(x - 0.4, y - 0.4, maxf(r * squash - 0.9, 0.6), r - 0.9, GOLD))
	if squash > 0.6:
		_rect(roundi(x) - 1, roundi(y) - 2, roundi(x) - 1, roundi(y) + 1, GLOW)
		_rect(roundi(x), roundi(y) - 1, roundi(x) + 1, roundi(y), Color("#C47A10"))


func _run_home(c: Dictionary, kind: int, level: int, step: int) -> void:
	var fy := 52 - step
	var wide := 12.0 if kind == 3 else 8.0
	_trunk(c, fy, false, wide, 1.0 if step == 0 else -1.0, [0, 4] if step == 0 else [4, 0])
	_small_head(c, 29 - step, SAD, false)
	_rank(level, 29 - step)
	_limb(c, [[24 - wide + 1, fy - 13], [20 - wide, 24 if step == 0 else 28]])
	_limb(c, [[24 + wide - 1, fy - 13], [28 + wide, 28 if step == 0 else 24]])


## A cat's face for its card in the tray.
func _tray_face(col: int, _row: int) -> void:
	var small := _img
	_canvas(48, 48)
	_small_head(_coat(col), 24, JOY if col in [3, 5] else CALM, false)
	small.blit_rect(_img, Rect2i(11, 11, 26, 22), Vector2i.ZERO)
	_img = small
	match GUARDS[col]:
		"apple":
			_ball(20.0, 18.0, 4.0, RED, true)
		"pumpkin":
			_gourd(20.0, 18.5, 5.0, AMBER)
		"honey":
			_layer(func() -> void:
				_slab(16, 15, 23, 22, HONEY[1])
				_rect(16, 13, 23, 14, WOOD[2])
				_rect(17, 15, 18, 17, HONEY[2]))
		"pie":
			_layer(func() -> void:
				_poly([[15, 16], [24, 14], [24, 21], [15, 19]], Color("#E8A850"))
				_rect(16, 17, 23, 18, Color("#B8383A")))
		"drum":
			_layer(func() -> void:
				_rect(16, 16, 23, 21, Color("#3FA2F8"))
				_ellipse(20.0, 16.0, 4.5, 2.0, WHITE)
				_rect(16, 20, 23, 20, GOLD))
		"fish":
			_coin(20.0, 18.0, 4.4)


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
	_rat_body(col, row, 20.0, 44.0, 1.0)


func _king(col: int, _row: int) -> void:
	_rat_body(col, 4, 32.0, 66.0, 1.5)


## Any rat, feet at (x, y), `k` times the size. kind: Street, Runner, Pot, Pot without the pot, King.
func _rat_body(col: int, kind: int, x: float, y: float, k: float) -> void:
	var f: Array = FURS[kind]
	var away := col == 7 or col == 8
	var step: int = [0, 1, 0, -1, 1, -1, 0, 1, -1, 0][col]  # Which foot is up.
	var lift := absf(float(step)) * (2.0 if kind == 1 else 1.0) + (1.0 if col == 9 else 0.0)
	var fat := 1.25 if kind == 4 else (0.84 if kind == 1 else 1.0)
	var foot := y - 1.4 * k
	var by := y - 10.0 * k - lift  # The middle of the body.
	var hy := by - 12.0 * k + (1.0 if col in [1, 3] else 0.0)  # And of the head.
	if col == 6:
		by += 2.0
		hy += 4.0
	var sway := float(step) * 0.8
	# The tail.
	var tail := func() -> void:
		var s := 1.0 if kind != 0 else -1.0
		_stroke([[x + s * 5 * k, y - 5 * k], [x + s * 12 * k, y - 3 * k], [x + s * 15 * k, y - (8 + step * 2) * k], [x + s * 13 * k, y - (13 + step * 2) * k]], 2.0 * k, PINK)
	if not away:
		_layer(tail)
	if kind == 4 and not away:
		_cape(x, by, y, k, step)
	if kind == 0:  # A sack for the loot, over the shoulder.
		_layer(func() -> void:
			_ellipse(x + 9.0, by - 2.0, 7.0, 7.4, Color("#A8804E"))
			_ellipse(x + 8.4, by - 2.6, 6.2, 6.6, Color("#CDA468"))
			_rect(int(x) + 5, int(by) - 11, int(x) + 8, int(by) - 8, Color("#CDA468")))
		_rect(int(x) + 10, int(by) - 3, int(x) + 13, int(by), Color("#E8574A"))
	for s: float in [-1.0, 1.0]:
		var up := 3.0 * k if float(step) == s else 0.0
		_layer(func() -> void:
			_ellipse(x + s * 4.6 * k * fat, foot - up, 3.6 * k, 1.9 * k, PINK))
	_layer(func() -> void:
		_ellipse(x, by + 1.0, 8.0 * k * fat, 8.4 * k, f[0])
		_ellipse(x - 0.6, by + 0.6, 7.2 * k * fat, 7.8 * k, f[1])
		if not away:
			_ellipse(x, by + 2.0 * k, 4.8 * k * fat, 5.6 * k, f[3]))
	if kind == 1 and not away:  # A runner's vest.
		_rect(int(x) - 4, int(by) - 4, int(x) + 3, int(by) + 4, Color("#48A8F8"))
		_rect(int(x) - 1, int(by) - 3, int(x), int(by) + 3, WHITE)
	if away:
		_layer(tail)
		if kind == 4:
			_cape(x, by, y, k, step)
	var hands := _rat_hands(col, kind, by, hy, k * (1.0 if kind != 4 else 1.05), step)
	var over := col in [4, 5, 9]
	if not over:
		_rat_arms(x, by, hands, k, fat, f)
	_rat_head(col, kind, x + sway, hy, k, away)
	if over:
		_rat_arms(x, by, hands, k, fat, f)
	if kind == 4 and col < 6:  # A big fork for a sceptre.
		var hx := x + float(hands[1][0])
		var top := by + float(hands[1][1])
		_layer(func() -> void:
			_rect(int(hx), int(top) - 16, int(hx) + 1, int(top) + 14, GOLD)
			_rect(int(hx) - 3, int(top) - 18, int(hx) + 4, int(top) - 16, GOLD)
			for t in [-3, 0, 3]:
				_rect(int(hx) + t, int(top) - 24, int(hx) + t + 1, int(top) - 18, GOLD))
		_layer(func() -> void: _ellipse(hx, top, 3.4, 3.4, PINK))
	if kind == 2 and col < 6:
		var hx := x + float(hands[1][0])
		var top := by + float(hands[1][1])
		_layer(func() -> void:
			_stroke([[hx, top + 2], [hx + 1, top - 9]], 1.8, WOOD[2])
			_ellipse(hx + 1.0, top - 11.0, 3.2, 3.0, WOOD[2]))
		_ellipse(hx + 1.0, top - 11.4, 1.8, 1.6, WOOD[1])


func _rat_hands(col: int, kind: int, by: float, hy: float, k: float, step: int) -> Array:
	match col:
		4, 5:  # Shaking both fists in turn.
			return [[-10 * k, (-12 if step > 0 else -5) * k], [10 * k, (-5 if step > 0 else -12) * k]]
		6:
			return [[-12 * k, -6 * k], [12 * k, -6 * k]]
		9:
			return [[-12 * k, hy - by - 9 * k], [12 * k, hy - by - 9 * k]]
	if kind == 1:
		return [[-10, -2 + step * 3], [10, -2 - step * 3]]
	if kind == 0:
		return [[-9, 2 + step], [6, -7]]
	return [[-10 * k, (2 + step) * k], [11 * k, (-1 - step) * k]]


func _rat_arms(x: float, by: float, hands: Array, k: float, fat: float, f: Array) -> void:
	for i in [0, 1]:
		var s := -1.0 if i == 0 else 1.0
		_layer(func() -> void:
			_stroke([[x + s * 5.0 * k * fat, by - 3.0 * k], [x + s * maxf(absf(float(hands[i][0])), 5.0 * k * fat), by - 2.0 * k], [x + float(hands[i][0]), by + float(hands[i][1])]], 3.0 * k, f[1] if i == 0 else f[0])
			_ellipse(x + float(hands[i][0]), by + float(hands[i][1]), 2.2 * k, 2.1 * k, PINK))


func _rat_head(col: int, kind: int, x: float, y: float, k: float, away: bool) -> void:
	var f: Array = FURS[kind]
	var ink := Color("#1E1E26")
	var hurt := col == 6
	_layer(func() -> void:
		for s: float in [-1.0, 1.0]:
			_ellipse(x + s * 9.0 * k, y - 5.6 * k, 5.4 * k, 5.4 * k, f[0] if s > 0.0 else f[1])
			if not away:
				_ellipse(x + s * 9.0 * k, y - 5.0 * k, 3.4 * k, 3.4 * k, PINK)
		_ellipse(x, y, 9.6 * k, 8.0 * k, f[0])
		_ellipse(x - 0.6, y - 0.6, 8.8 * k, 7.2 * k, f[1])
		_ellipse(x - 2.0 * k, y - 4.0 * k, 4.4 * k, 1.8 * k, f[2])
		if not away:
			_ellipse(x, y + 5.0 * k, 5.2 * k, 4.0 * k, f[2]))
	var ix := roundi(x)
	var iy := roundi(y)
	if not away:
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
			for d in range(ew + 3):  # A cheeky brow, down towards the nose.
				var bx := ex - 1 + d if s < 0 else ex + ew + 1 - d
				_rect(bx, ey - 4 + d / 2, bx, ey - 3 + d / 2, f[0].darkened(0.45))
	match kind:
		1:  # A headband, its ends flying.
			_rect(ix - 9, iy - 6, ix + 8, iy - 4, RED[1])
			_rect(ix - 9, iy - 4, ix + 8, iy - 4, RED[0])
			_layer(func() -> void:
				var up := 2.0 if col % 2 == 0 else -1.0
				_stroke([[x + 9, y - 5], [x + 14, y - 7 - up], [x + 18, y - 5 - up]], 2.0, RED[1])
				_stroke([[x + 9, y - 4], [x + 13, y - 2 - up], [x + 16, y + 1 - up]], 2.0, RED[0]))
		2:
			_cooking_pot(x, y - 6.0, 0.0)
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
		var p := Vector2(px, py).rotated(turn)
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


# --- Effects --------------------------------------------------------------------------------------

func _market_fx(col: int, row: int) -> void:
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


# --- The green ------------------------------------------------------------------------------------

const GX := 40
const GATE_Y := 102
const GRID_Y := 128
const CELL_H := 38  # A little taller than wide, so a cat doesn't hide what the one behind it is doing.
const TABLE_Y := 318
const TRAY_Y := 346


func _arena(_col: int, _row: int) -> void:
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
	for r in range(-1, 5):
		for c in range(5):
			var tone: Color = lawn[posmod(r + c, 2)]
			if r < 0:
				tone = Color("#C9A768") if c % 2 == 0 else Color("#BF9C5E")
			_rect(GX + c * 32, maxi(GRID_Y + r * CELL_H, GATE_Y), GX + c * 32 + 31, GRID_Y + r * CELL_H + CELL_H - 1, tone)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in range(190):  # Tufts of grass.
		var x := rng.randi_range(1, 236)
		var y := rng.randi_range(GRID_Y + 2, TABLE_Y - 4)
		var under := _at(x, y)
		_dots([[x, y], [x + 1, y + 1], [x + 2, y]], under.darkened(0.1) if i % 3 else under.lightened(0.16))
	for i in range(60):  # Trodden earth where the rats come in.
		var x := rng.randi_range(GX, 198)
		var y := rng.randi_range(GATE_Y + 6, GRID_Y - 2)
		_rect(x, y, x + 1, y, Color("#A88448"))
	for c in range(160):  # The grass starts ragged.
		_rect(GX + c, GRID_Y - [0, 1, 2, 1, 0, 3, 1][(c * 5 + c / 7) % 7], GX + c, GRID_Y, lawn[posmod(c / 32, 2)])
	for i in range(34):  # Fallen leaves, more of them at the sides.
		var x := rng.randi_range(2, 235)
		if i % 3:
			x = rng.randi_range(2, 36) if i % 2 else rng.randi_range(203, 235)
		_fallen_leaf(x, rng.randi_range(GRID_Y, TABLE_Y - 6), i)
	_sides()
	_fence()
	_fruit_table()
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
func _sides() -> void:
	for side in [0, 1]:
		var at := func(px: float) -> float: return px if side == 0 else 239.0 - px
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
func _fence() -> void:
	for x in range(0, 240, 8):
		var column := posmod(x - GX, 32)
		var hole := x >= GX and x < GX + 160 and column in [8, 16]
		var h := GATE_Y - 20 + (2 if (x / 8) % 2 == 0 else 0)
		_layer(func() -> void:
			_rect(x, h, x + 6, GATE_Y + 5 if not hole else GATE_Y - 15, WOOD[2])
			_poly([[x, h], [x + 3.5, h - 4], [x + 7, h]], WOOD[2])
			_rect(x + 5, h, x + 6, GATE_Y + 5 if not hole else GATE_Y - 15, WOOD[1])
			_rect(x, h, x, GATE_Y + 5 if not hole else GATE_Y - 15, WOOD[3])
			if hole:  # Gnawed edges.
				_rect(x + 1, GATE_Y - 14, x + 2, GATE_Y - 13, WOOD[1])
				_rect(x + 4, GATE_Y - 14, x + 5, GATE_Y - 12, WOOD[1]))
	for c in range(5):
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


func _fruit_table() -> void:
	_rect(0, TABLE_Y, 239, TRAY_Y, Color("#86A33E"))
	_rect(36, TABLE_Y + 24, 203, TABLE_Y + 26, Color(0.15, 0.2, 0.05, 0.35))
	_layer(func() -> void:
		_rect(38, TABLE_Y + 5, 201, TABLE_Y + 12, WHITE)
		_rect(38, TABLE_Y + 13, 201, TABLE_Y + 23, WHITE))
	for y in range(TABLE_Y + 5, TABLE_Y + 24):
		for x in range(38, 202):
			var a := (x / 4) % 2 == 0
			var b := ((y - TABLE_Y) / 4) % 2 == 0
			var tone := Color("#E8474A") if a and b else (Color("#F7A6A0") if a or b else Color("#FFF8F0"))
			_put(x, y, tone.darkened(0.12) if y >= TABLE_Y + 13 else tone)
	for x in range(38, 202):
		_rect(x, TABLE_Y + 22 + (1 if x % 8 in [2, 3, 4, 5] else 0), x, TABLE_Y + 23, Color("#B8303A"))
	_rect(38, TABLE_Y + 12, 201, TABLE_Y + 12, Color("#C43C42"))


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
