extends SceneTree

## Generates the Café Rush mini-game's pixel art. Run from the project folder:
##   godot --headless --path . --script res://tools/generate_cafe_assets.gd
## Files are drawn only when missing, so hand touch-ups stay: delete one to have it drawn again.
## Output, in assets/cafe/ (the game shows most of it at 4x):
##   guests.png       the cats behind the counter, 5 columns x 5 cats of 48x48, paws on the counter
##                    at the bottom. 0 waiting, 1 blinking, 2 impatient, 3 angry, 4 delighted.
##   ingredients.png  9 of 24x24 (CafeRush.COFFEE and so on).
##   dishes.png       what the orders make, one 32x32 per line of CafeRush.MENU.
##   wall.png         120x140, repeats sideways: striped wallpaper over wood panels.
##   decor.png        180x64, once in the middle of the wall: shelves and the menu board.
##   bunting.png      60x16, repeats sideways: a rope of flags. The board hangs from it, so both
##                    pictures start at the same height.
##   counter.png      48x64, repeats sideways: the counter top (12 px) and its front.

const OUT_DIR := "res://assets/cafe/"
const GUEST := 48
const LINE := Color("#2A1F1A")
const INK := Color("#4A2A2E")  # Around food, softer than the cats' line.
const WHITE := Color("#FFFFFF")
const CLEAR := Color(0, 0, 0, 0)
## The same five cats as on the island (see CATS in generate_merge_assets.gd), each with something
## of its own to wear.
const CATS := [
	{"fur": "#F2A24A", "shade": "#DB8636", "light": "#FFBE6E", "mark": "#C8742A", "belly": "#FFE3C2", "wear": "#4FA6E2", "wear_d": "#2F7DB8", "eyes": "#5FA83C", "eyes_d": "#3B7A2A", "style": "tabby", "outfit": "bandana"},
	{"fur": "#4A4A5C", "shade": "#393948", "light": "#5E5E74", "mark": "#35353F", "belly": "#66667C", "wear": "#F2545B", "wear_d": "#B8323F", "eyes": "#FFD84A", "eyes_d": "#E09A20", "style": "plain", "outfit": "bow"},
	{"fur": "#F4F1EC", "shade": "#D8D0C8", "light": "#FFFFFF", "mark": "#D9D2C8", "belly": "#FFFFFF", "wear": "#8CD14A", "wear_d": "#5E9E2C", "eyes": "#5CB2F0", "eyes_d": "#2C74B8", "style": "plain", "outfit": "collar"},
	{"fur": "#9AA3B0", "shade": "#7E8896", "light": "#B4BCC8", "mark": "#6F7886", "belly": "#DDE2E9", "wear": "#B76CE0", "wear_d": "#8646AE", "eyes": "#F0B040", "eyes_d": "#C07820", "style": "tabby", "outfit": "scarf"},
	{"fur": "#F4F1EC", "shade": "#D8D0C8", "light": "#FFFFFF", "mark": "#F2A24A", "belly": "#FFFFFF", "wear": "#FFD04A", "wear_d": "#D89A20", "eyes": "#6FBF5A", "eyes_d": "#3F8A3A", "style": "calico", "outfit": "ribbon"},
]
const PATCH := Color("#3A3A48")  # The calico's dark ear.
const CHEEK := Color("#FF9DB5")
# Shades run dark, middle, light, shine.
const RED := [Color("#B3283A"), Color("#E8404A"), Color("#F8685E"), Color("#FFB3A6")]
const LEAF := [Color("#2F7D38"), Color("#4FB046"), Color("#7ED35C"), Color("#B8F08C")]
const BEAN := [Color("#5A3024"), Color("#85492F"), Color("#A8694A"), Color("#D49A72")]
const CHOC := [Color("#4E2A22"), Color("#74402E"), Color("#9A5C40"), Color("#C48A64")]
const SPONGE := [Color("#D99F57"), Color("#F2C278"), Color("#FBDD9E"), Color("#FFF0C8")]
const CREAM := [Color("#E2C9B4"), Color("#FBEFDF"), Color("#FFFBF4"), Color("#FFFFFF")]
const HONEY := [Color("#DB7E18"), Color("#FFAE2A"), Color("#FFCB57"), Color("#FFEBA8")]
const LEMON := [Color("#E0A81E"), Color("#FFD93B"), Color("#FFEC7A"), Color("#FFFBD6")]
const PINK := [Color("#E8739C"), Color("#FF9DBE"), Color("#FFBFD4"), Color("#FFE3EC")]
const GLASS := [Color("#A9CDE2"), Color("#D3EAF7"), Color("#EDF8FF"), Color("#FFFFFF")]
const CHINA := [Color("#B9C6D6"), Color("#E9EFF5"), Color("#FFFFFF"), Color("#FFFFFF")]
const TERRA := [Color("#A8463A"), Color("#D9674F"), Color("#EF8A6C"), Color("#FFC3A8")]
const BLUE := [Color("#2F7DB8"), Color("#4FA6E2"), Color("#8CC8FF"), Color("#D2ECFF")]
const TEA := [Color("#C0702A"), Color("#E8963C"), Color("#F7B45E"), Color("#FFDDA0")]
const MILK_TEA := [Color("#B07A4C"), Color("#D3A071"), Color("#E6BE94"), Color("#F8E0C4")]
const WOOD := [Color("#8A5A36"), Color("#B47A48"), Color("#D9A066"), Color("#F7D2A4")]
const SEED := Color("#FFE9A8")

var _img: Image


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	_save(_make_guests(), "guests.png")
	_save(_make_strip(9, 24, _ingredient), "ingredients.png")
	_save(_make_strip(9, 32, _dish), "dishes.png")
	_save(_make_wall(), "wall.png")
	_save(_make_decor(), "decor.png")
	_save(_make_bunting(), "bunting.png")
	_save(_make_counter(), "counter.png")
	print("Cafe Rush art written to ", OUT_DIR)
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
	_img.fill(CLEAR)
	return _img


