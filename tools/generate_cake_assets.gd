extends SceneTree

## Generates the Cake Stack mini-game's pixel art (the hills and clouds are Fruit Basket's, the
## cats are the island's). Run from the project folder:
##   godot --headless --path . --script res://tools/generate_cake_assets.gd
## Files are drawn only when missing, so hand touch-ups stay: delete one to have it drawn again.
## Output, in assets/cake/ (the game shows everything at 4x):
##   layers.png  one cake layer per flavour, 72x16 each, one under the other. The game cuts pieces
##               out of them and draws the dark line down both ends itself (CakeGame.layer_texture),
##               so keep the ends plain.
##   stand.png   the cake stand, 88x20: the cake sits on its top row.
##   table.png   the tablecloth, 48x96, repeats sideways.
##   topper.png  the strawberry for the finished cake, 16x16.

const OUT_DIR := "res://assets/cake/"
const LAYER_W := 72
const LAYER_H := 16
const LINE := Color("#4A2A2E")
const CREAM := Color("#FFF8EC")
const CREAM_DARK := Color("#EAD9C0")
const VANILLA := [Color("#FBDD9E"), Color("#F2C278"), Color("#D99F57")]  # light, mid, dark
const CHOCOLATE := [Color("#A8694A"), Color("#8A5038"), Color("#6B3B2A")]
## Icing (light, mid, dark), sponge and the fruit in the filling of each flavour.
const FLAVOURS := [
	{"icing": ["#FFC4D8", "#FF8DB5", "#E8658F"], "sponge": VANILLA, "fruit": ["#E8404A", "#FFA39B"]},  # Strawberry
	{"icing": ["#D2C2FB", "#A98BEF", "#8265CF"], "sponge": VANILLA, "fruit": ["#4B66D8", "#A9BBFF"]},  # Blueberry
	{"icing": ["#D8F59B", "#A5DB55", "#7DB93A"], "sponge": VANILLA, "fruit": ["#5CBF4A", "#C9F5A6"]},  # Kiwi
	{"icing": ["#FFD9A0", "#FFAA45", "#E88426"], "sponge": VANILLA, "fruit": ["#FF8A2E", "#FFD28A"]},  # Orange
	{"icing": ["#FFFDF6", "#FFF0DC", "#E9D3B6"], "sponge": CHOCOLATE, "fruit": ["#C9283F", "#FF9AA6"]},  # Cherry
	{"icing": ["#FFF5AE", "#FFE057", "#E8BC2E"], "sponge": VANILLA, "fruit": ["#FFC928", "#FFF3B0"]},  # Lemon
	{"icing": ["#BDF3E4", "#74DCC2", "#4BB89C"], "sponge": CHOCOLATE, "fruit": ["#FF7A8A", "#FFC9CF"]},  # Mint and watermelon
	{"icing": ["#B97A58", "#95583C", "#74402B"], "sponge": VANILLA, "fruit": ["#FFD84A", "#FFF3B0"]},  # Chocolate and banana
]

var _img: Image


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	_save(_make_layers(), "layers.png")
	_save(_make_stand(), "stand.png")
	_save(_make_table(), "table.png")
	_save(_make_topper(), "topper.png")
	print("Cake Stack art written to ", OUT_DIR)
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


# --- The cake -------------------------------------------------------------------------------------

func _make_layers() -> Image:
	var sheet := Image.create(LAYER_W, LAYER_H * FLAVOURS.size(), false, Image.FORMAT_RGBA8)
	for i in range(FLAVOURS.size()):
		sheet.blit_rect(_layer(FLAVOURS[i], i), Rect2i(0, 0, LAYER_W, LAYER_H), Vector2i(0, i * LAYER_H))
	return sheet


