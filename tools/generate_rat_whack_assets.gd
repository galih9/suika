extends "res://tools/generate_harvest_games_assets.gd"

## Generates the pixel art of the Harvest Market's rat whacking mini-game. The rats, fruits, fruit boxes,
## the throwing cat and the puff of dust are those of Protect the Fruit. Run from the project folder:
##   godot --headless --path . --script res://tools/generate_rat_whack_assets.gd
## Files are drawn only when missing. To draw some again: ... -- --only=burrow.png
## Output, in assets/harvest/ (shown at 4x):
##   burrow.png       56x36, 2 columns: the burrow, and its front edge. Who pops out goes between the two.
##                    The middle of the hole is at (28, 14), and it is 38 wide and 14 high.
##   burrow_cats.png  48x56, 4 columns x 3 rows: friendly cats with a flower that pop up too. 0-1 waving,
##                    2 happy, 3 hit by mistake. Feet at (24, 52).
##   fruit_burst.png  32x32, 4 columns x 6 rows: fruit bursting on a rat, a row for each of BURSTS.
##   burrow_field.png 240x400: the pumpkin patch. The burrows' holes are at x 64, 120 and 176, y 150 + 46 a
##                    row, 4 rows. The boxes of fruit stand on y 368, the cat that throws on (120, 371).

const EARTH := [Color("#6E4526"), Color("#94643A"), Color("#B98550"), Color("#D8AC74")]
## Red, orange, purple, green, peach and yellow fruit.
const BURSTS := [
	[Color("#A82028"), Color("#E63B3B"), Color("#FF8478"), Color("#FFF0C8")],
	[Color("#C4541A"), Color("#F58A24"), Color("#FFC05A"), Color("#FFD98A")],
	[Color("#5E2E94"), Color("#8A4CC8"), Color("#D0A4FF"), Color("#F0E0FF")],
	[Color("#3F7A34"), Color("#6CB044"), Color("#C4E07A"), Color("#F4FFC8")],
	[Color("#E0705E"), Color("#FFAE8C"), Color("#FFDCC0"), Color("#FFF6E4")],
	[Color("#C47A10"), Color("#FFB820"), Color("#FFE68A"), Color("#FFF8D0")],
]
const HOLE_X := [64, 120, 176]
const HOLE_Y := 150
const HOLE_ROW := 46
const COUNTER_Y := 378


func _draw_all() -> void:
	_dir = HARVEST
	_save("burrow.png", _sheet.bind(56, 36, 2, 1, _burrow))
	_save("burrow_cats.png", _sheet.bind(48, 56, 4, 3, _burrow_cat))
	_save("fruit_burst.png", _sheet.bind(32, 32, 4, 6, _burst))
	_save("burrow_field.png", _sheet.bind(240, 400, 1, 1, _patch))


## A mound of dug-up earth around a dark hole, seen a little from above.
func _burrow(col: int, _row: int) -> void:
	_layer(func() -> void:
		_ellipse(28.0, 18.0, 25.0, 13.0, EARTH[1])
		for p in [[6, 24, 4], [50, 24, 4], [15, 29, 4], [41, 29, 4], [28, 31, 4]]:  # Loose lumps.
			_ellipse(p[0], p[1], p[2], p[2] * 0.75, EARTH[1]))
	_ellipse(27.4, 16.0, 23.2, 11.0, EARTH[2])
	for p in [[6, 23], [50, 23], [15, 28], [41, 28], [28, 30]]:
		_ellipse(p[0] - 0.6, p[1] - 0.4, 2.8, 1.8, EARTH[2])
		_rect(p[0] - 2, p[1] - 2, p[0], p[1] - 2, EARTH[3])
	_ellipse(28.0, 14.0, 20.4, 8.2, EARTH[3])
	_ellipse(28.0, 14.6, 20.0, 8.0, EARTH[0])
	_ellipse(28.0, 14.0, 19.0, 7.0, Color("#3A2430"))
	_ellipse(28.0, 15.4, 16.4, 5.4, Color("#241520"))
	for p in [[11, 23], [20, 25], [34, 26], [45, 21], [25, 28], [38, 23]]:  # Pebbles.
		_rect(p[0], p[1], p[0] + 1, p[1], EARTH[0])
		_put(p[0], p[1] - 1, EARTH[3])
	for p in [[3, 27], [52, 28], [21, 33], [36, 33]]:  # Grass around the foot.
		_dots([[p[0], p[1]], [p[0] + 1, p[1] + 1], [p[0] + 2, p[1]], [p[0] + 1, p[1] - 1]], LEAF[1])
	if col == 0:
		return
	for y in range(36):  # The front: all but the hole and what is behind it.
		for x in range(56):
			var inside := pow((x + 0.5 - 28.0) / 19.0, 2.0) + pow((y + 0.5 - 14.0) / 7.0, 2.0) < 1.0
			if y < 14 or inside:
				_img.set_pixel(x, y, CLEAR)


