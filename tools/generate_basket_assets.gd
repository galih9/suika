extends SceneTree

## Generates the Fruit Basket mini-game's pixel art (the falling fruits themselves are the match-3
## tiles, assets/match3/fruits.png). Run from the project folder:
##   godot --headless --path . --script res://tools/generate_basket_assets.gd
## Files are drawn only when missing, so hand touch-ups stay: delete one to have it drawn again.
## Output, in assets/basket/ (the game shows everything at 3x):
##   catcher.png      the cat with its basket, 8 columns x 5 cats of 48x56, feet at (24, 54).
##                    0 and 1 waiting, 2-5 running, 6 caught one, 7 hit by a bomb.
##   basket_back.png  the inside of the basket, one 48x56 frame. It goes behind the caught fruit,
##                    the catcher in front of it.
##   bomb.png         2 frames of 24x24 (the fuse sparks).
##   canopy.png, hills.png, grass.png   backdrop strips that repeat sideways.
##   cloud.png

const OUT_DIR := "res://assets/basket/"
const W := 48
const H := 56
const COLUMNS := 8
const LINE := Color("#2A1F1A")
## The same five cats as on the island (see CATS in generate_merge_assets.gd).
const CATS := [
	{"fur": "#F2A24A", "mark": "#C8742A", "belly": "#FFE3C2", "collar": "#4FA6E2", "eyes": "#2B2B33", "style": "tabby"},
	{"fur": "#4A4A5C", "mark": "#35353F", "belly": "#5C5C70", "collar": "#F2545B", "eyes": "#FFD84A", "style": "plain"},
	{"fur": "#F4F1EC", "mark": "#D9D2C8", "belly": "#FFFFFF", "collar": "#8CD14A", "eyes": "#3584C2", "style": "plain"},
	{"fur": "#9AA3B0", "mark": "#6F7886", "belly": "#D9DEE5", "collar": "#B76CE0", "eyes": "#2B2B33", "style": "tabby"},
	{"fur": "#F4F1EC", "mark": "#F2A24A", "belly": "#FFFFFF", "collar": "#FFD04A", "eyes": "#2B2B33", "style": "calico"},
]
const WEAVE := Color("#D9A05A")
const WEAVE_DARK := Color("#B0763C")
const WEAVE_LIGHT := Color("#F3CB88")
const INSIDE := Color("#6E4428")

var _img: Image


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	_save(_make_catcher(), "catcher.png")
	_save(_make_basket_back(), "basket_back.png")
	_save(_make_bomb(), "bomb.png")
	_save(_make_canopy(), "canopy.png")
	_save(_make_hills(), "hills.png")
	_save(_make_grass(), "grass.png")
	_save(_make_cloud(), "cloud.png")
	print("Fruit Basket art written to ", OUT_DIR)
	quit()


func _save(img: Image, file_name: String) -> void:
	if FileAccess.file_exists(OUT_DIR + file_name):
		return
	var err := img.save_png(ProjectSettings.globalize_path(OUT_DIR + file_name))
	if err != OK:
		push_error("Could not save %s (%d)" % [file_name, err])


# --- Helpers (all draw on _img) ------------------------------------------------------------------

func _canvas(w: int, h: int) -> Image:
	_img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	_img.fill(Color(0, 0, 0, 0))
	return _img


