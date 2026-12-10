extends SceneTree

## Generates the Fruit Shop match-3 tiles: the 15 Fruit Drop fruits, all drawn at the same size,
## with no faces, as one strip of 24x24 frames (index = Fruit Drop level, blueberry ... watermelon).
## Run from the project folder:
##   godot --headless --path . --script res://tools/generate_match3_assets.gd
## Every fruit gets its own silhouette as well as its own colour, so tiles stay easy to tell apart
## on a busy board: shading comes from the shape's edges (light top-left, dark bottom-right), then
## a dark outline goes around the whole frame.

const OUT_DIR := "res://assets/match3/"
const FRAME := 24
const COUNT := 15

const LEAF := Color("#5CBF4A")
const LEAF_DARK := Color("#3E8A32")
const STEM := Color("#6E4428")

var _img: Image
var _ox := 0  # Left edge of the frame being drawn.


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	_img = Image.create(FRAME * COUNT, FRAME, false, Image.FORMAT_RGBA8)
	_img.fill(Color(0, 0, 0, 0))
	var makers: Array[Callable] = [
		_blueberry, _cherry, _strawberry, _grape, _kiwi, _lime, _orange, _persimmon,
		_apple, _pear, _peach, _dragonfruit, _pineapple, _melon, _watermelon,
	]
	for i in range(COUNT):
		_ox = i * FRAME
		var outline: Color = makers[i].call()
		_outline_frame(outline)
	var err := _img.save_png(ProjectSettings.globalize_path(OUT_DIR + "fruits.png"))
	if err != OK:
		push_error("Could not save fruits.png (%d)" % err)
	print("Match-3 tiles written to ", OUT_DIR)
	quit()


# --- Helpers (x, y are frame-local) -------------------------------------------------------------

