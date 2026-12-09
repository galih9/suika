extends SceneTree

## Generates the Merge Mode pixel-art PNGs (isometric grass tiles + box items).
## Run from the project folder:
##   godot --headless --path . --script res://tools/generate_merge_assets.gd
## Output goes to res://assets/merge/. Tweak the palettes below and re-run to restyle.

const OUT_DIR := "res://assets/merge/"

# Tile: 32x16 top diamond + dirt sides below. Anchor (tile centre) is image pixel (16, 8).
const TILE_W := 32
const TILE_TOP_H := 16
const TILE_SIDE_H := 12

# Items: 32x40 canvas, the cube's bottom-face centre sits at image pixel (16, 32).
const ITEM_W := 32
const ITEM_H := 40
const ITEM_BASE := Vector2i(16, 32)

const GRASS_A := {
	"top": Color("#7FD65E"), "light": Color("#A2E67C"), "dark": Color("#66BE4A"),
}
const GRASS_B := {
	"top": Color("#6CC64F"), "light": Color("#8DDB69"), "dark": Color("#56AD3D"),
}
const GRASS_LIP_L := Color("#5AB043")
const GRASS_LIP_R := Color("#47933A")
const DIRT_L := Color("#B9784A")
const DIRT_R := Color("#94593A")
const DIRT_SPECK := Color("#D59A63")
const DIRT_DEEP := Color("#6E3F2C")


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	_save(_make_tile(GRASS_A, 0), "grass_a.png")
	_save(_make_tile(GRASS_B, 1), "grass_b.png")
	_save(_make_box_1(), "box_1.png")
	_save(_make_box_2(), "box_2.png")
	_save(_make_box_3(), "box_3.png")
	print("Merge assets written to ", OUT_DIR)
	quit()


func _save(img: Image, file_name: String) -> void:
	var err := img.save_png(ProjectSettings.globalize_path(OUT_DIR + file_name))
	if err != OK:
		push_error("Could not save %s (%d)" % [file_name, err])


# --- Diamond helpers ---------------------------------------------------------------------------

## Half-width (in px) of row `r` of a pixel diamond `w` px wide and `w/2` px tall (2:1 steps).
static func _diamond_half(w: int, r: int) -> int:
	var rows := w / 2
	return 2 * (r + 1) if r < rows / 2 else 2 * (rows - r)


## Calls `fn(x, y, r)` for every pixel of a diamond whose top-left bounding corner is (ox, oy).
static func _for_diamond(w: int, ox: int, oy: int, fn: Callable) -> void:
	var cx := ox + w / 2
	for r in range(w / 2):
		var hw := _diamond_half(w, r)
		for x in range(cx - hw, cx + hw):
			fn.call(x, oy + r, r)


## Lowest row (image y) of a diamond in column x, or -1 if the column is outside it.
static func _diamond_bottom(w: int, ox: int, oy: int, x: int) -> int:
	var cx := ox + w / 2
	var best := -1
	for r in range(w / 2):
		var hw := _diamond_half(w, r)
		if x >= cx - hw and x < cx + hw:
			best = oy + r
	return best