## A friendly cat with a flower in its paw. Not one to throw fruit at.
func _burrow_cat(col: int, row: int) -> void:
	var c: Dictionary = CATS[row]
	var hy := 33 - (1 if col == 2 else 0) + (2 if col == 3 else 0)
	var paw := Vector2(36.0, [hy + 5.0, hy + 3.0, hy + 2.0, hy + 9.0][col])
	_whole(func() -> void:
		_trunk(c, 52, false)
		_limb(c, [[19, 42], [15.5, 41 if col != 2 else 37]])
		_limb(c, [[29, 42], [34, paw.y + 2.0], [paw.x, paw.y]])
		_small_head(c, hy, SAD if col == 3 else CALM, false))
	if col == 2:  # Smiling eyes.
		for ex: int in [18, 27]:
			_rect(ex, hy - 2, ex + 2, hy + 2, Color(c["fur"]))
			_dots([[ex, hy + 1], [ex + 1, hy], [ex + 2, hy + 1]], Color("#1E1E26"))
	var top := Vector2(paw.x + (1.0 if col % 2 == 0 else 2.0), paw.y - 8.0)
	if col == 3:
		top = paw + Vector2(3.0, -4.0)
	_layer(func() -> void:
		_stroke([[paw.x, paw.y], [top.x, top.y]], 1.2, LEAF[1])
		for i in range(5):
			var v := Vector2.from_angle(TAU * i / 5.0 - PI / 2.0) * 2.6
			_ellipse(top.x + v.x, top.y + v.y, 1.9, 1.9, WHITE if row != 2 else Color("#FF9DB5")))
	_ellipse(top.x, top.y, 1.5, 1.5, GOLD)


func _burst(col: int, row: int) -> void:
	var t := float(col) / 3.0
	var tones: Array = BURSTS[row]
	_layer(func() -> void:
		if col < 3:
			_ellipse(16.0, 16.0, 7.0 - 3.4 * t, 6.0 - 3.0 * t, tones[1])
			_ellipse(16.0, 16.0, 3.8 - 1.8 * t, 3.4 - 1.8 * t, tones[3])
		for i in range(8):
			var v := Vector2.from_angle(TAU * i / 8.0 + 0.3) * (5.0 + 8.0 * t) * (1.0 if i % 2 == 0 else 0.7)
			var r := (2.8 if i % 2 == 0 else 1.9) * (1.0 - 0.5 * t)
			_ellipse(16.0 + v.x, 16.0 + v.y * 0.9 + 6.0 * t * t, r, r, tones[i % 3]), tones[0].darkened(0.4))


