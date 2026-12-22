extends SceneTree

## Generates the Café Rush mini-game's pixel art. Run from the project folder:
##   godot --headless --path . --script res://tools/generate_cafe_assets.gd
## Files are drawn only when missing, so hand touch-ups stay: delete one to have it drawn again.
## Output, in assets/cafe/ (the game shows most of it at 4x):
##   guests.png       the cats behind the counter, 5 columns x 5 cats of 44x44, cut off by the
##                    counter at the bottom. 0 waiting, 1 blinking, 2 impatient, 3 angry, 4 delighted.
##   ingredients.png  9 of 16x16 (CafeRush.COFFEE and so on).
##   dishes.png       what the orders make, one 24x24 per line of CafeRush.MENU.
##   wall.png         120x140, repeats sideways: striped wallpaper over wood panels.
##   counter.png      48x64, repeats sideways: the counter top (12 px) and its front.

const OUT_DIR := "res://assets/cafe/"
const GUEST := 44
const LINE := Color("#2A1F1A")
const INK := Color("#4A2A2E")  # Around food, softer than the cats' line.
const WHITE := Color("#FFFFFF")
## The same five cats as on the island (see CATS in generate_merge_assets.gd).
const CATS := [
	{"fur": "#F2A24A", "mark": "#C8742A", "belly": "#FFE3C2", "collar": "#4FA6E2", "eyes": "#2B2B33", "style": "tabby"},
	{"fur": "#4A4A5C", "mark": "#35353F", "belly": "#5C5C70", "collar": "#F2545B", "eyes": "#FFD84A", "style": "plain"},
	{"fur": "#F4F1EC", "mark": "#D9D2C8", "belly": "#FFFFFF", "collar": "#8CD14A", "eyes": "#3584C2", "style": "plain"},
	{"fur": "#9AA3B0", "mark": "#6F7886", "belly": "#D9DEE5", "collar": "#B76CE0", "eyes": "#2B2B33", "style": "tabby"},
	{"fur": "#F4F1EC", "mark": "#F2A24A", "belly": "#FFFFFF", "collar": "#FFD04A", "eyes": "#2B2B33", "style": "calico"},
]
const RED := Color("#E8404A")
const RED_D := Color("#B3283A")
const SEED := Color("#FFE9A8")
const LEAF := Color("#5CBF4A")
const LEAF_D := Color("#3E9A3A")
const COFFEE := Color("#8A5038")
const COFFEE_D := Color("#6B3B2A")
const CHOC := Color("#7A4430")
const CHOC_L := Color("#A8694A")
const SPONGE := Color("#F2C278")
const SPONGE_L := Color("#FBDD9E")
const SPONGE_D := Color("#D99F57")
const CREAM := Color("#FFF8EC")
const CREAM_D := Color("#E6D3BC")
const HONEY := Color("#FFB52E")
const LEMON := Color("#FFE057")
const LEMON_D := Color("#E8BC2E")
const GLASS := Color("#E8F6FF")
const GLASS_D := Color("#B9D9EA")
const PINK := Color("#FF9DBE")
const CUP_D := Color("#D3DDE5")

var _img: Image


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	_save(_make_guests(), "guests.png")
	_save(_make_strip(9, 16, _ingredient), "ingredients.png")
	_save(_make_strip(9, 24, _dish), "dishes.png")
	_save(_make_wall(), "wall.png")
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