func _put(x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < FRAME and y < FRAME:
		_img.set_pixel(_ox + x, y, c)


func _px(x: int, y: int) -> Color:
	if x < 0 or y < 0 or x >= FRAME or y >= FRAME:
		return Color(0, 0, 0, 0)
	return _img.get_pixel(_ox + x, y)


static func _in_ellipse(x: int, y: int, cx: float, cy: float, rx: float, ry: float) -> bool:
	var dx := (float(x) + 0.5 - cx) / rx
	var dy := (float(y) + 0.5 - cy) / ry
	return dx * dx + dy * dy <= 1.0


## Fills a shape (inside(x, y) -> bool) with base, a 2 px dark band on its lower-right edge, a
## 1 px light band on its upper-left edge, and a small white shine near the top-left.
func _body(inside: Callable, base: Color, shine := true) -> void:
	var dark := base.darkened(0.22)
	var light := base.lightened(0.3)
	var top_left := Vector2i(FRAME, FRAME)
	for y in range(FRAME):
		for x in range(FRAME):
			if not inside.call(x, y):
				continue
			var col := base
			if not inside.call(x + 2, y + 2) or not inside.call(x + 1, y + 2):
				col = dark
			elif not inside.call(x - 1, y - 1):
				col = light
			_put(x, y, col)
			if x + y < top_left.x + top_left.y:
				top_left = Vector2i(x, y)
	if shine:
		var s := top_left + Vector2i(3, 3)
		_put(s.x, s.y, Color.WHITE)
		_put(s.x + 1, s.y, Color.WHITE)
		_put(s.x, s.y + 1, Color.WHITE)


## Paints c on (x, y) only where the body is already drawn (keeps patterns inside the fruit).
func _mark(x: int, y: int, c: Color) -> void:
	if _px(x, y).a > 0.5:
		_put(x, y, c)


func _leaf(x: int, y: int, flip := false) -> void:
	var d := -1 if flip else 1
	_put(x, y, LEAF)
	_put(x + d, y, LEAF)
	_put(x + d, y - 1, LEAF)
	_put(x + 2 * d, y - 1, LEAF)
	_put(x + 2 * d, y - 2, LEAF_DARK)
	_put(x + 3 * d, y - 2, LEAF_DARK)


## Darkens every transparent pixel that touches an opaque one in this frame.
func _outline_frame(col: Color) -> void:
	var edge: Array[Vector2i] = []
	for y in range(FRAME):
		for x in range(FRAME):
			if _px(x, y).a > 0.5:
				continue
			for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if _px(x + o.x, y + o.y).a > 0.5:
					edge.append(Vector2i(x, y))
					break
	for p in edge:
		_put(p.x, p.y, col)


# --- The 15 fruits (each returns its outline colour) --------------------------------------------

func _blueberry() -> Color:
	var base := Color("#4C6EDC")
	var inside := func(x: int, y: int) -> bool: return _in_ellipse(x, y, 12.0, 13.0, 8.5, 8.0)
	_body(inside, base)
	# Star-shaped crown on top, and a soft bloom on the skin.
	for p in [Vector2i(11, 7), Vector2i(12, 7), Vector2i(10, 8), Vector2i(13, 8), Vector2i(11, 9), Vector2i(12, 9), Vector2i(9, 7), Vector2i(14, 7), Vector2i(11, 6), Vector2i(12, 6)]:
		_mark(p.x, p.y, Color("#24307A"))
	_mark(11, 8, Color("#8FA6F0"))
	_mark(12, 8, Color("#8FA6F0"))
	for p in [Vector2i(16, 12), Vector2i(8, 15), Vector2i(14, 17), Vector2i(17, 15)]:
		_mark(p.x, p.y, Color("#8FA6F0"))
	return Color("#1E2A66")



func _cherry() -> Color:
	var base := Color("#E02838")
	var inside := func(x: int, y: int) -> bool:
		return _in_ellipse(x, y, 7.5, 16.0, 5.5, 5.5) or _in_ellipse(x, y, 16.5, 15.0, 5.5, 5.5)
	_body(inside, base)
	# Two stems meeting at the top, and a leaf.
	for t in range(8):
		_put(8 + t / 3, 10 - t, STEM)
		_put(15 - t / 3, 9 - t, STEM)
	_put(11, 2, STEM)
	_put(12, 2, STEM)
	_leaf(13, 4)
	return Color("#6A0E18")


func _strawberry() -> Color:
	var base := Color("#F23A52")
	var inside := func(x: int, y: int) -> bool:
		var fy := float(y) + 0.5
		if fy < 7.0 or fy > 22.0:
			return false
		var hw := 9.0 if fy < 12.0 else 9.0 - (fy - 12.0) * 0.82
		if fy < 9.0:
			hw = 7.5 + (fy - 7.0) * 0.75
		return absf(float(x) + 0.5 - 12.0) <= hw
	_body(inside, base)
	# Seeds in a staggered grid.
	for y in range(10, 21, 3):
		for x in range(6 + (y % 2) * 2, 19, 4):
			_mark(x, y, Color("#FFE27A"))
	# Leafy top.
	for x in range(7, 17):
		_put(x, 6, LEAF)
	for p in [Vector2i(6, 7), Vector2i(9, 7), Vector2i(12, 7), Vector2i(15, 7), Vector2i(17, 7), Vector2i(11, 5), Vector2i(12, 5), Vector2i(12, 4), Vector2i(12, 3)]:
		_put(p.x, p.y, LEAF if p.y < 7 else LEAF_DARK)
	return Color("#7A1426")


func _grape() -> Color:
	var base := Color("#8E4CCC")
	var balls := [Vector2(7.0, 9.0), Vector2(12.0, 9.0), Vector2(17.0, 9.0), Vector2(9.5, 14.0), Vector2(14.5, 14.0), Vector2(12.0, 19.0)]
	var inside := func(x: int, y: int) -> bool:
		for b in balls:
			if _in_ellipse(x, y, b.x, b.y, 3.2, 3.2):
				return true
		return false
	_body(inside, base, false)
	# Each grape gets its own little shine.
	for b in balls:
		_mark(int(b.x) - 1, int(b.y) - 1, Color.WHITE)
		_mark(int(b.x) + 1, int(b.y) + 1, base.darkened(0.25))
	for t in range(4):
		_put(12, 5 - t, STEM)
	_leaf(13, 4)
	return Color("#3E1A66")


func _kiwi() -> Color:
	var base := Color("#9A7436")
	var inside := func(x: int, y: int) -> bool: return _in_ellipse(x, y, 12.0, 12.5, 9.5, 7.5)
	_body(inside, base)
	# Fuzzy speckles and a little nub at each end.
	for p in [Vector2i(7, 9), Vector2i(11, 8), Vector2i(15, 10), Vector2i(9, 13), Vector2i(13, 14), Vector2i(17, 13), Vector2i(6, 14), Vector2i(11, 17), Vector2i(15, 16), Vector2i(18, 9)]:
		_mark(p.x, p.y, Color("#6E4E22"))
	_put(2, 12, Color("#6E4E22"))
	_put(21, 12, Color("#6E4E22"))
	return Color("#4A3214")


func _lime() -> Color:
	var base := Color("#7CCB36")
	var inside := func(x: int, y: int) -> bool:
		return _in_ellipse(x, y, 11.5, 12.5, 8.5, 7.5) or _in_ellipse(x, y, 20.0, 12.0, 1.8, 1.6)
	_body(inside, base)
	# Pores as lighter dots.
	for p in [Vector2i(8, 10), Vector2i(12, 9), Vector2i(15, 11), Vector2i(7, 14), Vector2i(11, 13), Vector2i(14, 15), Vector2i(10, 17), Vector2i(17, 14)]:
		_mark(p.x, p.y, Color("#A8E26A"))
	_put(4, 12, LEAF_DARK)
	return Color("#2E5A14")


func _orange() -> Color:
	var base := Color("#F7A229")
	var inside := func(x: int, y: int) -> bool: return _in_ellipse(x, y, 12.0, 13.0, 8.5, 8.5)
	_body(inside, base)
	for p in [Vector2i(9, 11), Vector2i(13, 10), Vector2i(16, 13), Vector2i(8, 15), Vector2i(12, 15), Vector2i(15, 17), Vector2i(10, 18)]:
		_mark(p.x, p.y, Color("#E0861A"))
	_put(12, 4, STEM)
	_put(12, 5, STEM)
	_leaf(13, 5)
	return Color("#7A4208")


func _persimmon() -> Color:
	var base := Color("#F2601C")
	var inside := func(x: int, y: int) -> bool: return _in_ellipse(x, y, 12.0, 14.0, 9.5, 7.5)
	_body(inside, base)
	# Big four-leaf calyx on top.
	for p in [Vector2i(9, 7), Vector2i(10, 7), Vector2i(13, 7), Vector2i(14, 7), Vector2i(8, 8), Vector2i(15, 8),
			Vector2i(10, 8), Vector2i(11, 8), Vector2i(12, 8), Vector2i(13, 8), Vector2i(11, 9), Vector2i(12, 9),
			Vector2i(11, 6), Vector2i(12, 6), Vector2i(11, 10), Vector2i(12, 10)]:
		_put(p.x, p.y, LEAF_DARK if p.y >= 9 or p.x in [8, 15] else LEAF)
	_put(11, 5, STEM)
	_put(12, 5, STEM)
	return Color("#7A2408")


func _apple() -> Color:
	var base := Color("#DE2E3C")
	var inside := func(x: int, y: int) -> bool:
		if y < 7 and absi(x - 12) <= 1:
			return false  # The dip where the stem goes in.
		return _in_ellipse(x, y, 9.0, 13.5, 6.5, 8.0) or _in_ellipse(x, y, 15.0, 13.5, 6.5, 8.0)
	_body(inside, base)
	for t in range(4):
		_put(12 + t / 3, 7 - t, STEM)
	_leaf(14, 4)
	return Color("#6A0E18")


func _pear() -> Color:
	var base := Color("#E6D348")
	var inside := func(x: int, y: int) -> bool:
		return _in_ellipse(x, y, 12.0, 9.0, 4.8, 5.0) or _in_ellipse(x, y, 12.0, 15.5, 7.5, 6.8)
	_body(inside, base)
	for p in [Vector2i(9, 14), Vector2i(14, 12), Vector2i(15, 17), Vector2i(10, 18), Vector2i(12, 9)]:
		_mark(p.x, p.y, Color("#BCA830"))
	_put(12, 3, STEM)
	_put(12, 2, STEM)
	_put(13, 1, STEM)
	_leaf(13, 3)
	return Color("#6A5A10")


func _peach() -> Color:
	var base := Color("#F7A6A2")
	var inside := func(x: int, y: int) -> bool: return _in_ellipse(x, y, 12.0, 13.0, 8.5, 8.5)
	_body(inside, base)
	# The crease, from the top down the left of centre, with a rosy blush on the right.
	for y in range(6, 16):
		_mark(11 - (y - 6) / 4, y, Color("#C85A64"))
	for p in [Vector2i(15, 13), Vector2i(16, 14), Vector2i(15, 15), Vector2i(17, 12)]:
		_mark(p.x, p.y, Color("#F27E86"))
	_leaf(12, 5)
	return Color("#8A3A40")


func _dragonfruit() -> Color:
	var base := Color("#E2388A")
	var inside := func(x: int, y: int) -> bool: return _in_ellipse(x, y, 12.0, 13.0, 7.5, 8.5)
	_body(inside, base)
	# Green-tipped scales: a pink tab sticking out of the skin with a green tip, all round.
	for a in [200.0, 250.0, 290.0, 340.0, 20.0, 60.0, 120.0, 160.0]:
		var d := Vector2(cos(deg_to_rad(a)), sin(deg_to_rad(a)))
		var e := Vector2(12.0, 13.0) + Vector2(d.x * 7.5, d.y * 8.5)
		_put(int(e.x), int(e.y), base)
		_put(int(e.x + d.x * 1.2), int(e.y + d.y * 1.2), LEAF)
		_mark(int(e.x - d.x * 1.5), int(e.y - d.y * 1.5), LEAF_DARK)
	return Color("#6A1040")



func _pineapple() -> Color:
	var base := Color("#F5BE26")
	var inside := func(x: int, y: int) -> bool: return _in_ellipse(x, y, 12.0, 15.5, 7.0, 7.5)
	_body(inside, base)
	# Diamond crosshatch.
	for y in range(9, 23):
		for x in range(4, 21):
			if posmod(x + y, 4) == 0 or posmod(x - y, 4) == 0:
				_mark(x, y, Color("#D0901A"))
	# Crown: five pointed leaves fanning out from one base.
	for x in range(9, 16):
		_put(x, 8, LEAF_DARK)
	for t in range(6):
		_put(12, 7 - t, LEAF)
	for t in range(5):
		_put(11 - t / 2, 7 - t, LEAF)
		_put(13 + t / 2, 7 - t, LEAF)
	for t in range(3):
		_put(9 - t, 7 - t, LEAF_DARK)
		_put(15 + t, 7 - t, LEAF_DARK)
	return Color("#7A4A08")



func _melon() -> Color:
	var base := Color("#A8DC84")
	var inside := func(x: int, y: int) -> bool: return _in_ellipse(x, y, 12.0, 12.5, 9.0, 8.5)
	_body(inside, base)
	# Pale net: a loose diamond grid.
	for y in range(4, 22):
		for x in range(3, 22):
			if posmod(x + y, 5) == 0 or posmod(x - y, 5) == 0:
				_mark(x, y, Color("#E4F4CF"))
	_put(12, 3, STEM)
	_put(11, 3, STEM)
	return Color("#3A6A22")



func _watermelon() -> Color:
	var base := Color("#45B455")
	var inside := func(x: int, y: int) -> bool: return _in_ellipse(x, y, 12.0, 12.5, 9.5, 9.0)
	_body(inside, base)
	# Thick dark zigzag stripes from top to bottom.
	for k in range(4):
		var sx := 5.0 + float(k) * 4.5
		for y in range(3, 23):
			var x := int(sx + (1.0 if posmod(y, 4) < 2 else 0.0))
			_mark(x, y, Color("#1E6A2A"))
			_mark(x + 1, y, Color("#1E6A2A"))
	_put(12, 3, STEM)
	return Color("#123E18")