## The same autumn afternoon as Protect the Fruit, behind a pumpkin patch.
func _patch(_col: int, _row: int) -> void:
	_arena(0, 0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	# A whole fence: these rats come from below.
	_rect(0, GATE_Y - 26, 239, GATE_Y + 7, Color("#C0843A"))
	for x in range(0, 240, 8):
		var h := GATE_Y - 18 + (2 if (x / 8) % 2 == 0 else 0)
		_layer(func() -> void:
			_rect(x, h, x + 6, GATE_Y + 5, WOOD[2])
			_poly([[x, h], [x + 3.5, h - 4], [x + 7, h]], WOOD[2])
			_rect(x + 5, h, x + 6, GATE_Y + 5, WOOD[1])
			_rect(x, h, x, GATE_Y + 5, WOOD[3]))
		_put(x + 3, h + 5, WOOD[0])
	for x in range(0, 240):
		var sag := roundi(3.0 * sin(PI * float(posmod(x, 40)) / 40.0))
		_put(x, GATE_Y - 22 + sag, WOOD[0])
		if x % 10 == 5:
			var tone: Color = [RED[1], GOLD, LEAF[1], Color("#48A8F8")][(x / 10) % 4]
			for k in range(5):
				_rect(x - 2 + k / 2, GATE_Y - 21 + sag + k, x + 2 - k / 2, GATE_Y - 21 + sag + k, tone)
	# Mown stripes of grass, one for each row of burrows, with ragged edges.
	var lawn := [Color("#A3C04E"), Color("#93B244")]
	for y in range(GATE_Y + 6, COUNTER_Y):
		for x in range(240):
			var ragged: int = [0, 1, 2, 1, 0, 3, 1][(x * 5 + x / 7) % 7]
			_put(x, y, lawn[posmod((y + ragged - HOLE_Y + 23) / HOLE_ROW + 1, 2)])
	_rect(0, GATE_Y + 6, 239, GATE_Y + 8, Color("#7A9638"))
	for i in range(210):
		var x := rng.randi_range(1, 236)
		var y := rng.randi_range(GATE_Y + 12, COUNTER_Y - 4)
		_dots([[x, y], [x + 1, y + 1], [x + 2, y]], _at(x, y).darkened(0.1) if i % 3 else _at(x, y).lightened(0.16))
	for i in range(46):
		_fallen_leaf(rng.randi_range(30, 206), rng.randi_range(GATE_Y + 12, COUNTER_Y - 8), i)
	# Pumpkins on their vines between the burrows, small, so the rats stand out.
	for p in [[92, 128, 5], [150, 130, 6], [36, 126, 6], [205, 128, 5], [92, 174, 6], [148, 220, 6], [92, 266, 5], [148, 312, 5], [35, 220, 5], [205, 266, 6], [35, 312, 6], [205, 176, 5]]:
		_stroke([[p[0] - 9, p[1] + 5], [p[0] - 3, p[1] + 3], [p[0] + 5, p[1] + 5], [p[0] + 10, p[1] + 3]], 1.2, LEAF[0])
		for s in [-1, 1]:
			_ellipse(p[0] + s * 8.0, p[1] + 3.0, 2.6, 1.9, LEAF[0])
			_ellipse(p[0] + s * 8.0 - 0.4, p[1] + 2.5, 1.8, 1.1, LEAF[1])
		_gourd(p[0], p[1], p[2], AMBER if (p[0] + p[1]) % 3 else CREAM)
	# The shadows of the burrows, the boxes and the cat.
	for r in range(4):
		for x: int in HOLE_X:
			_ellipse(x, HOLE_Y + r * HOLE_ROW + 11.0, 28.0, 11.0, Color("#7A9638"))
	for x in [36, 70, 138, 172]:
		_rect(x, 366, x + 32, 368, Color("#7A9638"))
	_ellipse(120.0, 370.0, 13.0, 3.0, Color("#7A9638"))
	# The planks at the bottom.
	for y in range(COUNTER_Y, 400):
		_rect(0, y, 239, y, [WOOD[2], WOOD[1], WOOD[1], WOOD[0]][0 if (y - COUNTER_Y) % 11 == 0 else (3 if (y - COUNTER_Y) % 11 == 10 else 1)])
	_rect(0, COUNTER_Y, 239, COUNTER_Y + 2, WOOD[3])
	_rect(0, COUNTER_Y - 1, 239, COUNTER_Y - 1, LINE)