## Head and shoulders from the front, with the face of the cat in basket/catcher.png.
func _guest(c: Dictionary, mood: int) -> void:
	var fur := Color(c["fur"])
	var mark := Color(c["mark"])
	var belly := Color(c["belly"])
	var style := String(c["style"])
	var pink := Color("#FF9DB5")
	# Shoulders and tummy, down to the counter.
	_ellipse(22.0, 40.0, 11.0, 12.0, fur)
	_rect(11, 40, 32, 43, fur)
	_ellipse(22.0, 41.0, 6.0, 8.0, belly)
	if style == "tabby":
		for y in [36, 40]:
			_rect(11, y, 13, y, mark)
			_rect(30, y, 32, y, mark)
	elif style == "calico":
		_ellipse(30.0, 39.0, 2.5, 4.0, mark)
	_outline(LINE)
	var under := _img
	_canvas(GUEST, GUEST)
	# Ears: up, or folded out sideways when angry.
	for side in [-1, 1]:
		var out: int = 22 + int(side) * 14 - (1 if side > 0 else 0)
		for k in range(9):
			var y := 3 + k
			var inner: int = out - int(side) * (k + 1)
			var edge := out
			if mood == 3:
				y = 8 + k / 2
				edge = out + int(side) * (3 - k / 2)
			_rect(mini(edge, inner), y, maxi(edge, inner), y, fur)
			if k >= 3 and mood != 3:
				_rect(mini(edge - int(side) * 2, inner + int(side)), y, maxi(edge - int(side) * 2, inner + int(side)), y, pink)
	_ellipse(22.0, 19.0, 16.0, 12.0, fur)
	if style == "tabby":
		_rect(21, 7, 22, 12, mark)
		_rect(17, 8, 18, 11, mark)
		_rect(25, 8, 26, 11, mark)
		for y in [18, 22]:
			_rect(6, y, 9, y, mark)
			_rect(34, y, 37, y, mark)
	elif style == "calico":
		for y in range(3, 19):
			for x in range(5, 20):
				if _img.get_pixel(x, y).is_equal_approx(fur) and x + y < 32:
					_put(x, y, mark)
		for y in range(3, 15):
			for x in range(26, 40):
				if _img.get_pixel(x, y).is_equal_approx(fur) and x - y > 19:
					_put(x, y, Color("#3A3A48"))
	_ellipse(22.0, 25.0, 6.5, 4.5, belly)
	_rect(21, 22, 22, 22, pink)
	for x in [8, 33]:
		_rect(x, 24, x + 2, 25, pink)
	var lid := Color("#1E1E26") if fur.get_luminance() > 0.35 else Color("#F5F1E8")
	for ex in [12, 27]:
		match mood:
			1:
				_rect(ex, 19, ex + 4, 19, lid)
			4:  # Shut tight with joy.
				_rect(ex, 18, ex, 19, lid)
				_rect(ex + 1, 17, ex + 3, 17, lid)
				_rect(ex + 4, 18, ex + 4, 19, lid)
			_:
				_rect(ex, 15, ex + 4, 21, WHITE)
				_rect(ex, 16, ex + 4, 21, Color(c["eyes"]))
				_rect(ex + 1, 17, ex + 3, 20, Color("#1E1E26"))
				_rect(ex + 1, 17, ex + 2, 18, WHITE)
	if mood == 2:  # Half-shut eyes.
		for ex in [12, 27]:
			_rect(ex, 15, ex + 4, 17, fur)
			_rect(ex, 18, ex + 4, 18, lid)
	elif mood == 3:  # Brows sloping down to the nose.
		for k in range(6):
			_rect(11 + k, 13 + k / 2, 11 + k, 16 + k / 2, fur)
			_rect(11 + k, 15 + k / 2, 11 + k, 16 + k / 2, lid)
			_rect(32 - k, 13 + k / 2, 32 - k, 16 + k / 2, fur)
			_rect(32 - k, 15 + k / 2, 32 - k, 16 + k / 2, lid)
	var ink := LINE if belly.get_luminance() > 0.45 else Color("#1E1E26")
	match mood:
		4:
			_rect(19, 25, 24, 26, Color("#B5384F"))
			_rect(20, 27, 23, 27, Color("#FF6F8E"))
		2:
			_rect(19, 26, 24, 26, ink)
		3:
			_rect(20, 25, 23, 25, ink)
			_rect(19, 26, 19, 27, ink)
			_rect(24, 26, 24, 27, ink)
		_:
			_rect(21, 23, 22, 24, ink)
			_rect(18, 25, 20, 25, ink)
			_rect(23, 25, 25, 25, ink)
			_put(17, 24, ink)
			_put(26, 24, ink)
	_rect(15, 31, 28, 32, Color(c["collar"]))
	_rect(21, 32, 22, 34, Color("#FFD84A"))
	_put(22, 34, Color("#C8961E"))
	_outline(LINE)
	under.blend_rect(_img, Rect2i(0, 0, GUEST, GUEST), Vector2i.ZERO)
	_img = under


# --- Ingredients (16x16) --------------------------------------------------------------------------