## One layer: icing dripping over a sponge with a filling of cream and fruit through the middle.
func _layer(f: Dictionary, index: int) -> Image:
	var img := _canvas(LAYER_W, LAYER_H)
	var icing: Array = f["icing"]
	var sponge: Array = f["sponge"]
	_rect(0, 0, 71, 15, LINE)
	_rect(0, 1, 71, 14, sponge[1])
	_rect(0, 13, 71, 14, sponge[2])
	for x in range(LAYER_W):  # A few crumbly holes.
		if posmod(x * 5 + index * 3, 13) == 0:
			_put(x, 12, sponge[2])
		if posmod(x * 7 + index * 5, 17) == 0:
			_put(x, 7, sponge[0])
	# Cream, with a piece of fruit every 9 pixels.
	_rect(0, 9, 71, 10, CREAM)
	_rect(0, 11, 71, 11, CREAM_DARK)
	for k in range(8):
		var x := k * 9 + 3 + index % 3
		_rect(x, 9, x + 3, 11, Color(f["fruit"][0]))
		_rect(x, 9, x + 1, 9, Color(f["fruit"][1]))
	# Icing: a smooth top and round drips of three lengths, each with a shaded tip.
	_rect(0, 1, 71, 3, Color(icing[1]))
	_rect(0, 1, 71, 1, Color(icing[0]))
	for k in range(12):
		var x := k * 6
		var long: int = [6, 4, 7, 5][(k + index) % 4]
		_rect(x + 1, 4, x + 4, long - 1, Color(icing[1]))
		_rect(x + 2, long, x + 3, long, Color(icing[2]))
		_put(x, 4, Color(icing[2]))
		_put(x + 5, 4, Color(icing[2]))
		_put(x + 1, 3, Color(icing[0]))
	return img


func _make_stand() -> Image:
	var img := _canvas(88, 20)
	var light := Color("#FFFFFF")
	var mid := Color("#DCEBF5")
	var dark := Color("#A9C3D6")
	_rect(1, 1, 86, 3, mid)
	_rect(1, 1, 86, 1, light)
	_rect(3, 4, 84, 4, dark)
	for x in range(5, 84, 6):  # A scalloped rim.
		_rect(x, 5, x + 3, 5, mid)
		_rect(x + 1, 6, x + 2, 6, dark)
	_rect(38, 5, 49, 7, mid)
	_rect(40, 8, 47, 13, mid)
	_rect(40, 8, 41, 13, light)
	_rect(46, 8, 47, 13, dark)
	_rect(34, 14, 53, 15, mid)
	_rect(30, 16, 57, 17, mid)
	_rect(34, 14, 50, 14, light)
	_rect(30, 18, 57, 18, dark)
	_outline(Color("#4C6478"))
	return img


## The tablecloth: a lit top with the front edge hanging down in scallops, pink and white checks.
func _make_table() -> Image:
	var img := _canvas(48, 96)
	for y in range(96):
		for x in range(48):
			var a := posmod(x / 6, 2)
			var b := posmod(y / 6, 2)
			var c: Color = [Color("#FFFFFF"), Color("#FFC4D8"), Color("#FF9DBE")][a + b]
			_put(x, y, c if y < 30 else c.darkened(0.08))
	_rect(0, 0, 47, 0, LINE)
	_rect(0, 1, 47, 1, Color("#FFFFFF"))
	_rect(0, 29, 47, 30, Color("#F27BA2"))
	return img


func _make_topper() -> Image:
	var img := _canvas(16, 16)
	var red := Color("#E8404A")
	for r in [[3, 5, 12], [4, 3, 12], [5, 3, 12], [6, 3, 12], [7, 3, 12], [8, 4, 11], [9, 4, 11], [10, 5, 10], [11, 5, 10], [12, 6, 9], [13, 7, 8]]:
		_rect(r[1], r[0] + 1, r[2], r[0] + 1, red)
	for p in [[12, 5], [12, 6], [12, 7], [12, 8], [11, 9], [11, 10], [10, 11], [10, 12], [9, 13]]:
		_put(p[0], p[1], Color("#B3283A"))
	_rect(4, 6, 5, 7, Color("#FFA39B"))
	for p in [[7, 7], [10, 7], [8, 10], [6, 10], [9, 12]]:
		_put(p[0], p[1], Color("#FFE9A8"))
	for l in [[4, 4, 11, 4], [3, 5, 4, 5], [7, 5, 8, 5], [11, 5, 12, 5], [6, 3, 9, 3]]:
		_rect(l[0], l[1], l[2], l[3], Color("#5CBF4A"))
	_rect(7, 1, 8, 2, Color("#3E9A3A"))
	_outline(LINE)
	return img