func _put(x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < _img.get_width() and y < _img.get_height():
		_img.set_pixel(x, y, c)


func _at(x: int, y: int) -> Color:
	if x >= 0 and y >= 0 and x < _img.get_width() and y < _img.get_height():
		return _img.get_pixel(x, y)
	return CLEAR


func _rect(x0: int, y0: int, x1: int, y1: int, c: Color) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			_put(x, y, c)


func _dots(points: Array, c: Color) -> void:
	for p in points:
		_put(int(p[0]), int(p[1]), c)


func _ellipse(cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	for y in range(floori(cy - ry), ceili(cy + ry) + 1):
		for x in range(floori(cx - rx), ceili(cx + rx) + 1):
			if Vector2((float(x) + 0.5 - cx) / rx, (float(y) + 0.5 - cy) / ry).length() <= 1.0:
				_put(x, y, c)


## A rounded, lit shape: light from the top left. `angle` turns it.
func _ball(cx: float, cy: float, rx: float, ry: float, tones: Array, angle: float = 0.0) -> void:
	var far := ceili(maxf(rx, ry)) + 1
	for y in range(floori(cy) - far, ceili(cy) + far + 1):
		for x in range(floori(cx) - far, ceili(cx) + far + 1):
			var v := Vector2(float(x) + 0.5 - cx, float(y) + 0.5 - cy).rotated(-angle)
			if Vector2(v.x / rx, v.y / ry).length() > 1.0:
				continue
			var d := Vector2((float(x) + 0.5 - cx) / rx, (float(y) + 0.5 - cy) / ry).distance_to(Vector2(-0.35, -0.4))
			_put(x, y, tones[2] if d < 0.5 else (tones[1] if d < 1.08 else tones[0]))


func _poly(points: Array, c: Color) -> void:
	var shape := PackedVector2Array()
	for p in points:
		shape.append(Vector2(float(p[0]), float(p[1])))
	for y in range(_img.get_height()):
		for x in range(_img.get_width()):
			if Geometry2D.is_point_in_polygon(Vector2(float(x) + 0.5, float(y) + 0.5), shape):
				_put(x, y, c)


## A pointed leaf from its stalk to its tip, lit on one side of the vein.
func _leaf(from: Vector2, to: Vector2, half: float, tones: Array) -> void:
	var along := (to - from).normalized()
	var length := from.distance_to(to)
	for y in range(_img.get_height()):
		for x in range(_img.get_width()):
			var v := Vector2(float(x) + 0.5, float(y) + 0.5) - from
			var t := v.dot(along) / length
			if t < 0.0 or t > 1.0:
				continue
			var side := v.dot(along.orthogonal())
			var wide := half * pow(sin(PI * pow(t, 0.8)), 0.75)
			if absf(side) > wide + 0.3:
				continue
			var c: Color = tones[1] if side > 0.0 else tones[2]
			if absf(side) < 0.55 and t < 0.8:
				c = tones[0]
			_put(x, y, c)


## A dark line around everything drawn so far, tinted by what it goes around.
func _outline(col: Color, tint: float = 0.35) -> void:
	var src := _img.duplicate() as Image
	for y in range(src.get_height()):
		for x in range(src.get_width()):
			if src.get_pixel(x, y).a > 0.5:
				continue
			for o in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]:
				var n := Vector2i(x, y) + (o as Vector2i)
				if n.x >= 0 and n.y >= 0 and n.x < src.get_width() and n.y < src.get_height() and src.get_pixelv(n).a > 0.5:
					_img.set_pixel(x, y, col.lerp(src.get_pixelv(n).darkened(0.6), tint))
					break


## `count` pictures of size x size side by side, each drawn by draw(index).
func _make_strip(count: int, size: int, draw: Callable) -> Image:
	var sheet := Image.create(size * count, size, false, Image.FORMAT_RGBA8)
	for i in range(count):
		_canvas(size, size)
		draw.call(i)
		sheet.blit_rect(_img, Rect2i(0, 0, size, size), Vector2i(i * size, 0))
	return sheet


# --- The cats -------------------------------------------------------------------------------------

func _make_guests() -> Image:
	var sheet := Image.create(GUEST * 5, GUEST * CATS.size(), false, Image.FORMAT_RGBA8)
	for row in range(CATS.size()):
		for col in range(5):
			_canvas(GUEST, GUEST)
			_guest(CATS[row], col)
			sheet.blit_rect(_img, Rect2i(0, 0, GUEST, GUEST), Vector2i(col * GUEST, row * GUEST))
	return sheet


## A rect and its mirror image on the other half of the cat.
func _both(x0: int, y0: int, x1: int, y1: int, c: Color) -> void:
	_rect(x0, y0, x1, y1, c)
	_rect(GUEST - 1 - x1, y0, GUEST - 1 - x0, y1, c)


## Swaps one colour for another inside a box.
func _recolor(box: Rect2i, from: Color, to: Color, inside: Callable) -> void:
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			if _at(x, y).is_equal_approx(from) and inside.call(x, y):
				_put(x, y, to)


## Head, shoulders and paws from the front.
func _guest(c: Dictionary, mood: int) -> void:
	var fur := Color(c["fur"])
	var shade := Color(c["shade"])
	var light := Color(c["light"])
	var mark := Color(c["mark"])
	var belly := Color(c["belly"])
	var wear := Color(c["wear"])
	var wear_d := Color(c["wear_d"])
	var style := String(c["style"])
	var outfit := String(c["outfit"])

	# Shoulders and tummy, down to the counter.
	_ellipse(24.0, 46.0, 13.0, 14.0, shade)
	_ellipse(23.0, 45.5, 11.5, 13.0, fur)
	_ellipse(24.0, 45.0, 6.5, 9.0, belly)
	if style == "tabby":
		_both(12, 39, 14, 39, mark)
		_both(11, 42, 14, 42, mark)
	elif style == "calico":
		_ellipse(33.0, 41.0, 3.0, 4.0, mark)
	_outline(LINE, 0.2)
	# Paws on the counter.
	var body := _img
	_canvas(GUEST, GUEST)
	for px in [16.0, 32.0]:
		_ellipse(px, 45.0, 4.4, 3.6, shade)
		_ellipse(px - 0.5, 44.6, 3.9, 3.2, belly if style != "plain" else fur)
	_outline(LINE, 0.2)
	for px in [16, 32]:
		_rect(px - 2, 45, px - 2, 47, shade)
		_rect(px + 1, 45, px + 1, 47, shade)
	body.blend_rect(_img, Rect2i(0, 0, GUEST, GUEST), Vector2i.ZERO)

	_canvas(GUEST, GUEST)
	_ears(c, mood)
	# A wide head with full cheeks, shaded underneath.
	_ellipse(24.0, 20.0, 16.5, 12.5, shade)
	_ellipse(24.0, 23.5, 18.5, 10.0, shade)
	_ellipse(24.0, 19.0, 16.5, 12.0, fur)
	_ellipse(24.0, 22.0, 18.0, 9.8, fur)
	_ellipse(20.0, 13.5, 9.0, 4.2, light)
	_ellipse(20.5, 14.8, 9.6, 4.2, fur)
	if style == "tabby":
		_rect(23, 8, 24, 13, mark)
		_both(19, 9, 20, 12, mark)
		_both(16, 10, 16, 11, mark)
		_both(6, 20, 9, 20, mark)
		_both(6, 23, 8, 23, mark)
	elif style == "calico":
		var orange := func(x: int, y: int) -> bool: return Vector2(float(x) - 11.0, (float(y) - 11.0) * 1.1).length() < 11.0
		_recolor(Rect2i(0, 0, 24, 30), fur, mark, orange)
		_recolor(Rect2i(0, 0, 24, 30), light, Color("#FFBE6E"), orange)
		_recolor(Rect2i(0, 0, 24, 30), shade, Color("#DB8636"), orange)
		var dark := func(x: int, y: int) -> bool: return Vector2(float(x) - 38.0, float(y) - 7.0).length() < 9.0
		for from in [fur, light, shade]:
			_recolor(Rect2i(26, 0, 22, 24), from, PATCH, dark)
	# Muzzle: two soft puffs and a chin.
	_ellipse(20.8, 26.6, 4.2, 3.4, belly)
	_ellipse(27.2, 26.6, 4.2, 3.4, belly)
	_ellipse(24.0, 28.6, 3.6, 2.6, belly)
	_face(c, mood)
	_outline(LINE, 0.2)
	# Whiskers cross the outline.
	var hair := Color("#A9A9BC") if fur.get_luminance() < 0.35 else Color("#7A6A62")
	var lift := 1 if mood == 3 else 0
	_both(3, 24 - lift, 7, 24 - lift, hair)
	_both(4, 27, 8, 27, hair)
	_wear(outfit, wear, wear_d)
	body.blend_rect(_img, Rect2i(0, 0, GUEST, GUEST), Vector2i.ZERO)
	_img = body


## Up and pointed, or folded flat to the sides when it's angry.
func _ears(c: Dictionary, mood: int) -> void:
	var fur := Color(c["fur"])
	var shade := Color(c["shade"])
	var inner := Color("#F58CA6")
	for mirror in [false, true]:
		var outer := [[6, 18], [7, 5], [8, 2], [10, 2], [13, 5], [21, 10]]
		var pink := [[9.5, 14], [9.5, 6], [10.5, 5.5], [17, 10.5]]
		if mood == 3:
			outer = [[7, 20], [1.5, 10], [2, 8], [4, 7.5], [19, 9]]
			pink = [[9, 16], [5, 10.5], [6, 10], [15, 11]]
		if mirror:
			outer = outer.map(func(p: Array) -> Array: return [48.0 - float(p[0]), p[1]])
			pink = pink.map(func(p: Array) -> Array: return [48.0 - float(p[0]), p[1]])
		_poly(outer, fur)
		if mirror:  # The side away from the light.
			for y in range(24):
				for x in range(47, 24, -1):
					if _at(x, y).a > 0.5:
						_rect(x - 1, y, x, y, shade)
						break
		_poly(pink, inner)


func _face(c: Dictionary, mood: int) -> void:
	var fur := Color(c["fur"])
	var ink := Color("#1E1E26")
	var lid := ink if fur.get_luminance() > 0.35 else Color("#F5F1E8")
	var iris := Color(c["eyes"])
	var iris_d := Color(c["eyes_d"])
	# Blush.
	_both(8, 25, 11, 26, CHEEK)
	if mood == 4:
		_both(7, 25, 12, 26, CHEEK)
		_both(8, 27, 11, 27, CHEEK)
	# Eyes, 6 wide, from x 12 and x 30.
	var behind := _img.duplicate() as Image
	for ex in [12, 30]:
		match mood:
			1:
				_dots([[ex, 20], [ex + 5, 20]], lid)
				_rect(ex + 1, 21, ex + 4, 21, lid)
			4:  # Shut tight with joy.
				_rect(ex + 1, 17, ex + 4, 17, lid)
				_dots([[ex, 18], [ex + 1, 18], [ex + 4, 18], [ex + 5, 18], [ex, 19], [ex + 5, 19], [ex, 20], [ex + 5, 20]], lid)
			2:  # Bored: only the lower half is open.
				_rect(ex, 18, ex + 5, 18, lid)
				_rect(ex, 19, ex + 5, 21, ink)
				_rect(ex + 1, 22, ex + 4, 22, ink)
				_rect(ex + 1, 19, ex + 4, 21, iris)
				_rect(ex + 2, 19, ex + 3, 20, ink)
				_put(ex + 1, 19, WHITE)
			_:
				_rect(ex + 1, 15, ex + 4, 22, ink)
				_rect(ex, 16, ex + 5, 21, ink)
				_rect(ex + 1, 16, ex + 4, 21, iris_d)
				_rect(ex + 1, 19, ex + 4, 21, iris)
				_rect(ex + 2, 16, ex + 3, 20, ink)
				_rect(ex + 1, 16, ex + 2, 17, WHITE)
				_put(ex + 4, 20, WHITE)
				if mood == 3:  # The brow, sloping down to the nose, hides what's above it.
					for k in range(8):
						var x: int = ex - 1 + k if ex < 24 else ex + 6 - k
						var y := 14 + k / 2
						for above in range(14, y):
							_put(x, above, behind.get_pixel(x, above))
						_rect(x, y, x, y + 1, lid)
	# Nose and mouth.
	_rect(22, 23, 25, 23, Color("#F27A94"))
	_rect(23, 24, 24, 24, Color("#D95A78"))
	match mood:
		4:
			_rect(20, 26, 27, 26, ink)
			_rect(21, 27, 26, 28, Color("#A82E48"))
			_rect(22, 29, 25, 29, Color("#FF7F98"))
			_rect(22, 28, 25, 28, Color("#FF7F98"))
			_dots([[19, 25], [28, 25]], ink)
		2:
			_rect(21, 27, 26, 27, ink)
			_put(27, 28, ink)
		3:
			_rect(22, 26, 25, 26, ink)
			_dots([[21, 27], [26, 27], [20, 28], [27, 28]], ink)
		_:
			_rect(23, 25, 24, 25, ink)
			_dots([[22, 26], [25, 26], [18, 25], [29, 25]], ink)
			_rect(19, 26, 21, 26, ink)
			_rect(26, 26, 28, 26, ink)


## Something around the neck (the calico has its ribbon by the ear as well).
func _wear(outfit: String, col: Color, dark: Color) -> void:
	var gold := Color("#FFD84A")
	var under := _img
	_canvas(GUEST, GUEST)
	match outfit:
		"bandana":
			_rect(14, 33, 33, 34, col)
			_poly([[15, 35], [33, 35], [24, 43]], col)
			_rect(14, 34, 33, 34, dark)
			_dots([[20, 36], [24, 37], [28, 36], [23, 40]], WHITE)
		"bow":  # A bow tie: two wings and the knot, with a gap for the outline between them.
			for k in range(7):
				_both(13 + k, 32 + (k + 1) / 2, 13 + k, 41 - (k + 1) / 2, col)
				_both(13 + k, 40 - (k + 1) / 2, 13 + k, 41 - (k + 1) / 2, dark)
			_both(17, 36, 19, 37, dark)
			_rect(14, 34, 15, 34, Color("#FF9A96"))
			_rect(29, 35, 30, 35, Color("#FF9A96"))
			_rect(22, 34, 25, 39, col)
			_rect(22, 39, 25, 39, dark)
			_rect(23, 35, 23, 36, Color("#FF9A96"))
			_both(20, 35, 21, 38, LINE)
		"scarf":
			_rect(13, 32, 34, 35, col)
			_rect(13, 35, 34, 35, dark)
			_rect(27, 35, 31, 41, col)
			_rect(27, 38, 31, 38, WHITE)
			_rect(31, 35, 31, 41, dark)
			for x in [16, 20, 24]:
				_rect(x, 32, x, 34, WHITE)
		_:
			_rect(15, 33, 32, 34, col)
			_rect(15, 34, 32, 34, dark)
			_ellipse(24.0, 36.0, 2.2, 2.2, gold)
			_rect(23, 37, 24, 37, Color("#A87414"))
			_put(23, 35, WHITE)
	if outfit == "ribbon":
		_poly([[8, 5], [13, 8], [13, 10], [8, 13]], Color("#F2545B"))
		_poly([[19, 5], [14, 8], [14, 10], [19, 13]], Color("#F2545B"))
		_rect(12, 8, 14, 10, Color("#B8323F"))
	_outline(LINE, 0.2)
	under.blend_rect(_img, Rect2i(0, 0, GUEST, GUEST), Vector2i.ZERO)
	_img = under


# --- Ingredients (24x24) --------------------------------------------------------------------------

## A strawberry of any size, its middle at (cx, cy).
func _berry(cx: float, cy: float, r: float) -> void:
	for y in range(floori(cy - r), ceili(cy + r * 1.2) + 1):
		var t := (float(y) + 0.5 - (cy - r)) / (r * 2.2)
		if t < 0.0 or t > 1.0:
			continue
		var wide := r * minf(sqrt(minf(t * 5.0, 1.0)), 1.05 * pow(1.0 - t, 0.6) + 0.12 * (1.0 - t) + 0.1)
		for x in range(floori(cx - r), ceili(cx + r) + 1):
			var off := float(x) + 0.5 - cx
			if absf(off) > wide:
				continue
			var d := Vector2(off / r, t * 2.0 - 1.0).distance_to(Vector2(-0.4, -0.45))
			_put(x, y, RED[2] if d < 0.42 else (RED[1] if d < 1.05 else RED[0]))
	var x0 := int(cx)
	var top := roundi(cy - r)
	if r > 6.0:
		for p in [[-5, 6], [-1, 6], [3, 6], [-3, 9], [1, 9], [5, 9], [-1, 12], [3, 12], [0, 15]]:
			_put(x0 + int(p[0]), top + int(p[1]), SEED)
			_put(x0 + int(p[0]), top + int(p[1]) + 1, RED[0])
		_leaf(Vector2(cx, cy - r + 1.0), Vector2(cx - 8.0, cy - r + 3.5), 2.2, LEAF)
		_leaf(Vector2(cx, cy - r + 1.0), Vector2(cx + 8.0, cy - r + 3.5), 2.2, LEAF)
		_leaf(Vector2(cx, cy - r), Vector2(cx - 3.0, cy - r + 6.0), 1.8, LEAF)
		_leaf(Vector2(cx, cy - r), Vector2(cx + 4.0, cy - r + 6.0), 1.8, LEAF)
		_rect(x0 - 1, top - 2, x0, top, LEAF[1])
	else:
		for p in [[-2, 3], [1, 3], [-1, 5], [2, 5], [0, 7]]:
			_put(x0 + int(p[0]), top + int(p[1]), SEED)
		_rect(x0 - 3, top, x0 + 2, top, LEAF[1])
		_dots([[x0 - 4, top + 1], [x0 - 1, top + 1], [x0, top + 1], [x0 + 3, top + 1]], LEAF[1])
		_rect(x0 - 2, top, x0 - 1, top, LEAF[2])
		_rect(x0 - 1, top - 1, x0, top - 1, LEAF[0])


func _lemon_slice(cx: float, cy: float, r: float) -> void:
	_ellipse(cx, cy, r, r, LEMON[0])
	_ellipse(cx - 0.4, cy - 0.4, r - 0.6, r - 0.6, LEMON[1])
	_ellipse(cx, cy, r - 1.4, r - 1.4, LEMON[3])
	for y in range(floori(cy - r), ceili(cy + r) + 1):
		for x in range(floori(cx - r), ceili(cx + r) + 1):
			var v := Vector2(float(x) + 0.5 - cx, float(y) + 0.5 - cy)
			if v.length() > r - 2.3 or v.length() < 1.0:
				continue
			var spoke := false
			for k in range(4):
				if absf(v.dot(Vector2.from_angle(PI * 0.25 * float(k)))) < (0.6 if r > 7.0 else 0.45):
					spoke = true
			if not spoke:
				_put(x, y, LEMON[2] if v.x + v.y < -r * 0.35 else LEMON[1])


## A swirl of cream, widest at the bottom row `y`.
func _swirl(cx: float, y: float, r: float, tiers: int) -> void:
	for k in range(tiers):
		var wide := r * (1.0 - float(k) / (float(tiers) + 0.4))
		var at := y - float(k) * r * 0.42
		_ellipse(cx, at, wide, r * 0.36, CREAM[0])
		_ellipse(cx - 0.4, at - 0.8, wide - 0.4, r * 0.33, CREAM[1])
		_ellipse(cx - wide * 0.3, at - 1.0, wide * 0.5, r * 0.2, CREAM[3])
	var tip := y - float(tiers - 1) * r * 0.42 - r * 0.36
	_rect(int(cx) - 1, int(tip) - 1, int(cx), int(tip) + 1, CREAM[2])
	_put(int(cx), int(tip) - 2, CREAM[1])


func _ingredient(i: int) -> void:
	match i:
		0:  # Coffee: two beans, one in front of the other.
			for b in [[16.0, 8.4, 0.6], [8.4, 14.6, 0.6]]:
				var under := _img
				_canvas(24, 24)
				var c := Vector2(float(b[0]), float(b[1]))
				var turn := float(b[2])
				_ball(c.x, c.y, 5.2, 7.2, [BEAN[1], BEAN[2], Color("#BC7D58")], turn)
				# The crease, a lazy S from end to end.
				for k in range(-13, 14):
					var t := float(k) * 0.5
					var p := c + Vector2(sin(t * 0.5) * 1.5, t).rotated(turn)
					_put(floori(p.x), floori(p.y), BEAN[0])
				var shine := c + Vector2(-3.0, -2.0).rotated(turn)
				_rect(floori(shine.x), floori(shine.y), floori(shine.x), floori(shine.y) + 1, SEED)
				_outline(INK)
				under.blend_rect(_img, Rect2i(0, 0, 24, 24), Vector2i.ZERO)
				_img = under
		1:  # Milk: a carton with a folded top.
			_rect(5, 9, 14, 21, CHINA[2])
			_poly([[15, 9], [19, 8], [19, 20], [15, 22]], CHINA[0])
			_poly([[5, 9], [7, 4], [15, 4], [15, 9]], BLUE[2])
			_poly([[15, 4], [19, 8], [15, 9]], BLUE[0])
			_rect(7, 2, 15, 3, BLUE[1])
			_rect(7, 2, 15, 2, BLUE[2])
			# A splash of blue along the bottom and a drop.
			_rect(5, 17, 14, 21, BLUE[1])
			_poly([[15, 17], [19, 16], [19, 20], [15, 22]], BLUE[0])
			_rect(6, 16, 8, 16, BLUE[1])
			_rect(11, 16, 13, 16, BLUE[1])
			_rect(5, 21, 14, 21, BLUE[0])
			_ellipse(10.0, 13.4, 2.1, 2.1, BLUE[2])
			_rect(9, 10, 10, 12, BLUE[2])
			_put(9, 13, WHITE)
			_outline(INK)
		2:  # Tea: two leaves and a bud.
			_rect(11, 17, 12, 22, LEAF[0])
			_leaf(Vector2(12.0, 19.0), Vector2(1.5, 7.0), 4.0, LEAF)
			_leaf(Vector2(12.0, 19.0), Vector2(22.5, 7.0), 4.0, [LEAF[0], LEAF[2], LEAF[1]])
			_leaf(Vector2(12.0, 17.0), Vector2(12.0, 1.8), 3.4, [LEAF[1], LEAF[3], LEAF[2]])
			_outline(INK)
		3:
			_lemon_slice(12.0, 12.0, 10.4)
			_outline(INK)
		4:  # Honey: a round jar with a drip under the lid.
			_ball(12.0, 14.0, 9.6, 8.2, HONEY)
			_rect(5, 6, 18, 9, HONEY[1])
			_rect(17, 7, 18, 9, HONEY[0])
			_rect(6, 21, 17, 21, HONEY[0])
			_rect(5, 2, 18, 5, WOOD[2])
			_rect(5, 2, 18, 2, WOOD[3])
			_rect(5, 5, 18, 5, WOOD[1])
			_rect(4, 6, 19, 6, HONEY[0])
			# The label: a honeycomb cell.
			_poly([[8, 11], [16, 11], [18, 15], [16, 19], [8, 19], [6, 15]], CREAM[2])
			_poly([[10, 12.4], [14, 12.4], [16, 15], [14, 17.6], [10, 17.6], [8, 15]], HONEY[1])
			_rect(10, 13, 12, 13, HONEY[3])
			_dots([[4, 11], [4, 12], [4, 13], [5, 10]], HONEY[3])
			_outline(INK)
		5:
			_berry(12.0, 11.8, 8.8)
			_outline(INK)
		6:  # Chocolate: a bar half out of its wrapper.
			_rect(5, 1, 18, 14, CHOC[1])
			for y in [1, 6, 11]:
				for x in [5, 12]:
					_rect(x, y, x + 6, y + 4, CHOC[1])
					_rect(x, y, x + 6, y, CHOC[2])
					_rect(x, y, x, y + 4, CHOC[2])
					_rect(x + 6, y + 1, x + 6, y + 4, CHOC[0])
					_rect(x + 1, y + 4, x + 6, y + 4, CHOC[0])
					_rect(x + 2, y + 2, x + 3, y + 2, CHOC[3])
			_rect(4, 13, 19, 22, RED[1])
			for x in [4, 8, 12, 16]:  # Torn foil.
				_dots([[x, 12], [x + 1, 11], [x + 1, 12], [x + 2, 12]], GLASS[2])
				_put(x + 3, 12, GLASS[0])
			_rect(4, 13, 19, 13, GLASS[1])
			_rect(18, 14, 19, 22, RED[0])
			_rect(4, 14, 4, 21, RED[2])
			_rect(4, 16, 19, 19, HONEY[2])
			_rect(18, 16, 19, 19, HONEY[0])
			_rect(8, 17, 15, 18, CHOC[1])
			_outline(INK)
		7:  # Sponge: a round golden cake.
			_ellipse(12.0, 17.0, 10.6, 5.0, SPONGE[0])
			_rect(2, 9, 21, 16, SPONGE[1])
			_ellipse(12.0, 16.2, 10.4, 4.8, SPONGE[1])
			_rect(2, 9, 6, 16, SPONGE[2])
			_rect(18, 9, 21, 17, SPONGE[0])
			_dots([[5, 15], [6, 15], [9, 18], [10, 18], [13, 16], [14, 16], [16, 18], [9, 15], [4, 17]], SPONGE[0])
			_ellipse(12.0, 8.6, 10.6, 5.0, WOOD[1])
			_ellipse(12.0, 7.8, 10.6, 4.9, Color("#E0A050"))
			_ellipse(10.5, 7.0, 7.0, 2.9, Color("#F0B868"))
			_dots([[8, 6], [9, 6], [13, 8], [6, 8]], SPONGE[3])
			_outline(INK)
		_:
			_swirl(12.0, 18.9, 9.8, 4)
			_outline(INK)


# --- Dishes (32x32), in the order of CafeRush.MENU ------------------------------------------------

func _plate() -> void:
	_ellipse(16.0, 27.2, 15.0, 3.6, CHINA[0])
	_ellipse(16.0, 26.4, 15.0, 3.4, CHINA[2])
	_ellipse(16.0, 26.6, 11.5, 2.2, CHINA[1])


## A round cup on a saucer, with this drink in it and a paw on its side.
func _mug(cup: Array, paw: Color, drink: Array) -> void:
	_plate()
	# The handle, a ring behind the cup.
	_ellipse(25.0, 17.0, 5.0, 5.0, cup[1])
	_rect(26, 20, 28, 21, cup[0])
	_ellipse(24.8, 17.0, 2.5, 2.6, INK)
	for y in range(11, 27):
		var t := float(y - 11) / 15.0
		var wide := 10.5 - 4.5 * pow(t, 2.6)
		for x in range(32):
			var off := float(x) + 0.5 - 14.0
			if absf(off) <= wide:
				_put(x, y, cup[2] if off < -wide * 0.45 else (cup[1] if off < wide * 0.5 else cup[0]))
	_ellipse(14.0, 11.0, 10.6, 3.8, cup[2])
	_ellipse(14.0, 11.4, 9.0, 2.7, drink[0])
	_ellipse(14.0, 11.9, 8.4, 2.2, drink[1])
	_rect(12, 19, 15, 21, paw)
	_rect(11, 20, 16, 21, paw)
	_dots([[10, 17], [10, 18], [12, 16], [12, 17], [15, 16], [15, 17], [17, 17], [17, 18]], paw)


## A tall glass. `layers` are [from row, tones], top to bottom.
func _tall(layers: Array) -> void:
	for y in range(8, 30):
		var wide := 8.6 - 2.0 * float(y - 8) / 21.0
		var tones: Array = GLASS
		for l in layers:
			if y >= int(l[0]):
				tones = l[1]
		for x in range(32):
			var off := float(x) + 0.5 - 16.0
			if absf(off) > wide:
				continue
			var c: Color = tones[2] if off < -wide * 0.4 else (tones[1] if off < wide * 0.45 else tones[0])
			if absf(off) > wide - 1.1 or y >= 28:
				c = GLASS[1] if off < 0.0 else GLASS[0]
			_put(x, y, c)
	_rect(10, 12, 10, 22, Color(1, 1, 1))
	_put(10, 24, WHITE)


func _straw(x: int, top: int, bottom: int, col: Color) -> void:
	for y in range(top, bottom + 1):
		var c := col if (y / 2) % 2 == 0 else WHITE
		_rect(x, y, x + 1, y, c)


## A wedge of cake on a plate: its cut side with two layers, the icing on top and at the back.
func _slice(icing: Array, sponge: Array, filling: Array) -> void:
	_plate()
	_poly([[3, 14], [23, 8], [29, 14]], icing[2])
	_poly([[12, 14], [25, 10], [29, 14]], icing[1])
	_rect(3, 14, 28, 26, sponge[1])
	_rect(3, 14, 28, 15, icing[1])
	_rect(3, 16, 28, 16, icing[0])
	for x in [5, 11, 17, 22]:
		_rect(x, 16, x + 2, 17, icing[1])
		_put(x + 1, 18, icing[1])
	_rect(3, 20, 25, 21, filling[1])
	_rect(3, 22, 25, 22, filling[0])
	_rect(3, 26, 25, 26, sponge[0])
	_rect(26, 14, 28, 26, icing[1])
	_rect(28, 15, 28, 26, icing[0])
	_dots([[7, 24], [8, 24], [13, 25], [18, 24], [19, 24], [9, 19], [15, 19], [21, 19], [23, 25]], sponge[0])
	_dots([[5, 25], [11, 24], [16, 25], [21, 25]], sponge[2])


func _dish(i: int) -> void:
	match i:
		0:  # Latte: coffee, milk.
			_mug(CHINA, BLUE[1], [BEAN[1], Color("#C98F62")])
			_rect(11, 10, 13, 11, CREAM[1])  # A milk heart.
			_rect(15, 10, 17, 11, CREAM[1])
			_rect(11, 11, 17, 11, CREAM[1])
			_rect(12, 12, 16, 12, CREAM[1])
			_rect(14, 13, 14, 13, CREAM[1])
			_outline(INK)
			for x in [9, 14, 19]:
				_rect(x, 4, x, 5, WHITE)
				_rect(x + 1, 2, x + 1, 3, WHITE)
				_put(x, 1, WHITE)
		1:  # Strawberry milk.
			_straw(20, 1, 9, RED[1])
			_tall([[10, PINK]])
			_ellipse(16.0, 9.0, 8.6, 2.8, CREAM[0])
			_ellipse(16.0, 8.2, 8.4, 2.8, CREAM[2])
			_berry(13.0, 6.2, 4.4)
			_outline(INK)
		2:  # Lemon tea.
			_straw(10, 1, 9, LEAF[1])
			_tall([[10, TEA]])
			_ellipse(16.0, 9.2, 8.0, 2.0, TEA[2])
			for p in [[11, 13], [16, 17], [12, 21]]:  # Ice.
				_rect(int(p[0]), int(p[1]), int(p[0]) + 4, int(p[1]) + 4, TEA[3])
				_rect(int(p[0]) + 1, int(p[1]) + 1, int(p[0]) + 4, int(p[1]) + 4, TEA[2])
				_put(int(p[0]) + 1, int(p[1]) + 1, WHITE)
			_outline(INK)
			var glass := _img
			_canvas(32, 32)
			_lemon_slice(23.0, 8.0, 6.4)
			_outline(INK)
			glass.blend_rect(_img, Rect2i(0, 0, 32, 32), Vector2i.ZERO)
			_img = glass
		3:  # Honey cake: sponge, honey.
			_slice(HONEY, SPONGE, HONEY)
			# A honey dipper's worth on top, running down the front.
			_ball(18.0, 9.6, 5.6, 3.2, HONEY)
			_rect(15, 8, 17, 8, HONEY[3])
			_rect(8, 14, 9, 19, HONEY[1])
			_rect(8, 14, 8, 18, HONEY[3])
			_outline(INK)
		4:  # Mocha: coffee, milk, chocolate.
			_mug(TERRA, CREAM[1], [CHOC[0], CHOC[1]])
			_swirl(14.0, 9.6, 7.4, 3)
			_dots([[10, 8], [11, 9], [12, 9], [13, 8], [14, 7], [16, 9], [17, 8], [12, 5], [13, 6], [15, 5], [16, 5]], CHOC[1])
			_outline(INK)
		5:  # Honey milk tea: tea, milk, honey.
			_straw(18, 1, 9, HONEY[1])
			_tall([[10, MILK_TEA], [22, TEA], [24, HONEY]])
			_ellipse(16.0, 9.2, 8.0, 2.2, CREAM[1])
			_rect(12, 9, 16, 9, WHITE)
			# Milk clouding down into the tea.
			_dots([[12, 12], [13, 12], [13, 13], [14, 14], [14, 15], [18, 12], [19, 13], [19, 14], [18, 15], [15, 16], [11, 14]], CREAM[1])
			_leaf(Vector2(13.0, 9.0), Vector2(5.0, 3.5), 2.4, LEAF)
			_outline(INK)
		6:  # Strawberry shortcake: sponge, cream, strawberry.
			_slice(CREAM, SPONGE, CREAM)
			for x in [6, 12, 18]:  # Berries between the layers.
				_rect(x, 20, x + 3, 21, RED[1])
				_put(x, 20, RED[2])
				_put(x + 3, 21, RED[0])
			_swirl(18.0, 10.4, 5.2, 1)
			_berry(18.0, 6.0, 4.6)
			_outline(INK)
		7:  # Chocolate cake: sponge, chocolate, cream.
			_slice(CHOC, [CHOC[1], BEAN[2], BEAN[3]], CREAM)
			_swirl(18.0, 9.6, 6.0, 3)
			_rect(23, 4, 24, 10, CHOC[2])  # A chocolate stick.
			_rect(24, 4, 24, 10, CHOC[0])
			_outline(INK)
		_:  # Sundae: cream, strawberry, chocolate, honey.
			_ellipse(16.0, 29.0, 7.0, 2.0, GLASS[0])
			_ellipse(16.0, 28.4, 6.6, 1.6, GLASS[2])
			_rect(15, 24, 16, 28, GLASS[1])
			_rect(16, 24, 16, 28, GLASS[0])
			_ball(11.0, 11.4, 5.4, 5.0, CREAM)
			_ball(21.0, 11.4, 5.4, 5.0, CHOC)
			for y in range(14, 25):
				var wide := 11.0 * sqrt(1.0 - pow(float(y - 14) / 11.5, 2.0))
				var tones: Array = GLASS
				if y >= 21:
					tones = HONEY
				elif y >= 18:
					tones = CREAM
				elif y >= 15:
					tones = PINK
				for x in range(32):
					var off := float(x) + 0.5 - 16.0
					if absf(off) <= wide:
						var c: Color = tones[2] if off < -wide * 0.4 else (tones[1] if off < wide * 0.45 else tones[0])
						_put(x, y, c if absf(off) < wide - 1.2 else GLASS[1])
			_rect(5, 14, 26, 14, GLASS[2])
			_rect(8, 16, 8, 19, WHITE)
			_poly([[24, 1], [27, 2], [24, 9], [22, 8]], SPONGE[0])  # A wafer.
			_dots([[25, 3], [24, 5], [23, 7]], SPONGE[2])
			_berry(16.0, 6.0, 4.6)
			_outline(INK)


# --- Backdrop -------------------------------------------------------------------------------------

func _make_wall() -> Image:
	var img := _canvas(120, 140)
	var pale := Color("#D3F0E5")
	var deep := Color("#C2E8DA")
	var seam := Color("#B2DDCD")
	for x in range(120):
		_rect(x, 0, x, 139, pale if (x / 10) % 2 == 0 else deep)
		if x % 20 == 10 or x % 20 == 19:
			_rect(x, 0, x, 139, seam)
	# Paw prints on the pale stripes, at two heights.
	for k in range(6):
		var x := k * 20 + 5
		for y in [14 + (k % 2) * 20, 54 + (k % 2) * 20]:
			_rect(x - 1, y + 3, x, y + 5, seam)
			_rect(x - 2, y + 4, x + 1, y + 5, seam)
			_rect(x - 3, y + 2, x - 3, y + 2, seam)
			_rect(x - 2, y, x - 2, y + 1, seam)
			_rect(x + 1, y, x + 1, y + 1, seam)
			_rect(x + 2, y + 2, x + 2, y + 2, seam)
	# Wood panels under a cream rail, with a soft shadow on both sides of it.
	_rect(0, 90, 119, 91, Color("#AFD9CA"))
	_rect(0, 92, 119, 92, WHITE)
	_rect(0, 93, 119, 94, CREAM[1])
	_rect(0, 95, 119, 95, CREAM[0])
	_rect(0, 96, 119, 139, Color("#E3B27C"))
	_rect(0, 96, 119, 97, Color("#BE8D5A"))
	for k in range(5):
		var x0 := k * 24 + 3
		var x1 := x0 + 17
		_rect(x0, 101, x1, 139, Color("#D6A169"))
		_rect(x0, 101, x1, 102, Color("#B98A58"))
		_rect(x0, 101, x0 + 1, 139, Color("#B98A58"))
		_rect(x1, 102, x1, 139, Color("#F2C998"))
		_rect(x0 + 4, 105, x1 - 3, 139, Color("#DDAA72"))
		_rect(x0 + 4, 105, x1 - 3, 105, Color("#EFC593"))
		_rect(x0 + 4, 105, x0 + 4, 139, Color("#EFC593"))
		for g in [[7, 112, 119], [11, 124, 133], [9, 128, 131]]:
			_rect(x0 + int(g[0]), int(g[1]), x0 + int(g[0]), int(g[2]), Color("#CB965F"))
	return img


func _shelf(x0: int, x1: int, y: int) -> void:
	_rect(x0, y, x1, y, WOOD[3])
	_rect(x0, y + 1, x1, y + 2, WOOD[2])
	_rect(x0, y + 3, x1, y + 3, WOOD[1])
	for x in [x0 + 5, x1 - 7]:
		_rect(x, y + 4, x + 2, y + 6, WOOD[1])
		_rect(x, y + 7, x + 1, y + 7, WOOD[1])


## A small cup on the shelf, standing on row `y`.
func _cup(x: int, y: int, tones: Array) -> void:
	_rect(x, y - 5, x + 6, y - 1, tones[1])
	_rect(x + 1, y, x + 5, y, tones[0])
	_rect(x, y - 5, x + 1, y - 1, tones[2])
	_rect(x + 6, y - 4, x + 6, y - 1, tones[0])
	_rect(x + 7, y - 4, x + 8, y - 4, tones[1])
	_put(x + 8, y - 3, tones[1])
	_rect(x + 7, y - 2, x + 8, y - 2, tones[0])


func _jar(x: int, y: int, fill: Array, lid: Color) -> void:
	_rect(x, y - 9, x + 7, y, GLASS[1])
	_rect(x + 1, y - 6, x + 6, y - 1, fill[1])
	_rect(x + 5, y - 6, x + 6, y - 1, fill[0])
	_dots([[x + 2, y - 5], [x + 4, y - 3], [x + 2, y - 2]], fill[2])
	_rect(x + 7, y - 9, x + 7, y, GLASS[0])
	_rect(x, y - 8, x, y - 2, WHITE)
	_rect(x, y - 11, x + 7, y - 10, lid)


## One swag of rope with four flags; the ends meet when it repeats.
func _make_bunting() -> Image:
	var img := _canvas(60, 16)
	var flags := [PINK, HONEY, BLUE, LEAF]
	for k in range(4):
		var x := k * 15 + 4
		var y := 2 + roundi(5.0 * sin(PI * (float(x) + 3.5) / 60.0))
		for r in range(7):
			_rect(x + r / 2, y + r, x + 7 - r / 2, y + r, flags[k][1])
			_put(x + 7 - r / 2, y + r, flags[k][0])
		_rect(x, y, x + 7, y, flags[k][2])
	_outline(INK)
	for x in range(60):
		_put(x, 1 + roundi(5.0 * sin(PI * float(x) / 60.0)), WOOD[0])
	return img


func _make_decor() -> Image:
	var sheet := _canvas(180, 64)
	# Left shelf: cups, a jar of beans and a jar of tea.
	_shelf(6, 60, 52)
	_cup(9, 51, PINK)
	_cup(20, 51, BLUE)
	_jar(33, 51, BEAN, WOOD[1])
	_jar(45, 51, LEAF, WOOD[1])
	# Right shelf: a plant, a cake under glass and a cup.
	_shelf(119, 173, 52)
	_rect(123, 45, 130, 51, TERRA[1])
	_rect(122, 44, 131, 45, TERRA[2])
	_rect(129, 46, 130, 51, TERRA[0])
	for tip in [Vector2(119, 36), Vector2(127, 31), Vector2(135, 36), Vector2(122, 32), Vector2(132, 32)]:
		_leaf(Vector2(127, 45), tip, 2.6, LEAF)
	_ellipse(147.0, 45.0, 8.5, 9.5, GLASS[1])
	_rect(138, 47, 155, 56, CLEAR)
	_shelf(119, 173, 52)
	_rect(138, 47, 155, 49, GLASS[1])
	_rect(141, 43, 152, 49, SPONGE[1])
	_rect(141, 43, 152, 44, PINK[1])
	_dots([[142, 45], [143, 45], [147, 45], [150, 45], [151, 45]], PINK[1])
	_rect(141, 47, 152, 47, CREAM[2])
	_rect(146, 41, 147, 42, RED[1])
	_rect(140, 40, 140, 47, WHITE)
	_rect(145, 34, 148, 35, WOOD[1])
	_rect(137, 50, 156, 50, CHINA[2])
	_rect(140, 51, 153, 51, CHINA[0])
	_cup(161, 51, LEMON)
	_outline(INK)
	# The menu board, on two strings.
	_canvas(180, 64)
	_rect(68, 20, 111, 61, WOOD[1])
	_rect(68, 20, 111, 20, WOOD[3])
	_rect(68, 20, 68, 61, WOOD[2])
	_rect(68, 60, 111, 61, WOOD[0])
	_rect(71, 23, 108, 58, Color("#35524A"))
	_rect(71, 23, 108, 23, Color("#27403A"))
	_rect(71, 23, 71, 58, Color("#27403A"))
	var chalk := Color("#E8F3EC")
	# Chalk drawings: a cat's face, then three lines of drink, dots and price.
	_dots([[85, 26], [94, 26], [85, 27], [86, 27], [93, 27], [94, 27], [85, 28], [87, 28], [92, 28], [94, 28]], chalk)
	_rect(88, 28, 91, 28, chalk)
	_rect(84, 29, 84, 33, chalk)
	_rect(95, 29, 95, 33, chalk)
	_rect(86, 34, 93, 34, chalk)
	_dots([[85, 34], [94, 34], [87, 31], [92, 31], [89, 32], [90, 32]], chalk)
	var y := 39
	for tones in [PINK, LEMON, BLUE]:
		_rect(75, y, 79, y + 2, tones[2])
		_rect(76, y + 3, 78, y + 3, tones[2])
		_put(80, y + 1, tones[2])
		for x in range(84, 98, 3):
			_put(x, y + 2, Color("#8FB0A4"))
		_rect(100, y, 101, y + 3, chalk)
		_rect(103, y, 104, y + 3, chalk)
		y += 6
	_outline(INK)
	for k in range(12):
		_put(78 + k, 18 - k, WOOD[0])
		_put(101 - k, 18 - k, WOOD[0])
	sheet.blend_rect(_img, Rect2i(0, 0, 180, 64), Vector2i.ZERO)
	return sheet


func _make_counter() -> Image:
	var img := _canvas(48, 64)
	_rect(0, 0, 47, 0, INK)
	_rect(0, 1, 47, 1, Color("#FFE7C4"))
	_rect(0, 2, 47, 8, Color("#EDBB84"))
	_rect(0, 2, 47, 2, Color("#F7D2A4"))
	for g in [[4, 4, 15], [30, 4, 36], [22, 5, 27], [26, 6, 40], [9, 7, 23], [44, 7, 47], [0, 7, 3]]:
		_rect(int(g[0]), int(g[1]), int(g[2]), int(g[1]), Color("#D9A066"))
	_rect(0, 9, 47, 11, Color("#B47A48"))
	_rect(0, 9, 47, 9, Color("#C98E58"))
	_rect(0, 12, 47, 12, INK)
	# The front: planks with grain, in the shadow of the top.
	_rect(0, 13, 47, 63, Color("#9C663B"))
	for x in [0, 16, 32]:
		_rect(x, 13, x, 63, Color("#7C4E2E"))
		_rect(x + 1, 13, x + 1, 63, Color("#B07645"))
		_rect(x + 15, 13, x + 15, 63, Color("#8E5B35"))
	for g in [[5, 18, 30], [9, 34, 52], [12, 20, 25], [21, 40, 60], [25, 17, 34], [28, 46, 51], [38, 22, 44], [42, 50, 62], [44, 18, 24]]:
		_rect(int(g[0]), int(g[1]), int(g[0]), int(g[2]), Color("#8E5B35"))
	_rect(0, 13, 47, 14, Color("#6B4228"))
	_rect(0, 15, 47, 16, Color("#7F5130"))
	return img