func _berry(x: int, y: int) -> void:
	_rect(x, y + 1, x + 7, y + 4, RED)
	_rect(x + 1, y + 5, x + 6, y + 6, RED)
	_rect(x + 2, y + 7, x + 5, y + 7, RED)
	_rect(x + 3, y + 8, x + 4, y + 8, RED_D)
	_rect(x + 7, y + 2, x + 7, y + 4, RED_D)
	_rect(x + 6, y + 5, x + 6, y + 6, RED_D)
	for p in [[2, 3], [5, 3], [3, 5], [4, 7]]:
		_put(x + int(p[0]), y + int(p[1]), SEED)
	_rect(x + 1, y, x + 6, y, LEAF)
	_rect(x + 1, y + 1, x + 1, y + 1, LEAF_D)
	_rect(x + 3, y + 1, x + 4, y + 1, LEAF_D)
	_rect(x + 6, y + 1, x + 6, y + 1, LEAF_D)
	_rect(x + 3, y - 2, x + 4, y - 1, LEAF_D)


func _ingredient(i: int) -> void:
	match i:
		0:  # Coffee: two beans.
			for b in [[5.0, 7.0], [10.5, 9.0]]:
				var x := int(b[0])
				var y := int(b[1])
				_ellipse(b[0], b[1], 3.6, 5.0, CHOC_L)
				_rect(x, y - 5, x, y - 2, COFFEE_D)
				_rect(x - 1, y - 2, x - 1, y, COFFEE_D)
				_rect(x, y + 1, x, y + 4, COFFEE_D)
				_rect(x - 3, y - 2, x - 3, y, Color("#CB8E68"))
				_outline(INK)
		1:  # Milk: a carton.
			_rect(4, 6, 11, 14, WHITE)
			_rect(9, 6, 11, 14, CUP_D)
			_rect(5, 3, 10, 5, Color("#8CC8FF"))
			_rect(6, 1, 9, 2, Color("#4FA6E2"))
			_rect(4, 8, 11, 11, Color("#4FA6E2"))
			_rect(6, 9, 8, 10, WHITE)
			_outline(INK)
		2:  # Tea: two leaves on a stem.
			_ellipse(5.0, 6.5, 3.6, 4.6, LEAF)
			_ellipse(11.0, 8.0, 3.4, 4.0, LEAF)
			_rect(5, 3, 5, 10, LEAF_D)
			_rect(11, 5, 11, 11, LEAF_D)
			_rect(3, 5, 3, 7, Color("#A6E67C"))
			_rect(9, 7, 9, 9, Color("#A6E67C"))
			_rect(6, 11, 11, 12, LEAF_D)
			_rect(8, 13, 9, 14, LEAF_D)
			_outline(INK)
		3:  # Lemon: a round slice.
			_ellipse(8.0, 8.0, 6.6, 6.6, LEMON_D)
			_ellipse(8.0, 8.0, 5.6, 5.6, Color("#FFF8D0"))
			_ellipse(8.0, 8.0, 4.7, 4.7, LEMON)
			_rect(7, 3, 8, 12, Color("#FFF8D0"))
			_rect(3, 7, 12, 8, Color("#FFF8D0"))
			_outline(INK)
		4:  # Honey: a jar.
			_rect(3, 5, 12, 13, HONEY)
			_rect(4, 14, 11, 14, Color("#E08A1E"))
			_rect(11, 5, 12, 13, Color("#E08A1E"))
			_rect(4, 6, 4, 11, Color("#FFE08A"))
			_rect(3, 2, 12, 4, Color("#C98E58"))
			_rect(3, 2, 12, 2, Color("#E9B57C"))
			_rect(6, 8, 9, 11, CREAM)
			_rect(7, 9, 8, 10, HONEY)
			_outline(INK)
		5:  # Strawberry.
			_rect(2, 4, 13, 8, RED)
			_rect(3, 9, 12, 10, RED)
			_rect(4, 11, 11, 12, RED)
			_rect(6, 13, 9, 14, RED)
			_rect(12, 5, 13, 8, RED_D)
			_rect(11, 9, 12, 10, RED_D)
			_rect(10, 11, 11, 12, RED_D)
			_rect(3, 5, 4, 6, Color("#FFA39B"))
			for p in [[7, 6], [10, 7], [5, 8], [8, 9], [6, 11], [9, 12]]:
				_put(int(p[0]), int(p[1]), SEED)
			_rect(3, 3, 12, 4, LEAF)
			_rect(4, 5, 4, 5, LEAF)
			_rect(8, 5, 8, 5, LEAF)
			_rect(11, 5, 11, 5, LEAF)
			_rect(7, 1, 8, 2, LEAF_D)
			_outline(INK)
		6:  # Chocolate: a bar of six squares.
			_rect(3, 2, 12, 13, CHOC)
			for y in [2, 6, 10]:
				for x in [3, 8]:
					_rect(x, y, x + 4, y + 3, CHOC)
					_rect(x, y, x + 4, y, CHOC_L)
					_rect(x, y, x, y + 3, CHOC_L)
					_rect(x + 4, y + 1, x + 4, y + 3, COFFEE_D)
					_rect(x + 1, y + 3, x + 4, y + 3, COFFEE_D)
			_outline(INK)
		7:  # Sponge: a square of plain cake.
			_rect(2, 4, 13, 7, SPONGE_L)
			_rect(2, 7, 13, 12, SPONGE)
			_rect(2, 12, 13, 13, SPONGE_D)
			_rect(2, 4, 13, 4, Color("#C98544"))
			for p in [[4, 9], [8, 10], [11, 8]]:
				_rect(int(p[0]), int(p[1]), int(p[0]) + 1, int(p[1]), SPONGE_D)
			_outline(INK)
		_:  # Cream: a swirl.
			_rect(2, 11, 13, 13, CREAM)
			_rect(3, 8, 12, 10, CREAM)
			_rect(5, 5, 10, 7, CREAM)
			_rect(7, 2, 9, 4, CREAM)
			_rect(3, 13, 13, 13, CREAM_D)
			_rect(8, 10, 12, 10, CREAM_D)
			_rect(8, 7, 10, 7, CREAM_D)
			_rect(9, 4, 9, 4, CREAM_D)
			_outline(INK)