func _put(x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < _img.get_width() and y < _img.get_height():
		_img.set_pixel(x, y, c)


func _rect(x0: int, y0: int, x1: int, y1: int, c: Color) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			_put(x, y, c)


func _ellipse(cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	for y in range(floori(cy - ry), ceili(cy + ry) + 1):
		for x in range(floori(cx - rx), ceili(cx + rx) + 1):
			if Vector2((float(x) + 0.5 - cx) / rx, (float(y) + 0.5 - cy) / ry).length() <= 1.0:
				_put(x, y, c)


## A dark line around everything drawn so far.
func _outline(col: Color) -> void:
	var src := _img.duplicate() as Image
	for y in range(src.get_height()):
		for x in range(src.get_width()):
			if src.get_pixel(x, y).a > 0.5:
				continue
			for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var n := Vector2i(x, y) + (o as Vector2i)
				if n.x >= 0 and n.y >= 0 and n.x < src.get_width() and n.y < src.get_height() and src.get_pixelv(n).a > 0.5:
					_img.set_pixel(x, y, col)
					break


# --- The cat --------------------------------------------------------------------------------------

func _make_catcher() -> Image:
	var sheet := Image.create(W * COLUMNS, H * CATS.size(), false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for row in range(CATS.size()):
		for col in range(COLUMNS):
			var img := _canvas(W, H)
			_cat(CATS[row], col)
			sheet.blit_rect(img, Rect2i(0, 0, W, H), Vector2i(col * W, row * H))
	return sheet


## Seen from the front, the basket on its head and two short paws up beside the cheeks (kiki doesn't like
## long arms). The basket stays put in every frame, so what's drawn inside it lines up.
func _cat(c: Dictionary, col: int) -> void:
	var fur := Color(c["fur"])
	var dark := fur.darkened(0.2)
	var mark := Color(c["mark"])
	var belly := Color(c["belly"])
	var style := String(c["style"])
	var tip := mark if style != "plain" else dark
	var pink := Color("#FF9DB5")
	var running := col >= 2 and col <= 5
	var step: int = col - 2 if running else -1
	var low := 1 if col == 1 or step == 1 or step == 3 or col == 6 else 0  # The body dips a pixel.

	# Tail, behind everything: swings from side to side.
	var swing: int = [0, 1, 2, 1, 0, 1, 2, 0][col]
	_rect(30, 48, 37, 50, fur)
	_rect(36, 43, 38, 50, fur)
	_rect(37 + swing, 39, 39 + swing, 44, fur)
	_rect(37 + swing, 37, 39 + swing, 39, tip)
	# Legs and feet: lifted in turn while running.
	var lift_l := 3 if step == 0 else 0
	var lift_r := 3 if step == 2 else 0
	_rect(17, 47, 22, 53 - lift_l, dark if lift_l > 0 else fur)
	_rect(25, 47, 30, 53 - lift_r, dark if lift_r > 0 else fur)
	_rect(16, 52 - lift_l, 22, 53 - lift_l, belly)
	_rect(25, 52 - lift_r, 31, 53 - lift_r, belly)
	# Body, with a light tummy.
	_ellipse(24.0, 43.0 + low, 9.0, 8.5, fur)
	_ellipse(24.0, 46.5 + low, 5.0, 4.5, belly)
	if style == "tabby":
		for y in [44, 47]:
			_rect(15, y + low, 17, y + low, mark)
			_rect(30, y + low, 32, y + low, mark)
	elif style == "calico":
		_ellipse(30.0, 45.0 + low, 2.5, 3.5, mark)
	_outline(LINE)

	# Head, over the arms, on a layer of its own so it gets its own outline.
	var under := _img
	_canvas(W, H)
	var top := low - 3  # Its head reaches up into the bottom of the basket.
	var hy := 30.5 + top
	for side in [-1, 1]:  # Ears.
		for k in range(6):
			# A triangle leaning outwards, clear of the basket's bottom corners.
			var tip_x: int = 24 + int(side) * 13 - (1 if side > 0 else 0)
			var inner: int = tip_x - int(side) * (k + 1)
			_rect(mini(tip_x, inner), 18 + top + k, maxi(tip_x, inner), 18 + top + k, fur)
			if k >= 2:
				_rect(mini(tip_x - int(side), inner + int(side)), 18 + top + k, maxi(tip_x - int(side), inner + int(side)), 18 + top + k, pink)
	_ellipse(24.0, hy, 13.0, 9.5, fur)
	if style == "tabby":
		_rect(23, 21 + top, 24, 25 + top, mark)
		_rect(19, 22 + top, 20, 24 + top, mark)
		_rect(27, 22 + top, 28, 24 + top, mark)
		for y in [30, 33]:
			_rect(11, y + top, 13, y + top, mark)
			_rect(34, y + top, 36, y + top, mark)
	elif style == "calico":
		for y in range(21, 30):
			for x in range(10, 21):
				if _img.get_pixel(x, y + top).is_equal_approx(fur) and x + y < 47:
					_put(x, y + top, mark)
		for y in range(21, 27):
			for x in range(30, 38):
				if _img.get_pixel(x, y + top).is_equal_approx(fur) and x - y > 7:
					_put(x, y + top, Color("#3A3A48"))
	_ellipse(24.0, 35.0 + top, 5.5, 3.5, belly)
	_rect(23, 33 + top, 24, 33 + top, pink)
	var ey := 28 + top
	var lid := Color("#1E1E26") if fur.get_luminance() > 0.35 else Color("#F5F1E8")
	match col:
		6:
			# Delighted: eyes shut tight, mouth wide open.
			for ex in [16, 28]:
				_rect(ex, ey + 2, ex, ey + 3, lid)
				_rect(ex + 1, ey + 1, ex + 2, ey + 1, lid)
				_rect(ex + 3, ey + 2, ex + 3, ey + 3, lid)
			_rect(21, 35 + top, 26, 36 + top, Color("#B5384F"))
			_rect(22, 37 + top, 25, 37 + top, Color("#FF6F8E"))
		7:
			# Crossed eyes, wobbly mouth and soot on the face.
			for ex in [16, 28]:
				for k in range(4):
					_put(ex + k, ey + k, lid)
					_put(ex + 3 - k, ey + k, lid)
			for x in range(21, 27):
				_put(x, 36 + top + (x % 2), LINE)
			for s in [[13, 31], [14, 32], [33, 23], [34, 24], [33, 24], [31, 33], [32, 33]]:
				_put(int(s[0]), int(s[1]) + 2 + top, Color("#4A4A52"))
		_:
			# Looking up: pupils at the top of big round eyes.
			for ex in [16, 28]:
				_rect(ex, ey, ex + 3, ey + 4, Color("#FFFFFF"))
				_rect(ex, ey, ex + 3, ey + 2, Color(c["eyes"]))
				_rect(ex + 1, ey, ex + 2, ey + 2, Color("#1E1E26"))
				_put(ex + 1, ey, Color.WHITE)
			_put(21, 35 + top, LINE)  # A little "w" of a smile.
			_put(26, 35 + top, LINE)
			_rect(22, 36 + top, 22, 36 + top, LINE)
			_rect(25, 36 + top, 25, 36 + top, LINE)
			_rect(23, 35 + top, 24, 35 + top, LINE)
	# Whiskers and cheeks.
	for x in [13, 33]:
		_rect(x, 34 + top, x + 1, 34 + top, pink)
	# Collar and bell.
	_rect(18, 38 + low, 29, 39 + low, Color(c["collar"]))
	_rect(23, 39 + low, 24, 41 + low, Color("#FFD84A"))
	_put(24, 41 + low, Color("#C8961E"))
	_outline(LINE)
	under.blend_rect(_img, Rect2i(0, 0, W, H), Vector2i.ZERO)

	# The basket's front, then the paws.
	_canvas(W, H)
	_basket_front()
	_outline(LINE)
	# The front rim stops at the opening: no line across the inside.
	under.blend_rect(_img, Rect2i(0, 0, W, H), Vector2i.ZERO)
	_canvas(W, H)
	for side in [-1, 1]:
		var up: float = 1.0 if (step == 0 and side < 0) or (step == 2 and side > 0) or col == 6 else 0.0
		for k in range(5):
			_ellipse(24.0 + side * (9.5 + 1.2 * k), 41.5 + low - (1.1 + 0.25 * up) * k, 3.0, 3.0, fur if side < 0 else dark)
		_ellipse(24.0 + side * 14.5, 36.5 + low - up, 3.2, 3.0, belly if style != "plain" else fur.lightened(0.12))
	_outline(LINE)
	under.blend_rect(_img, Rect2i(0, 0, W, H), Vector2i.ZERO)
	_img = under


## Woven front of the basket: a curved rim across the full width, narrowing towards the bottom.
func _basket_front() -> void:
	for x in range(5, 43):
		var d := (float(x) + 0.5 - 24.0) / 19.0
		var rim := 7 + roundi(3.0 * sqrt(maxf(1.0 - d * d, 0.0)))
		for y in range(rim, 18):
			var half := 19.0 - 0.7 * float(y - 7)
			var bottom := 17 - roundi(2.0 * d * d)
			if absf(float(x) + 0.5 - 24.0) > half or y > bottom:
				continue
			var col := WEAVE
			if y <= rim + 1:
				col = WEAVE_LIGHT if y == rim else WEAVE
			elif y == rim + 2:
				col = WEAVE_DARK
			else:
				# Over-and-under weave: blocks of 4x2 that swap on every row.
				var cell := posmod((x - 1) / 4 + (y - rim) / 2, 2)
				col = WEAVE if cell == 0 else WEAVE_DARK
				if cell == 0 and posmod(y - rim, 2) == 1 and posmod(x - 1, 4) != 3:
					col = WEAVE_LIGHT.lerp(WEAVE, 0.4)
			_put(x, y, col)


func _make_basket_back() -> Image:
	var img := _canvas(W, H)
	_ellipse(24.0, 7.5, 19.0, 4.5, WEAVE)
	_ellipse(24.0, 8.5, 17.5, 4.0, INSIDE)
	_rect(8, 9, 39, 12, INSIDE)
	_outline(LINE)
	return img


# --- Bomb -----------------------------------------------------------------------------------------

func _make_bomb() -> Image:
	var sheet := Image.create(48, 24, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for f in range(2):
		var img := _canvas(24, 24)
		_ellipse(11.0, 14.0, 8.4, 8.4, Color("#3B3F52"))
		_ellipse(10.0, 13.0, 6.4, 6.4, Color("#50566E"))
		_rect(6, 10, 8, 11, Color("#C9D2E6"))
		_rect(6, 12, 6, 13, Color("#C9D2E6"))
		_rect(13, 5, 17, 7, Color("#8D94AA"))  # Cap.
		_rect(13, 7, 17, 7, Color("#666C82"))
		# A warning skull would be too small to read: a red band does it.
		for x in range(3, 20):
			if _img.get_pixel(x, 16).a > 0.5:
				_rect(x, 16, x, 18, Color("#E8404A") if x < 15 else Color("#B3283A"))
		_rect(16, 3, 17, 4, Color("#E3B878"))  # Fuse.
		_outline(Color("#1B1D29"))
		if f == 0:
			_rect(18, 1, 20, 3, Color("#FFD84A"))
			_put(19, 2, Color.WHITE)
			for s in [[19, 0], [21, 2], [17, 1], [20, 4]]:
				_put(int(s[0]), int(s[1]), Color("#FF8A2E"))
		else:
			_rect(18, 2, 19, 3, Color("#FF8A2E"))
			_put(18, 2, Color("#FFD84A"))
			for s in [[17, 0], [21, 0], [21, 4], [22, 2]]:
				_put(int(s[0]), int(s[1]), Color("#FFD84A"))
		sheet.blit_rect(img, Rect2i(0, 0, 24, 24), Vector2i(f * 24, 0))
	return sheet


# --- Backdrop -------------------------------------------------------------------------------------

const LEAVES := {"line": Color("#1F5130"), "deep": Color("#2B7440"), "dark": Color("#3B9648"), "mid": Color("#57B94F"), "light": Color("#85D85F"), "hi": Color("#B9F07F")}


## A clump of leaves lit from above (as the island's bushes), wrapping round the strip's sides.
func _clump(cx: float, cy: float, rx: float, ry: float) -> void:
	var w := _img.get_width()
	for y in range(floori(cy - ry) - 1, ceili(cy + ry) + 2):
		for x in range(floori(cx - rx) - 1, ceili(cx + rx) + 2):
			var px := float(x) + 0.5 - cx
			var py := float(y) + 0.5 - cy
			var r := Vector2(px / rx, py / ry).length()
			if r > 1.0 or y < 0 or y >= _img.get_height():
				continue
			var t := (fposmod(px + 2.0, 6.0) - 3.0) / 3.0
			var shade := 0.3 * px / rx + 0.9 * py / ry + 0.22 * (t * t - 0.5)
			var key := "deep"
			if r > 1.0 - 1.2 / minf(rx, ry):
				key = "line" if py > 0.0 else "deep"
			elif shade < -0.6:
				key = "light"
			elif shade < 0.05:
				key = "mid"
			elif shade < 0.55:
				key = "dark"
			_put(posmod(x, w), y, LEAVES[key])


## The treetops the fruit falls from: hangs down from the top of the screen, apples in it.
func _make_canopy() -> Image:
	var img := _canvas(160, 64)
	_rect(0, 0, 159, 30, LEAVES["deep"])
	# Bunches of round clumps in three rows, the lowest ones hanging at different heights.
	for i in range(8):
		_clump(float(i) * 20.0 + 4.0, 10.0 + float(i % 2) * 5.0, 13.0, 11.0)
	for i in range(8):
		_clump(float(i) * 20.0 + 13.0, 26.0 + float((i * 5) % 3) * 2.0, 13.0, 11.5)
	for i in range(8):
		_clump(float(i) * 20.0 + 3.0, 39.0 + [0.0, 6.0, 2.0, 8.0, 3.0, 9.0, 1.0, 5.0][i], 12.5, 11.5)
	for a in [[18, 38], [47, 46], [77, 36], [104, 47], [136, 42], [150, 24], [60, 22], [118, 26]]:
		var x := int(a[0])
		var y := int(a[1])
		_ellipse(x, y, 5.0, 4.8, LEAVES["line"])
		_ellipse(x, y, 4.0, 3.8, Color("#E8404A"))
		_ellipse(x + 1.0, y + 1.5, 2.5, 2.0, Color("#B3283A"))
		_rect(x - 2, y - 2, x - 1, y - 1, Color("#FFA39B"))
		_rect(x, y - 6, x, y - 4, Color("#6E4428"))
	return img


## Two rows of soft far-off hills with little round trees along them.
func _make_hills() -> Image:
	var img := _canvas(240, 72)
	for x in range(240):
		var a := float(x) / 240.0 * TAU
		var far := 16 + roundi(7.0 * sin(a * 2.0) + 4.0 * sin(a * 3.0 + 1.0))
		_rect(x, far, x, 71, Color("#A9E3C0"))
		_rect(x, far, x, far + 1, Color("#C4F0D2"))
	for t in [[22, 24], [32, 21], [88, 26], [150, 15], [160, 17], [214, 20]]:
		_ellipse(float(t[0]), float(t[1]), 6.0, 6.0, Color("#86CFA4"))
		_ellipse(float(t[0]) - 1.0, float(t[1]) - 1.5, 4.0, 3.5, Color("#9BDDB4"))
	for x in range(240):
		var a := float(x) / 240.0 * TAU
		var near := 44 + roundi(6.0 * sin(a + 2.0) + 4.0 * sin(a * 3.0))
		_rect(x, near, x, 71, Color("#8FDB8A"))
		_rect(x, near, x, near + 1, Color("#B0EBA2"))
	return img


## The ground the cat runs on: a grassy lip with tufts, over soil with a few stones.
func _make_grass() -> Image:
	var img := _canvas(96, 96)
	_rect(0, 4, 95, 95, Color("#B9784A"))
	_rect(0, 4, 95, 17, Color("#6CC64F"))
	_rect(0, 4, 95, 6, Color("#A2E67C"))
	for x in range(96):
		var drip: int = 18 + [0, 2, 3, 1, 0, 1, 3, 2][(x / 3) % 8]
		_rect(x, 18, x, drip, Color("#4E9A3C"))
		_put(x, drip + 1, Color("#8A5236"))
	for t in [6, 21, 40, 58, 79]:  # Tufts sticking up.
		_rect(t, 2, t, 4, Color("#A2E67C"))
		_rect(t + 2, 1, t + 2, 4, Color("#8DDB69"))
		_rect(t + 4, 3, t + 4, 4, Color("#A2E67C"))
	for t in [[12, 11], [33, 13], [50, 10], [68, 12], [88, 13]]:
		_rect(int(t[0]), int(t[1]), int(t[0]) + 2, int(t[1]), Color("#56AD3D"))
	for s in [[14, 34, 4], [52, 44, 5], [80, 32, 3], [30, 60, 4], [70, 70, 5], [8, 82, 3]]:
		_ellipse(float(s[0]), float(s[1]), float(s[2]) + 1.0, float(s[2]) * 0.7 + 1.0, Color("#94593A"))
		_ellipse(float(s[0]) - 0.5, float(s[1]) - 0.5, float(s[2]), float(s[2]) * 0.7, Color("#D59A63"))
	return img


func _make_cloud() -> Image:
	var img := _canvas(56, 24)
	for b in [[14.0, 16.0, 11.0, 6.5], [28.0, 11.0, 12.0, 10.0], [42.0, 16.0, 11.0, 6.5]]:
		_ellipse(b[0], b[1], b[2], b[3], Color("#E3F6FF"))
	for b in [[14.0, 14.5, 10.0, 5.0], [27.0, 9.5, 11.0, 8.5], [41.0, 14.5, 10.0, 5.0]]:
		_ellipse(b[0], b[1], b[2], b[3], Color.WHITE)
	return img