## Paints (x, y) only where the image already shows match (keeps decorations on their face).
static func _put_on(img: Image, x: int, y: int, c: Color, match: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height() and img.get_pixel(x, y).is_equal_approx(match):
		img.set_pixel(x, y, c)


static func _put(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)


# --- Tiles -------------------------------------------------------------------------------------

func _make_tile(pal: Dictionary, variant: int) -> Image:
	var img := Image.create(TILE_W, TILE_TOP_H + TILE_SIDE_H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	# Sides first (they sit under the top face).
	for x in range(TILE_W):
		var top_y := _diamond_bottom(TILE_W, 0, 0, x)
		if top_y < 0:
			continue
		var left := x < TILE_W / 2
		# Ragged dirt bottom so the island edge looks hand-made.
		var depth := TILE_SIDE_H - (1 if (x * 7 + variant) % 5 == 0 else 0) - (1 if (x * 3) % 7 == 0 else 0)
		for d in range(1, depth + 1):
			var c: Color
			if d <= 2:
				c = GRASS_LIP_L if left else GRASS_LIP_R
			elif d == depth:
				c = DIRT_DEEP
			else:
				c = DIRT_L if left else DIRT_R
				if (x * 5 + d * 3 + variant * 2) % 11 == 0:
					c = DIRT_SPECK
			_put(img, x, top_y + d, c)
		# Little grass drips over the lip.
		if (x + variant) % 6 == 2:
			_put(img, x, top_y + 3, GRASS_LIP_L if left else GRASS_LIP_R)

	# Top face.
	_for_diamond(TILE_W, 0, 0, func(x: int, y: int, _r: int) -> void:
		var c: Color = pal["top"]
		var hw := _diamond_half(TILE_W, y)
		var cx := TILE_W / 2
		# Soft highlight along the two back edges, shade along the two front edges.
		if y < TILE_TOP_H / 2 and (x == cx - hw or x == cx - hw + 1 or x == cx + hw - 1 or x == cx + hw - 2):
			c = pal["light"]
		elif y >= TILE_TOP_H / 2 and (x == cx - hw or x == cx - hw + 1 or x == cx + hw - 1 or x == cx + hw - 2):
			c = pal["dark"]
		img.set_pixel(x, y, c)
	)

	# Grass tufts: tiny "v" marks, placed differently per variant.
	var tufts := [Vector2i(10, 6), Vector2i(20, 9), Vector2i(15, 3)] if variant == 0 else [Vector2i(12, 9), Vector2i(21, 5), Vector2i(8, 7)]
	for t in tufts:
		_put(img, t.x, t.y, pal["dark"])
		_put(img, t.x + 2, t.y, pal["dark"])
		_put(img, t.x + 1, t.y + 1, pal["dark"])
		_put(img, t.x + 1, t.y - 1, pal["light"])
	if variant == 1:
		# A small flower on the darker variant.
		_put(img, 18, 11, Color("#FFF3B0"))
		_put(img, 17, 11, Color("#FFFFFF"))
		_put(img, 19, 11, Color("#FFFFFF"))
		_put(img, 18, 10, Color("#FFFFFF"))
	return img


# --- Boxes -------------------------------------------------------------------------------------

## Draws an isometric cube with a `w`-wide top diamond and `h`-tall sides, standing on ITEM_BASE.
## Returns a dictionary describing where the faces landed, for decorations.
func _draw_cube(img: Image, w: int, h: int, top: Color, left: Color, right: Color) -> Dictionary:
	var ox := ITEM_BASE.x - w / 2
	# Bottom face centre is ITEM_BASE; the top face is h px higher.
	var top_oy := ITEM_BASE.y - w / 4 - h
	for x in range(ox, ox + w):
		var ty := _diamond_bottom(w, ox, top_oy, x)
		if ty < 0:
			continue
		var is_left := x < ITEM_BASE.x
		for d in range(1, h + 1):
			img.set_pixel(x, ty + d, left if is_left else right)
	_for_diamond(w, ox, top_oy, func(x: int, y: int, _r: int) -> void:
		img.set_pixel(x, y, top)
	)
	return {"ox": ox, "top_oy": top_oy, "w": w, "h": h, "top_cy": top_oy + w / 4}


## Darkens every opaque pixel that touches a transparent one: a chunky pixel outline.
func _outline(img: Image, col: Color) -> void:
	var src := img.duplicate() as Image
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			if src.get_pixel(x, y).a < 0.5:
				continue
			var edge := false
			for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx: int = x + o.x
				var ny: int = y + o.y
				if nx < 0 or ny < 0 or nx >= img.get_width() or ny >= img.get_height() or src.get_pixel(nx, ny).a < 0.5:
					edge = true
					break
			if edge:
				img.set_pixel(x, y, col)


## Highlights the top face's front edge (where it meets the sides) for a crisp cube read.
func _ridge(img: Image, cube: Dictionary, col: Color) -> void:
	var w: int = cube["w"]
	var ox: int = cube["ox"]
	var oy: int = cube["top_oy"]
	for x in range(ox, ox + w):
		var y := _diamond_bottom(w, ox, oy, x)
		if y >= 0:
			img.set_pixel(x, y, col)


## Level 1: small kraft cardboard box with a tape strip.
func _make_box_1() -> Image:
	var img := Image.create(ITEM_W, ITEM_H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var cube := _draw_cube(img, 16, 10, Color("#E8B27A"), Color("#CC8F55"), Color("#A9703F"))
	_ridge(img, cube, Color("#F5CB98"))
	# Tape across the top (along one iso axis) and down the left face.
	var cy: int = cube["top_cy"]
	for i in range(-3, 4):
		_put_on(img, ITEM_BASE.x + i * 2, cy - i, Color("#F7E1B5"), Color("#E8B27A"))
		_put_on(img, ITEM_BASE.x + i * 2 + 1, cy - i, Color("#F7E1B5"), Color("#E8B27A"))
	_outline(img, Color("#6B4126"))
	return img


## Level 2: blue crate with white bands.
func _make_box_2() -> Image:
	var img := Image.create(ITEM_W, ITEM_H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var cube := _draw_cube(img, 20, 14, Color("#7CCBFA"), Color("#4FA6E2"), Color("#3584C2"))
	_ridge(img, cube, Color("#B5E4FF"))
	# Horizontal band around the middle of both side faces.
	var ox: int = cube["ox"]
	var w: int = cube["w"]
	var oy: int = cube["top_oy"]
	for x in range(ox, ox + w):
		var ty := _diamond_bottom(w, ox, oy, x)
		for d in [7, 8]:
			_put(img, x, ty + d, Color("#E6F6FF") if x < ITEM_BASE.x else Color("#C2E3F7"))
	# Plank seam on the top face.
	var cy: int = cube["top_cy"]
	for i in range(-4, 5):
		_put_on(img, ITEM_BASE.x + i * 2, cy + i, Color("#5DB5EE"), Color("#7CCBFA"))
		_put_on(img, ITEM_BASE.x + i * 2 + 1, cy + i, Color("#5DB5EE"), Color("#7CCBFA"))
	_outline(img, Color("#1F4E7A"))
	return img


## Level 3: big pink gift box with a gold ribbon and bow.
func _make_box_3() -> Image:
	var img := Image.create(ITEM_W, ITEM_H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var cube := _draw_cube(img, 28, 18, Color("#FF8DB5"), Color("#F0638F"), Color("#C9466F"))
	_ridge(img, cube, Color("#FFC2D8"))
	var gold := Color("#FFD04A")
	var gold_dark := Color("#E3A21A")
	var cy: int = cube["top_cy"]
	var ox: int = cube["ox"]
	var w: int = cube["w"]
	var oy: int = cube["top_oy"]
	# Ribbon across the top along both iso axes.
	for i in range(-7, 8):
		for k in [0, 1]:
			_put_on(img, ITEM_BASE.x + i * 2 + k, cy + i, gold, Color("#FF8DB5"))
			_put_on(img, ITEM_BASE.x + i * 2 + k, cy - i, gold, Color("#FF8DB5"))
	# Ribbon down the middle of each side face.
	for x in [ITEM_BASE.x - w / 4 - 1, ITEM_BASE.x - w / 4, ITEM_BASE.x + w / 4 - 1, ITEM_BASE.x + w / 4]:
		var ty := _diamond_bottom(w, ox, oy, x)
		for d in range(1, 19):
			_put(img, x, ty + d, gold if x < ITEM_BASE.x else gold_dark)
	# Bow: two loops above the centre.
	var bow := [
		Vector2i(-4, -3), Vector2i(-3, -3), Vector2i(-5, -2), Vector2i(-2, -2), Vector2i(-4, -1), Vector2i(-3, -1),
		Vector2i(3, -3), Vector2i(2, -3), Vector2i(4, -2), Vector2i(1, -2), Vector2i(3, -1), Vector2i(2, -1),
		Vector2i(-1, -1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 0),
	]
	for b in bow:
		_put(img, ITEM_BASE.x + b.x, cy + b.y - 1, gold)
	_put(img, ITEM_BASE.x - 4, cy - 3, Color("#FFF1B8"))
	_put(img, ITEM_BASE.x + 3, cy - 3, Color("#FFF1B8"))
	_outline(img, Color("#7A2443"))
	return img