# --- Dishes (24x24), in the order of CafeRush.MENU ------------------------------------------------

## A white mug on a saucer, with this drink in it.
func _mug(drink: Color, light: Color) -> void:
	_rect(4, 20, 19, 21, WHITE)
	_rect(6, 22, 17, 22, CUP_D)
	_rect(5, 8, 16, 17, WHITE)
	_rect(6, 18, 15, 19, WHITE)
	_rect(14, 9, 16, 17, CUP_D)
	_rect(14, 18, 15, 19, CUP_D)
	_rect(17, 10, 19, 11, WHITE)
	_rect(19, 11, 20, 14, WHITE)
	_rect(17, 14, 19, 15, CUP_D)
	_rect(6, 8, 15, 9, drink)
	_rect(8, 8, 12, 8, light)


## A tall glass with this drink in it, up to row `from`.
func _tall(drink: Color, dark: Color, from: int) -> void:
	_rect(6, 6, 17, 21, GLASS)
	_rect(7, from, 16, 21, drink)
	_rect(14, from, 16, 21, dark)
	_rect(8, from + 2, 8, 18, drink.lightened(0.45))


## A wedge of cake on a plate: icing over two layers with a filling.
func _slice(icing: Color, icing_d: Color, sponge: Color, sponge_d: Color, filling: Color) -> void:
	_rect(2, 21, 21, 21, WHITE)
	_rect(4, 22, 19, 22, CUP_D)
	_rect(4, 9, 19, 20, sponge)
	_rect(4, 20, 19, 20, sponge_d)
	_rect(4, 9, 19, 11, icing)
	_rect(4, 14, 19, 15, filling)
	for x in [5, 10, 15]:
		_rect(x, 12, x + 2, 12, icing)
		_rect(x + 1, 13, x + 1, 13, icing_d)


func _dish(i: int) -> void:
	match i:
		0:  # Latte: coffee, milk.
			_mug(Color("#C08A62"), CREAM)
			_outline(INK)
			_steam()
		1:  # Strawberry milk.
			_tall(PINK, Color("#F27BA2"), 8)
			_rect(7, 7, 16, 8, CREAM)
			_berry(8, 2)
			_outline(INK)
		2:  # Lemon tea.
			_tall(Color("#F2A24A"), Color("#D67A1C"), 8)
			_ellipse(16.0, 6.0, 4.4, 4.4, LEMON_D)
			_ellipse(16.0, 6.0, 3.0, 3.0, LEMON)
			_rect(15, 3, 16, 8, Color("#FFF8D0"))
			_rect(13, 5, 18, 6, Color("#FFF8D0"))
			_outline(INK)
		3:  # Honey cake: sponge, honey.
			_slice(HONEY, Color("#E08A1E"), SPONGE_L, SPONGE_D, HONEY)
			_rect(9, 6, 14, 8, HONEY)
			_rect(10, 6, 11, 6, Color("#FFE08A"))
			_outline(INK)
		4:  # Mocha: coffee, milk, chocolate.
			_mug(COFFEE, CHOC_L)
			_rect(6, 5, 15, 7, CREAM)
			_rect(8, 3, 13, 4, CREAM)
			_rect(9, 4, 10, 5, CHOC)
			_rect(12, 6, 13, 6, CHOC)
			_rect(7, 6, 8, 6, CHOC)
			_outline(INK)
		5:  # Honey milk tea: tea, milk, honey.
			_tall(Color("#D9A877"), Color("#BC8653"), 8)
			_rect(7, 18, 16, 21, HONEY)
			_rect(7, 7, 16, 8, CREAM)
			_rect(12, 1, 13, 6, LEAF)
			_outline(INK)
		6:  # Strawberry shortcake: sponge, cream, strawberry.
			_slice(CREAM, CREAM_D, SPONGE, SPONGE_D, RED)
			_berry(8, 2)
			_outline(INK)
		7:  # Chocolate cake: sponge, chocolate, cream.
			_slice(CHOC, COFFEE_D, CHOC_L, COFFEE, CREAM)
			_rect(8, 6, 15, 8, CREAM)
			_rect(10, 4, 13, 5, CREAM)
			_outline(INK)
		_:  # Sundae: cream, strawberry, chocolate, honey.
			_rect(5, 9, 18, 13, GLASS)
			_rect(6, 14, 17, 15, GLASS)
			_rect(8, 16, 15, 17, GLASS_D)
			_rect(11, 18, 12, 20, GLASS)
			_rect(7, 21, 16, 22, GLASS_D)
			_rect(6, 11, 17, 13, PINK)
			_rect(7, 14, 16, 14, HONEY)
			_ellipse(8.5, 8.0, 3.8, 3.4, CREAM)
			_ellipse(15.5, 8.0, 3.8, 3.4, CHOC)
			_rect(7, 6, 8, 6, WHITE)
			_rect(14, 6, 15, 6, CHOC_L)
			_berry(8, 2)
			_outline(INK)


func _steam() -> void:
	for x in [8, 13]:
		_rect(x, 4, x, 5, WHITE)
		_rect(x + 1, 2, x + 1, 3, WHITE)


# --- Backdrop -------------------------------------------------------------------------------------

func _make_wall() -> Image:
	var img := _canvas(120, 140)
	for x in range(120):
		_rect(x, 0, x, 139, Color("#CDEFE2") if (x / 10) % 2 == 0 else Color("#BFE8D8"))
	# Paw prints, one on every other pale stripe, at two heights.
	for k in range(6):
		var x := k * 20 + 5
		for y in [14 + (k % 2) * 20, 54 + (k % 2) * 20]:
			var c := Color("#A5D8C8")
			_rect(x - 1, y + 3, x + 1, y + 5, c)
			_rect(x - 2, y + 4, x + 2, y + 5, c)
			_rect(x - 3, y + 1, x - 3, y + 2, c)
			_rect(x - 1, y, x - 1, y + 1, c)
			_rect(x + 1, y, x + 1, y + 1, c)
			_rect(x + 3, y + 1, x + 3, y + 2, c)
	# Wood panels with a cream rail.
	_rect(0, 96, 119, 139, Color("#E0AE78"))
	_rect(0, 92, 119, 95, CREAM)
	_rect(0, 96, 119, 96, Color("#B98A58"))
	for k in range(5):
		_rect(k * 24 + 3, 101, k * 24 + 20, 139, Color("#D39E66"))
		_rect(k * 24 + 3, 101, k * 24 + 20, 101, Color("#B98A58"))
		_rect(k * 24 + 3, 101, k * 24 + 3, 139, Color("#B98A58"))
	return img


func _make_counter() -> Image:
	var img := _canvas(48, 64)
	_rect(0, 0, 47, 0, INK)
	_rect(0, 1, 47, 2, Color("#F7D2A4"))
	_rect(0, 3, 47, 8, Color("#E9B57C"))
	for g in [[4, 4, 15], [26, 6, 40], [18, 7, 23]]:
		_rect(int(g[0]), int(g[1]), int(g[2]), int(g[1]), Color("#D9A066"))
	_rect(0, 9, 47, 11, Color("#B47A48"))
	_rect(0, 12, 47, 12, INK)
	_rect(0, 13, 47, 63, Color("#A66F40"))
	_rect(0, 13, 47, 15, Color("#8A5A36"))
	for x in [0, 16, 32]:
		_rect(x, 13, x, 63, Color("#8A5A36"))
		_rect(x + 1, 16, x + 1, 63, Color("#B9804C"))
	return img
