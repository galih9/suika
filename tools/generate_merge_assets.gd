extends SceneTree

## Generates the Merge Mode pixel-art PNGs (isometric grass tiles + box items).
## Run from the project folder:
##   godot --headless --path . --script res://tools/generate_merge_assets.gd
## Output goes to res://assets/merge/. Tweak the palettes below and re-run to restyle.
## To redraw only some files (and leave every other PNG alone, e.g. ones kiki is editing):
##   godot --headless --path . --script res://tools/generate_merge_assets.gd -- --only=grill.png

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


var _only: PackedStringArray = []  # File names to write (--only=a.png,b.png); empty: all.


func _init() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):
			_only = arg.substr(7).split(",", false)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	_save(_make_tile(GRASS_A, 0), "grass_a.png")
	_save_if_missing(_make_tile(GRASS_B, 1), "grass_b.png")  # kiki edits this one by hand.
	_save(_make_box_1(), "box_1.png")
	_save(_make_box_2(), "box_2.png")
	_save(_make_box_3(), "box_3.png")
	_save(_make_juice_1(), "juice_1.png")
	# juice_2 and juice_3 were touched up by hand (iso wheel, front roof post, straw): only draw them
	# if they're missing, so re-running this never wipes those fixes.
	_save_if_missing(_make_juice_2(), "juice_2.png")
	_save_if_missing(_make_juice_3(), "juice_3.png")
	_save(_make_juice_4(), "juice_4.png")
	_save(_make_juice_5(), "juice_5.png")
	_save(_make_juice_6(), "juice_6.png")
	for i in range(3):  # Drawn only when missing, so hand touch-ups stay.
		_save_if_missing(_make_bush_sheet(i), "bush_%d.png" % (i + 1))
	_save(_make_forest(), "forest.png")
	_save(_make_toilet(), "toilet.png")
	_save(_make_cherry(), "cherry.png")
	_save(_make_trash(), "trash.png")
	_save(_make_autotile_sheet(_draw_path_piece), "path.png")
	_save(_make_autotile_sheet(_draw_hedge_piece), "hedge.png")
	_save(_make_dojo(1), "dojo_1.png")
	_save(_make_dojo(2), "dojo_2.png")
	_save(_make_pond(), "pond.png")
	_save(_make_vending(0), "vending_1.png")
	_save(_make_vending(1), "vending_2.png")
	_save(_make_vending(2), "vending_3.png")
	_save(_make_pine_tree(), "pine.png")
	_save(_make_autotile_sheet(_draw_flowerbed_piece), "flowerbed.png")
	_save(_make_autotile_sheet(_draw_fence_piece), "fence.png")
	_save(_make_bench(), "bench.png")
	_save(_make_fountain(), "fountain.png")
	_save(_make_lantern(), "lantern.png")
	_save(_make_bamboo(), "bamboo.png")
	_save(_make_grill(), "grill.png")
	_save(_make_fruit_1(), "fruit_1.png")
	_save(_make_fruit_2(), "fruit_2.png")
	_save(_make_fruit_3(), "fruit_3.png")
	# The Apple Orchard and its cats: drawn only when missing, so hand touch-ups stay.
	_save_if_missing(_make_orchard(), "orchard.png")
	# The Bakery: also drawn only when missing.
	_save_if_missing(_make_bakery(), "bakery.png")
	_save_if_missing(_make_bakery_props(), "bakery_props.png")
	# The Cat Café: the same.
	_save_if_missing(_make_cafe(), "cafe.png")
	_save_if_missing(_make_cafe_props(), "cafe_props.png")
	# Customer spritesheet: meant to be touched up by hand, so it's only drawn when missing.
	_save_if_missing(_make_customers(), "customers.png")
	# Cat customers (what the game uses now): same layout as customers.png, also meant to be
	# touched up by hand, so it's only drawn when missing too.
	_save_if_missing(_make_cats(), "cats.png")
	_save_if_missing(_make_cat_actions(), "cat_actions.png")
	_save_if_missing(_make_cat_meals(), "cat_meals.png")
	_save_if_missing(_make_cat_play(), "cat_play.png")
	_save_if_missing(_make_cat_props(), "cat_props.png")
	_save_if_missing(_make_cat_orchard(), "cat_orchard.png")
	_save_if_missing(_make_orchard_props(), "orchard_props.png")
	# Cat furniture and seasonal decorations: drawn only when missing, so hand touch-ups stay.
	_save_if_missing(_make_cat_tree(), "cat_tree.png")
	_save_if_missing(_strip(range(3).map(_make_lucky_cat)), "lucky_cat.png")
	_save_if_missing(_strip(range(3).map(_make_speaker)), "speaker.png")
	_save_if_missing(_make_signpost(), "signpost.png")
	_save_if_missing(_strip(range(4).map(_make_tip_jar)), "tip_jar.png")
	_save_if_missing(_strip(range(4).map(_make_campfire)), "campfire.png")
	_save_if_missing(_make_cat_box(), "cat_box.png")
	_save_if_missing(_make_cat_box_front(), "cat_box_front.png")
	_save_if_missing(_strip(range(4).map(_make_yarn)), "yarn.png")
	_save_if_missing(_strip([0, 1, -1].map(_make_hammock)), "hammock.png")
	_save_if_missing(_strip([0, 1, -1].map(_make_hammock_front)), "hammock_front.png")
	_save_if_missing(_make_picnic(), "picnic.png")
	_save_if_missing(_strip([2, 0, 1, 3, 4].map(_make_swing)), "swing.png")
	_save_if_missing(_make_swing_front(), "swing_front.png")
	_save_if_missing(_make_snowman(), "snowman.png")
	_save_if_missing(_make_fairy_lights(), "fairy_lights.png")
	_save_if_missing(_make_cat_fun(), "cat_fun.png")
	_save_if_missing(_make_cat_fun_props(), "cat_fun_props.png")
	print("Merge assets written to ", OUT_DIR)
	quit()


func _save(img: Image, file_name: String) -> void:
	if not _only.is_empty() and not _only.has(file_name):
		return
	var err := img.save_png(ProjectSettings.globalize_path(OUT_DIR + file_name))
	if err != OK:
		push_error("Could not save %s (%d)" % [file_name, err])


func _save_if_missing(img: Image, file_name: String) -> void:
	if not FileAccess.file_exists(OUT_DIR + file_name):
		_save(img, file_name)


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
	return _draw_cube_at(img, ITEM_BASE, w, h, top, left, right)


## Same as _draw_cube, but standing on any bottom-face centre `base`.
func _draw_cube_at(img: Image, base: Vector2i, w: int, h: int, top: Color, left: Color, right: Color) -> Dictionary:
	var ox := base.x - w / 2
	# Bottom face centre is base; the top face is h px higher.
	var top_oy := base.y - w / 4 - h
	for x in range(ox, ox + w):
		var ty := _diamond_bottom(w, ox, top_oy, x)
		if ty < 0:
			continue
		var is_left := x < base.x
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


# --- Juice Stand -------------------------------------------------------------------------------
# Taller 32x52 canvas (room for the roof); the base centre sits at (16, 44), 8 px above the bottom
# edge like the boxes, so MergeBoard anchors every item at (width / 2, height - 8).

const JUICE_W := 32
const JUICE_H := 52
const JUICE_BASE := Vector2i(16, 44)

const WOOD_TOP := Color("#E9B57C")
const WOOD_L := Color("#C98E58")
const WOOD_R := Color("#A66F40")
const WOOD_LEG := Color("#B47A48")
const ORANGE := Color("#FF9A2E")
const ORANGE_LIGHT := Color("#FFC46B")
const ORANGE_DARK := Color("#E07A1A")
const LEAF := Color("#5CBF4A")
const JUICE_OUTLINE := Color("#5A3420")


func _juice_canvas() -> Image:
	var img := Image.create(JUICE_W, JUICE_H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return img


static func _rect(img: Image, x0: int, y0: int, x1: int, y1: int, c: Color) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			_put(img, x, y, c)


## A little orange: 3x3 with a highlight and a leaf.
static func _orange(img: Image, cx: int, cy: int) -> void:
	for o in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1)]:
		_put(img, cx + o.x, cy + o.y, ORANGE)
	_put(img, cx + 1, cy + 1, ORANGE_DARK)
	_put(img, cx - 1, cy - 1, ORANGE_LIGHT)
	_put(img, cx, cy - 2, LEAF)


## The juicer (white machine with an orange press dome), a glass of juice and an orange, placed
## around `t`, the centre of the table's top face.
func _juicer_set(img: Image, t: Vector2i) -> void:
	var body := _draw_cube_at(img, t + Vector2i(-3, 0), 8, 5, Color("#F2F6F9"), Color("#D3DDE5"), Color("#AEBBC6"))
	var top: int = body["top_cy"]
	var cx := t.x - 3
	# Press dome on top of the machine.
	_rect(img, cx - 2, top - 2, cx + 1, top, ORANGE)
	_rect(img, cx - 1, top - 4, cx, top - 3, ORANGE)
	_put(img, cx - 1, top - 3, ORANGE_LIGHT)
	_put(img, cx - 2, top - 2, ORANGE_LIGHT)
	_rect(img, cx + 1, top - 1, cx + 1, top, ORANGE_DARK)
	# Spout dripping into the front.
	_put(img, cx + 3, top + 3, Color("#AEBBC6"))
	# Glass of juice with a white rim and a straw.
	_rect(img, t.x + 3, t.y - 3, t.x + 5, t.y, Color("#FFD84A"))
	_put(img, t.x + 5, t.y, Color("#F0B92E"))
	_rect(img, t.x + 3, t.y - 4, t.x + 5, t.y - 4, Color("#FFFFFF"))
	_put(img, t.x + 5, t.y - 5, Color("#F2545B"))
	_put(img, t.x + 6, t.y - 6, Color("#F2545B"))
	# A spare orange at the front corner.
	_orange(img, t.x + 1, t.y + 3)


## Level 1: a simple wooden table with a juicer on top.
func _make_juice_1() -> Image:
	var img := _juice_canvas()
	# Back legs (left and right corners), then the top, then the front leg.
	_rect(img, 5, 33, 7, 44, WOOD_LEG)
	_rect(img, 25, 33, 27, 44, WOOD_LEG)
	var top := _draw_cube_at(img, Vector2i(16, 34), 24, 3, WOOD_TOP, WOOD_L, WOOD_R)
	_ridge(img, top, Color("#F7D2A4"))
	_rect(img, 15, 38, 17, 49, WOOD_L)
	_juicer_set(img, Vector2i(16, 31))
	_outline(img, JUICE_OUTLINE)
	return img


## Cabinet cart on two wheels with an orange stripe, shared by levels 2 and 3.
func _draw_cart(img: Image) -> void:
	var cab := _draw_cube_at(img, Vector2i(16, 40), 24, 10, WOOD_TOP, WOOD_L, WOOD_R)
	_ridge(img, cab, Color("#F7D2A4"))
	var ox: int = cab["ox"]
	var w: int = cab["w"]
	var oy: int = cab["top_oy"]
	for x in range(ox, ox + w):
		var ty := _diamond_bottom(w, ox, oy, x)
		for d in [4, 5]:
			_put(img, x, ty + d, ORANGE if x < JUICE_BASE.x else ORANGE_DARK)
	# Wheels on both sides.
	for c in [Vector2i(8, 41), Vector2i(24, 41)]:
		for dy in range(-3, 4):
			for dx in range(-3, 4):
				var d2 := dx * dx + dy * dy
				if d2 <= 10:
					_put(img, c.x + dx, c.y + dy, Color("#3B3B4A") if d2 > 2 else Color("#9AA3B0"))
		_put(img, c.x, c.y, Color("#D0D6DE"))
	# Push handle on the right.
	_rect(img, 28, 30, 29, 31, Color("#8A5A36"))
	_rect(img, 29, 27, 30, 30, Color("#8A5A36"))


## Level 2: the table becomes a cart on wheels.
func _make_juice_2() -> Image:
	var img := _juice_canvas()
	_draw_cart(img)
	_juicer_set(img, Vector2i(16, 30))
	_outline(img, JUICE_OUTLINE)
	return img


## Level 3: the cart gets two poles and a red-and-white striped roof with an orange on top.
func _make_juice_3() -> Image:
	var img := _juice_canvas()
	_draw_cart(img)
	_juicer_set(img, Vector2i(16, 30))
	_rect(img, 4, 15, 6, 30, WOOD_L)
	_rect(img, 26, 15, 28, 30, WOOD_R)
	var red := Color("#F2545B")
	var white := Color("#FFF4E8")
	var roof := _draw_cube_at(img, Vector2i(16, 14), 30, 3, white, Color("#C83A44"), Color("#A72F38"))
	var ox: int = roof["ox"]
	var w: int = roof["w"]
	var oy: int = roof["top_oy"]
	# Stripes running down the slope of the top face.
	_for_diamond(w, ox, oy, func(x: int, y: int, _r: int) -> void:
		if posmod(floori(float(x - 16) * 0.5) + (y - 11), 6) < 3:
			img.set_pixel(x, y, red)
	)
	# Scalloped trim hanging under the roof edge.
	for x in range(ox, ox + w):
		var ty := _diamond_bottom(w, ox, oy, x)
		if ty >= 0 and posmod(x, 4) < 2:
			_put(img, x, ty + 4, Color("#C83A44") if x < 16 else Color("#A72F38"))
	_orange(img, 16, 6)
	_outline(img, JUICE_OUTLINE)
	return img


# --- Big Juice Stand tiers (2x2 tiles) ---------------------------------------------------------
# 64 px wide canvases. The footprint centre sits at (32, height - 16), so the front corner of the
# 2x2 diamond touches the bottom edge. Positions are given in iso units: one tile is 8 units
# along u (towards the right / +x cell) and v (towards the left / +y cell); z is height in px.
# Lessons from the hand fixes: posts at every visible corner, two-tone so they read as 3D;
# nothing round drawn face-on; small details as clean solid shapes, not stray pixels.

const BIG_W := 64
const DECK_TOP := Color("#D9A066")
const DECK_L := Color("#B7814E")
const DECK_R := Color("#956238")
const SEAT := Color("#F2545B")
const SEAT_L := Color("#C83A44")
const SEAT_R := Color("#A72F38")
const CLOTH := Color("#FFF4E8")
const CLOTH_L := Color("#E6D9C6")
const CLOTH_R := Color("#CBBBA5")
const STRIPE_RED := Color("#F2545B")
const WALL_L := Color("#FFE2B8")
const WALL_R := Color("#E9BE88")
const GLASS := Color("#9FDDF5")
const GLASS_DARK := Color("#6FB6D8")

var _c := Vector2.ZERO  # Footprint centre of the canvas being drawn.


func _big_canvas(h: int) -> Image:
	var img := Image.create(BIG_W, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_c = Vector2(32.0, float(h - 16))
	return img


## Screen position of iso point (u, v) at height z.
func _p(u: float, v: float, z: float = 0.0) -> Vector2:
	return _c + Vector2(2.0 * u - 2.0 * v, u + v - z)


## A box standing on ground point (u, v) at height z, ex by ey units across, h px tall.
## top_fn(u, v) may recolour the top face (stripes, planks).
func _box(img: Image, u: float, v: float, z: float, ex: float, ey: float, h: int, top: Color, left: Color, right: Color, top_fn := Callable()) -> void:
	var c := _p(u, v, z)
	for x in range(img.get_width()):
		var ymin := 1 << 20
		var ymax := -(1 << 20)
		for y in range(-8, img.get_height() + h + 8):
			var q := Vector2(float(x) + 0.5, float(y) + 0.5) - c
			var uu := (q.x * 0.5 + q.y) * 0.5
			var vv := (q.y - q.x * 0.5) * 0.5
			if absf(uu) <= ex * 0.5 and absf(vv) <= ey * 0.5:
				ymin = mini(ymin, y)
				ymax = maxi(ymax, y)
		if ymax < ymin:
			continue
		var qb := Vector2(float(x) + 0.5, float(ymax) + 0.5) - c
		var ub := (qb.x * 0.5 + qb.y) * 0.5
		var vb := (qb.y - qb.x * 0.5) * 0.5
		var side := right if ex * 0.5 - ub < ey * 0.5 - vb else left
		for y in range(ymax - h + 1, ymax + 1):
			_put(img, x, y, side)
		for y in range(ymin, ymax + 1):
			var col := top
			if top_fn.is_valid():
				var q := Vector2(float(x) + 0.5, float(y) + 0.5) - c
				col = top_fn.call((q.x * 0.5 + q.y) * 0.5 + u, (q.y - q.x * 0.5) * 0.5 + v)
			_put(img, x, y - h, col)


## Paints a patch on a box's left face (v = const) or right face (u = const).
func _face(img: Image, on_left: bool, fixed: float, a0: float, a1: float, z0: int, z1: int, col: Color) -> void:
	var a := a0
	while a <= a1:
		for z in range(z0, z1 + 1):
			var pt := _p(a, fixed, float(z)) if on_left else _p(fixed, a, float(z))
			_put(img, floori(pt.x), floori(pt.y), col)
		a += 0.25


## A square post (two-tone, so it reads as 3D) from z0 up to z1.
func _post(img: Image, u: float, v: float, z0: float, z1: float, left := WOOD_L, right := WOOD_R) -> void:
	_box(img, u, v, z0, 1.6, 1.6, int(z1 - z0), left, left, right)


func _wood_deck(img: Image) -> void:
	_box(img, 0.0, 0.0, 0.0, 15.0, 15.0, 2, DECK_TOP, DECK_L, DECK_R, func(_u: float, v: float) -> Color:
		return DECK_L.lerp(DECK_TOP, 0.55) if posmod(floori(v), 4) == 0 else DECK_TOP
	)


## Stool: one leg and a red seat.
func _stool(img: Image, u: float, v: float, z: float = 2.0) -> void:
	_post(img, u, v, z, z + 5.0, Color("#8A5A36"), Color("#6E4428"))
	_box(img, u, v, z + 5.0, 3.5, 3.5, 2, SEAT, SEAT_L, SEAT_R)


## Small round-ish café table with a glass of juice on it.
func _cafe_table(img: Image, u: float, v: float, z: float = 2.0) -> void:
	_post(img, u, v, z, z + 7.0, Color("#8A5A36"), Color("#6E4428"))
	_box(img, u, v, z, 3.0, 3.0, 1, Color("#8A5A36"), Color("#8A5A36"), Color("#6E4428"))
	_box(img, u, v, z + 7.0, 6.0, 6.0, 2, CLOTH, CLOTH_L, CLOTH_R)
	var g := _p(u, v, z + 9.0)
	_rect(img, floori(g.x) - 1, floori(g.y) - 3, floori(g.x), floori(g.y), Color("#FFD84A"))
	_put(img, floori(g.x), floori(g.y), Color("#F0B92E"))
	_rect(img, floori(g.x) - 1, floori(g.y) - 4, floori(g.x), floori(g.y) - 4, Color.WHITE)


## A wooden bucket heaped with oranges, apples and limes.
func _fruit_bucket(img: Image, u: float, v: float, z: float) -> void:
	_box(img, u, v, z, 5.0, 5.0, 5, Color("#7A4A2A"), Color("#B47A48"), Color("#8A5A36"))
	_face(img, true, v + 2.5, u - 2.5, u + 2.5, int(z) + 1, int(z) + 1, Color("#8B98A6"))
	_face(img, false, u + 2.5, v - 2.5, v + 2.5, int(z) + 1, int(z) + 1, Color("#6E7A88"))
	var top := _p(u, v, z + 5.0)
	var fruit := [
		[Vector2i(-3, 0), ORANGE], [Vector2i(0, 1), Color("#E8423F")], [Vector2i(3, 0), Color("#8CD14A")],
		[Vector2i(-1, -2), ORANGE], [Vector2i(2, -2), ORANGE], [Vector2i(0, -4), Color("#E8423F")],
	]
	for f in fruit:
		var o: Vector2i = f[0]
		var col: Color = f[1]
		var cx := floori(top.x) + o.x
		var cy := floori(top.y) + o.y
		_rect(img, cx - 1, cy - 1, cx + 1, cy, col)
		_put(img, cx, cy - 2, col)
		_put(img, cx - 1, cy - 1, col.lightened(0.35))
	_put(img, floori(top.x), floori(top.y) - 6, LEAF)


## Level 4: the striped juice stand in the back corner of a wooden deck, with a café table and
## two stools on the other three tiles.
func _make_juice_4() -> Image:
	var img := _big_canvas(76)
	_wood_deck(img)
	var stand := Image.load_from_file(ProjectSettings.globalize_path(OUT_DIR + "juice_3.png"))
	var at := _p(-4.0, -4.0, 2.0)
	img.blend_rect(stand, Rect2i(Vector2i.ZERO, stand.get_size()), Vector2i(floori(at.x) - JUICE_BASE.x, floori(at.y) - JUICE_BASE.y))
	_stool(img, 4.5, -3.0)
	_stool(img, -3.0, 4.5)
	_cafe_table(img, 3.5, 3.5)
	_outline(img, JUICE_OUTLINE)
	return img


## Level 5: a juice bar counter along the back two tiles, under a striped awning on four posts,
## with a juicer and a heaped fruit bucket on the counter; a café table and stool in front.
func _make_juice_5() -> Image:
	var img := _big_canvas(100)
	_wood_deck(img)
	# Back posts first (they sit behind the counter).
	_post(img, -7.2, -7.2, 2.0, 40.0)
	_post(img, 7.2, -7.2, 2.0, 40.0)
	# Bottle shelf on a back wall.
	_box(img, 0.0, -6.8, 2.0, 13.0, 1.5, 24, WALL_L, WALL_L, WALL_R)
	_face(img, true, -6.05, -6.5, 6.5, 15, 15, WOOD_R)
	for i in range(5):
		var b := _p(-5.0 + float(i) * 2.5, -6.0, 20.0)
		var col: Color = [ORANGE, Color("#8CD14A"), Color("#E8423F"), Color("#FFD84A"), Color("#B76CE0")][i]
		_rect(img, floori(b.x) - 1, floori(b.y) - 4, floori(b.x), floori(b.y), col)
		_put(img, floori(b.x) - 1, floori(b.y) - 4, col.lightened(0.4))
		_rect(img, floori(b.x) - 1, floori(b.y) - 6, floori(b.x) - 1, floori(b.y) - 5, Color("#EDEDED"))
	# Counter with an orange stripe on both visible faces.
	_box(img, 0.0, -2.0, 2.0, 15.0, 5.0, 11, WOOD_TOP, WOOD_L, WOOD_R)
	_face(img, true, 0.5, -7.5, 7.5, 7, 8, ORANGE)
	_face(img, false, 7.5, -4.5, 0.5, 7, 8, ORANGE_DARK)
	# Juicer and the fruit bucket on the counter top.
	var j := _p(-3.5, -2.0, 13.0)
	_box(img, -3.5, -2.0, 13.0, 3.5, 3.5, 5, Color("#F2F6F9"), Color("#D3DDE5"), Color("#AEBBC6"))
	_rect(img, floori(j.x) - 2, floori(j.y) - 8, floori(j.x) + 1, floori(j.y) - 6, ORANGE)
	_rect(img, floori(j.x) - 1, floori(j.y) - 9, floori(j.x), floori(j.y) - 9, ORANGE_LIGHT)
	_fruit_bucket(img, 3.0, -2.0, 13.0)
	# Front posts (left and front-right corners) and the awning, high enough to show the counter.
	_post(img, -7.2, 0.2, 2.0, 40.0)
	_post(img, 7.2, 0.2, 2.0, 40.0)
	_box(img, 0.0, -3.5, 40.0, 16.5, 9.0, 3, CLOTH, SEAT_L, SEAT_R, func(u: float, _v: float) -> Color:
		return STRIPE_RED if posmod(floori(u + 8.0), 4) < 2 else CLOTH
	)
	# Seating on the two front tiles.
	_stool(img, -4.5, 4.0)
	_cafe_table(img, 3.0, 4.5)
	_outline(img, JUICE_OUTLINE)
	return img


## Level 6: a two-floor juice store. Ground floor: shop with a door, windows and striped awnings.
## Upstairs: an open terrace with railings, two café tables with stools and a parasol.
func _make_juice_6() -> Image:
	var img := _big_canvas(108)
	# Ground floor.
	_box(img, 0.0, 0.0, 0.0, 15.0, 15.0, 22, WALL_L, WALL_L, WALL_R)
	# Left face: door and a window.
	_face(img, true, 7.5, -1.0, 2.5, 0, 12, Color("#8A5A36"))
	_face(img, true, 7.5, -0.5, 2.0, 1, 11, Color("#A66F40"))
	_face(img, true, 7.5, 1.5, 1.75, 5, 6, Color("#FFD04A"))
	_face(img, true, 7.5, -6.0, -2.5, 5, 12, GLASS_DARK)
	_face(img, true, 7.5, -5.5, -3.0, 6, 11, GLASS)
	# Right face: a big shop window with oranges on display.
	_face(img, false, 7.5, -5.5, 5.0, 4, 13, GLASS_DARK)
	_face(img, false, 7.5, -5.0, 4.5, 5, 12, GLASS)
	for k in range(4):
		var o := _p(7.5, -3.5 + float(k) * 2.5, 6.0)
		_orange(img, floori(o.x), floori(o.y))
	# Striped awnings over both shop fronts.
	_box(img, 0.0, 8.6, 14.0, 15.0, 2.2, 2, CLOTH, SEAT_L, SEAT_R, func(u: float, _v: float) -> Color:
		return STRIPE_RED if posmod(floori(u + 8.0), 4) < 2 else CLOTH
	)
	_box(img, 8.6, 0.0, 14.0, 2.2, 15.0, 2, CLOTH, SEAT_L, SEAT_R, func(_u: float, v: float) -> Color:
		return STRIPE_RED if posmod(floori(v + 8.0), 4) < 2 else CLOTH
	)
	# Upstairs floor.
	_box(img, 0.0, 0.0, 22.0, 16.0, 16.0, 2, DECK_TOP, DECK_L, DECK_R, func(_u: float, v: float) -> Color:
		return DECK_L.lerp(DECK_TOP, 0.55) if posmod(floori(v), 4) == 0 else DECK_TOP
	)
	var fz := 24.0
	# Back railings.
	for t in [-7.4, -2.5, 2.5]:
		_post(img, t, -7.4, fz, fz + 6.0)
		_post(img, -7.4, t, fz, fz + 6.0)
	_box(img, 0.0, -7.4, fz + 5.0, 15.0, 1.0, 1, WOOD_TOP, WOOD_L, WOOD_R)
	_box(img, -7.4, 0.0, fz + 5.0, 1.0, 15.0, 1, WOOD_TOP, WOOD_L, WOOD_R)
	# Back table under a small parasol, then the front table.
	_stool(img, -0.5, -4.5, fz)
	_stool(img, -4.5, -0.5, fz)
	_cafe_table(img, -4.0, -4.0, fz)
	_post(img, -4.0, -4.0, fz + 9.0, fz + 20.0, Color("#EDEDED"), Color("#C9C9C9"))
	_box(img, -4.0, -4.0, fz + 20.0, 7.0, 7.0, 1, CLOTH, SEAT_L, SEAT_R, func(u: float, v: float) -> Color:
		return STRIPE_RED if posmod(floori(u - v + 16.0), 4) < 2 else CLOTH
	)
	_stool(img, 1.0, 4.5, fz)
	_stool(img, 4.5, 1.0, fz)
	_cafe_table(img, 3.5, 3.5, fz)
	# Front railings, with a post on every corner including the front one.
	for t in [-2.5, 2.5, 7.4]:
		_post(img, t, 7.4, fz, fz + 6.0)
		_post(img, 7.4, t, fz, fz + 6.0)
	_post(img, -7.4, 7.4, fz, fz + 6.0)
	_post(img, 7.4, -7.4, fz, fz + 6.0)
	_box(img, 0.0, 7.4, fz + 5.0, 15.6, 1.0, 1, WOOD_TOP, WOOD_L, WOOD_R)
	_box(img, 7.4, 0.0, fz + 5.0, 1.0, 15.6, 1, WOOD_TOP, WOOD_L, WOOD_R)
	_outline(img, JUICE_OUTLINE)
	return img


# --- Bushes ------------------------------------------------------------------------------------
# bush_1..3.png: one sheet per merge level, BUSH_VARIANTS frames side by side (32x40, level 3 is
# 32x48). Column = variation: red berries, pink camellias, blue hydrangeas, golden daisies.
# Every bush is a stack of leaf clumps drawn back to front, so each variation has its own shape.
# Customers walk out of them; the level 3 bush has a little hollow at the front.

const BUSH_VARIANTS := 4
const BUSH_PALS := [
	{"line": Color("#1F5130"), "deep": Color("#2B7440"), "dark": Color("#3B9648"), "mid": Color("#57B94F"), "light": Color("#85D85F"), "hi": Color("#B9F07F")},
	{"line": Color("#1B4A3A"), "deep": Color("#22664A"), "dark": Color("#2F8656"), "mid": Color("#46A764"), "light": Color("#6FC878"), "hi": Color("#A3E59A")},
	{"line": Color("#1A4650"), "deep": Color("#22636A"), "dark": Color("#2E847B"), "mid": Color("#45A78C"), "light": Color("#72CBA0"), "hi": Color("#A9E8BD")},
	{"line": Color("#48581C"), "deep": Color("#5F7A24"), "dark": Color("#7C9E2E"), "mid": Color("#A0C23C"), "light": Color("#C6DE58"), "hi": Color("#E9F48C")},
]
## Clumps [centre x, centre y, half width, half height] per level and variation, back to front.
const BUSH_CLUMPS := [
	[
		[[12.5, 28.0, 4.5, 4.0], [20.0, 28.5, 4.5, 4.0], [16.0, 29.5, 6.0, 5.5]],
		[[16.0, 25.5, 5.0, 4.5], [12.0, 30.0, 4.5, 4.0], [20.0, 30.0, 4.5, 4.0]],
		[[10.5, 30.0, 4.0, 3.5], [21.5, 30.0, 4.0, 3.5], [16.0, 29.0, 6.0, 5.5]],
		[[19.0, 26.0, 4.5, 4.5], [12.5, 29.0, 5.0, 5.0], [20.0, 31.0, 4.5, 3.5]],
	],
	[
		[[16.0, 19.5, 6.5, 5.5], [9.5, 24.0, 5.5, 5.0], [22.5, 24.0, 5.5, 5.0], [11.5, 29.5, 6.0, 5.0], [20.5, 29.5, 6.0, 5.0]],
		[[11.0, 21.0, 5.5, 5.0], [20.5, 20.0, 6.0, 5.5], [8.5, 27.5, 5.0, 5.0], [23.5, 27.5, 5.0, 5.0], [16.0, 28.5, 7.5, 6.0]],
		[[16.0, 20.0, 8.0, 6.0], [8.5, 27.0, 5.5, 5.0], [23.5, 27.0, 5.5, 5.0], [16.0, 29.5, 6.5, 5.0]],
		[[20.0, 18.5, 5.5, 5.0], [12.0, 22.0, 6.5, 5.5], [23.0, 26.0, 5.5, 5.0], [9.5, 29.0, 5.5, 4.5], [18.0, 30.0, 6.0, 4.5]],
	],
	[
		[[16.0, 18.5, 7.0, 6.0], [9.0, 25.0, 6.0, 5.5], [23.0, 25.0, 6.0, 5.5], [16.0, 27.5, 7.5, 6.0], [7.5, 35.0, 5.5, 6.0], [24.5, 35.0, 5.5, 6.0]],
		[[11.5, 20.0, 6.0, 5.5], [21.0, 18.5, 6.5, 6.0], [7.5, 28.0, 5.5, 5.5], [24.5, 27.5, 5.5, 5.5], [16.0, 27.5, 7.5, 6.0], [8.0, 36.0, 5.5, 5.5], [24.0, 36.0, 5.5, 5.5]],
		[[16.0, 20.0, 9.5, 7.5], [7.5, 28.0, 5.5, 5.5], [24.5, 28.0, 5.5, 5.5], [16.0, 29.0, 7.0, 5.0], [7.5, 36.0, 5.5, 5.5], [24.5, 36.0, 5.5, 5.5]],
		[[20.5, 17.0, 5.5, 5.0], [13.0, 21.5, 6.5, 5.5], [24.0, 25.0, 5.5, 5.5], [8.0, 28.5, 5.5, 5.5], [17.0, 29.0, 7.0, 5.0], [7.5, 36.5, 5.5, 5.0], [24.5, 35.5, 5.5, 6.0]],
	],
]
## Where the berries or blossoms sit (their middle pixel).
const BUSH_BLOOMS := [
	[
		[[14, 27], [19, 29], [15, 32]],
		[[16, 24], [11, 29], [21, 30]],
		[[15, 27], [10, 30], [19, 31]],
		[[19, 25], [12, 28], [20, 31]],
	],
	[
		[[13, 18], [19, 20], [8, 23], [24, 24], [11, 29], [21, 28], [17, 32]],
		[[10, 20], [21, 18], [7, 27], [24, 27], [15, 27], [19, 31]],
		[[13, 18], [20, 19], [8, 26], [24, 26], [15, 29]],
		[[20, 17], [12, 21], [24, 25], [8, 29], [17, 29]],
	],
	[
		[[13, 17], [19, 19], [7, 24], [24, 24], [13, 26], [19, 28], [6, 33], [9, 37], [24, 33], [26, 37]],
		[[10, 19], [21, 16], [6, 27], [25, 26], [13, 26], [19, 28], [7, 36], [25, 36]],
		[[11, 17], [19, 16], [16, 22], [7, 27], [25, 27], [15, 29], [7, 36], [25, 36]],
		[[20, 16], [12, 20], [25, 24], [7, 27], [16, 28], [7, 36], [25, 35]],
	],
]


func _make_bush_sheet(level: int) -> Image:
	var h := 48 if level == 2 else ITEM_H
	var sheet := Image.create(ITEM_W * BUSH_VARIANTS, h, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for v in range(BUSH_VARIANTS):
		sheet.blit_rect(_bush_frame(level, v, h), Rect2i(0, 0, ITEM_W, h), Vector2i(v * ITEM_W, 0))
	return sheet


func _bush_frame(level: int, v: int, h: int) -> Image:
	var img := Image.create(ITEM_W, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var pal: Dictionary = BUSH_PALS[v]
	if level == 2:
		# The hollow customers come out of: a dark arch, framed by the clumps drawn over it.
		_rect(img, 9, 30, 22, 39, pal["line"])
		_rect(img, 13, 33, 18, 40, (pal["line"] as Color).darkened(0.45))
		_rect(img, 12, 35, 19, 40, (pal["line"] as Color).darkened(0.45))
	for c in BUSH_CLUMPS[level][v]:
		_leaf_clump(img, float(c[0]), float(c[1]), float(c[2]), float(c[3]), pal)
	for b in BUSH_BLOOMS[level][v]:
		_bush_bloom(img, int(b[0]), int(b[1]), v, level)
	_outline_outside(img, pal["line"])
	return img


## A rounded clump of leaves lit from the top left. The edges between its shades are scalloped,
## which reads as leaves, and a dark rim keeps it apart from the clumps behind it.
func _leaf_clump(img: Image, cx: float, cy: float, rx: float, ry: float, pal: Dictionary) -> void:
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var px := float(x) + 0.5 - cx
			var py := float(y) + 0.5 - cy
			var rim := Vector2(px / (rx + 1.0), py / (ry + 1.0)).length()
			if rim > 0.97:
				continue
			if Vector2(px / rx, py / ry).length() > 0.97:
				if img.get_pixel(x, y).a > 0.5:
					img.set_pixel(x, y, pal["line"] if py > 0.0 else pal["deep"])
				continue
			var t := (fposmod(px + 1.5, 4.0) - 2.0) / 2.0
			var shade := 0.4 * px / rx + 0.85 * py / ry + 0.26 * (t * t - 0.5)
			var key := "deep"
			if shade < -0.68:
				key = "hi"
			elif shade < -0.28:
				key = "light"
			elif shade < 0.22:
				key = "mid"
			elif shade < 0.6:
				key = "dark"
			img.set_pixel(x, y, pal[key])


## One berry or blossom centred on (x, y).
func _bush_bloom(img: Image, x: int, y: int, v: int, level: int) -> void:
	match v:
		0:  # A pair of red berries.
			_rect(img, x, y, x + 1, y + 1, Color("#E23B45"))
			_put(img, x, y, Color("#FF9C94"))
			_put(img, x + 1, y + 1, Color("#A3213A"))
		1:  # A pink camellia: four petals around a yellow middle.
			for o in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]:
				_put(img, x + o.x, y + o.y, Color("#FF8DB5") if o.x + o.y < 0 else Color("#E85A94"))
			_put(img, x, y, Color("#FFE27A"))
		2:  # A round blue hydrangea head.
			_rect(img, x - 1, y - 1, x + 1, y + 1, Color("#6E8BF0"))
			_rect(img, x - 1, y - 1, x, y - 1, Color("#C3D2FF"))
			_put(img, x - 1, y, Color("#9DB4FF"))
			_put(img, x + 1, y + 1, Color("#4A5CC4"))
			if level > 0:
				_put(img, x, y - 2, Color("#9DB4FF"))
				_put(img, x + 2, y, Color("#4A5CC4"))
				_put(img, x - 2, y, Color("#9DB4FF"))
				_put(img, x, y + 2, Color("#4A5CC4"))
		_:  # A white daisy with a golden middle.
			for o in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]:
				_put(img, x + o.x, y + o.y, Color("#FFFFFF") if o.x + o.y < 0 else Color("#E6E3D3"))
			_put(img, x, y, Color("#FF9F2E"))


# --- Customers ---------------------------------------------------------------------------------
# customers.png: 4 columns x 5 rows of 12x18 frames. Columns: stand, stand + drink, sit,
# sit + drink. Rows: 5 customers. The feet (or, sitting, the seat) are at frame pixel (6, 16).
# The outline goes around the figure (not over it) so 2 px legs and arms keep their colour.

const CUST_W := 12
const CUST_H := 18
const CUSTOMERS := [
	{"skin": "#F6D2B3", "hair": "#6B3E26", "style": "short", "shirt": "#4FA6E2", "pants": "#3B4A6B"},
	{"skin": "#D9A27A", "hair": "#2B2B33", "style": "long", "shirt": "#F2545B", "pants": "#5A4636"},
	{"skin": "#8D5A3B", "hair": "#2B2B33", "style": "puff", "shirt": "#8CD14A", "pants": "#3B3B4A"},
	{"skin": "#F6D2B3", "hair": "#F2C94C", "style": "pigtails", "shirt": "#B76CE0", "pants": "#2E5E8C"},
	{"skin": "#C68B62", "hair": "#D9692B", "style": "cap", "shirt": "#FFD04A", "pants": "#4A4A5A"},
]


func _make_customers() -> Image:
	var sheet := Image.create(CUST_W * 4, CUST_H * CUSTOMERS.size(), false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for row in range(CUSTOMERS.size()):
		for col in range(4):
			var f := _customer_frame(CUSTOMERS[row], col >= 2, col % 2 == 1)
			sheet.blit_rect(f, Rect2i(0, 0, CUST_W, CUST_H), Vector2i(col * CUST_W, row * CUST_H))
	return sheet


## One tiny person. Sitting lowers the body 3 px and bends the legs; drinking raises a juice cup.
func _customer_frame(c: Dictionary, sitting: bool, drinking: bool) -> Image:
	var img := Image.create(CUST_W, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var skin := Color(c["skin"])
	var hair := Color(c["hair"])
	var shirt := Color(c["shirt"])
	var pants := Color(c["pants"])
	var shoe := Color("#3A2A22")
	var dy := 3 if sitting else 0
	# Legs.
	if sitting:
		_rect(img, 4, 12, 8, 13, pants)  # Lap.
		_rect(img, 3, 14, 4, 14, pants)  # Shins hang down in front.
		_rect(img, 8, 14, 9, 14, pants)
		_put(img, 3, 15, shoe)
		_put(img, 9, 15, shoe)
	else:
		_rect(img, 4, 11, 5, 14, pants)
		_rect(img, 7, 11, 8, 14, pants)
		_rect(img, 4, 15, 5, 15, shoe)
		_rect(img, 7, 15, 8, 15, shoe)
	# Body and arms.
	_rect(img, 4, 6 + dy, 8, 10 + dy - (1 if sitting else 0), shirt)
	_rect(img, 3, 6 + dy, 3, 9 + dy - (1 if sitting else 0), shirt)
	_put(img, 3, 10 + dy - (1 if sitting else 0), skin)
	if drinking:
		# Right arm up, cup at the mouth.
		_put(img, 9, 6 + dy, shirt)
		_put(img, 9, 5 + dy, skin)
		_rect(img, 9, 3 + dy, 10, 4 + dy, Color("#FFD84A"))
		_put(img, 10, 2 + dy, Color("#F2545B"))
	else:
		_rect(img, 9, 6 + dy, 9, 9 + dy - (1 if sitting else 0), shirt)
		_put(img, 9, 10 + dy - (1 if sitting else 0), skin)
	# Head.
	_rect(img, 4, 1 + dy, 8, 5 + dy, skin)
	_put(img, 5, 3 + dy, Color("#2B2B33"))
	_put(img, 7, 3 + dy, Color("#2B2B33"))
	# Hair.
	_rect(img, 4, 0 + dy, 8, 1 + dy, hair)
	match String(c["style"]):
		"long":
			_rect(img, 3, 1 + dy, 3, 6 + dy, hair)
			_rect(img, 9, 1 + dy, 9, 6 + dy, hair)
		"puff":
			_rect(img, 3, 0 + dy, 9, 1 + dy, hair)
			_rect(img, 3, 2 + dy, 3, 3 + dy, hair)
			_rect(img, 9, 2 + dy, 9, 3 + dy, hair)
		"pigtails":
			_put(img, 3, 2 + dy, hair)
			_put(img, 9, 2 + dy, hair)
			_put(img, 2, 3 + dy, hair)
			_put(img, 10, 3 + dy, hair)
		"cap":
			_rect(img, 4, 0 + dy, 9, 1 + dy, hair)
			_rect(img, 9, 2 + dy, 10, 2 + dy, hair)
		_:
			_put(img, 4, 2 + dy, hair)
			_put(img, 8, 2 + dy, hair)
	var out := Image.create(CUST_W, CUST_H, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	out.blit_rect(img, Rect2i(0, 0, CUST_W, 16), Vector2i(0, 1))
	_outline_outside(out, Color("#2A1F1A"))
	return out


## Darkens every transparent pixel that touches an opaque one: an outline around the shape.
func _outline_outside(img: Image, col: Color) -> void:
	var src := img.duplicate() as Image
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			if src.get_pixel(x, y).a > 0.5:
				continue
			for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx: int = x + o.x
				var ny: int = y + o.y
				if nx >= 0 and ny >= 0 and nx < img.get_width() and ny < img.get_height() and src.get_pixel(nx, ny).a > 0.5:
					img.set_pixel(x, y, col)
					break


# --- Forest (2x2 obstacle) ---------------------------------------------------------------------

const PINE_L := Color("#3E9A3A")
const PINE_R := Color("#2E7A32")
const PINE_LIGHT := Color("#5CBF4A")
const CANOPY := Color("#5CBF4A")
const CANOPY_DARK := Color("#3E9A3A")
const CANOPY_LIGHT := Color("#8DDB69")
const TRUNK_L := Color("#8A5A36")
const TRUNK_R := Color("#6E4428")


## A pine: trunk plus three stacked triangles, lit from the left.
func _pine(img: Image, u: float, v: float, tall: int) -> void:
	_post(img, u, v, 0.0, 4.0, TRUNK_L, TRUNK_R)
	var base := _p(u, v, 0.0)
	var cx := floori(base.x)
	for k in range(3):
		var bottom := floori(base.y) - 3 - k * (tall / 3)
		var half := 10 - k * 3
		var height := 8 + (tall / 12)
		for r in range(height):
			var w := int(round(float(half) * float(r + 1) / float(height)))
			var y := bottom - height + 1 + r
			for x in range(cx - w, cx + w):
				var col := PINE_L if x < cx else PINE_R
				if x == cx - w and r > 1:
					col = PINE_LIGHT
				_put(img, x, y, col)


## A round broadleaf tree: trunk plus a shaded ball of leaves with a few highlights.
func _round_tree(img: Image, u: float, v: float, r: float) -> void:
	_post(img, u, v, 0.0, 5.0, TRUNK_L, TRUNK_R)
	var c := _p(u, v, 4.0 + r)
	for y in range(floori(c.y - r) - 1, floori(c.y + r) + 2):
		for x in range(floori(c.x - r) - 1, floori(c.x + r) + 2):
			var d := Vector2(float(x) + 0.5, float(y) + 0.5) - c
			if d.length() <= r:
				var shade := d.dot(Vector2(0.6, 0.8)) / r
				_put(img, x, y, CANOPY_LIGHT if shade < -0.5 else (CANOPY_DARK if shade > 0.3 else CANOPY))
	for o in [Vector2i(-3, -2), Vector2i(1, -4), Vector2i(3, 1), Vector2i(-1, 3)]:
		_put(img, floori(c.x) + o.x, floori(c.y) + o.y, CANOPY_DARK)
		_put(img, floori(c.x) + o.x + 1, floori(c.y) + o.y - 1, CANOPY_LIGHT)


## Forest: a dense clump of pines and round trees on a dark forest floor covering 2x2 tiles.
func _make_forest() -> Image:
	var img := _big_canvas(78)
	_box(img, 0.0, 0.0, 0.0, 15.0, 15.0, 1, Color("#4FA342"), Color("#3E8A36"), Color("#2F6E2B"), func(u: float, v: float) -> Color:
		return Color("#5BB04B") if posmod(floori(u * 1.7 + v * 2.3), 5) == 0 else Color("#4FA342")
	)
	# Back to front so nearer trees overlap the ones behind.
	_pine(img, -4.5, -4.5, 30)
	_round_tree(img, 3.5, -4.0, 9.5)
	_round_tree(img, -4.0, 3.5, 9.0)
	_pine(img, 0.0, 0.0, 34)
	_pine(img, 5.0, 2.5, 24)
	_pine(img, 2.0, 5.5, 26)
	# A stump and a mushroom at the front edge.
	_box(img, -2.0, 6.5, 0.0, 2.0, 2.0, 2, Color("#D9A066"), TRUNK_L, TRUNK_R)
	var m := _p(6.5, 6.0, 0.0)
	_rect(img, floori(m.x), floori(m.y) - 2, floori(m.x), floori(m.y), Color("#FFF4E8"))
	_rect(img, floori(m.x) - 1, floori(m.y) - 3, floori(m.x) + 1, floori(m.y) - 3, Color("#E8423F"))
	_outline(img, Color("#1F4A24"))
	return img


# --- Support items (1x1) -----------------------------------------------------------------------
# Same 32x40 canvas as the boxes, drawn with the iso helpers: one tile is 8 units across.

func _small_canvas() -> Image:
	var img := Image.create(ITEM_W, ITEM_H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_c = Vector2(16.0, 32.0)
	return img


## Small toilet booth: blue walls, white roof, a door with a little window on the front left.
func _make_toilet() -> Image:
	var img := _small_canvas()
	_box(img, 0.0, 0.0, 0.0, 5.5, 5.5, 19, Color("#7CCBFA"), Color("#4FA6E2"), Color("#3584C2"))
	_box(img, 0.0, 0.0, 19.0, 6.5, 6.5, 2, Color("#FFFFFF"), Color("#E6EEF4"), Color("#C9D6E0"))
	# Door on the left face, with a heart-shaped vent and a handle.
	_face(img, true, 2.75, -2.0, 1.5, 1, 15, Color("#3584C2"))
	_face(img, true, 2.75, -1.5, 1.0, 2, 14, Color("#5DB5EE"))
	_face(img, true, 2.75, -0.75, 0.25, 11, 12, Color("#F2545B"))
	_face(img, true, 2.75, 0.5, 0.75, 7, 7, Color("#FFD04A"))
	# A small sign on the right face.
	_face(img, false, 2.75, -1.0, 1.0, 12, 15, Color("#FFFFFF"))
	_face(img, false, 2.75, -0.5, 0.5, 13, 14, Color("#3584C2"))
	_outline(img, Color("#1F4E7A"))
	return img


## Cherry blossom tree, bonsai style: a twisted trunk rooted in a little dirt mound, under a
## canopy of layered pink blossom clumps. 32x50, the ground in the usual spot.
func _make_cherry() -> Image:
	var img := Image.create(ITEM_W, 50, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_c = Vector2(16.0, 42.0)
	var gy := 42.0
	# Dirt mound, with crumbs around it.
	for y in range(36, 47):
		for x in range(4, 29):
			var d := Vector2((float(x) + 0.5 - 16.0) / 10.0, (float(y) + 0.5 - gy) / 3.6)
			if d.length() <= 1.0:
				var col := Color("#6B4226") if d.y > 0.35 else (Color("#9A6A40") if d.y < -0.4 else Color("#83552F"))
				_put(img, x, y, col)
	for cr in [Vector2i(4, 44), Vector2i(27, 43), Vector2i(7, 46), Vector2i(24, 46), Vector2i(29, 41)]:
		_put(img, cr.x, cr.y, Color("#83552F"))
	# Roots spreading over the mound.
	for root in [[Vector2(15.0, 39.0), Vector2(8.0, 42.0)], [Vector2(18.0, 39.0), Vector2(25.0, 42.0)], [Vector2(16.0, 40.0), Vector2(12.0, 44.0)], [Vector2(18.0, 40.0), Vector2(21.0, 44.0)]]:
		var a: Vector2 = root[0]
		var b: Vector2 = root[1]
		for k in range(9):
			var q := a.lerp(b, float(k) / 8.0)
			_put(img, floori(q.x), floori(q.y), Color("#4E2E1C"))
			_put(img, floori(q.x), floori(q.y) - 1, Color("#7A4A2E"))
	# Twisted trunk: leans right, then curves back up-left into the canopy.
	for y in range(18, 41):
		var t := float(40 - y) / 22.0
		var cx := 16.0 + 4.0 * sin(t * PI * 0.9) - 2.5 * t
		var w := lerpf(4.2, 2.0, t)
		for x in range(floori(cx - w), ceili(cx + w)):
			var f := (float(x) + 0.5 - (cx - w)) / (2.0 * w)
			var col := Color("#A8703F") if f < 0.3 else (Color("#4E2E1C") if f > 0.72 else Color("#7A4A2E"))
			# Bark twist: a light streak winding round.
			if absf(f - fposmod(float(y) * 0.11, 1.0)) < 0.12:
				col = Color("#C08A55")
			_put(img, x, y, col)
	# Branches into the canopy.
	for br in [[Vector2(16.0, 24.0), Vector2(23.0, 19.0)], [Vector2(15.0, 25.0), Vector2(9.0, 21.0)], [Vector2(16.0, 21.0), Vector2(15.0, 14.0)]]:
		var a: Vector2 = br[0]
		var b: Vector2 = br[1]
		for k in range(11):
			var q := a.lerp(b, float(k) / 10.0)
			_put(img, floori(q.x), floori(q.y), Color("#5A3428"))
			_put(img, floori(q.x) + 1, floori(q.y), Color("#7A4A2E"))
	# Blossom clumps, back to front: light on the top-left, a darker rim on the bottom-right so
	# each clump stands out from the one behind it.
	var clumps := [
		[15.0, 6.5, 5.0], [10.0, 9.0, 4.5], [20.5, 8.5, 4.5], [6.5, 14.0, 4.0], [15.5, 12.0, 5.0],
		[25.0, 14.5, 3.8], [10.5, 17.0, 4.2], [20.5, 16.5, 4.2], [5.5, 20.5, 3.2], [26.0, 21.0, 3.2],
	]
	for cl in clumps:
		var cc := Vector2(cl[0], cl[1])
		var r: float = cl[2]
		for y in range(floori(cc.y - r) - 1, ceili(cc.y + r) + 1):
			for x in range(floori(cc.x - r) - 1, ceili(cc.x + r) + 1):
				var d := Vector2(float(x) + 0.5, float(y) + 0.5) - cc
				# Bumpy edge, like little flower bunches.
				var rr := r + 0.6 * sin(atan2(d.y, d.x) * 5.0 + cc.x)
				if d.length() > rr:
					continue
				var shade := d.dot(Vector2(0.6, 0.8)) / rr
				var col := Color("#F4A3B9")
				if d.length() > rr - 0.9 and shade > 0.25:
					col = Color("#8E3E5A")
				elif d.length() > rr - 1.8 and shade > 0.0:
					col = Color("#C4607F")
				elif shade < -0.45:
					col = Color("#FFE0EA")
				elif shade < -0.1:
					col = Color("#FFC2D3")
				elif shade > 0.45:
					col = Color("#DE7E9C")
				_put(img, x, y, col)
		# A few single flowers with peach centres.
		for o in [Vector2i(-2, -1), Vector2i(1, 1), Vector2i(-1, 2)]:
			var fx: int = floori(cc.x) + o.x
			var fy: int = floori(cc.y) + o.y
			if img.get_pixel(fx, fy).a > 0.0:
				_put(img, fx, fy, Color("#F7B28A"))
				_put(img, fx - 1, fy, Color("#FFE0EA"))
	# Twigs peeking out between clumps.
	for tw in [Vector2i(12, 13), Vector2i(19, 12), Vector2i(8, 18), Vector2i(23, 18), Vector2i(16, 9)]:
		_put(img, tw.x, tw.y, Color("#5A3428"))
		_put(img, tw.x + 1, tw.y + 1, Color("#5A3428"))
	_outline(img, Color("#3E2028"))
	# Fallen petals on the grass.
	for pt in [Vector2i(3, 47), Vector2i(28, 46), Vector2i(26, 48)]:
		_put(img, pt.x, pt.y, Color("#FFC2D3"))
	return img


## Trash can: a green bin with a lid, a handle and a little recycling stripe.
func _make_trash() -> Image:
	var img := _small_canvas()
	_box(img, 0.0, 0.0, 0.0, 4.5, 4.5, 10, Color("#5CBF4A"), Color("#4FA342"), Color("#3E8A36"))
	_face(img, true, 2.25, -2.25, 2.25, 4, 5, Color("#FFFFFF"))
	_face(img, false, 2.25, -2.25, 2.25, 4, 5, Color("#E0E0E0"))
	_box(img, 0.0, 0.0, 10.0, 5.5, 5.5, 2, Color("#6FD35A"), Color("#4FA342"), Color("#3E8A36"))
	_box(img, 0.0, 0.0, 12.0, 1.5, 1.5, 1, Color("#3E8A36"), Color("#3E8A36"), Color("#2E6E2A"))
	_outline(img, Color("#245B2A"))
	return img


# --- Decorations: autotile sheets ---------------------------------------------------------------
# 4x4 frames of 32x40; frame index = connection mask: 1 = north (cell y-1), 2 = east (x+1),
# 4 = south (y+1), 8 = west (x-1). Each piece reaches the tile edge on its connected sides, so
# neighbours join up. No outline on these, so joins stay seamless.

const MASK_N := 1
const MASK_E := 2
const MASK_S := 4
const MASK_W := 8


func _make_autotile_sheet(piece: Callable) -> Image:
	var sheet := Image.create(ITEM_W * 4, ITEM_H * 4, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for mask in range(16):
		var img := _small_canvas()
		piece.call(img, mask)
		sheet.blit_rect(img, Rect2i(0, 0, ITEM_W, ITEM_H), Vector2i((mask % 4) * ITEM_W, (mask / 4) * ITEM_H))
	return sheet


## Strips of the piece: the centre plus an arm towards each connected side (back arms first).
func _autotile_parts(mask: int, half: float) -> Array:
	var parts: Array = []
	if mask & MASK_N:
		parts.append([0.0, -2.0 - half * 0.5, 2.0 * half, 4.0 - half + 0.01])
	if mask & MASK_W:
		parts.append([-2.0 - half * 0.5, 0.0, 4.0 - half + 0.01, 2.0 * half])
	parts.append([0.0, 0.0, 2.0 * half, 2.0 * half])
	if mask & MASK_E:
		parts.append([2.0 + half * 0.5, 0.0, 4.0 - half + 0.01, 2.0 * half])
	if mask & MASK_S:
		parts.append([0.0, 2.0 + half * 0.5, 2.0 * half, 4.0 - half + 0.01])
	return parts


## Solid made of all the parts at once (so joins show no seams): top face where the footprint is
## seen from above, left/right faces on its front edges. Parts are [u, v, ex, ey] boxes.
func _prism(img: Image, parts: Array, h: int, top: Color, left: Color, right: Color, top_fn := Callable()) -> void:
	var inside := func(u: float, v: float) -> bool:
		for part in parts:
			if absf(u - part[0]) <= part[2] * 0.5 and absf(v - part[1]) <= part[3] * 0.5:
				return true
		return false
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var q := Vector2(float(x) + 0.5, float(y) + 0.5) - _c
			for z in range(h, -1, -1):
				var uu := (q.x * 0.5 + q.y + float(z)) * 0.5
				var vv := (q.y + float(z) - q.x * 0.5) * 0.5
				if not inside.call(uu, vv):
					continue
				var col := top
				if z == h:
					if top_fn.is_valid():
						col = top_fn.call(uu, vv)
				elif not inside.call(uu, vv + 0.5):
					col = left
				else:
					col = right
				img.set_pixel(x, y, col)
				break


## Cobblestone path, 1 px thick, 3.5 units wide.
func _draw_path_piece(img: Image, mask: int) -> void:
	var stone := func(u: float, v: float) -> Color:
		var gu := posmod(floori(u * 1.0 + 8.0), 2)
		var gv := posmod(floori(v * 1.0 + 8.0), 2)
		return Color("#E8DCC4") if (gu + gv) % 2 == 0 else Color("#D6C6A8")
	_prism(img, _autotile_parts(mask, 1.75), 1, Color("#E8DCC4"), Color("#B8A584"), Color("#A08E70"), stone)


## Trimmed box hedge, 10 px tall, 4.5 units wide.
func _draw_hedge_piece(img: Image, mask: int) -> void:
	var leaves := func(u: float, v: float) -> Color:
		return Color("#6CC64F") if posmod(floori(u * 1.3) + floori(v * 1.7), 3) == 0 else Color("#5CBF4A")
	_prism(img, _autotile_parts(mask, 2.25), 10, Color("#5CBF4A"), Color("#3E9A3A"), Color("#2E7A32"), leaves)


# --- Dojo (2x2 production item, 2 levels) -------------------------------------------------------

const DOJO_STONE := [Color("#C9C3B8"), Color("#A8A196"), Color("#8E877C")]
const DOJO_PAPER_L := Color("#F6EEDF")
const DOJO_PAPER_R := Color("#DDD0BA")
const DOJO_WOOD := Color("#5A3A28")
const DOJO_WOOD_R := Color("#462C1F")
const DOJO_ROOF := [Color("#4A5878"), Color("#3A4663"), Color("#2C3650")]  # top, left, right
const DOJO_ROOF_LIGHT := Color("#6878A0")


## Walls of one storey: paper panels in a dark wooden frame (corner posts, top and bottom beams,
## a middle post on each face), half extent `e` units, from z0 to z1.
func _dojo_walls(img: Image, e: float, z0: float, z1: float) -> void:
	_box(img, 0.0, 0.0, z0, e * 2.0, e * 2.0, int(z1 - z0), DOJO_PAPER_L, DOJO_PAPER_L, DOJO_PAPER_R)
	for z in [z0, z0 + 1.0, z1 - 1.0]:
		_face(img, true, e, -e, e, int(z), int(z), DOJO_WOOD)
		_face(img, false, e, -e, e, int(z), int(z), DOJO_WOOD_R)
	for a in [-e, 0.0, e]:
		_face(img, true, e, a, a, int(z0), int(z1), DOJO_WOOD)
		_face(img, false, e, a, a, int(z0), int(z1), DOJO_WOOD_R)
	# Lattice on the paper: a thin cross bar half-way up.
	var mid := int((z0 + z1) * 0.5)
	_face(img, true, e, -e, e, mid, mid, DOJO_PAPER_R)
	_face(img, false, e, -e, e, mid, mid, Color("#C4B59C"))


## A hipped tile roof: stacked layers shrinking towards the ridge, eaves hanging over the walls.
func _dojo_roof(img: Image, eave: float, z0: float, layers: int, step: float) -> float:
	var z := z0
	var e := eave
	for k in range(layers):
		var top: Color = DOJO_ROOF_LIGHT if k % 2 == 0 else DOJO_ROOF[0]
		_box(img, 0.0, 0.0, z, e * 2.0, e * 2.0, 1, top, DOJO_ROOF[1], DOJO_ROOF[2])
		z += 1.0
		e -= step
	# Ridge cap.
	_box(img, 0.0, 0.0, z, maxf(e * 2.0, 2.0), maxf(e * 2.0, 2.0), 2, Color("#2C3650"), Color("#232B40"), Color("#1B2131"))
	return z + 2.0


func _make_dojo(level: int) -> Image:
	var img := _big_canvas(84 if level == 1 else 104)
	# Stone platform and a step up to the door.
	_box(img, 0.0, 0.0, 0.0, 15.0, 15.0, 3, DOJO_STONE[0], DOJO_STONE[1], DOJO_STONE[2])
	_box(img, 0.0, 7.0, 0.0, 4.0, 2.0, 1, DOJO_STONE[0], DOJO_STONE[1], DOJO_STONE[2])
	var e := 5.5
	var wall_top := 21.0 if level == 1 else 25.0
	_dojo_walls(img, e, 3.0, wall_top)
	# Door on the front-left face: dark opening with a red half-curtain, and a sign above it.
	var door_top := 3.0 + 10.0
	_face(img, true, e, -1.75, 1.75, 3, int(door_top), Color("#2A1C14"))
	_face(img, true, e, -1.75, 1.75, int(door_top) - 4, int(door_top), Color("#D8433C"))
	_face(img, true, e, -0.1, 0.1, int(door_top) - 4, int(door_top) - 1, Color("#2A1C14"))
	_face(img, true, e, -1.25, 1.25, int(door_top) + 2, int(door_top) + 4, Color("#E8C27A"))
	_face(img, true, e, -0.5, 0.5, int(door_top) + 3, int(door_top) + 3, DOJO_WOOD)
	var z := _dojo_roof(img, e + 2.5, wall_top, 8 if level == 1 else 4, 0.9)
	if level == 2:
		# Second storey with its own smaller roof: a taller, grander dojo.
		_dojo_walls(img, 3.5, z - 2.0, z + 9.0)
		_face(img, true, 3.5, -1.0, 1.0, int(z + 2.0), int(z + 5.0), Color("#2A1C14"))
		_face(img, false, 3.5, -1.0, 1.0, int(z + 2.0), int(z + 5.0), Color("#2A1C14"))
		z = _dojo_roof(img, 5.5, z + 9.0, 7, 0.75)
	_outline(img, Color("#1E2433"))
	return img


# --- Fishpond (3x3 decoration) -----------------------------------------------------------------
# 96 px wide: one tile is 8 units, so the footprint spans -12..12 on both axes.

const ROCK_LIGHT := Color("#D3D8DF")
const ROCK_MID := Color("#A9B0BB")
const ROCK_DARK := Color("#7D8594")
const ROCK_EDGE := Color("#5A6270")
const ROCK_WARM := Color("#BDB3A6")
const WATER_SHALLOW := Color("#86D8EC")
const WATER := Color("#55B8DE")
const WATER_DEEP := Color("#3A95C8")
const WATER_SHINE := Color("#D2F3FB")


func _pond_canvas(h: int) -> Image:
	var img := Image.create(96, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_c = Vector2(48.0, float(h - 24))
	return img


## A rounded stone sitting on ground pixel (gx, gy): shaded from the top left, with a dark rim so
## stones next to each other stay apart.
func _rock(img: Image, gx: float, gy: float, rx: float, ry: float, mid := ROCK_MID) -> void:
	var c := Vector2(gx, gy - ry + 1.0)
	for y in range(floori(c.y - ry) - 1, floori(c.y + ry) + 2):
		for x in range(floori(c.x - rx) - 1, floori(c.x + rx) + 2):
			var d := Vector2((float(x) + 0.5 - c.x) / rx, (float(y) + 0.5 - c.y) / ry)
			var r := d.length()
			if r > 1.0:
				continue
			var shade := d.dot(Vector2(0.6, 0.8))
			var col := mid
			if r > 0.82 and shade > -0.2:
				col = ROCK_EDGE
			elif shade < -0.4:
				col = ROCK_LIGHT
			elif shade > 0.35:
				col = ROCK_DARK
			_put(img, x, y, col)


## Fishpond: clear water bordered by a ring of stones, lily pads, a koi, and a big mossy boulder
## on the right corner.
func _make_pond() -> Image:
	var img := _pond_canvas(64)
	var water_half := 9.5
	_box(img, 0.0, 0.0, 0.0, water_half * 2.0, water_half * 2.0, 0, WATER, WATER, WATER, func(u: float, v: float) -> Color:
		var edge := water_half - maxf(absf(u), absf(v))
		if edge < 1.2:
			return WATER_SHALLOW
		if posmod(floori(u * 1.3 - v * 0.9 + 0.5), 7) == 0 and posmod(floori(u + v), 3) == 0:
			return WATER_SHINE
		return WATER_DEEP if edge > 4.5 else WATER
	)
	# Lily pads with a pink flower, and a koi.
	for pad in [Vector2(-4.0, 3.0), Vector2(2.5, 5.0), Vector2(-2.0, -4.5)]:
		var g := _p(pad.x, pad.y, 0.0)
		for y in range(-2, 3):
			for x in range(-4, 5):
				if Vector2(float(x) / 4.0, float(y) / 2.0).length() <= 1.0 and not (x > 0 and y == 0):
					_put(img, floori(g.x) + x, floori(g.y) + y, Color("#4FA342") if y > 0 else Color("#6FD35A"))
	var f := _p(-4.0, 3.0, 0.0)
	_rect(img, floori(f.x) - 1, floori(f.y) - 2, floori(f.x), floori(f.y) - 1, Color("#FF8DB5"))
	_put(img, floori(f.x), floori(f.y) - 2, Color("#FFD6E5"))
	var k := _p(3.0, -2.0, 0.0)
	_rect(img, floori(k.x) - 2, floori(k.y), floori(k.x) + 1, floori(k.y), Color("#FF8A2E"))
	_put(img, floori(k.x) - 1, floori(k.y) - 1, Color("#FFFFFF"))
	_put(img, floori(k.x) + 2, floori(k.y) - 1, Color("#FF8A2E"))
	_put(img, floori(k.x) + 2, floori(k.y) + 1, Color("#FF8A2E"))
	# The stone ring, plus the boulder, drawn back to front.
	var stones: Array = []
	var ring := 10.6
	var i := 0
	var t := -ring
	while t < ring:
		for pt in [Vector2(t, -ring), Vector2(ring, t), Vector2(-t, ring), Vector2(-ring, -t)]:
			var jitter := float(posmod(i * 7 + 3, 5)) * 0.18
			stones.append([pt.x, pt.y, 3.0 + jitter + float(posmod(i, 3)) * 0.4, 2.4 + float(posmod(i * 5, 3)) * 0.35, ROCK_WARM if posmod(i, 4) == 1 else ROCK_MID])
			i += 1
		t += 2.65
	stones.append([8.6, -8.6, 9.5, 7.5, ROCK_MID, true])  # The boulder.
	stones.sort_custom(func(a: Array, b: Array) -> bool: return a[0] + a[1] < b[0] + b[1])
	for st in stones:
		var g := _p(st[0], st[1], 0.0)
		_rock(img, g.x, g.y, st[2], st[3], st[4])
		if st.size() > 5:
			# Moss on top of the boulder and a little crack.
			var top := Vector2(g.x, g.y - st[3] * 2.0 + 1.0)
			for y in range(0, 3):
				for x in range(-5 + y, 4 - y):
					_put(img, floori(top.x) + x - 1, floori(top.y) + y + 1, Color("#6FC255") if y == 0 else Color("#5AAE45"))
			_put(img, floori(g.x) + 3, floori(g.y) - 6, ROCK_EDGE)
			_put(img, floori(g.x) + 4, floori(g.y) - 5, ROCK_EDGE)
	_outline(img, Color("#3E4656"))
	return img


# --- Vending machine (1x1 decoration, 3 colours) -----------------------------------------------

const VENDING_COLORS := [
	{"top": Color("#FF8A8F"), "left": Color("#F2545B"), "right": Color("#C83A44"), "line": Color("#7A1F28")},
	{"top": Color("#8FD3FB"), "left": Color("#4FA6E2"), "right": Color("#3584C2"), "line": Color("#1F4E7A")},
	{"top": Color("#FFE07A"), "left": Color("#FFC234"), "right": Color("#E09A1A"), "line": Color("#7A4A12")},
]


## A drinks vending machine: the front (left face) has a window full of cans, buttons, a coin
## slot and the pickup tray at the bottom; a lit sign runs along the top.
func _make_vending(variant: int) -> Image:
	var img := _small_canvas()
	var pal: Dictionary = VENDING_COLORS[variant]
	var front := 1.9  # v of the front face
	_box(img, 0.0, 0.0, 0.0, 5.6, 3.8, 22, pal["top"], pal["left"], pal["right"])
	# Lit sign.
	_face(img, true, front, -2.5, 2.5, 19, 20, Color("#FFFFFF"))
	# Window with three shelves of cans.
	_face(img, true, front, -2.25, 0.75, 8, 17, Color("#2E3A4A"))
	_face(img, true, front, -2.0, 0.5, 9, 16, Color("#BEE9F7"))
	var cans := [Color("#F2545B"), Color("#5CBF4A"), Color("#FF9A2E"), Color("#4FA6E2")]
	for shelf in range(3):
		var z := 10 + shelf * 2 + shelf
		var a := -1.75
		var n := 0
		while a <= 0.25:
			_face(img, true, front, a, a + 0.25, z, z + 1, cans[(n + shelf) % cans.size()])
			a += 0.75
			n += 1
	# Buttons and coin slot to the right of the window.
	for z in [15, 13, 11]:
		_face(img, true, front, 1.5, 1.75, z, z, Color("#FFFFFF"))
	_face(img, true, front, 1.25, 2.0, 8, 9, Color("#2E3A4A"))
	# Pickup tray.
	_face(img, true, front, -1.75, 0.5, 2, 4, Color("#1E2633"))
	# A little side stripe.
	_face(img, false, 2.8, -1.5, 1.5, 17, 18, pal["top"])
	_outline(img, pal["line"])
	return img


# --- Pine tree (1x1 decoration) ----------------------------------------------------------------

func _make_pine_tree() -> Image:
	var img := Image.create(ITEM_W, 48, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_c = Vector2(16.0, 40.0)
	_post(img, 0.0, 0.0, 0.0, 5.0, TRUNK_L, TRUNK_R)
	# Four overlapping tiers, widest at the bottom, lit from the left with a darker underside.
	var base := _p(0.0, 0.0, 0.0)
	var cx := floori(base.x)
	for k in range(4):
		var bottom := floori(base.y) - 4 - k * 7
		var half := 12.0 - float(k) * 2.6
		var height := 11
		for r in range(height):
			var w := int(round(half * float(r + 1) / float(height)))
			var y := bottom - height + 1 + r
			for x in range(cx - w, cx + w):
				var col := PINE_L if x < cx else PINE_R
				if r == height - 1:
					col = Color("#2A6B2E")
				elif x <= cx - w + 1 and r > 1:
					col = PINE_LIGHT
				_put(img, x, y, col)
	_outline(img, Color("#1F4A24"))
	return img


# --- Cat customers -----------------------------------------------------------------------------
# cats.png: CAT_COLUMNS columns x 5 rows (one per cat) of 24x20 frames, feet at frame pixel
# (12, 17). Columns: 0-3 walking towards the viewer (down-right), 4-7 walking away (up-right),
# 8 standing, 9 standing with the head down to a cup, 10 sitting, 11 sitting and lapping from a
# cup, 12 curled up asleep (on a bench), 13 drinking water with the head down (at a fountain). Everything faces right; the game mirrors frames to go left. Four-legged iso cats, after
# the reference walk cycles kiki shared, with a soft shadow under them.

const CAT_W := 24
const CAT_H := 20
const CAT_COLUMNS := 14
const CATS := [
	{"fur": "#F2A24A", "mark": "#C8742A", "belly": "#FFE3C2", "collar": "#4FA6E2", "eyes": "#2B2B33", "style": "tabby"},
	{"fur": "#4A4A5C", "mark": "#35353F", "belly": "#5C5C70", "collar": "#F2545B", "eyes": "#FFD84A", "style": "plain"},
	{"fur": "#F4F1EC", "mark": "#D9D2C8", "belly": "#FFFFFF", "collar": "#8CD14A", "eyes": "#3584C2", "style": "plain"},
	{"fur": "#9AA3B0", "mark": "#6F7886", "belly": "#D9DEE5", "collar": "#B76CE0", "eyes": "#2B2B33", "style": "tabby"},
	{"fur": "#F4F1EC", "mark": "#F2A24A", "belly": "#FFFFFF", "collar": "#FFD04A", "eyes": "#2B2B33", "style": "calico"},
]


func _make_cats() -> Image:
	var sheet := Image.create(CAT_W * CAT_COLUMNS, CAT_H * CATS.size(), false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for row in range(CATS.size()):
		for col in range(CAT_COLUMNS):
			var f := _cat_frame(CATS[row], col)
			sheet.blit_rect(f, Rect2i(0, 0, CAT_W, CAT_H), Vector2i(col * CAT_W, row * CAT_H))
	return sheet


## One frame of a cat (see the column list above).
func _cat_frame(c: Dictionary, col: int) -> Image:
	var img := Image.create(CAT_W, CAT_H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var pal := _cat_palette(c)
	if col < 8:
		_cat_walk(img, pal, col % 4, col >= 4, 0)
	elif col == 8 or col == 9:
		_cat_walk(img, pal, -1, false, 3 if col == 9 else 0)
	elif col == 12:
		_cat_loaf(img, pal)
	elif col == 13:
		_cat_walk(img, pal, -1, false, 3, false)
	else:
		_cat_sit(img, pal, col == 11)
	return _cat_finish(img)


func _cat_palette(c: Dictionary) -> Dictionary:
	var fur := Color(c["fur"])
	return {
		"fur": fur, "dark": fur.darkened(0.22), "mark": Color(c["mark"]), "belly": Color(c["belly"]),
		"eyes": Color(c["eyes"]), "collar": Color(c["collar"]), "pink": Color("#FF9DB5"), "style": String(c["style"]),
	}


## Outlines a drawn cat and puts a soft shadow on the ground under it.
func _cat_finish(img: Image) -> Image:
	_outline_outside(img, Color("#2A1F1A"))
	# Soft shadow on the ground, under everything.
	var out := Image.create(CAT_W, CAT_H, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	var sh := Color(0.16, 0.2, 0.3, 0.28)
	for y in range(15, 20):
		for x in range(3, 21):
			if Vector2((float(x) + 0.5 - 12.0) / 8.5, (float(y) + 0.5 - 17.0) / 2.2).length() <= 1.0:
				out.set_pixel(x, y, sh)
	out.blend_rect(img, Rect2i(0, 0, CAT_W, CAT_H), Vector2i.ZERO)
	return out


## A cat on all fours facing right. walk = 0..3 (step of the walk cycle) or -1 standing still;
## away = seen from behind (walking up the screen); head_down lowers the head to drink.
func _cat_walk(img: Image, p: Dictionary, walk: int, away: bool, head_down: int, cup := true) -> void:
	var fur: Color = p["fur"]
	var dark: Color = p["dark"]
	var belly: Color = p["belly"]
	# Body slopes up a little towards the head when walking away.
	var rise := 1 if away else 0
	# Tail: rises from the rump and curls; it sways with the steps.
	var sway: int = 0 if walk < 0 else [0, 1, 0, -1][walk]
	for pt in [Vector2i(6, 11), Vector2i(5, 10), Vector2i(4, 9), Vector2i(4, 8), Vector2i(4 + sway, 7), Vector2i(5 + sway, 6)]:
		_put(img, pt.x, pt.y, fur)
	_put(img, 5 + sway, 6, p["mark"] if p["style"] != "plain" else fur)
	# Legs: far ones darker. Diagonal pairs swing together: [x, phase, near].
	var legs := [[8, 0, false], [15, 2, false], [9, 2, true], [16, 0, true]]
	for leg in legs:
		var x: int = leg[0]
		var lift := 0
		if walk >= 0:
			var ph: int = (walk + int(leg[1])) % 4
			x += int([1, 0, -1, 0][ph])
			lift = 1 if ph == 1 else 0
		var col := fur if leg[2] else dark
		var top := 12 - (rise if x > 12 else 0)
		_rect(img, x, top, x, 16 - lift, col)
		_put(img, x, 16 - lift, belly if leg[2] else dark)
	# Body: a long rounded blob.
	for x in range(7, 17):
		var y0 := 9 - (rise if x > 11 else 0)
		var y1 := 13 - (rise if x > 12 else 0)
		if x == 7 or x == 16:
			y0 += 1
			y1 -= 1
		_rect(img, x, y0, x, y1, fur)
		if not away:
			_put(img, x, y1, belly)  # Light belly line.
		else:
			_put(img, x, y0, dark)  # Darker back seen from behind.
	match String(p["style"]):
		"tabby":
			for x in [9, 11, 13]:
				_rect(img, x, 9 - (rise if x > 11 else 0), x, 10 - (rise if x > 11 else 0), p["mark"])
		"calico":
			_rect(img, 8, 9, 10, 10, p["mark"])
			_rect(img, 13, 10 - rise, 14, 11 - rise, Color("#3A3A48"))
	# Head (the front of it towards the viewer, or the back of it when walking away).
	var hx := 14
	var hy := 3 - rise + head_down
	_rect(img, hx, hy + 1, hx + 5, hy + 5, fur)
	_rect(img, hx + 1, hy, hx + 4, hy + 6, fur)
	# Ears.
	_put(img, hx, hy - 1, fur)
	_put(img, hx, hy, fur)
	_put(img, hx + 5, hy - 1, fur)
	_put(img, hx + 5, hy, fur)
	if away:
		_put(img, hx + 2, hy + 1, p["mark"] if p["style"] != "plain" else dark)
		_put(img, hx + 3, hy + 1, p["mark"] if p["style"] != "plain" else dark)
		_rect(img, hx + 1, hy + 5, hx + 4, hy + 5, p["collar"])
	else:
		_put(img, hx, hy, p["pink"])
		_put(img, hx + 5, hy, p["pink"])
		if p["style"] == "tabby":
			_put(img, hx + 2, hy, p["mark"])
			_put(img, hx + 3, hy, p["mark"])
		elif p["style"] == "calico":
			_rect(img, hx, hy + 1, hx + 1, hy + 2, p["mark"])
			_put(img, hx + 5, hy + 1, Color("#3A3A48"))
		_put(img, hx + 2, hy + 3, p["eyes"])
		_put(img, hx + 4, hy + 3, p["eyes"])
		_rect(img, hx + 2, hy + 4, hx + 4, hy + 5, belly)
		_put(img, hx + 3, hy + 4, p["pink"])
		# Collar with a bell.
		if head_down == 0:
			_rect(img, hx + 1, hy + 6, hx + 3, hy + 6, p["collar"])
			_put(img, hx + 2, hy + 7, Color("#FFD84A"))
	if head_down > 0 and cup:
		_cup(img, 20, 13)


## A cat sitting up on its haunches facing right, tail wrapped round its feet; lapping lowers the
## head over a cup held in front.
func _cat_sit(img: Image, p: Dictionary, lapping: bool) -> void:
	var fur: Color = p["fur"]
	var dark: Color = p["dark"]
	var belly: Color = p["belly"]
	# Tail round the front.
	_rect(img, 7, 16, 14, 16, fur)
	_put(img, 6, 15, fur)
	# Haunch and back.
	for y in range(9, 17):
		var x0 := 8 if y > 11 else 10
		_rect(img, x0, y, 14, y, fur)
	_rect(img, 8, 15, 10, 15, dark)
	# Chest and front legs.
	_rect(img, 13, 8, 16, 15, fur)
	_rect(img, 15, 10, 16, 15, belly)
	_rect(img, 14, 13, 14, 16, dark)
	_rect(img, 16, 12, 16, 16, fur)
	_put(img, 16, 16, belly)
	match String(p["style"]):
		"tabby":
			_put(img, 10, 11, p["mark"])
			_put(img, 11, 10, p["mark"])
			_put(img, 9, 13, p["mark"])
		"calico":
			_rect(img, 9, 12, 11, 13, p["mark"])
			_put(img, 12, 10, Color("#3A3A48"))
	var hx := 13
	var hy := 2 + (3 if lapping else 0)
	_rect(img, hx, hy + 1, hx + 5, hy + 5, fur)
	_rect(img, hx + 1, hy, hx + 4, hy + 6, fur)
	_put(img, hx, hy - 1, fur)
	_put(img, hx, hy, p["pink"])
	_put(img, hx + 5, hy - 1, fur)
	_put(img, hx + 5, hy, p["pink"])
	if p["style"] == "tabby":
		_put(img, hx + 2, hy, p["mark"])
		_put(img, hx + 3, hy, p["mark"])
	elif p["style"] == "calico":
		_rect(img, hx, hy + 1, hx + 1, hy + 2, p["mark"])
	if lapping:
		# Eyes closed, happy.
		_put(img, hx + 2, hy + 3, Color("#2B2B33"))
		_put(img, hx + 4, hy + 3, Color("#2B2B33"))
	else:
		_put(img, hx + 2, hy + 3, p["eyes"])
		_put(img, hx + 4, hy + 3, p["eyes"])
		_rect(img, hx + 1, hy + 6, hx + 3, hy + 6, p["collar"])
		_put(img, hx + 2, hy + 7, Color("#FFD84A"))
	_rect(img, hx + 2, hy + 4, hx + 4, hy + 5, belly)
	_put(img, hx + 3, hy + 4, p["pink"])
	if lapping:
		_cup(img, 19, 10)


## Curled up asleep: a round loaf with the tail wrapped round, eyes shut, and a little "z".
func _cat_loaf(img: Image, p: Dictionary, zz := true) -> void:
	var fur: Color = p["fur"]
	var dark: Color = p["dark"]
	for y in range(10, 17):
		var w: int = [4, 6, 7, 7, 7, 7, 6][y - 10]
		_rect(img, 12 - w, y, 11 + w, y, fur)
	_rect(img, 6, 16, 17, 16, dark)
	# Tail round the front.
	_rect(img, 7, 15, 13, 15, p["mark"] if p["style"] != "plain" else dark)
	if p["style"] == "tabby":
		for x in [9, 12, 15]:
			_put(img, x, 11, p["mark"])
	elif p["style"] == "calico":
		_rect(img, 7, 11, 9, 12, p["mark"])
		_rect(img, 14, 12, 15, 13, Color("#3A3A48"))
	# Head tucked in on the right.
	_rect(img, 14, 9, 18, 13, fur)
	_put(img, 14, 8, fur)
	_put(img, 18, 8, fur)
	_put(img, 14, 9, p["pink"])
	_put(img, 18, 9, p["pink"])
	_rect(img, 15, 11, 15, 11, Color("#2B2B33"))
	_rect(img, 17, 11, 17, 11, Color("#2B2B33"))
	_put(img, 16, 12, p["pink"])
	if not zz:
		return
	# z z
	_rect(img, 19, 3, 21, 3, Color("#FFFFFF"))
	_put(img, 20, 4, Color("#FFFFFF"))
	_rect(img, 19, 5, 21, 5, Color("#FFFFFF"))
	_rect(img, 21, 0, 22, 0, Color("#FFFFFF"))
	_rect(img, 21, 1, 22, 1, Color("#FFFFFF"))


## A small juice cup with a straw, top-left corner at (x, y).
func _cup(img: Image, x: int, y: int) -> void:
	_rect(img, x, y, x + 2, y + 3, Color("#FFD84A"))
	_rect(img, x, y, x + 2, y, Color("#FF9A2E"))
	_put(img, x + 2, y - 1, Color("#F2545B"))
	_put(img, x + 3, y - 2, Color("#F2545B"))


# --- Cat actions -------------------------------------------------------------------------------
# cat_actions.png: more poses for the same 5 cats, laid out like cats.png (CAT_COLUMNS columns x 5
# rows of 24x20, feet at (12, 17), facing right). Columns: 0 crouching (sitting down / getting up),
# 1 sitting, 2 and 3 tail swishing, 4 blinking, 5 flicking an ear, 6 leaning in to a drink,
# 7 sipping, 8 paw up, 9 and 10 licking the paw, 11 looking down, 12 yawning, 13 smiling.
# cat_meals.png: the same layout again, for eating. Columns: 0-2 sitting and holding food (tail
# round, out, up), 3 blinking, 4 biting, 5 and 6 chewing, 7 and 8 sniffing on all fours,
# 9 and 10 up on the hind legs reaching for something, 11 pleased, 12 and 13 spare (sitting).
# cat_play.png: the same layout, for stops on the way home. Columns: 0 and 1 asleep (breathing),
# 2 and 3 stretching, 4 and 5 stalking, 6 leaping, 7 and 8 batting at the water, 9 and 10 lapping,
# 11 licking its lips, 12 looking up, 13 rolling on its back.
# cat_props.png: what a cat has in front of it, as frames drawn over the cat's own 24x20 frame.
# Columns: 0-2 a juice cup, full to nearly empty; then two skewers of 4 frames each (3 pieces
# down to a bare stick); then four fruits of 3 frames each (whole, bitten, nearly gone);
# then 2 frames each of three cans (held, tipped up), three butterflies (wings open, shut), the
# "z" of a sleeping cat and a splash.

const PROP_COLUMNS := 39
const CAN_COLORS := ["#E84C5C", "#4B96E8", "#F2C94C"]  # As the vending machines.
const BUTTERFLY_COLORS := ["#FFFFFF", "#FFD84A", "#8CC8FF"]
const SKEWER_FOODS := [
	["#B5532F", "#5CBF4A", "#B5532F"],  # Sausage and green pepper.
	["#FF8A6B", "#F2C94C", "#FF8A6B"],  # Shrimp and corn.
]
const PROP_FRUITS := [
	{"skin": "#E8404A", "shine": "#FF8A8A", "flesh": "#FFF1C9"},  # Apple.
	{"skin": "#FF9A2E", "shine": "#FFC46B", "flesh": "#FFE0A3"},  # Orange.
	{"skin": "#A6D645", "shine": "#D3F08A", "flesh": "#F7FFD9"},  # Pear.
	{"skin": "#A45CD6", "shine": "#CF9BF2", "flesh": "#F0D9FF"},  # Plum.
]


func _make_cat_actions() -> Image:
	var sheet := Image.create(CAT_W * CAT_COLUMNS, CAT_H * CATS.size(), false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for row in range(CATS.size()):
		for col in range(CAT_COLUMNS):
			var img := Image.create(CAT_W, CAT_H, false, Image.FORMAT_RGBA8)
			img.fill(Color(0, 0, 0, 0))
			_cat_action(img, _cat_palette(CATS[row]), col)
			sheet.blit_rect(_cat_finish(img), Rect2i(0, 0, CAT_W, CAT_H), Vector2i(col * CAT_W, row * CAT_H))
	return sheet


func _make_cat_props() -> Image:
	var sheet := Image.create(CAT_W * PROP_COLUMNS, CAT_H, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for col in range(PROP_COLUMNS):
		var img := Image.create(CAT_W, CAT_H, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		if col < 3:
			_prop_cup(img, col)
		elif col < 11:
			_prop_skewer(img, SKEWER_FOODS[(col - 3) / 4], (col - 3) % 4)
		elif col < 23:
			_prop_fruit(img, PROP_FRUITS[(col - 11) / 3], (col - 11) % 3)
		elif col < 29:
			_prop_can(img, Color(CAN_COLORS[(col - 23) / 2]), col % 2 == 0)
		elif col < 35:
			_prop_butterfly(img, Color(BUTTERFLY_COLORS[(col - 29) / 2]), col % 2 == 0)
		elif col < 37:
			_prop_zz(img, col - 35)
		else:
			_prop_splash(img, col - 37)
		sheet.blit_rect(img, Rect2i(0, 0, CAT_W, CAT_H), Vector2i(col * CAT_W, 0))
	return sheet


## A clear cup standing on the ground; the juice goes down as it empties.
func _prop_cup(img: Image, sips: int) -> void:
	_rect(img, 19, 13, 21, 16, Color("#E8F6FF"))
	_rect(img, 19, 13 + sips, 21, 16, Color("#FFB52E"))
	_rect(img, 19, 13 + sips, 21, 13 + sips, Color("#FFD84A"))
	_outline_outside(img, Color("#2A1F1A"))
	# Straw, bent towards the cat.
	_put(img, 20, 12, Color("#F2545B"))
	_put(img, 20, 11, Color("#F2545B"))
	_put(img, 19, 10, Color("#F2545B"))


## A skewer held upright in the raised paw, eaten from the top.
func _prop_skewer(img: Image, foods: Array, eaten: int) -> void:
	for i in range(eaten, 3):
		var y := 3 + i * 3
		var food := Color(foods[i])
		_rect(img, 19, y, 21, y + 1, food)
		_put(img, 19, y, food.lightened(0.35))
		_put(img, 21, y + 1, food.darkened(0.25))
	_outline_outside(img, Color("#2A1F1A"))
	for y in range(1, 15):
		if img.get_pixel(20, y).a < 0.5 or img.get_pixel(20, y).is_equal_approx(Color("#2A1F1A")):
			_put(img, 20, y, Color("#E3B878"))


## A round fruit held up to the mouth, bitten from the cat's side.
func _prop_fruit(img: Image, f: Dictionary, bites: int) -> void:
	var skin := Color(f["skin"])
	_rect(img, 19, 9, 22, 11, skin)
	_rect(img, 20, 8, 21, 12, skin)
	_put(img, 21, 9, Color(f["shine"]))
	if bites >= 1:
		_rect(img, 19, 8, 19, 12, Color(0, 0, 0, 0))
		_put(img, 20, 8, Color(0, 0, 0, 0))
		_rect(img, 20, 9, 20, 11, Color(f["flesh"]))
	if bites >= 2:
		_rect(img, 20, 8, 20, 12, Color(0, 0, 0, 0))
		_rect(img, 21, 9, 21, 11, Color(f["flesh"]))
	_outline_outside(img, Color("#2A1F1A"))
	_put(img, 21, 7, Color("#7A4E22"))
	_put(img, 22, 6, Color("#5CBF4A"))


func _prop_can(img: Image, color: Color, tipped: bool) -> void:
	if tipped:
		_rect(img, 19, 7, 22, 9, color)
		_rect(img, 19, 7, 19, 9, Color("#DDE3EA"))
		_rect(img, 20, 7, 22, 7, color.lightened(0.4))
	else:
		_rect(img, 19, 9, 21, 12, color)
		_rect(img, 19, 9, 21, 9, Color("#DDE3EA"))
		_rect(img, 19, 10, 19, 12, color.lightened(0.4))
	_outline_outside(img, Color("#2A1F1A"))


## In the middle of the frame; the game moves it about.
func _prop_butterfly(img: Image, color: Color, wings_shut: bool) -> void:
	if wings_shut:
		_rect(img, 11, 7, 11, 9, color)
		_rect(img, 13, 7, 13, 9, color)
	else:
		_rect(img, 9, 7, 11, 8, color)
		_rect(img, 13, 7, 15, 8, color)
		_rect(img, 10, 9, 11, 10, color.darkened(0.15))
		_rect(img, 13, 9, 14, 10, color.darkened(0.15))
	_rect(img, 12, 7, 12, 10, Color("#2A1F1A"))
	_outline_outside(img, Color("#2A1F1A"))


func _prop_zz(img: Image, step: int) -> void:
	var x := 12 + step * 2
	var y := 4 - step * 2
	_rect(img, x, y, x + 2, y, Color.WHITE)
	_put(img, x + 2, y + 1, Color.WHITE)
	_put(img, x + 1, y + 2, Color.WHITE)
	_rect(img, x, y + 3, x + 2, y + 3, Color.WHITE)
	_outline_outside(img, Color("#2A1F1A"))


func _prop_splash(img: Image, step: int) -> void:
	var drops := [Vector2i(19, 13), Vector2i(21, 12), Vector2i(23, 13)]
	if step == 1:
		drops = [Vector2i(18, 11), Vector2i(20, 9), Vector2i(22, 10), Vector2i(23, 12)]
	for d in drops:
		_put(img, d.x, d.y, Color("#E8F8FF"))
		_put(img, d.x, d.y + 1, Color("#8FD8F5"))
	_rect(img, 18 - step, 16, 22 + step, 16, Color("#D6F2FF"))


func _make_cat_play() -> Image:
	var sheet := Image.create(CAT_W * CAT_COLUMNS, CAT_H * CATS.size(), false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for row in range(CATS.size()):
		for col in range(CAT_COLUMNS):
			var img := Image.create(CAT_W, CAT_H, false, Image.FORMAT_RGBA8)
			img.fill(Color(0, 0, 0, 0))
			_cat_play(img, _cat_palette(CATS[row]), col)
			sheet.blit_rect(_cat_finish(img), Rect2i(0, 0, CAT_W, CAT_H), Vector2i(col * CAT_W, row * CAT_H))
	return sheet


func _cat_play(img: Image, p: Dictionary, col: int) -> void:
	var fur: Color = p["fur"]
	var dark: Color = p["dark"]
	var pad: Color = Color(p["belly"]).lightened(0.25)
	match col:
		0, 1:
			if col == 1:
				_rect(img, 8, 9, 13, 9, fur)  # Breathing in.
			_cat_loaf(img, p, false)
		2, 3:
			# Front end down, rump up, claws out in front.
			_cat_tail_up(img, p, 7, 8, col - 2)
			_rect(img, 7, 11, 7, 16, dark)
			_rect(img, 9, 11, 9, 16, fur)
			for x in range(6, 16):
				var y := 8 + (x - 6) * 5 / 9
				_rect(img, x, y, x, mini(y + 4, 15), fur)
			_cat_marks(img, p, 8, 10)
			_rect(img, 13, 16, 20 + (col - 2), 16, fur)
			_rect(img, 20, 16, 20 + (col - 2), 16, pad)
			_cat_head(img, p, 13, 8, "shut" if col == 2 else "smile")
		4, 5:
			# Flat to the ground, rump wiggling.
			var w := col - 4
			_cat_tail_up(img, p, 6, 9, w)
			_rect(img, 6, 10 + w, 10, 15, fur)
			_rect(img, 9, 12, 16, 15, fur)
			_rect(img, 7, 16, 9, 16, dark)
			_rect(img, 14, 16, 18, 16, fur)
			_rect(img, 17, 16, 18, 16, pad)
			_cat_marks(img, p, 7, 12)
			_cat_head(img, p, 14, 7, "open")
		6:
			for pt in [Vector2i(6, 9), Vector2i(5, 8), Vector2i(4, 8), Vector2i(3, 7)]:
				_put(img, pt.x, pt.y, fur)
			_rect(img, 7, 9, 15, 13, fur)
			_rect(img, 9, 13, 15, 13, p["belly"])
			_rect(img, 5, 13, 8, 14, fur)
			_rect(img, 4, 15, 5, 15, dark)
			_rect(img, 15, 11, 20, 12, fur)
			_rect(img, 20, 11, 20, 12, pad)
			_cat_marks(img, p, 9, 10)
			_cat_head(img, p, 13, 3, "open")
		7, 8:
			_cat_sit_body(img, p, 1 if col == 7 else 2, true, false)
			_cat_head(img, p, 13, 5, "open")
			if col == 7:
				_rect(img, 17, 12, 20, 12, fur)
				_rect(img, 20, 11, 20, 12, pad)
			else:
				_rect(img, 17, 13, 19, 14, fur)
				_rect(img, 19, 15, 20, 15, pad)
		9, 10:
			_cat_walk(img, p, -1, false, 4 if col == 9 else 5, false)
			if col == 10:
				_rect(img, 17, 14, 17, 15, Color("#FF6F8E"))  # Tongue.
		11:
			_cat_walk(img, p, -1, false, 0, false)
			_put(img, 18, 8, Color("#FF6F8E"))
		12:
			_cat_sit_body(img, p, 2, false, false)
			_cat_head(img, p, 13, 3, "open")
		13:
			# Belly up, paws in the air.
			_rect(img, 5, 12, 16, 15, fur)
			_rect(img, 6, 11, 15, 16, fur)
			_rect(img, 7, 11, 14, 12, p["belly"])
			for x in [7, 9, 12, 14]:
				_rect(img, x, 9, x, 10, fur)
				_put(img, x, 8, pad)
			_put(img, 4, 14, fur)
			_put(img, 3, 15, fur)
			_put(img, 2, 15, p["mark"] if p["style"] != "plain" else fur)
			_cat_marks(img, p, 7, 14)
			_cat_head(img, p, 15, 9, "smile")


## A tail standing up from (x, y), its tip swaying by sway px.
func _cat_tail_up(img: Image, p: Dictionary, x: int, y: int, sway: int) -> void:
	_rect(img, x - 1, y - 1, x, y, p["fur"])
	_rect(img, x - 2, y - 4, x - 2, y - 1, p["fur"])
	_put(img, x - 2 - sway, y - 5, p["mark"] if p["style"] != "plain" else p["fur"])


## This cat's stripes or patches, from (x, y) on its back.
func _cat_marks(img: Image, p: Dictionary, x: int, y: int) -> void:
	match String(p["style"]):
		"tabby":
			for i in range(3):
				_rect(img, x + i * 2, y + i / 2, x + i * 2, y + 1 + i / 2, p["mark"])
		"calico":
			_rect(img, x, y, x + 2, y + 1, p["mark"])
			_rect(img, x + 5, y + 1, x + 6, y + 2, Color("#3A3A48"))


func _make_cat_meals() -> Image:
	var sheet := Image.create(CAT_W * CAT_COLUMNS, CAT_H * CATS.size(), false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for row in range(CATS.size()):
		for col in range(CAT_COLUMNS):
			var img := Image.create(CAT_W, CAT_H, false, Image.FORMAT_RGBA8)
			img.fill(Color(0, 0, 0, 0))
			_cat_meal(img, _cat_palette(CATS[row]), col)
			sheet.blit_rect(_cat_finish(img), Rect2i(0, 0, CAT_W, CAT_H), Vector2i(col * CAT_W, row * CAT_H))
	return sheet


func _cat_meal(img: Image, p: Dictionary, col: int) -> void:
	match col:
		7, 8:
			# On all fours with the nose out, bobbing up and down.
			_cat_walk(img, p, -1, false, 0 if col == 7 else 2, false)
		9, 10:
			_cat_reach(img, p, col == 10)
		12, 13:
			_cat_sit_body(img, p, 0, false, false)
			_cat_head(img, p, 12, 4, "open")
		_:
			_cat_sit_body(img, p, {1: 1, 2: 2, 6: 1, 11: 1}.get(col, 0), true, false)
			match col:
				3, 5: _cat_head(img, p, 12, 4, "shut")
				4: _cat_head(img, p, 13, 4, "shut")
				6, 11: _cat_head(img, p, 12, 4, "smile")
				_: _cat_head(img, p, 12, 4, "open")
			if col == 4:
				_rect(img, 17, 9, 18, 9, Color("#B5384F"))  # Open mouth.
			elif col == 5 or col == 6:
				_put(img, 18, 8, p["belly"])  # A full cheek.
			_paw(img, p, 18, 11)


## Up on the hind legs, one paw stretched out; high = reaching further.
func _cat_reach(img: Image, p: Dictionary, high: bool) -> void:
	var fur: Color = p["fur"]
	var dark: Color = p["dark"]
	var tip: Color = p["mark"] if p["style"] != "plain" else fur
	for pt in [Vector2i(7, 15), Vector2i(6, 15), Vector2i(5, 14), Vector2i(4, 13)]:
		_put(img, pt.x, pt.y, fur)
	_put(img, 4, 12, tip)
	_rect(img, 9, 8, 14, 14, fur)
	_rect(img, 8, 11, 14, 15, fur)
	_rect(img, 13, 9, 14, 13, p["belly"])
	_rect(img, 8, 16, 10, 16, dark)
	_rect(img, 12, 15, 14, 16, fur)
	_rect(img, 13, 16, 14, 16, p["belly"])
	if p["style"] == "tabby":
		_rect(img, 9, 10, 10, 10, p["mark"])
		_rect(img, 8, 12, 9, 12, p["mark"])
	elif p["style"] == "calico":
		_rect(img, 9, 11, 11, 13, p["mark"])
	_cat_head(img, p, 10, 2, "open")
	var up := 3 if high else 0
	for i in range(4):
		var lift := i if high else i / 2
		_rect(img, 15 + i, 10 - lift, 15 + i, 11 - lift, fur)
	var pad: Color = Color(p["belly"]).lightened(0.25)
	_rect(img, 19, 9 - up, 19, 10 - up, pad)
	# The other front leg rests on the edge.
	_rect(img, 15, 12, 17, 12, dark)


func _cat_action(img: Image, p: Dictionary, col: int) -> void:
	if col == 0:
		_cat_sit_body(img, p, 0, false, true)
		_cat_head(img, p, 13, 4, "open")
		return
	var tail: int = {2: 1, 3: 2, 5: 1, 13: 1}.get(col, 0)
	_cat_sit_body(img, p, tail, col >= 8 and col <= 10, false)
	match col:
		4: _cat_head(img, p, 12, 4, "shut")
		5: _cat_head(img, p, 12, 4, "open", true)
		6: _cat_head(img, p, 13, 6, "open")
		7: _cat_head(img, p, 13, 7, "shut")
		8: _cat_head(img, p, 12, 4, "open")
		9: _cat_head(img, p, 12, 5, "shut")
		10: _cat_head(img, p, 13, 5, "shut")
		11: _cat_head(img, p, 13, 5, "open")
		12: _cat_head(img, p, 12, 3, "shut")
		13: _cat_head(img, p, 12, 4, "smile")
		_: _cat_head(img, p, 12, 4, "open")
	match col:
		8:
			_paw(img, p, 18, 11)
		9:
			_paw(img, p, 18, 10)
		10:
			_paw(img, p, 18, 9)
			_put(img, 17, 10, Color("#FF6F8E"))  # Tongue.
		12:
			_rect(img, 15, 8, 16, 9, Color("#B5384F"))
			_put(img, 15, 9, p["pink"])


## The raised front paw, held up in front of the chest.
func _paw(img: Image, p: Dictionary, x: int, y: int) -> void:
	_rect(img, 16, y + 2, 17, y + 3, p["fur"])
	_rect(img, x - 1, y + 1, x, y + 2, p["fur"])
	var pad: Color = Color(p["belly"]).lightened(0.25)  # So it shows on the dark cat too.
	_put(img, x, y, pad)
	_put(img, x, y + 1, pad)


## Body of a cat sitting on its haunches. tail: 0 round its feet, 1 out behind, 2 lifted;
## paw_up leaves out the near front leg; crouch: half-way down, back still level.
func _cat_sit_body(img: Image, p: Dictionary, tail: int, paw_up: bool, crouch: bool) -> void:
	var fur: Color = p["fur"]
	var dark: Color = p["dark"]
	var belly: Color = p["belly"]
	var tip: Color = p["mark"] if p["style"] != "plain" else fur
	if crouch:
		tail = 1
	match tail:
		1:
			for pt in [Vector2i(7, 16), Vector2i(6, 16), Vector2i(5, 15), Vector2i(4, 14)]:
				_put(img, pt.x, pt.y, fur)
			_put(img, 4, 13, tip)
		2:
			for pt in [Vector2i(7, 16), Vector2i(6, 15), Vector2i(5, 14), Vector2i(5, 13), Vector2i(5, 12)]:
				_put(img, pt.x, pt.y, fur)
			_put(img, 6, 11, tip)
	# Back and haunch: a slope from the neck down to a round bottom.
	var left := [11, 10, 9, 8, 8, 7, 7, 8]  # First column of rows 9-16.
	if crouch:
		left = [13, 9, 8, 7, 7, 7, 7, 8]
	for i in range(left.size()):
		_rect(img, left[i], 9 + i, 15, 9 + i, fur)
	# Curve of the back leg, and its foot.
	_put(img, 11, 13, dark)
	_put(img, 12, 14, dark)
	_put(img, 12, 15, dark)
	_rect(img, 10, 16, 12, 16, belly)
	# Chest and the two front legs.
	_rect(img, 14, 10, 17, 12, fur)
	_rect(img, 15, 11, 16, 13, belly)
	_rect(img, 14, 13, 14, 16, dark)
	_rect(img, 15, 14, 15, 16, dark)
	if not paw_up:
		_rect(img, 16, 13, 17, 16, fur)
		_rect(img, 16, 16, 17, 16, belly)
	if tail == 0:
		_rect(img, 7, 16, 12, 16, fur)
		_rect(img, 12, 16, 13, 16, tip)
	match String(p["style"]):
		"tabby":
			for pt in [Vector2i(10, 11), Vector2i(11, 11), Vector2i(9, 13), Vector2i(8, 13), Vector2i(8, 15)]:
				_put(img, pt.x, pt.y, p["mark"])
		"calico":
			_rect(img, 8, 12, 10, 14, p["mark"])
			_rect(img, 11, 10, 12, 11, Color("#3A3A48"))


## The 6x7 cat head from cats.png with its top-left corner at (hx, hy) and the ears above it.
## eyes: "open", "shut" (a flat line) or "smile" (shut and lifted). flick folds the right ear.
func _cat_head(img: Image, p: Dictionary, hx: int, hy: int, eyes: String, flick := false) -> void:
	var fur: Color = p["fur"]
	_rect(img, hx, hy + 1, hx + 5, hy + 5, fur)
	_rect(img, hx + 1, hy, hx + 4, hy + 6, fur)
	_put(img, hx, hy - 1, fur)
	_put(img, hx, hy, p["pink"])
	if flick:
		_put(img, hx + 5, hy, fur)
		_put(img, hx + 6, hy, p["pink"])
	else:
		_put(img, hx + 5, hy - 1, fur)
		_put(img, hx + 5, hy, p["pink"])
	if p["style"] == "tabby":
		_rect(img, hx + 2, hy, hx + 3, hy, p["mark"])
	elif p["style"] == "calico":
		_rect(img, hx, hy + 1, hx + 1, hy + 2, p["mark"])
		_put(img, hx + 5, hy + 1, Color("#3A3A48"))
	_rect(img, hx + 2, hy + 4, hx + 4, hy + 5, p["belly"])
	_put(img, hx + 3, hy + 4, p["pink"])
	# Shut eyes are a two-pixel line in a colour that shows on this fur.
	var lid: Color = Color("#1E1E26") if fur.get_luminance() < 0.4 else fur.darkened(0.55)
	match eyes:
		"open":
			_put(img, hx + 2, hy + 3, p["eyes"])
			_put(img, hx + 4, hy + 3, p["eyes"])
		"shut":
			_rect(img, hx + 1, hy + 3, hx + 2, hy + 3, lid)
			_rect(img, hx + 4, hy + 3, hx + 5, hy + 3, lid)
		"smile":
			_put(img, hx + 1, hy + 3, lid)
			_put(img, hx + 2, hy + 2, lid)
			_put(img, hx + 4, hy + 2, lid)
			_put(img, hx + 5, hy + 3, lid)
	_rect(img, hx + 1, hy + 6, hx + 4, hy + 6, p["collar"])
	_put(img, hx + 3, hy + 7, Color("#FFD84A"))


# --- More decorations ---------------------------------------------------------------------------

## Flower bed: a low wooden planter full of leaves and flowers, joining up with its neighbours.
func _draw_flowerbed_piece(img: Image, mask: int) -> void:
	var flowers := [Color("#FF8DB5"), Color("#FFD84A"), Color("#FFFFFF"), Color("#B76CE0"), Color("#F2545B")]
	var top := func(u: float, v: float) -> Color:
		var gu := floori(u * 1.6 + 16.0)
		var gv := floori(v * 1.6 + 16.0)
		if posmod(gu * 3 + gv * 5, 7) == 0:
			return flowers[posmod(gu + gv * 2, flowers.size())]
		return Color("#6CC64F") if posmod(gu + gv, 2) == 0 else Color("#4FA342")
	_prism(img, _autotile_parts(mask, 2.6), 3, Color("#5CBF4A"), Color("#B7814E"), Color("#956238"), top)


const FENCE_TOP := Color("#FFF4E8")
const FENCE_L := Color("#E6D9C6")
const FENCE_R := Color("#C9B9A2")


## White picket fence: a post in the middle of the tile and two rails out to each connected side
## (lone pieces get short rails either way, so they still read as a fence).
func _draw_fence_piece(img: Image, mask: int) -> void:
	var arms: Array = []  # [u, v, ex, ey], back arms first
	var reach := 4.0
	if mask == 0:
		arms = [[-1.25, 0.0, 2.5, 0.5], [1.25, 0.0, 2.5, 0.5]]
	else:
		if mask & MASK_N:
			arms.append([0.0, -reach * 0.5, 0.5, reach])
		if mask & MASK_W:
			arms.append([-reach * 0.5, 0.0, reach, 0.5])
	var front: Array = []
	if mask & MASK_E:
		front.append([reach * 0.5, 0.0, reach, 0.5])
	if mask & MASK_S:
		front.append([0.0, reach * 0.5, 0.5, reach])
	for a in arms:
		_fence_rails(img, a)
	_box(img, 0.0, 0.0, 0.0, 1.3, 1.3, 11, FENCE_TOP, FENCE_L, FENCE_R)
	var tip := _p(0.0, 0.0, 12.0)
	_put(img, floori(tip.x), floori(tip.y), FENCE_TOP)
	for a in front:
		_fence_rails(img, a)


func _fence_rails(img: Image, a: Array) -> void:
	for z in [3.0, 7.0]:
		_box(img, a[0], a[1], z, a[2], a[3], 1, FENCE_TOP, FENCE_L, FENCE_R)
	# A picket half-way along the arm.
	var mu: float = a[0] + (0.0 if a[2] < 1.0 else (1.0 if a[0] > 0.0 else -1.0))
	var mv: float = a[1] + (0.0 if a[3] < 1.0 else (1.0 if a[1] > 0.0 else -1.0))
	_box(img, mu, mv, 0.0, 0.8, 0.8, 9, FENCE_TOP, FENCE_L, FENCE_R)


## Park bench: wooden slats on two dark iron legs, with a backrest.
func _make_bench() -> Image:
	var img := _small_canvas()
	var wood := [Color("#E9B57C"), Color("#C98E58"), Color("#A66F40")]
	var iron := [Color("#5A6270"), Color("#454C58"), Color("#353B45")]
	# Backrest (behind the seat), on two iron uprights.
	for u in [-2.4, 2.4]:
		_box(img, u, -1.6, 0.0, 0.8, 0.8, 11, iron[0], iron[1], iron[2])
	_box(img, 0.0, -1.6, 7.0, 6.6, 0.6, 3, wood[0], wood[1], wood[2])
	# Legs and seat.
	for u in [-2.4, 2.4]:
		_box(img, u, 0.6, 0.0, 0.8, 0.8, 4, iron[0], iron[1], iron[2])
	_box(img, 0.0, -0.3, 4.0, 6.6, 3.2, 1, wood[0], wood[1], wood[2], func(u: float, _v: float) -> Color:
		return wood[1] if posmod(floori(u * 2.0), 3) == 0 else wood[0]
	)
	_outline(img, Color("#4A2E1C"))
	return img


## Fountain (2x2): a square stone basin of water with a tiered bowl in the middle and a spout.
func _make_fountain() -> Image:
	var img := _big_canvas(62)
	var stone := [Color("#D8D2C6"), Color("#B5AEA1"), Color("#958E82")]
	var water := func(u: float, v: float) -> Color:
		if posmod(floori(u * 1.2 - v * 0.8), 5) == 0 and posmod(floori(u + v), 3) == 0:
			return WATER_SHINE
		return WATER if absf(u) + absf(v) > 4.0 else WATER_SHALLOW
	_box(img, 0.0, 0.0, 0.0, 14.0, 14.0, 4, stone[0], stone[1], stone[2])
	_box(img, 0.0, 0.0, 3.0, 11.0, 11.0, 0, WATER, WATER, WATER, water)
	# Ripples where the spout lands.
	for o in [Vector2(-3.0, 2.0), Vector2(2.5, -3.0), Vector2(3.5, 2.5)]:
		var g := _p(o.x, o.y, 3.0)
		_rect(img, floori(g.x) - 1, floori(g.y), floori(g.x) + 1, floori(g.y), WATER_SHINE)
	# Pedestal and upper bowl.
	_box(img, 0.0, 0.0, 3.0, 2.0, 2.0, 12, stone[0], stone[1], stone[2])
	_box(img, 0.0, 0.0, 14.0, 6.0, 6.0, 2, stone[0], stone[1], stone[2])
	_box(img, 0.0, 0.0, 15.0, 4.5, 4.5, 0, WATER, WATER, WATER, water)
	_box(img, 0.0, 0.0, 16.0, 1.0, 1.0, 4, stone[0], stone[1], stone[2])
	# Water spilling over the bowl's front edges and a spout jet.
	for e in [Vector2(3.0, 0.5), Vector2(0.5, 3.0), Vector2(3.0, -1.5), Vector2(-1.5, 3.0)]:
		var top := _p(e.x, e.y, 14.0)
		_rect(img, floori(top.x), floori(top.y), floori(top.x), floori(top.y) + 9, Color("#9FDDF5"))
	var jet := _p(0.0, 0.0, 20.0)
	_rect(img, floori(jet.x), floori(jet.y) - 4, floori(jet.x), floori(jet.y), Color("#9FDDF5"))
	_put(img, floori(jet.x) - 2, floori(jet.y) - 3, WATER_SHINE)
	_put(img, floori(jet.x) + 2, floori(jet.y) - 3, WATER_SHINE)
	_put(img, floori(jet.x), floori(jet.y) - 5, WATER_SHINE)
	_outline(img, Color("#4E4A44"))
	return img


## Stone lantern (like the Dojo's garden): base, post, a lit fire box and a wide cap.
func _make_lantern() -> Image:
	var img := Image.create(ITEM_W, 44, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_c = Vector2(16.0, 36.0)
	var stone := DOJO_STONE
	_box(img, 0.0, 0.0, 0.0, 4.5, 4.5, 2, stone[0], stone[1], stone[2])
	_box(img, 0.0, 0.0, 2.0, 1.8, 1.8, 8, stone[0], stone[1], stone[2])
	_box(img, 0.0, 0.0, 10.0, 4.0, 4.0, 1, stone[0], stone[1], stone[2])
	_box(img, 0.0, 0.0, 11.0, 3.2, 3.2, 5, stone[0], stone[1], stone[2])
	# Glowing windows.
	_face(img, true, 1.6, -0.75, 0.75, 12, 14, Color("#FFD84A"))
	_face(img, false, 1.6, -0.75, 0.75, 12, 14, Color("#FFB43A"))
	_box(img, 0.0, 0.0, 16.0, 6.0, 6.0, 2, stone[1], stone[1], stone[2])
	_box(img, 0.0, 0.0, 18.0, 3.0, 3.0, 1, stone[0], stone[1], stone[2])
	_box(img, 0.0, 0.0, 19.0, 1.2, 1.2, 2, stone[0], stone[1], stone[2])
	_outline(img, Color("#4E4A44"))
	return img


## Bamboo: a clump of jointed green stalks with leaves at the top.
func _make_bamboo() -> Image:
	var img := Image.create(ITEM_W, 52, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_c = Vector2(16.0, 44.0)
	var stalks := [[-2.0, -1.5, 34], [2.0, -2.0, 38], [-1.0, 2.0, 28], [2.5, 1.5, 31], [0.0, 0.0, 40]]
	stalks.sort_custom(func(a: Array, b: Array) -> bool: return a[0] + a[1] < b[0] + b[1])
	for st in stalks:
		var g := _p(st[0], st[1], 0.0)
		var x := floori(g.x)
		var h: int = st[2]
		for z in range(h):
			var y := floori(g.y) - z
			var joint := z > 0 and z % 7 == 0
			_put(img, x, y, Color("#C7E86A") if joint else Color("#8CC63F"))
			_put(img, x + 1, y, Color("#A6D85A") if joint else Color("#5FA131"))
		# Leaves: a few slanted strokes near the top.
		var ty := floori(g.y) - h
		for leaf in [[-4, 3], [2, 2], [-3, 7], [3, 6], [-2, 11]]:
			if leaf[1] >= h - 4:
				continue
			var lx: int = x + (1 if leaf[0] > 0 else 0)
			var ly: int = ty + leaf[1]
			var dir := 1 if leaf[0] > 0 else -1
			for k in range(absi(leaf[0])):
				_put(img, lx + dir * (k + 1), ly + k / 2, Color("#4FA342") if k % 2 == 0 else Color("#6CC64F"))
	_outline(img, Color("#2F5A1E"))
	return img


# --- Grill Stall (2x2 production item, 1 level) -------------------------------------------------

const GRILL_BRICK := [Color("#C9734E"), Color("#A85A3C"), Color("#8A472F")]  # top, left, right
const GRILL_COUNTER := [Color("#7A4A2E"), Color("#9C6440"), Color("#7A4A2E")]
const GRILL_IRON := [Color("#3A3E46"), Color("#2C2F36"), Color("#1F2227")]
const GRILL_ROOF := [Color("#8A5A36"), Color("#6E4428"), Color("#5A3820")]
const GRILL_NOREN := Color("#D8433C")
const GRILL_NOREN_R := Color("#B03530")
const COAL := Color("#FF8A2E")
const COAL_HOT := Color("#FFD84A")


## A skewer lying along u on a surface at height z: a stick with chunks of food, from u0 to u1.
func _skewer(img: Image, u0: float, u1: float, v: float, z: float, cols: Array) -> void:
	var a := _p(u0 - 1.0, v, z)
	var b := _p(u1 + 1.0, v, z)
	var n := maxi(absi(floori(b.x) - floori(a.x)), 1)
	for i in range(n + 1):
		var q := a.lerp(b, float(i) / float(n))
		_put(img, floori(q.x), floori(q.y), Color("#E9C891"))
	for k in range(cols.size()):
		var t := (float(k) + 0.5) / float(cols.size())
		var q := _p(lerpf(u0, u1, t), v, z)
		var col: Color = cols[k]
		_rect(img, floori(q.x) - 1, floori(q.y) - 3, floori(q.x) + 1, floori(q.y) - 1, col)
		_rect(img, floori(q.x) - 1, floori(q.y) - 3, floori(q.x), floori(q.y) - 3, col.lightened(0.4))
		_put(img, floori(q.x) + 1, floori(q.y) - 1, col.darkened(0.3))


## A red paper lantern hanging from a roof at screen point top.
func _paper_lantern(img: Image, top: Vector2) -> void:
	var x := floori(top.x)
	var y := floori(top.y)
	_rect(img, x, y, x, y + 1, Color("#2A1C14"))
	_rect(img, x - 1, y + 2, x + 1, y + 2, Color("#2A1C14"))
	_rect(img, x - 2, y + 3, x + 2, y + 7, GRILL_NOREN)
	_rect(img, x + 1, y + 3, x + 2, y + 7, GRILL_NOREN_R)
	_rect(img, x - 2, y + 5, x + 2, y + 5, COAL_HOT)
	_rect(img, x - 1, y + 8, x + 1, y + 8, Color("#2A1C14"))


## Grill Stall: a brick floor, a wooden counter along the back with a charcoal grill full of
## skewers, a plank roof on four posts with a red cloth banner, a paper lantern, and two stools in
## front for its two customers (seats match MergeCustomers.GRILL_SEATS).
func _make_grill() -> Image:
	var img := _big_canvas(86)
	_box(img, 0.0, 0.0, 0.0, 15.0, 15.0, 2, GRILL_BRICK[0], GRILL_BRICK[1], GRILL_BRICK[2], func(u: float, v: float) -> Color:
		return GRILL_BRICK[1] if posmod(floori(u), 4) == 0 or posmod(floori(v + (2.0 if posmod(floori(u / 4.0), 2) == 0 else 0.0)), 4) == 0 else GRILL_BRICK[0]
	)
	# Back posts first (behind the counter).
	_post(img, -7.2, -6.6, 2.0, 42.0)
	_post(img, 7.2, -6.6, 2.0, 42.0)
	# Counter along the back, with a dark plank seam on both faces.
	_box(img, 0.0, -3.0, 2.0, 15.0, 7.0, 10, GRILL_COUNTER[1], GRILL_COUNTER[1], GRILL_COUNTER[2])
	_box(img, 0.0, -3.0, 12.0, 15.5, 7.5, 1, Color("#C98E58"), Color("#A66F40"), Color("#8A5A36"))
	_face(img, true, 0.5, -7.5, 7.5, 6, 6, Color("#5A3420"))
	_face(img, false, 7.5, -6.5, 0.5, 6, 6, Color("#4A2A18"))
	# Charcoal grill on the left of the counter: an iron box, glowing coals, a grate and skewers.
	_box(img, -2.5, -3.0, 13.0, 8.0, 5.0, 3, GRILL_IRON[0], GRILL_IRON[1], GRILL_IRON[2], func(u: float, v: float) -> Color:
		if absf(u + 2.5) > 3.4 or absf(v + 3.0) > 1.9:
			return GRILL_IRON[0]
		return COAL if posmod(floori(v * 2.0), 2) == 0 else Color("#4A2A22")
	)
	_skewer(img, -5.0, 0.0, -4.0, 16.0, [Color("#FF7A6E"), Color("#FF7A6E")])
	_skewer(img, -5.0, 0.0, -1.8, 16.0, [Color("#C0603E"), Color("#6FBF4A")])
	# Menu board on the counter front: a cream panel with two lines of writing.
	_face(img, true, 0.5, 2.0, 6.0, 3, 10, Color("#F6EEDF"))
	_face(img, true, 0.5, 2.75, 5.25, 8, 8, Color("#8A5A36"))
	_face(img, true, 0.5, 2.75, 4.5, 5, 5, Color("#8A5A36"))
	# Front posts, the plank roof and the red banner along its front edge.
	_post(img, -7.2, 0.4, 2.0, 42.0)
	_post(img, 7.2, 0.4, 2.0, 42.0)
	_box(img, 0.0, -3.1, 42.0, 17.0, 10.0, 3, GRILL_ROOF[0], GRILL_ROOF[1], GRILL_ROOF[2], func(u: float, _v: float) -> Color:
		return GRILL_ROOF[1] if posmod(floori(u + 8.0), 3) == 0 else GRILL_ROOF[0]
	)
	for k in range(4):
		var a := -7.5 + float(k) * 4.0
		_face(img, true, 1.9, a, a + 3.0, 38, 41, GRILL_NOREN)
		_face(img, true, 1.9, a, a + 0.5, 38, 41, GRILL_NOREN_R)
	_face(img, false, 8.5, -7.5, 1.5, 39, 41, GRILL_NOREN_R)
	_paper_lantern(img, _p(-3.0, 1.9, 38.0))
	# Two stools in front of the counter.
	_stool(img, -4.0, 4.5)
	_stool(img, 4.0, 4.5)
	_outline(img, Color("#3A2216"))
	# Smoke rising from the grill (after the outline, so it stays soft), hidden by the roof.
	var smoke := _p(-2.5, -3.0, 19.0)
	var roofs := [GRILL_ROOF[0], GRILL_ROOF[1], GRILL_ROOF[2], GRILL_NOREN, GRILL_NOREN_R, Color("#3A2216")]
	for o in [Vector2i(0, 0), Vector2i(-2, -3), Vector2i(1, -6), Vector2i(-1, -9)]:
		for d in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0), Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, -2)]:
			var x: int = floori(smoke.x) + o.x + d.x
			var y: int = floori(smoke.y) + o.y + d.y
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
				continue
			var under := img.get_pixel(x, y)
			if roofs.any(func(c: Color) -> bool: return under.is_equal_approx(c)):
				continue
			img.set_pixel(x, y, under.lerp(Color.WHITE, 0.5) if under.a > 0.5 else Color(1, 1, 1, 0.5))
	return img


# --- Fruit Shop (production line: 1x1 crate, 2x1 counter, 2x2 stall) ----------------------------
# Customers stand in front of each tier (MergeCustomers.FRUIT_SPOTS). Fruit is drawn as chunky
# 3x3 rounds with a light top-left pixel, heaped back to front so the pile reads as a mound.

const FRUIT_MIX: Array[Color] = [Color("#E8423F"), Color("#FF9A2E"), Color("#FFD84A"), Color("#8CD14A"), Color("#B76CE0"), Color("#FF8DB5")]
const CRATE_TOP := Color("#7A4A2A")
const CRATE_SLAT := Color("#8A5A36")
const AWNING_GREEN := Color("#5CBF4A")
const AWNING_GREEN_D := Color("#3E9A3A")


## Canvas for an item covering tw x th tiles: 16 px wide per tile of tw + th, the footprint centre
## a quarter of the width above the bottom edge (matches MergeBoard.item_anchor()).
func _footprint_canvas(tw: int, th: int, h: int) -> Image:
	var w := 16 * (tw + th)
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_c = Vector2(float(w) * 0.5, float(h) - float(w) * 0.25)
	return img


## One round fruit centred at screen point pt.
func _fruit_dot(img: Image, pt: Vector2, col: Color) -> void:
	var x := floori(pt.x)
	var y := floori(pt.y)
	_rect(img, x - 1, y - 2, x + 1, y, col)
	_put(img, x - 2, y - 1, col)
	_put(img, x + 2, y - 1, col.darkened(0.2))
	_put(img, x + 1, y, col.darkened(0.2))
	_put(img, x - 1, y - 2, col.lightened(0.45))


## A heap of mixed fruit on a rectangle centred on (u, v) at height z, ex by ey units: fruit every
## `step` units, drawn back to front, piled higher towards the middle.
func _fruit_heap(img: Image, u: float, v: float, z: float, ex: float, ey: float, step := 2.0, seed := 0) -> void:
	var pts: Array = []
	var a := -ex * 0.5 + step * 0.5
	while a <= ex * 0.5 - step * 0.4:
		var b := -ey * 0.5 + step * 0.5
		while b <= ey * 0.5 - step * 0.4:
			pts.append(Vector2(a, b))
			b += step
		a += step
	pts.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.x + p.y < q.x + q.y)
	var i := seed
	for p in pts:
		var mid := 1.0 - maxf(absf(p.x) / maxf(ex * 0.5, 0.1), absf(p.y) / maxf(ey * 0.5, 0.1))
		_fruit_dot(img, _p(u + p.x, v + p.y, z + 1.0 + 3.0 * mid), FRUIT_MIX[(i * 7 + 3) % FRUIT_MIX.size()])
		i += 1


## A wooden crate with slats on both visible faces, heaped with fruit.
func _fruit_crate(img: Image, u: float, v: float, z: float, ex: float, ey: float, h: int, seed := 0, step := 2.0) -> void:
	_box(img, u, v, z, ex, ey, h, CRATE_TOP, WOOD_L, WOOD_R)
	for k in range(1, 3):
		var zz := int(z) + k * h / 3
		_face(img, true, v + ey * 0.5, u - ex * 0.5 + 0.75, u + ex * 0.5 - 0.75, zz, zz, CRATE_SLAT)
		_face(img, false, u + ex * 0.5, v - ey * 0.5 + 0.75, v + ey * 0.5 - 0.75, zz, zz, Color("#7A4A2A"))
	_fruit_heap(img, u, v, z + float(h) - 2.0, ex - 0.5, ey - 0.5, step, seed)


## A little price card on a stick, standing at (u, v) from height z.
func _price_card(img: Image, u: float, v: float, z: float) -> void:
	var p := _p(u, v, z)
	var x := floori(p.x)
	var y := floori(p.y)
	_rect(img, x, y - 4, x, y, Color("#8A5A36"))
	_rect(img, x - 2, y - 9, x + 2, y - 5, Color("#FFF4E8"))
	_rect(img, x - 1, y - 7, x + 1, y - 7, Color("#E8423F"))


## Level 1: a table-sized wooden crate heaped with fruit, with a price card in it.
func _make_fruit_1() -> Image:
	var img := _footprint_canvas(1, 1, 46)
	# One tile is 8 units: the crate fills most of it, standing table-high.
	_fruit_crate(img, 0.0, 0.0, 0.0, 7.0, 7.0, 10, 0, 1.4)
	_price_card(img, 2.0, -2.0, 11.0)
	_outline(img, JUICE_OUTLINE)
	return img


## Level 2: a long table (2 tiles along u) with a glass display case of fruit on it.
func _make_fruit_2() -> Image:
	var img := _footprint_canvas(2, 1, 54)
	# Back legs, the table top with a green trim, then the front legs.
	_post(img, -7.0, -2.8, 0.0, 10.0)
	_post(img, 7.0, -2.8, 0.0, 10.0)
	_post(img, -7.0, 2.8, 0.0, 10.0)
	_box(img, 0.0, 0.0, 10.0, 15.5, 7.0, 3, WOOD_TOP, WOOD_L, WOOD_R)
	_face(img, true, 3.5, -7.75, 7.75, 11, 11, AWNING_GREEN)
	_face(img, false, 7.75, -3.5, 3.5, 11, 11, AWNING_GREEN_D)
	_post(img, 7.0, 2.8, 0.0, 10.0)
	# Glass case: pale glass with rows of fruit showing through its long front face.
	_box(img, 0.0, -0.3, 13.0, 13.0, 5.0, 9, Color("#D8F1FB"), GLASS, GLASS_DARK)
	for row in range(2):
		var zz := 15.0 + float(row) * 4.0
		var k := 0
		var a := -5.5 + float(row) * 1.0
		while a <= 5.5:
			var col: Color = FRUIT_MIX[(k + row * 3) % FRUIT_MIX.size()]
			_fruit_dot(img, _p(a, 2.2, zz), col.lerp(GLASS, 0.1))
			a += 2.0
			k += 1
	# Shelf line, a white rim along the top and bottom edges, and two glints on the glass.
	_face(img, true, 2.2, -6.5, 6.5, 17, 17, GLASS_DARK)
	_face(img, true, 2.2, -6.5, 6.5, 13, 13, Color.WHITE)
	_face(img, true, 2.2, -6.5, 6.5, 21, 21, Color.WHITE)
	_face(img, false, 6.5, -2.8, 2.2, 21, 21, Color("#E6EEF2"))
	for g in [-4.0, 2.5]:
		for t in range(3):
			var q := _p(g + float(t) * 0.5, 2.2, 19.0 - float(t))
			_put(img, floori(q.x), floori(q.y), Color.WHITE)
	# A few loose fruits on top of the case.
	_fruit_dot(img, _p(-3.0, -0.3, 23.0), FRUIT_MIX[0])
	_fruit_dot(img, _p(-1.0, 0.5, 23.0), FRUIT_MIX[2])
	_price_card(img, 4.5, -0.5, 22.0)
	_outline(img, JUICE_OUTLINE)
	return img


## Level 3: a fruit stall. A counter along the back holds three crates of fruit, under a green
## and white striped awning on four posts with a scalloped front edge and a fruit sign on top.
## Customers stand on the open front half (MergeCustomers.FRUIT_SPOTS).
func _make_fruit_3() -> Image:
	var img := _footprint_canvas(2, 2, 98)
	# A flat stone floor.
	_box(img, 0.0, 0.0, 0.0, 15.0, 15.0, 1, Color("#D9CBB2"), Color("#BFAF94"), Color("#A3937A"), func(u: float, v: float) -> Color:
		return Color("#C9BA9F") if posmod(floori(u + 0.5), 5) == 0 or posmod(floori(v + 0.5), 5) == 0 else Color("#D9CBB2")
	)
	# Back posts, the counter (green band on both faces), then the fruit crates on it.
	_post(img, -7.2, -6.6, 1.0, 40.0)
	_post(img, 7.2, -6.6, 1.0, 40.0)
	_box(img, 0.0, -3.0, 1.0, 15.0, 6.5, 10, WOOD_TOP, WOOD_L, WOOD_R)
	_face(img, true, 0.25, -7.5, 7.5, 7, 8, AWNING_GREEN)
	_face(img, false, 7.5, -6.25, 0.25, 7, 8, AWNING_GREEN_D)
	# A wooden riser at the back of the counter with three crates on it, a low tray in front.
	_box(img, 0.0, -5.0, 11.0, 15.0, 2.5, 5, WOOD_TOP, WOOD_L, WOOD_R)
	_fruit_crate(img, -5.0, -5.0, 16.0, 4.5, 3.0, 3, 0, 1.5)
	_fruit_crate(img, 0.0, -5.0, 16.0, 4.5, 3.0, 3, 2, 1.5)
	_fruit_crate(img, 5.0, -5.0, 16.0, 4.5, 3.0, 3, 4, 1.5)
	_fruit_crate(img, -3.75, -1.75, 11.0, 7.0, 3.5, 2, 1, 1.5)
	_fruit_crate(img, 3.75, -1.75, 11.0, 7.0, 3.5, 2, 5, 1.5)
	# Front posts, the striped awning, its scalloped edge and a hanging banana bunch.
	_post(img, -7.2, 0.4, 1.0, 40.0)
	_post(img, 7.2, 0.4, 1.0, 40.0)
	_box(img, 0.0, -3.1, 40.0, 17.0, 10.0, 3, CLOTH, CLOTH_L, CLOTH_R, func(u: float, _v: float) -> Color:
		return AWNING_GREEN if posmod(floori(u + 8.5), 4) < 2 else CLOTH
	)
	var a := -8.5
	while a < 8.5:
		var stripe := posmod(floori(a + 8.5), 4) < 2
		_face(img, true, 1.9, a, a + 0.75, 37, 39, AWNING_GREEN if stripe else CLOTH_L)
		_face(img, true, 1.9, a + 1.0, a + 1.5, 38, 39, AWNING_GREEN if stripe else CLOTH_L)
		a += 2.0
	var hook := _p(3.5, 1.9, 37.0)
	var hx := floori(hook.x)
	var hy := floori(hook.y)
	_rect(img, hx, hy, hx, hy + 2, Color("#5A3420"))
	for k in range(4):
		_rect(img, hx - 2 + k, hy + 3, hx - 2 + k, hy + 7 - absi(k - 1), Color("#FFD84A"))
	_put(img, hx - 2, hy + 7, Color("#E0B020"))
	_put(img, hx + 1, hy + 5, Color("#E0B020"))
	# Sign on top of the awning: a wooden board with a cream panel and a big red apple.
	_box(img, 0.0, -4.0, 43.0, 10.0, 1.5, 10, WOOD_TOP, WOOD_L, WOOD_R)
	_face(img, true, -3.25, -4.0, 4.0, 45, 51, Color("#F6EEDF"))
	var s := _p(0.0, -3.25, 48.0)
	var sx := floori(s.x)
	var sy := floori(s.y)
	_rect(img, sx - 2, sy - 2, sx + 2, sy + 2, Color("#E8423F"))
	_rect(img, sx - 3, sy - 1, sx + 3, sy + 1, Color("#E8423F"))
	_put(img, sx - 1, sy - 1, Color("#FF8A80"))
	_rect(img, sx, sy - 4, sx, sy - 3, Color("#5A3420"))
	_put(img, sx + 1, sy - 4, LEAF)
	_outline(img, JUICE_OUTLINE)
	return img


# --- Apple Orchard (2x2) -----------------------------------------------------------------------

const APPLE := Color("#E8404A")
const APPLE_SHINE := Color("#FFA39B")
const APPLE_DARK := Color("#B3283A")
const SOIL := Color("#A9713F")
const SOIL_DARK := Color("#8A5A36")
## Leaf clumps of each tree [x, y, half width, half height] from the top of its trunk, back to
## front, and its apples [x, y]. Four different trees: back, left, right, front.
const ORCHARD_TREES := [
	{"at": Vector2(-4.5, -4.5), "clumps": [[-3.0, -9.0, 5.0, 4.5], [3.5, -9.5, 5.0, 4.5], [-5.0, -4.0, 4.5, 4.0], [5.0, -4.0, 4.5, 4.0], [0.0, -3.5, 5.0, 4.5]],
		"apples": [[-4, -10], [4, -11], [-6, -4], [6, -4], [0, -5]]},
	{"at": Vector2(-4.5, 3.75), "clumps": [[1.0, -9.5, 5.0, 4.5], [-4.5, -6.5, 4.5, 4.5], [5.0, -5.0, 4.5, 4.5], [0.0, -3.0, 5.5, 4.0]],
		"apples": [[1, -11], [-6, -7], [5, -6], [-1, -3]]},
	{"at": Vector2(3.75, -4.5), "clumps": [[-1.0, -9.5, 5.0, 4.5], [4.5, -6.5, 4.5, 4.5], [-5.0, -5.0, 4.5, 4.5], [0.0, -3.0, 5.5, 4.0]],
		"apples": [[-1, -11], [5, -7], [-6, -5], [1, -3]]},
	{"at": Vector2(3.75, 3.75), "clumps": [[0.0, -9.5, 5.5, 4.5], [-5.0, -5.0, 4.5, 4.5], [5.0, -5.0, 4.5, 4.5], [0.0, -3.0, 5.0, 4.0]],
		"apples": [[-1, -11], [-6, -5], [5, -6], [0, -3]]},
]


## Four apple trees, one on each tile, on a mown lawn with a low fence along the two back edges.
## The front edges stay open: that's where the cats stand and catch apples.
func _make_orchard() -> Image:
	var img := _footprint_canvas(2, 2, 52)
	_box(img, 0.0, 0.0, 0.0, 15.0, 15.0, 1, Color("#A6E873"), Color("#4E9A3C"), Color("#3E8233"), func(u: float, _v: float) -> Color:
		return Color("#A6E873") if posmod(floori((u + 7.5) / 2.5), 2) == 0 else Color("#93DB62")
	)
	_outline(img, Color("#2B7440"))
	_blend_over(img, _orchard_fence(img))
	for t in ORCHARD_TREES:
		var at: Vector2 = t["at"]
		var c := _p(at.x, at.y, 1.0)
		for y in range(floori(c.y) - 4, floori(c.y) + 5):
			for x in range(floori(c.x) - 8, floori(c.x) + 9):
				var d := Vector2((float(x) + 0.5 - c.x) / 6.5, (float(y) + 0.5 - c.y) / 3.2)
				if d.length() <= 1.0:
					_put(img, x, y, SOIL_DARK if d.y > 0.35 else SOIL)
	for t in ORCHARD_TREES:
		_blend_over(img, _apple_tree(img, t))
	return img


static func _blend_over(img: Image, layer: Image) -> void:
	img.blend_rect(layer, Rect2i(Vector2i.ZERO, layer.get_size()), Vector2i.ZERO)


static func _empty_like(img: Image) -> Image:
	var out := Image.create(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	return out


## The fence, on a layer of its own with its own outline so the rails stay clean lines.
func _orchard_fence(like: Image) -> Image:
	var img := _empty_like(like)
	for a in [-6.5, 0.0, 6.5]:
		_box(img, float(a), -6.75, 1.0, 1.2, 1.2, 9, FENCE_TOP, FENCE_L, FENCE_R)
		_box(img, -6.75, float(a), 1.0, 1.2, 1.2, 9, FENCE_TOP, FENCE_L, FENCE_R)
	_face(img, true, -6.75, -6.5, 6.5, 5, 7, FENCE_L)
	_face(img, false, -6.75, -6.5, 6.5, 5, 7, FENCE_R)
	_face(img, true, -6.75, -6.5, 6.5, 7, 7, FENCE_TOP)
	_face(img, false, -6.75, -6.5, 6.5, 7, 7, FENCE_TOP)
	_outline_outside(img, JUICE_OUTLINE)
	return img


## One tree, on a layer of its own so its outline sets it apart from the trees behind.
func _apple_tree(like: Image, t: Dictionary) -> Image:
	var img := _empty_like(like)
	var at: Vector2 = t["at"]
	var c := _p(at.x, at.y, 1.0)
	var cx := floori(c.x)
	var base := floori(c.y)
	const TALL := 11
	# Trunk: lit on the left, with a wider foot.
	_rect(img, cx - 2, base - TALL, cx + 1, base, TRUNK_L)
	_rect(img, cx + 1, base - TALL, cx + 1, base, TRUNK_R)
	_rect(img, cx - 2, base - TALL, cx - 2, base, Color("#A8703F"))
	_put(img, cx - 3, base, TRUNK_L)
	_put(img, cx + 2, base, TRUNK_R)
	var pal: Dictionary = BUSH_PALS[0]
	for cl in t["clumps"]:
		_leaf_clump(img, float(cx) + float(cl[0]), float(base - TALL) + float(cl[1]) + 2.0, float(cl[2]), float(cl[3]), pal)
	for a in t["apples"]:
		_apple(img, cx + int(a[0]), base - TALL + int(a[1]) + 2, pal["line"])
	_outline_outside(img, Color("#1F4A2C"))
	return img


## A little apple: a 3x3 with a shine, a dark underside and a stalk.
func _apple(img: Image, x: int, y: int, line: Color) -> void:
	_rect(img, x - 1, y - 1, x + 1, y + 1, APPLE)
	_put(img, x - 1, y - 1, APPLE_SHINE)
	_rect(img, x, y + 1, x + 1, y + 1, APPLE_DARK)
	_put(img, x + 1, y, APPLE_DARK)
	_put(img, x, y - 2, line)


# cat_orchard.png: cats catching apples at the Orchard, laid out like cats.png. Everyone stands on
# the hind legs holding a basket out in front. Columns 0-3 with an empty basket, 4-7 with one apple
# showing, 8-11 with a full one: looking up, looking up (tail up), stepping, catching (knees bent).
# 12 and 13: pleased, showing off the full basket.
# orchard_props.png: 0 a falling apple, 1 the same turned, 2 and 3 leaves shaken loose.

func _make_cat_orchard() -> Image:
	var sheet := Image.create(CAT_W * CAT_COLUMNS, CAT_H * CATS.size(), false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for row in range(CATS.size()):
		for col in range(CAT_COLUMNS):
			var img := Image.create(CAT_W, CAT_H, false, Image.FORMAT_RGBA8)
			img.fill(Color(0, 0, 0, 0))
			_cat_catch(img, _cat_palette(CATS[row]), 0 if col >= 12 else col % 4, mini(col / 4, 2), col >= 12, col == 13)
			sheet.blit_rect(_cat_finish(img), Rect2i(0, 0, CAT_W, CAT_H), Vector2i(col * CAT_W, row * CAT_H))
	return sheet


func _cat_catch(img: Image, p: Dictionary, pose: int, apples: int, pleased: bool, bounce: bool) -> void:
	var fur: Color = p["fur"]
	var dark: Color = p["dark"]
	var tip: Color = p["mark"] if p["style"] != "plain" else fur
	var dip := 1 if pose == 3 or bounce else 0
	# Tail behind, up or down.
	if pose == 1 or bounce:
		_rect(img, 4, 11, 4, 14, fur)
		_rect(img, 5, 15, 7, 15, fur)
		_put(img, 4, 10, tip)
	else:
		_rect(img, 5, 15, 7, 15, fur)
		_rect(img, 4, 13, 4, 14, fur)
		_put(img, 3, 12, tip)
	# Body and legs.
	_rect(img, 8, 9 + dip, 13, 14, fur)
	_rect(img, 7, 12, 13, 15, fur)
	_rect(img, 12, 10 + dip, 13, 14, p["belly"])
	var step := 1 if pose == 2 else 0
	_rect(img, 7 - step, 16, 9 - step, 16, dark)
	_rect(img, 11 + step, 16, 13 + step, 16, p["belly"])
	if p["style"] == "tabby":
		_rect(img, 8, 10 + dip, 9, 10 + dip, p["mark"])
		_rect(img, 7, 13, 8, 13, p["mark"])
	elif p["style"] == "calico":
		_rect(img, 8, 12, 10, 14, p["mark"])
	_cat_head(img, p, 8, 2 + dip, "smile" if pleased else "open")
	if not pleased:
		# Looking up at the tree.
		var hy := 2 + dip
		for ex in [10, 12]:
			_put(img, ex, hy + 3, fur)
			_put(img, ex, hy + 2, p["eyes"])
	# The basket, held out in front.
	var by := 10 + dip
	if apples > 0:
		_rect(img, 17, by - 1, 18, by - 1, APPLE)
		_put(img, 17, by - 1, APPLE_SHINE)
	if apples > 1:
		_rect(img, 16, by - 1, 21, by - 1, APPLE)
		_rect(img, 18, by - 2, 19, by - 2, APPLE)
		for ax in [16, 18, 20]:
			_put(img, ax, by - 1, APPLE_SHINE)
		_put(img, 18, by - 2, APPLE_SHINE)
	_rect(img, 15, by, 22, by, Color("#F3CB88"))
	_rect(img, 15, by + 1, 22, by + 2, Color("#D49A55"))
	_rect(img, 16, by + 3, 21, by + 3, Color("#A96F38"))
	for wx in [16, 18, 20, 22]:
		_put(img, wx, by + 1, Color("#A96F38"))
		_put(img, wx - 1, by + 2, Color("#A96F38"))
	# Paws on the basket.
	_rect(img, 13, by + 1, 15, by + 1, fur)
	_put(img, 15, by + 1, Color(p["belly"]).lightened(0.25))
	_rect(img, 13, by + 3, 15, by + 3, dark)


func _make_orchard_props() -> Image:
	var sheet := Image.create(CAT_W * 4, CAT_H, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for col in range(4):
		var img := Image.create(CAT_W, CAT_H, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		if col < 2:
			_rect(img, 17, 7, 20, 9, APPLE)
			_rect(img, 18, 6, 19, 10, APPLE)
			_rect(img, 18, 10, 19, 10, APPLE_DARK)
			_put(img, 20, 9, APPLE_DARK)
			_put(img, 18, 7, APPLE_SHINE)
			_outline_outside(img, Color("#2A1F1A"))
			_put(img, 18 + col, 5, Color("#7A4E22"))
			_put(img, 19 if col == 0 else 18, 4, LEAF)
		else:
			for l in [[15, 6], [21, 4], [18, 9]]:
				var x: int = int(l[0]) + (1 if col == 3 else 0)
				var y: int = int(l[1]) + (2 if col == 3 else 0)
				_rect(img, x, y, x + 1, y, CANOPY_LIGHT)
				_put(img, x + 1, y + 1, CANOPY_DARK)
		sheet.blit_rect(img, Rect2i(0, 0, CAT_W, CAT_H), Vector2i(col * CAT_W, 0))
	return sheet


# --- Bakery (2x2) ------------------------------------------------------------------------------

const CAKE_PINK := [Color("#FFA9C6"), Color("#F683AB"), Color("#D9648F")]  # top, left, right
const CAKE_CREAM := [Color("#FFF8EC"), Color("#F6E6CE"), Color("#DDC7A8")]
const CAKE_SPONGE := [Color("#F7CE86"), Color("#EDB566"), Color("#CC9149")]
const BAKERY_WALL := [Color("#FFF1DA"), Color("#FFE6C4"), Color("#E8C598")]
const BAKERY_LINE := Color("#6B3A3F")
const BAKERY_WOOD := Color("#9C6440")
const BAKERY_WOOD_D := Color("#74462B")


## A little house in the back corner with a two-tier strawberry cake for a roof, cakes in the
## window, a striped awning round the corner, and three cushions for the cats on the tiled patio.
func _make_bakery() -> Image:
	var img := _footprint_canvas(2, 2, 92)
	_box(img, 0.0, 0.0, 0.0, 15.0, 15.0, 1, Color("#FFE9DC"), Color("#D9B8A8"), Color("#BC9788"), func(u: float, v: float) -> Color:
		return Color("#FFF7EF") if posmod(floori((u + 7.5) / 2.5) + floori((v + 7.5) / 2.5), 2) == 0 else Color("#FFD0DA")
	)
	_box(img, -2.5, -2.5, 1.0, 10.0, 10.0, 27, BAKERY_WALL[0], BAKERY_WALL[1], BAKERY_WALL[2])
	_face(img, true, 2.5, -7.5, 2.5, 1, 3, CAKE_PINK[1])
	_face(img, false, 2.5, -7.5, 2.5, 1, 3, CAKE_PINK[2])
	# The window on the left wall: a wooden frame and two cakes behind the glass.
	_face(img, true, 2.5, -7.0, 1.5, 6, 19, BAKERY_WOOD)
	_face(img, true, 2.5, -6.5, 1.0, 8, 19, GLASS)
	for k in range(2):
		var a := -6.0 + float(k) * 3.75
		_face(img, true, 2.5, a, a + 2.75, 8, 10, CAKE_SPONGE[1])
		_face(img, true, 2.5, a, a + 2.75, 11, 12, [CAKE_PINK[1], Color("#A98BEF")][k])
		_face(img, true, 2.5, a, a + 2.75, 9, 9, CAKE_CREAM[0])
		_face(img, true, 2.5, a + 1.0, a + 1.5, 13, 14, APPLE)
	# The door and a small window on the right wall.
	_face(img, false, 2.5, -1.75, 1.5, 1, 16, BAKERY_WOOD_D)
	_face(img, false, 2.5, -1.25, 1.0, 1, 15, BAKERY_WOOD)
	_face(img, false, 2.5, -0.75, 0.5, 9, 14, GLASS_DARK)
	_face(img, false, 2.5, 0.5, 0.5, 6, 7, Color("#FFD84A"))
	_face(img, false, 2.5, -6.75, -3.5, 7, 17, BAKERY_WOOD_D)
	_face(img, false, 2.5, -6.25, -4.0, 9, 16, GLASS_DARK)
	_face(img, false, 2.5, -6.25, -5.75, 9, 16, GLASS)
	# A striped awning over each wall, meeting at the corner.
	var stripes := func(a: float) -> bool: return posmod(floori(a + 7.5), 4) < 2
	_box(img, 3.25, -2.0, 21.0, 1.5, 11.0, 3, CLOTH, CLOTH_L, CLOTH_R, func(_u: float, v: float) -> Color:
		return CAKE_PINK[1] if stripes.call(v) else CLOTH
	)
	_box(img, -2.0, 3.25, 21.0, 11.0, 1.5, 3, CLOTH, CLOTH_L, CLOTH_R, func(u: float, _v: float) -> Color:
		return CAKE_PINK[1] if stripes.call(u) else CLOTH
	)
	var at_edge := -7.5
	while at_edge < 3.5:
		if stripes.call(at_edge):
			_face(img, true, 3.99, at_edge, at_edge + 0.2, 21, 23, CAKE_PINK[1])
			_face(img, false, 3.99, at_edge, at_edge + 0.2, 21, 23, CAKE_PINK[2])
		at_edge += 0.25
	# The roof: two tiers of cake, then a strawberry.
	_cake_tier(img, -2.5, -2.5, 28.0, 11.5, 9, CAKE_PINK)
	for o in [[-5.5, 1.75], [-2.0, 1.75], [1.75, 1.75], [1.75, -2.0], [1.75, -5.5]]:
		_fruit_dot(img, _p(o[0], o[1], 38.0), APPLE)
	_cake_tier(img, -2.5, -2.5, 37.0, 6.0, 8, CAKE_CREAM)
	_strawberry(img, _p(-2.5, -2.5, 45.0))
	# Cushions for the cats: one by the window, one by the door, one in the front corner.
	for at in [Vector2(-5.5, 5.5), Vector2(5.5, -5.5), Vector2(5.5, 5.5)]:
		_box(img, at.x, at.y, 1.0, 4.0, 4.0, 3, Color("#8FE0C8"), Color("#5FC2A6"), Color("#45A58A"))
	_outline(img, BAKERY_LINE)
	return img


## A square tier of cake: sponge with a line of cream, and icing running down its sides.
func _cake_tier(img: Image, u: float, v: float, z: float, e: float, h: int, icing: Array) -> void:
	_box(img, u, v, z, e, e, h, icing[0], CAKE_SPONGE[1], CAKE_SPONGE[2])
	var half := e * 0.5
	var zi := int(z)
	_face(img, true, v + half, u - half + 0.5, u + half, zi + 2, zi + 2, CAKE_CREAM[0])
	_face(img, false, u + half, v - half + 0.5, v + half, zi + 2, zi + 2, CAKE_CREAM[2])
	_face(img, true, v + half, u - half, u + half, zi + h - 3, zi + h, icing[1])
	_face(img, false, u + half, v - half, v + half, zi + h - 3, zi + h, icing[2])
	var a := -half + 0.5
	while a < half - 0.5:
		_face(img, true, v + half, u + a, u + a + 0.75, zi + h - 4, zi + h - 4, icing[1])
		_face(img, false, u + half, v + a, v + a + 0.75, zi + h - 4, zi + h - 4, icing[2])
		a += 2.0


## A big strawberry sitting on pt.
func _strawberry(img: Image, pt: Vector2) -> void:
	var x := floori(pt.x)
	var y := floori(pt.y)
	_rect(img, x - 4, y - 7, x + 3, y - 4, APPLE)
	_rect(img, x - 3, y - 3, x + 2, y - 2, APPLE)
	_rect(img, x - 2, y - 1, x + 1, y - 1, APPLE)
	_rect(img, x - 1, y, x, y, APPLE_DARK)
	_rect(img, x + 3, y - 6, x + 3, y - 4, APPLE_DARK)
	_rect(img, x + 2, y - 3, x + 2, y - 2, APPLE_DARK)
	_rect(img, x - 3, y - 6, x - 3, y - 5, APPLE_SHINE)
	for s in [Vector2i(-1, -5), Vector2i(1, -4), Vector2i(-1, -3)]:
		_put(img, x + s.x, y + s.y, Color("#FFE9A8"))
	_rect(img, x - 3, y - 8, x + 2, y - 8, LEAF)
	_rect(img, x - 1, y - 9, x, y - 9, LEAF)


# bakery_props.png: a slice of cake held up to the mouth, 3 frames each (whole, bitten, nearly
# gone) of strawberry, blueberry and lemon cake. Same frames as cat_props.png.

func _make_bakery_props() -> Image:
	var kinds := [[Color("#FF8DB5"), APPLE], [Color("#B79BF0"), Color("#4B66D8")], [Color("#FFE36B"), Color("#FF9A2E")]]
	var sheet := Image.create(CAT_W * 9, CAT_H, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for col in range(9):
		var img := Image.create(CAT_W, CAT_H, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		var from := 18 + col % 3
		var icing: Color = kinds[col / 3][0]
		_rect(img, from, 8, 22, 8, icing)
		_rect(img, from, 9, 22, 9, CAKE_SPONGE[0])
		_rect(img, from, 10, 22, 10, CAKE_CREAM[0])
		_rect(img, from, 11, 22, 12, CAKE_SPONGE[1])
		_put(img, 22, 9, icing)
		_rect(img, 20, 6, 21, 7, kinds[col / 3][1])
		_put(img, 20, 6, Color(kinds[col / 3][1]).lightened(0.5))
		_outline_outside(img, Color("#2A1F1A"))
		sheet.blit_rect(img, Rect2i(0, 0, CAT_W, CAT_H), Vector2i(col * CAT_W, 0))
	return sheet


# --- Cat Café (3x3) ------------------------------------------------------------------------------

const CAFE_WALL := [Color("#FFF6E6"), Color("#CDEFE2"), Color("#A5D8C8")]  # top, left, right
const CAFE_WOOD := [Color("#C98E58"), Color("#A66F40"), Color("#8A5A36")]
const CAFE_LINE := Color("#4A3028")
const CAFE_POUF := [Color("#FFB84D"), Color("#F2952E"), Color("#D67A1C")]
const CAFE_SIGN := [Color("#4F968C"), Color("#3F7F76"), Color("#2F625B")]
const CAFE_ROSE := [Color("#FF9DB5"), Color("#F2708F"), Color("#CC4F70")]


## An outdoor café: a stone terrace with a little coffee kiosk at the back, a big cup with a cat's
## face on its roof, and a table under a parasol on either side with two poufs each
## (MergeCustomers.CAFE_SEATS). The table tops are just high enough for a cat's cup to stand on them.
func _make_cafe() -> Image:
	var img := _footprint_canvas(3, 3, 92)
	# Paving: big pale slabs with a darker rim.
	_box(img, 0.0, 0.0, 0.0, 23.0, 23.0, 2, Color("#F3E2C6"), Color("#CDAE86"), Color("#B0906A"), func(u: float, v: float) -> Color:
		if maxf(absf(u), absf(v)) > 10.6:
			return Color("#DDBF96")
		return Color("#F6E8D0") if posmod(floori((u + 12.0) / 4.0) + floori((v + 12.0) / 4.0), 2) == 0 else Color("#EBD3B0")
	)
	# Flower boxes along the back edges, on both sides of the kiosk.
	for k in range(2):
		var on_left := k == 0
		var at := Vector2(-10.6, 5.5) if on_left else Vector2(5.5, -10.6)
		var long := Vector2(1.6, 11.0) if on_left else Vector2(11.0, 1.6)
		_box(img, at.x, at.y, 2.0, long.x, long.y, 3, CAFE_WOOD[0], CAFE_WOOD[1], CAFE_WOOD[2])
		_box(img, at.x, at.y, 5.0, long.x + 0.4, long.y, 4, CANOPY_LIGHT, CANOPY, CANOPY_DARK)
		for n in range(4):
			var a := 1.6 + 2.7 * float(n)
			var pt := _p(-9.8, a, 7.0) if on_left else _p(a, -9.8, 7.0)
			var col: Color = [CAFE_ROSE[0], Color("#FFFFFF"), Color("#FFD84A"), Color("#FFFFFF")][n]
			_rect(img, floori(pt.x) - 1, floori(pt.y) - 1, floori(pt.x), floori(pt.y), col)

	_cafe_kiosk(img, -6.5, -6.5)

	# The tables, their poufs and parasols.
	for t in [[-4.0, 7.0], [7.0, -4.0]]:
		var u: float = t[0]
		var v: float = t[1]
		_box(img, u - 2.75, v + 2.75, 2.0, 3.2, 3.2, 3, CAFE_POUF[0], CAFE_POUF[1], CAFE_POUF[2])
		_box(img, u + 2.75, v - 2.75, 2.0, 3.2, 3.2, 3, CAFE_POUF[0], CAFE_POUF[1], CAFE_POUF[2])
		_post(img, u, v, 2.0, 4.0, CAFE_WOOD[1], CAFE_WOOD[2])
		_box(img, u, v, 4.0, 4.4, 4.4, 2, Color("#E0A872"), CAFE_WOOD[1], CAFE_WOOD[2])
		var pole := _p(u, v, 6.0)
		_rect(img, floori(pole.x) - 1, floori(pole.y) - 22, floori(pole.x) - 1, floori(pole.y), CAFE_WOOD[0])
		_rect(img, floori(pole.x), floori(pole.y) - 22, floori(pole.x), floori(pole.y), CAFE_WOOD[2])
		_parasol(img, u, v, 27.0, 3.9)

	# The menu board and a flower pot by the way in.
	_box(img, 5.0, 9.8, 2.0, 4.0, 1.4, 11, CAFE_WOOD[0], CAFE_WOOD[1], CAFE_WOOD[2])
	_face(img, true, 10.5, 3.5, 6.25, 4, 11, Color("#35524A"))
	_face(img, true, 10.5, 4.0, 5.25, 8, 9, Color("#FFFFFF"))
	_face(img, true, 10.5, 4.0, 5.75, 6, 6, CAFE_ROSE[0])
	_box(img, 9.8, 6.0, 2.0, 2.6, 2.6, 4, Color("#7A4A2A"), Color("#D9764A"), Color("#B3582F"))
	var plant := _p(9.8, 6.0, 6.0)
	_round_leaves(img, floori(plant.x), floori(plant.y))
	_outline(img, CAFE_LINE)
	return img


## A closed little hut, 9 x 9: a serving hatch with a counter on the left, a door on the right,
## striped awnings over both and a hipped roof with the café's cup on top.
func _cafe_kiosk(img: Image, u: float, v: float) -> void:
	var half := 4.5
	var fu := u + half  # The right wall.
	var fv := v + half  # The left wall.
	_box(img, u, v, 2.0, 9.0, 9.0, 22, CAFE_WALL[0], CAFE_WALL[1], CAFE_WALL[2])
	# Wood below, posts at the corners.
	_face(img, true, fv, u - half + 0.25, u + half - 0.25, 2, 8, CAFE_WOOD[0])
	_face(img, false, fu, v - half + 0.25, v + half - 0.25, 2, 8, CAFE_WOOD[1])
	for k in range(4):
		var a := -2.6 + 1.75 * float(k)
		_face(img, true, fv, u + a, u + a, 2, 8, CAFE_WOOD[1])
		_face(img, false, fu, v + a, v + a, 2, 8, CAFE_WOOD[2])
	# The hatch: dark inside, with the red coffee machine and two cups.
	_face(img, true, fv, u - 3.5, u + 3.5, 10, 19, Color("#5A4038"))
	_face(img, true, fv, u - 3.0, u - 0.25, 11, 17, Color("#E8483F"))
	_face(img, true, fv, u - 2.5, u - 0.75, 12, 14, Color("#3A3E46"))
	_face(img, true, fv, u + 1.0, u + 1.75, 11, 13, Color("#FFFFFF"))
	_face(img, true, fv, u + 2.5, u + 3.0, 11, 13, CAFE_ROSE[0])
	_box(img, u, fv + 0.7, 9.0, 8.4, 1.4, 2, CAFE_WALL[0], Color("#E9D8BC"), Color("#CDB894"))
	# The door, with a round paw window.
	_face(img, false, fu, v - 2.0, v + 2.0, 2, 18, CAFE_WOOD[2])
	_face(img, false, fu, v - 1.5, v + 1.5, 2, 17, CAFE_ROSE[1])
	_face(img, false, fu, v - 0.75, v + 0.75, 10, 15, GLASS)
	_face(img, false, fu, v + 1.0, v + 1.0, 8, 8, Color("#FFD84A"))
	# Awnings.
	for on_left in [true, false]:
		var at := Vector2(u, fv + 1.0) if on_left else Vector2(fu + 1.0, v)
		var long := Vector2(9.0, 2.0) if on_left else Vector2(2.0, 9.0)
		var mid := u if on_left else v
		var rose := func(a: float) -> bool: return posmod(floori((a - mid + half) / 1.8), 2) == 0
		_box(img, at.x, at.y, 19.0, long.x, long.y, 3, CLOTH, CLOTH_L, CLOTH_R, func(pu: float, pv: float) -> Color:
			return CAFE_ROSE[0] if rose.call(pu if on_left else pv) else CLOTH
		)
		for k in range(5):
			if k % 2 == 0:
				var a := mid - half + 1.8 * float(k)
				_face(img, on_left, (fv if on_left else fu) + 1.99, a, a + 1.55, 19, 21, CAFE_ROSE[1] if on_left else CAFE_ROSE[2])
	# The roof, hipped, in thin steps so its slopes are smooth.
	var slope := func(pu: float, pv: float) -> Color:
		var d := Vector2(pu - u, pv - v)
		var right := d.x > d.y
		var far := maxf(absf(d.x), absf(d.y))
		var course := far > 2.6 and posmod(floori(far * 2.0), 4) == 0
		return CAFE_SIGN[(1 if right else 0) + (1 if course else 0)]
	_box(img, u, v, 24.0, 10.6, 10.6, 2, CAFE_SIGN[0], CAFE_SIGN[1], CAFE_SIGN[2], slope)
	for k in range(7):
		var e := 10.0 - 1.1 * float(k)
		_box(img, u, v, 26.0 + float(k), e, e, 1, CAFE_SIGN[0], CAFE_SIGN[0], CAFE_SIGN[1], slope)
	_big_cup(img, _p(u, v, 34.0))


## The café's sign, a cup with a cat's face and ears; pt is the middle of its foot.
func _big_cup(img: Image, pt: Vector2) -> void:
	var x := floori(pt.x)
	var y := floori(pt.y)
	var white := Color("#FFFFFF")
	var shade := Color("#D3DDE5")
	# Drawn on its own so it gets its own outline in front of the roof.
	var cup := img.duplicate() as Image
	cup.fill(Color(0, 0, 0, 0))
	_rect(cup, x - 8, y - 11, x + 7, y - 4, white)
	_rect(cup, x - 7, y - 3, x + 6, y - 2, white)
	_rect(cup, x - 5, y - 1, x + 4, y, white)
	_rect(cup, x + 6, y - 11, x + 7, y - 4, shade)
	_rect(cup, x + 5, y - 3, x + 6, y - 2, shade)
	_rect(cup, x - 4, y, x + 4, y, shade)
	for k in range(4):  # Ears.
		_rect(cup, x - 8, y - 12 - k, x - 4 - k, y - 12 - k, white)
		_rect(cup, x + 3 + k, y - 12 - k, x + 7, y - 12 - k, white)
	_rect(cup, x - 7, y - 13, x - 6, y - 12, CAFE_ROSE[0])
	_rect(cup, x + 5, y - 13, x + 6, y - 12, CAFE_ROSE[0])
	_rect(cup, x + 8, y - 9, x + 10, y - 8, white)  # The handle.
	_rect(cup, x + 10, y - 8, x + 11, y - 5, shade)
	_rect(cup, x + 8, y - 5, x + 10, y - 4, shade)
	_outline_outside(cup, CAFE_LINE)
	_rect(cup, x - 5, y - 8, x - 4, y - 6, CAFE_LINE)
	_rect(cup, x + 3, y - 8, x + 4, y - 6, CAFE_LINE)
	_rect(cup, x - 1, y - 6, x, y - 6, CAFE_ROSE[1])
	_rect(cup, x - 2, y - 5, x - 2, y - 5, CAFE_LINE)
	_rect(cup, x + 1, y - 5, x + 1, y - 5, CAFE_LINE)
	_rect(cup, x - 1, y - 4, x, y - 4, CAFE_LINE)
	_rect(cup, x - 7, y - 5, x - 6, y - 5, CAFE_ROSE[0])
	_rect(cup, x + 5, y - 5, x + 6, y - 5, CAFE_ROSE[0])
	img.blend_rect(cup, Rect2i(Vector2i.ZERO, cup.get_size()), Vector2i.ZERO)


## A square parasol with its rim at height z, `half` wide to each side, in striped wedges.
func _parasol(img: Image, u: float, v: float, z: float, half: float) -> void:
	var red := func(d: Vector2) -> bool:
		var along := d.x / maxf(absf(d.y), 0.01) if absf(d.y) >= absf(d.x) else d.y / maxf(absf(d.x), 0.01)
		return absf(along) > 0.4
	# Drawn on its own, for a line between it and what's behind.
	var top := img.duplicate() as Image
	top.fill(Color(0, 0, 0, 0))
	var steps := 8
	for k in range(-2, steps):
		var e := half * 2.0 * (1.0 - float(maxi(k, 0)) / float(steps))
		var c := _p(u, v, z + float(k))
		for y in range(top.get_height()):
			for x in range(top.get_width()):
				var q := Vector2(float(x) + 0.5, float(y) + 0.5) - c
				var d := Vector2((q.x * 0.5 + q.y) * 0.5, (q.y - q.x * 0.5) * 0.5)
				if maxf(absf(d.x), absf(d.y)) > e * 0.5:
					continue
				var tone := 0
				if d.x + d.y > 0.0:
					tone = 0 if d.y >= d.x else 1
				if k < 0:  # The rim hangs straight down, a shade darker.
					tone += 1
				_put(top, x, y, CAFE_ROSE[tone] if red.call(d) else [CLOTH, CLOTH_L, CLOTH_R][tone])
	var knob := _p(u, v, z + float(steps))
	_rect(top, floori(knob.x) - 1, floori(knob.y) - 2, floori(knob.x), floori(knob.y), Color("#FFD84A"))
	_outline_outside(top, CAFE_LINE)
	img.blend_rect(top, Rect2i(Vector2i.ZERO, top.get_size()), Vector2i.ZERO)


## Three round clumps of leaves standing in a pot at (x, y).
func _round_leaves(img: Image, x: int, y: int) -> void:
	for c in [[-3, -4], [3, -4], [0, -8]]:
		var px: int = x + int(c[0])
		var py: int = y + int(c[1])
		_rect(img, px - 3, py - 1, px + 2, py + 2, CANOPY)
		_rect(img, px - 2, py - 2, px + 1, py + 3, CANOPY)
		_rect(img, px, py + 2, px + 1, py + 3, CANOPY_DARK)
		_rect(img, px + 2, py, px + 2, py + 2, CANOPY_DARK)
		_rect(img, px - 2, py - 1, px - 1, py - 1, CANOPY_LIGHT)


# cafe_props.png: a mug of coffee and a glass of strawberry milk standing in front of a cat, 3
# frames each (full, half empty, nearly gone). Same frames as cat_props.png.

func _make_cafe_props() -> Image:
	var sheet := Image.create(CAT_W * 6, CAT_H, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for col in range(6):
		var img := Image.create(CAT_W, CAT_H, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		var sips := col % 3
		if col < 3:
			_rect(img, 18, 12, 21, 16, Color("#FFFFFF"))
			_rect(img, 21, 13, 21, 16, Color("#D3DDE5"))
			_rect(img, 18, 12, 21, 12, [Color("#8A5038"), Color("#8A5038"), Color("#E4D3C4")][sips])
			_rect(img, 22, 13, 22, 15, Color("#FFFFFF"))
			_outline_outside(img, Color("#2A1F1A"))
			if sips == 0:  # Steam.
				_rect(img, 19, 8, 19, 9, Color.WHITE)
				_rect(img, 20, 6, 20, 7, Color.WHITE)
		else:
			_rect(img, 19, 11, 21, 16, Color("#E8F6FF"))
			_rect(img, 19, 11 + sips * 2, 21, 16, Color("#FF9DBE"))
			_rect(img, 19, 11 + sips * 2, 21, 11 + sips * 2, Color("#FFF8EC"))
			_outline_outside(img, Color("#2A1F1A"))
			if sips == 0:
				_rect(img, 20, 9, 21, 10, APPLE)
		sheet.blit_rect(img, Rect2i(0, 0, CAT_W, CAT_H), Vector2i(col * CAT_W, 0))
	return sheet


# --- Cat furniture and seasonal decorations ------------------------------------------------------
# Items that move are drawn as a row of frames (see MergeBoard.ITEM_FRAMES); frame 0 is the item at
# rest and its Store icon. The "_front" files hold only the parts that go in front of a cat inside
# the item (the box's near walls, the hammock's near edge, the swing's near legs).

const FUN_LINE := Color("#3E2A22")
const ROPE := [Color("#F0DDB4"), Color("#D9BE8A"), Color("#BC9C66")]
const TEAL := [Color("#7FD6C8"), Color("#4FB3A5"), Color("#3A8F84")]  # top, left, right
const KRAFT := [Color("#EBBB82"), Color("#D39A60"), Color("#B27A46")]


## Puts same-sized frames side by side.
func _strip(frames: Array) -> Image:
	var size := (frames[0] as Image).get_size()
	var sheet := Image.create(size.x * frames.size(), size.y, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for i in range(frames.size()):
		sheet.blit_rect(frames[i], Rect2i(Vector2i.ZERO, size), Vector2i(i * size.x, 0))
	return sheet


## The pixels of `img` that `part` also covers.
func _cut_front(img: Image, part: Image) -> Image:
	var out := _empty_like(img)
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			if part.get_pixel(x, y).a > 0.0:
				out.set_pixel(x, y, img.get_pixel(x, y))
	return out


## A round patch on a box's left face (v = fixed) or right face (u = fixed), r px in radius: drawn
## on the slanted face, so it leans with it.
func _disc(img: Image, on_left: bool, fixed: float, a0: float, z0: float, r: float, col: Color) -> void:
	for i in range(floori(-r), ceili(r) + 1):
		var a := a0 + (float(i) + 0.5) * 0.5  # One column of pixels.
		for dz in range(floori(-r), ceili(r) + 1):
			if Vector2(float(i) + 0.5, float(dz) + 0.5).length() <= r:
				var pt := _p(a, fixed, z0 + float(dz)) if on_left else _p(fixed, a, z0 + float(dz))
				_put(img, floori(pt.x), floori(pt.y), col)


func _ellipse(img: Image, cx: float, cy: float, rx: float, ry: float, col: Color) -> void:
	for y in range(floori(cy - ry) - 1, ceili(cy + ry) + 1):
		for x in range(floori(cx - rx) - 1, ceili(cx + rx) + 1):
			if Vector2((float(x) + 0.5 - cx) / rx, (float(y) + 0.5 - cy) / ry).length() <= 1.0:
				_put(img, x, y, col)


func _line(img: Image, a: Vector2, b: Vector2, col: Color, thick := 1) -> void:
	var n := maxi(ceili(maxf(absf(b.x - a.x), absf(b.y - a.y))), 1)
	for i in range(n + 1):
		var q := a.lerp(b, float(i) / float(n))
		_rect(img, floori(q.x), floori(q.y), floori(q.x) + thick - 1, floori(q.y), col)


## Cat Tree: a carpeted base, a low perch on a scratching post, and a bed on a tall one.
func _make_cat_tree() -> Image:
	var img := _footprint_canvas(1, 1, 52)
	_box(img, 0.0, 0.0, 0.0, 6.6, 6.6, 2, TEAL[0], TEAL[1], TEAL[2])
	_rope_post(img, -1.3, -1.3, 2, 30)
	# The bed on top: a cushion with a raised rim.
	_box(img, -1.0, -1.0, 30.0, 5.6, 5.6, 3, TEAL[0], TEAL[1], TEAL[2], func(u: float, v: float) -> Color:
		return TEAL[0] if maxf(absf(u + 1.0), absf(v + 1.0)) > 2.0 else Color("#FFF1DA")
	)
	_rope_post(img, 1.5, 1.5, 2, 13)
	_box(img, 1.3, 1.3, 13.0, 4.6, 4.6, 2, TEAL[0], TEAL[1], TEAL[2])
	_outline(img, FUN_LINE)
	# A pompom hanging from the bed.
	var from := _p(1.6, -2.6, 30.0)
	_rect(img, floori(from.x), floori(from.y) + 1, floori(from.x), floori(from.y) + 5, FUN_LINE)
	var pom := _empty_like(img)
	_rect(pom, floori(from.x) - 1, floori(from.y) + 6, floori(from.x) + 1, floori(from.y) + 8, Color("#FF7FA5"))
	_put(pom, floori(from.x) - 1, floori(from.y) + 6, Color("#FFC2D3"))
	_outline_outside(pom, FUN_LINE)
	_blend_over(img, pom)
	return img


## A post wound with sisal rope.
func _rope_post(img: Image, u: float, v: float, z0: int, z1: int) -> void:
	_box(img, u, v, float(z0), 2.0, 2.0, z1 - z0, ROPE[0], ROPE[0], ROPE[1])
	for z in range(z0 + 1, z1, 3):
		_face(img, true, v + 0.99, u - 1.0, u + 0.75, z, z, ROPE[1])
		_face(img, false, u + 0.99, v - 1.0, v + 0.75, z, z, ROPE[2])


## Lucky Cat: a white waving cat with a gold coin on a red cushion. paw: 0 up, 1 half-way, 2 down.
func _make_lucky_cat(paw: int) -> Image:
	var img := _footprint_canvas(1, 1, 42)
	_box(img, 0.0, 0.0, 0.0, 6.4, 6.4, 3, Color("#F2545B"), Color("#D13E48"), Color("#A72F38"))
	_face(img, true, 3.19, -3.0, 3.0, 1, 1, Color("#FFD04A"))
	_face(img, false, 3.19, -3.0, 3.0, 1, 1, Color("#E3A21A"))
	_outline(img, Color("#5E1F28"))
	var cat := _empty_like(img)
	var white := Color("#FFFFFF")
	var shade := Color("#DCE1E8")
	var gold := Color("#FFD04A")
	# Body, feet and tail.
	_rect(cat, 11, 21, 20, 32, white)
	_rect(cat, 10, 24, 21, 31, white)
	_rect(cat, 20, 24, 21, 31, shade)
	_rect(cat, 18, 32, 20, 32, shade)
	_rect(cat, 10, 32, 13, 33, white)
	_rect(cat, 18, 32, 21, 33, white)
	# Head and ears.
	_rect(cat, 10, 11, 21, 19, white)
	_rect(cat, 11, 10, 20, 20, white)
	_rect(cat, 21, 12, 21, 18, shade)
	for k in range(3):
		_rect(cat, 10, 9 - k, 13 - k, 9 - k, white)
		_rect(cat, 18 + k, 9 - k, 21, 9 - k, white)
	_rect(cat, 11, 8, 11, 9, Color("#FF7F8E"))
	_rect(cat, 20, 8, 20, 9, Color("#FF7F8E"))
	# The waving paw, on the left as we see it.
	match paw:
		0:
			_rect(cat, 6, 9, 8, 21, white)
			_rect(cat, 7, 21, 10, 23, white)
			_rect(cat, 5, 8, 8, 11, white)
			_rect(cat, 6, 9, 7, 9, Color("#FF9DB5"))
		1:
			_rect(cat, 6, 14, 8, 22, white)
			_rect(cat, 7, 21, 10, 23, white)
			_rect(cat, 5, 12, 8, 15, white)
			_rect(cat, 6, 13, 7, 13, Color("#FF9DB5"))
		2:
			_rect(cat, 6, 19, 8, 22, white)
			_rect(cat, 7, 21, 10, 24, white)
			_rect(cat, 5, 17, 8, 20, white)
			_rect(cat, 6, 18, 7, 18, Color("#FF9DB5"))
	_outline_outside(cat, FUN_LINE)
	# Face: happy shut eyes, nose, blush.
	for x in [12, 17]:
		_put(cat, x, 14, FUN_LINE)
		_rect(cat, x + 1, 13, x + 1, 13, FUN_LINE)
		_put(cat, x + 2, 14, FUN_LINE)
	_rect(cat, 15, 15, 16, 15, Color("#FF7F8E"))
	for m in [[13, 16], [14, 17], [15, 16], [16, 16], [17, 17], [18, 16]]:
		_put(cat, m[0], m[1], FUN_LINE)
	_rect(cat, 10, 16, 11, 17, Color("#FFC2CC"))
	_rect(cat, 20, 16, 21, 17, Color("#FFC2CC"))
	# Collar and bell, and the big coin.
	_rect(cat, 11, 20, 20, 21, Color("#F2545B"))
	_rect(cat, 15, 21, 16, 22, gold)
	_rect(cat, 13, 24, 18, 30, Color("#C98A14"))
	_rect(cat, 14, 23, 17, 31, Color("#C98A14"))
	_rect(cat, 14, 24, 17, 30, gold)
	_put(cat, 14, 24, Color("#FFF1B8"))
	_rect(cat, 15, 26, 16, 28, Color("#C98A14"))
	_blend_over(img, cat)
	return img


## Speaker: a party speaker with a big and a small cone. beat 0 is quiet; 1 and 2 thump, with a
## note coming out on either side.
func _make_speaker(beat: int) -> Image:
	var img := _footprint_canvas(1, 1, 44)
	var case_ := [Color("#8E7BD0"), Color("#6E5AB0"), Color("#524290")]
	_box(img, 0.0, 0.0, 0.0, 5.6, 5.6, 2, Color("#3A3350"), Color("#3A3350"), Color("#2A2540"))
	_box(img, 0.0, 0.0, 2.0, 6.0, 6.0, 23, case_[0], case_[1], case_[2])
	_ridge_box(img, 0.0, 0.0, 25.0, 6.0, Color("#B7A8EA"))
	_outline(img, Color("#241B38"))
	var f := 2.99
	var thump := 1.0 if beat > 0 else 0.0
	for side in [true, false]:
		var rim: Color = Color("#F2C94C") if side else Color("#CF9F2C")
		var dark: Color = Color("#2A2540") if side else Color("#201C33")
		_disc(img, side, f, 0.0, 9.0, 4.6, rim)
		_disc(img, side, f, 0.0, 9.0, 3.7, dark)
		_disc(img, side, f, 0.0, 9.0, 1.5 + thump * 1.2, Color("#FF7FA5") if side else Color("#D9648F"))
		_disc(img, side, f, 0.0, 19.0, 3.0, rim)
		_disc(img, side, f, 0.0, 19.0, 2.0, dark)
	if beat > 0:
		var note := _empty_like(img)
		var x := 25 if beat == 1 else 3
		var y := 6 if beat == 1 else 4
		var col := Color("#FFE066") if beat == 1 else Color("#7FE0F5")
		_rect(note, x + 2, y, x + 2, y + 5, col)
		_rect(note, x, y + 4, x + 2, y + 5, col)
		_rect(note, x + 2, y, x + 4, y + 1, col)
		_outline_outside(note, Color("#241B38"))
		_blend_over(img, note)
	return img


## A light line along the two front edges of a square top face at height z.
func _ridge_box(img: Image, u: float, v: float, z: float, e: float, col: Color) -> void:
	var a := -e * 0.5
	while a <= e * 0.5 - 0.25:
		for pt in [_p(u + a, v + e * 0.5 - 0.05, z), _p(u + e * 0.5 - 0.05, v + a, z)]:
			_put(img, floori(pt.x), floori(pt.y), col)
		a += 0.25


## Signpost: a wooden post with three painted arrow boards.
func _make_signpost() -> Image:
	var img := _footprint_canvas(1, 1, 50)
	# A little mound of earth.
	_ellipse(img, 16.0, 43.0, 7.5, 3.8, Color("#9A6A40"))
	_ellipse(img, 16.0, 42.2, 6.0, 2.6, Color("#B9824F"))
	_box(img, 0.0, 0.0, 0.0, 1.8, 1.8, 36, WOOD_TOP, WOOD_L, WOOD_R)
	_outline(img, FUN_LINE)
	for b in [[true, 1, 27, "#7FD6C8", "#4FB3A5"], [false, 1, 20, "#FFD66B", "#DDA63A"], [true, -1, 13, "#FF9DB5", "#D9648F"]]:
		var board := _empty_like(img)
		_arrow_board(board, b[0], int(b[1]), int(b[2]), Color(b[3]), Color(b[4]))
		_blend_over(img, board)
	return img


## One arrow board across the post's left or right face, from z up, pointing along +a or -a.
func _arrow_board(img: Image, on_left: bool, dir: int, z: int, col: Color, dark: Color) -> void:
	var a := -3.0
	while a <= 3.75:
		var into := maxf(a - 2.0, 0.0) * 1.8  # The tip.
		for h in range(6):
			if absf(float(h) - 2.5) > 2.6 - into:
				continue
			var at := a * float(dir)
			var pt := _p(at, 1.2, float(z + h)) if on_left else _p(1.2, at, float(z + h))
			_put(img, floori(pt.x), floori(pt.y), dark if h == 0 else col)
		a += 0.125
	_outline_outside(img, FUN_LINE)
	# A line of "writing".
	a = -1.75
	while a <= 1.5:
		var pt := _p(a * float(dir), 1.2, float(z + 3)) if on_left else _p(1.2, a * float(dir), float(z + 3))
		_put(img, floori(pt.x), floori(pt.y), Color.WHITE)
		a += 0.25


## Tip Jar on a tree stump. fill: 0 empty to 3 full.
func _make_tip_jar(fill: int) -> Image:
	var img := _footprint_canvas(1, 1, 38)
	# Stump, with rings on top.
	_rect(img, 8, 24, 23, 30, Color("#8A5A36"))
	_ellipse(img, 16.0, 31.0, 8.0, 3.6, Color("#8A5A36"))
	_rect(img, 18, 24, 23, 30, Color("#6E4428"))
	_ellipse(img, 16.0, 24.0, 8.0, 3.8, Color("#E9B57C"))
	_ellipse(img, 16.0, 24.0, 5.6, 2.5, Color("#C98E58"))
	_ellipse(img, 16.0, 24.0, 4.6, 1.9, Color("#E9B57C"))
	_outline(img, FUN_LINE)
	var jar := _empty_like(img)
	_ellipse(jar, 16.0, 22.5, 6.0, 2.5, Color("#CDEBF5"))
	_rect(jar, 10, 11, 21, 22, Color("#CDEBF5"))
	_rect(jar, 11, 9, 20, 11, Color("#CDEBF5"))
	_rect(jar, 20, 11, 21, 22, Color("#A9D5E5"))
	# Coins, heaped from the bottom.
	if fill > 0:
		var top := [0, 20, 17, 13][fill] as int
		for y in range(top, 24):
			for x in range(11, 21):
				if jar.get_pixel(x, y).a > 0.0:
					_put(jar, x, y, Color("#FFD04A"))
		for y in range(top, 24, 3):
			for x in range(11, 21):
				if (x + y) % 4 != 0 and jar.get_pixel(x, y + 1).a > 0.0:
					_put(jar, x, y + 1, Color("#E3A21A"))
		_ellipse(jar, 16.0, float(top), 5.0, 1.7, Color("#FFE58A"))
		_rect(jar, 15, top, 17, top, Color("#E3A21A"))
	_outline_outside(jar, Color("#2F5668"))
	# Rim, a shine and a heart label.
	_rect(jar, 10, 8, 21, 9, Color("#F4FCFF"))
	_rect(jar, 11, 12, 11, 17, Color("#FFFFFF"))
	for r in [[14, 17, 14], [18, 18, 14]]:
		_rect(jar, r[0], r[2], r[0] + 0, r[2], Color("#F2545B"))
	_rect(jar, 13, 15, 14, 16, Color("#F2545B"))
	_rect(jar, 17, 15, 18, 16, Color("#F2545B"))
	_rect(jar, 14, 14, 14, 14, Color("#F2545B"))
	_rect(jar, 17, 14, 18, 14, Color("#F2545B"))
	_rect(jar, 13, 14, 14, 14, Color("#F2545B"))
	_rect(jar, 13, 15, 18, 16, Color("#F2545B"))
	_rect(jar, 14, 17, 17, 17, Color("#F2545B"))
	_rect(jar, 15, 18, 16, 18, Color("#F2545B"))
	if fill == 3:  # Coins poking out over the rim.
		var over := _empty_like(img)
		_rect(over, 12, 5, 15, 8, Color("#FFD04A"))
		_rect(over, 16, 4, 19, 8, Color("#FFD04A"))
		_put(over, 13, 6, Color("#FFF1B8"))
		_put(over, 17, 5, Color("#FFF1B8"))
		_rect(over, 15, 6, 15, 8, Color("#E3A21A"))
		_rect(over, 19, 5, 19, 8, Color("#E3A21A"))
		_outline_outside(over, FUN_LINE)
		_blend_over(img, over)
	_blend_over(img, jar)
	return img


## Campfire (2x2): a ring of stones with a fire in it, and four log seats round it.
func _make_campfire(step: int) -> Image:
	var img := _big_canvas(56)
	# Trodden earth.
	_ellipse(img, 32.0, 40.0, 25.0, 12.5, Color("#C99B66"))
	_ellipse(img, 32.0, 40.0, 23.5, 11.5, Color("#DDB27E"))
	_ellipse(img, 32.0, 40.0, 13.0, 6.6, Color("#C99B66"))
	# The two seats at the back, the fire, the two at the front.
	_log_seat(img, -6.0, 2.0, true)
	_log_seat(img, 2.0, -6.0, false)
	var pit := _empty_like(img)
	for k in range(4):
		var ang := PI + PI * (float(k) + 0.5) / 4.0
		_fire_stone(pit, 32.0 + cos(ang) * 9.0, 40.0 + sin(ang) * 4.0)
	_ellipse(pit, 32.0, 40.5, 7.5, 3.4, Color("#5A3A30"))
	_line(pit, Vector2(26, 41), Vector2(37, 36), Color("#7A4A2E"), 2)
	_line(pit, Vector2(26, 42), Vector2(37, 37), Color("#5A3420"), 2)
	_line(pit, Vector2(37, 41), Vector2(27, 36), Color("#A8703F"), 2)
	_line(pit, Vector2(37, 42), Vector2(27, 37), Color("#7A4A2E"), 2)
	_flame(pit, 32.0, 41.0, 6.6, 21.0, step, Color("#F2602E"))
	_flame(pit, 32.0, 41.0, 5.0, 15.5, step + 1, Color("#FF9A2E"))
	_flame(pit, 32.0, 41.0, 3.3, 10.0, step + 2, Color("#FFD84A"))
	_flame(pit, 32.0, 41.0, 1.8, 5.5, step + 3, Color("#FFF6C8"))
	for at in [Vector2(23, 40), Vector2(41, 40), Vector2(27, 43), Vector2(37, 43), Vector2(32, 44)]:
		_fire_stone(pit, at.x, at.y)
	_outline_outside(pit, FUN_LINE)
	_blend_over(img, pit)
	_log_seat(img, 1.6, 6.2, true)
	_log_seat(img, 6.2, 1.6, false)
	# Sparks.
	var sparks := [[Vector2i(27, 17), Vector2i(37, 21)], [Vector2i(26, 13), Vector2i(38, 17)], [Vector2i(35, 14), Vector2i(28, 22)], [Vector2i(36, 11), Vector2i(27, 19)]]
	for sp in sparks[step % 4]:
		_put(img, sp.x, sp.y, Color("#FFD84A"))
	return img


## One stone of the fire's ring, with its own dark rim.
func _fire_stone(img: Image, x: float, y: float) -> void:
	_ellipse(img, x, y, 3.6, 3.0, FUN_LINE)
	_ellipse(img, x, y, 2.7, 2.1, Color("#A9B0BB"))
	_rect(img, floori(x) - 1, floori(y) - 2, floori(x), floori(y) - 2, Color("#E3E8EE"))
	_rect(img, floori(x) - 1, floori(y) + 1, floori(x) + 1, floori(y) + 1, Color("#7D8594"))


## A tongue of fire h px tall standing on (cx, by), leaning and flickering with the step.
func _flame(img: Image, cx: float, by: float, half: float, h: float, step: int, col: Color) -> void:
	var phase := float(step) * PI * 0.5
	var tall := h + 1.5 * sin(phase)
	for i in range(ceili(tall)):
		var k := float(i) / tall
		var w := half * (sqrt(1.0 - k) * (0.72 + 0.6 * k * (1.0 - k) * 2.0))
		var x := cx + sin(phase + k * 4.0) * 2.2 * k
		_rect(img, floori(x - w), floori(by) - i, floori(x + w) - 1, floori(by) - i, col)


## A short log to sit on, lying along u or v.
func _log_seat(img: Image, u: float, v: float, along_u: bool) -> void:
	var seat := _empty_like(img)
	var ex := 5.0 if along_u else 2.4
	var ey := 2.4 if along_u else 5.0
	_box(seat, u, v, 0.0, ex, ey, 3, Color("#C98E58"), Color("#9C6440"), Color("#7A4A2E"))
	# The sawn end.
	if along_u:
		_face(seat, false, u + ex * 0.5 - 0.01, v - 1.0, v + 0.75, 0, 2, Color("#F0CB96"))
	else:
		_face(seat, true, v + ey * 0.5 - 0.01, u - 1.0, u + 0.75, 0, 2, Color("#F7D9AC"))
	_outline_outside(seat, FUN_LINE)
	_blend_over(img, seat)


## Cardboard Box to sit in: open, flaps folded out, a blanket inside hanging over the near edge.
## front_only: just what's in front of a cat in it.
func _draw_cat_box(img: Image, front_only: bool) -> void:
	var e := 5.6
	var h := 9
	var r := e * 0.5
	if not front_only:
		_flap(img, true, -r, r, float(h), 1.5)
		_flap(img, false, -r, r, float(h), 1.5)
	_box(img, 0.0, 0.0, 0.0, e, e, h, KRAFT[0], KRAFT[1], KRAFT[2], func(u: float, v: float) -> Color:
		if front_only:
			return KRAFT[0] if maxf(u, v) > r - 0.55 else Color(0, 0, 0, 0)
		if maxf(absf(u), absf(v)) > r - 0.55:
			return KRAFT[0]
		if minf(u, v) < -r + 1.6:  # The far walls, in shade.
			return Color("#9A6638") if u < v else Color("#83542C")
		return Color("#FFFFFF") if posmod(floori(u * 1.5 + 20.0), 3) == 0 or posmod(floori(v * 1.5 + 20.0), 3) == 0 else Color("#8CC4F2")
	)
	# A paw print on the left wall.
	_disc(img, true, r - 0.01, -0.4, 3.2, 1.4, Color("#8A5A36"))
	for t in [[-1.3, 5.0], [-0.4, 6.0], [0.5, 5.0]]:
		_disc(img, true, r - 0.01, t[0], t[1], 0.6, Color("#8A5A36"))
	_flap(img, true, r, r, float(h), -3.0)
	# The blanket over the right wall.
	for z in range(3, h + 1):
		_face(img, false, r + 0.1, -1.6, 1.4, z, z, Color("#6FA9DC") if z > 4 else Color("#FFFFFF"))
	for a in [-1.0, 0.5]:
		_face(img, false, r + 0.1, a, a + 0.25, 3, h, Color("#DCEBF7"))


## A flap folded out from the box's edge at `at` (v = at when on_left, u = at otherwise), its far
## edge `rise` px higher.
func _flap(img: Image, on_left: bool, at: float, half: float, z: float, rise: float) -> void:
	var out := 1.0 if at > 0.0 else -1.0
	var k := 0.0
	while k <= 1.0:
		var a := -half + 0.2
		while a <= half - 0.3:
			var b := at + out * 1.2 * k
			var pt := _p(a, b, z + rise * k) if on_left else _p(b, a, z + rise * k)
			_put(img, floori(pt.x), floori(pt.y), KRAFT[0].lightened(0.2))
			a += 0.125
		k += 0.1


func _make_cat_box() -> Image:
	var img := _footprint_canvas(1, 1, 30)
	_draw_cat_box(img, false)
	_outline(img, FUN_LINE)
	return img


func _make_cat_box_front() -> Image:
	var part := _footprint_canvas(1, 1, 30)
	_draw_cat_box(part, true)
	return _cut_front(_make_cat_box(), part)


## Yarn Ball. roll: how far it has been batted along (0..3).
func _make_yarn(roll: int) -> Image:
	var img := _footprint_canvas(1, 1, 30)
	var c := Vector2(15.0 + float(roll) * 1.7, 18.0 + float(roll) * 0.4)
	# The loose end trailing on the grass.
	var thread := [Vector2(c.x, c.y + 5.0), Vector2(9, 25), Vector2(5, 23), Vector2(3, 25), Vector2(5, 27), Vector2(9, 27)]
	for i in range(thread.size() - 1):
		_line(img, thread[i] + Vector2(0, 1), thread[i + 1] + Vector2(0, 1), Color("#8E3560"))
	for i in range(thread.size() - 1):
		_line(img, thread[i], thread[i + 1], Color("#FF9DBE"))
	var ball := _empty_like(img)
	var r := 6.6
	var spin := float(roll) * 0.8
	for y in range(ball.get_height()):
		for x in range(ball.get_width()):
			var d := Vector2(float(x) + 0.5, float(y) + 0.5) - c
			if d.length() > r:
				continue
			var q := d.rotated(-spin)
			# Two bands of strands wound across each other.
			var strand := posmod(floori((q.x + q.y * 0.5 + q.y * q.y * 0.05) * 0.7 + 20.0), 2) if q.y < q.x else posmod(floori((q.y - q.x * 0.4 + q.x * q.x * 0.05) * 0.7 + 20.0), 2)
			var col := Color("#FF7FA5") if strand == 0 else Color("#E85C8A")
			var shade := d.dot(Vector2(0.6, 0.8)) / r
			if shade > 0.5:
				col = Color("#C4456F")
			elif shade < -0.55:
				col = Color("#FFB3CB")
			_put(ball, x, y, col)
	_outline_outside(ball, Color("#5E1F3C"))
	_blend_over(img, ball)
	return img


const HAMMOCK_Z := 8.0  # The height of its lowest point.


## Hammock (2x1): striped cloth slung between two posts. sway -1..1 swings it to either side.
func _draw_hammock(img: Image, sway: int, front_only: bool) -> void:
	var dv := float(sway) * 0.9
	if not front_only:
		_box(img, -6.6, 0.0, 0.0, 1.6, 1.6, 23, WOOD_TOP, WOOD_L, WOOD_R)
	var cloth := _empty_like(img)
	var u := -5.6
	while u <= 5.6:
		var k := u / 5.6
		var z := HAMMOCK_Z + 10.0 * k * k
		var half := 2.7 * (1.0 - 0.75 * k * k)
		var stripe := posmod(floori((u + 8.0) / 1.4), 2) == 0
		var v := -half
		while v <= half:
			var up := 3.0 * pow(v / half, 2.0) * (1.0 - k * k)  # The edges curl up.
			if not front_only or v > half * 0.55:
				var pt := _p(u, v + dv * (1.0 - k * k), z + up)
				var col: Color = Color("#FF8A6B") if stripe else Color("#FFF4E0")
				if v < -half * 0.35:
					col = col.darkened(0.16)
				_put(cloth, floori(pt.x), floori(pt.y), col)
				if v > half - 0.2:  # The near edge has some depth to it.
					_put(cloth, floori(pt.x), floori(pt.y) + 1, col.darkened(0.12))
					_put(cloth, floori(pt.x), floori(pt.y) + 2, col.darkened(0.22))
			v += 0.125
		u += 0.125
	if not front_only:
		_outline_outside(cloth, FUN_LINE)
	_blend_over(img, cloth)
	if front_only:
		return
	for side in [-1.0, 1.0]:
		_line(img, _p(side * 5.5, 0.0, HAMMOCK_Z + 10.0), _p(side * 6.6, 0.0, 20.0), ROPE[0], 2)
	_box(img, 6.6, 0.0, 0.0, 1.6, 1.6, 23, WOOD_TOP, WOOD_L, WOOD_R)


func _make_hammock(sway: int) -> Image:
	var img := _footprint_canvas(2, 1, 48)
	_draw_hammock(img, sway, false)
	_outline_outside(img, FUN_LINE)
	return img


func _make_hammock_front(sway: int) -> Image:
	var part := _footprint_canvas(2, 1, 48)
	_draw_hammock(part, sway, true)
	return _cut_front(_make_hammock(sway), part)


const SWING_TOP := 34.0
const SWING_ROPE := 26.0


## Swing (2x1): a plank on two ropes under a beam, with a pair of legs at each end. Frames swing
## it from the back (0) to the front (4); MergeCustomers.swing_offset() moves the cat with it.
func _draw_swing(img: Image, step: int, front_only: bool) -> void:
	var red := [Color("#FF8A8F"), Color("#F2545B"), Color("#C83A44")]
	if not front_only:
		_swing_legs(img, -6.4, red)
		var angle := deg_to_rad(float(step - 2) * 13.0)
		var dv := sin(angle) * SWING_ROPE / 2.2
		var z := SWING_TOP - cos(angle) * SWING_ROPE
		_box(img, 0.0, 0.0, SWING_TOP, 14.0, 1.5, 2, red[0], red[1], red[2])
		_line(img, _p(-3.2, 0.0, SWING_TOP), _p(-3.2, dv, z), Color("#8A6A3A"))
		_line(img, _p(3.2, 0.0, SWING_TOP), _p(3.2, dv, z), Color("#8A6A3A"))
		var plank := _empty_like(img)
		_box(plank, 0.0, dv, z - 2.0, 7.4, 2.6, 2, WOOD_TOP, WOOD_L, WOOD_R)
		_outline_outside(plank, FUN_LINE)
		_blend_over(img, plank)
	_swing_legs(img, 6.4, red)


func _swing_legs(img: Image, u: float, cols: Array) -> void:
	var legs := _empty_like(img)
	for v in [-3.0, 3.0]:
		_line(legs, _p(u, v, 0.0), _p(u, 0.0, SWING_TOP), cols[1] if v > 0.0 else cols[2], 2)
	_line(legs, _p(u, -1.6, 15.0), _p(u, 1.6, 15.0), cols[2], 1)
	_outline_outside(legs, FUN_LINE)
	_blend_over(img, legs)


func _make_swing(step: int) -> Image:
	var img := _footprint_canvas(2, 1, 56)
	_draw_swing(img, step, false)
	var line := _empty_like(img)
	_blend_over(line, img)
	return line


func _make_swing_front() -> Image:
	var part := _footprint_canvas(2, 1, 56)
	_draw_swing(part, 2, true)
	return part


## Picnic Blanket (2x2): red gingham with a basket, sandwiches and a slice of watermelon.
func _make_picnic() -> Image:
	var img := _big_canvas(48)
	_box(img, 0.0, 0.0, 0.0, 14.6, 14.6, 1, CLOTH, Color("#D13E48"), Color("#A72F38"), func(u: float, v: float) -> Color:
		if maxf(absf(u), absf(v)) > 6.8:
			return Color("#FFFFFF")
		var a := posmod(floori((u + 8.0) / 1.7), 2)
		var b := posmod(floori((v + 8.0) / 1.7), 2)
		return [Color("#FFF8F0"), Color("#FF9A9A"), Color("#EE5A60")][a + b]
	)
	_outline(img, Color("#7A2430"))
	# The basket at the back, with a cloth and a bottle in it.
	var basket := _empty_like(img)
	_box(basket, -4.0, -4.0, 1.0, 5.0, 4.0, 6, Color("#8A5A36"), Color("#D9A066"), Color("#B7814E"))
	for z in [2, 4]:
		_face(basket, true, -2.01, -6.25, -1.75, z, z, Color("#B7814E"))
		_face(basket, false, -1.51, -6.0, -2.25, z, z, Color("#956238"))
	_box(basket, -4.0, -4.0, 7.0, 4.2, 3.2, 1, Color("#FFF4E8"), Color("#FFF4E8"), Color("#E6D9C6"))
	# Its handle, arching over from side to side.
	for i in range(25):
		var ang := PI * float(i) / 24.0
		var at := _p(-4.0 + cos(ang) * 2.3, -4.0, 7.0 + sin(ang) * 8.0)
		_rect(basket, floori(at.x), floori(at.y), floori(at.x) + 1, floori(at.y), Color("#B7814E"))
	_outline_outside(basket, FUN_LINE)
	_blend_over(img, basket)
	# A plate of sandwiches in the middle and a watermelon slice in front.
	var plate := _empty_like(img)
	var mid := _p(1.0, 1.0, 1.0)
	_ellipse(plate, mid.x, mid.y, 6.0, 3.0, Color("#FFFFFF"))
	_outline_outside(plate, Color("#8C99A8"))
	for o in [-3, 1]:
		var x: int = floori(mid.x) + o
		var y := floori(mid.y)
		_rect(plate, x, y - 4, x + 2, y, Color("#F2C98A"))
		_rect(plate, x, y - 3, x + 2, y - 3, Color("#8CD14A"))
		_rect(plate, x, y - 2, x + 2, y - 2, Color("#F2545B"))
		_put(plate, x, y - 4, Color("#FFE6BC"))
	_blend_over(img, plate)
	var melon := _empty_like(img)
	var m := _p(5.0, 5.0, 1.0)
	for i in range(5):
		_rect(melon, floori(m.x) - i, floori(m.y) - 5 + i, floori(m.x) + i, floori(m.y) - 5 + i, Color("#F2545B"))
	_rect(melon, floori(m.x) - 5, floori(m.y), floori(m.x) + 5, floori(m.y), Color("#F2FBD8"))
	_rect(melon, floori(m.x) - 5, floori(m.y) + 1, floori(m.x) + 5, floori(m.y) + 1, Color("#4FA342"))
	_outline_outside(melon, FUN_LINE)
	for s in [Vector2i(-1, -2), Vector2i(1, -2), Vector2i(-2, -1), Vector2i(2, -1)]:
		_put(melon, floori(m.x) + s.x, floori(m.y) + s.y, FUN_LINE)
	_blend_over(img, melon)
	return img


## Snowman: two balls of snow, a carrot nose, a red scarf and a top hat.
func _make_snowman() -> Image:
	var img := _footprint_canvas(1, 1, 48)
	# A patch of snow on the grass.
	_ellipse(img, 16.0, 41.0, 12.0, 4.6, Color("#C9DCEC"))
	_ellipse(img, 16.0, 40.3, 11.5, 4.0, Color("#F2F8FD"))
	# Stick arms, behind the body.
	for s in [-1, 1]:
		var from := Vector2(16 + s * 6, 28)
		_line(img, from, from + Vector2(s * 7, -6), Color("#6E4428"), 1)
		_line(img, from + Vector2(s * 4, -3), from + Vector2(s * 4, -7), Color("#6E4428"), 1)
	var snow := _empty_like(img)
	for ball in [[16.0, 32.5, 9.0], [16.0, 20.0, 6.8]]:
		var c := Vector2(ball[0], ball[1])
		var r: float = ball[2]
		for y in range(snow.get_height()):
			for x in range(snow.get_width()):
				var d := (Vector2(float(x) + 0.5, float(y) + 0.5) - c) / r
				if d.length() > 1.0:
					continue
				var shade := d.dot(Vector2(0.65, 0.75))
				_put(snow, x, y, Color("#B9D0E4") if shade > 0.68 else (Color("#DCE9F4") if shade > 0.35 else Color.WHITE))
	_outline_outside(snow, Color("#4A6580"))
	_blend_over(img, snow)
	# Hat.
	var hat := _empty_like(img)
	_rect(hat, 8, 14, 23, 15, Color("#3A4058"))
	_rect(hat, 11, 6, 20, 13, Color("#3A4058"))
	_rect(hat, 12, 6, 13, 10, Color("#5A6280"))
	_rect(hat, 11, 11, 20, 12, Color("#F2545B"))
	_outline_outside(hat, Color("#1E2233"))
	_blend_over(img, hat)
	# Face, scarf and buttons.
	_rect(img, 13, 18, 13, 19, Color("#1E2233"))
	_rect(img, 18, 18, 18, 19, Color("#1E2233"))
	_rect(img, 15, 20, 19, 21, Color("#FF9A2E"))
	_rect(img, 20, 21, 21, 21, Color("#E07A1A"))
	for x in [13, 15, 17]:
		_put(img, x, 23, Color("#1E2233"))
	var scarf := _empty_like(img)
	_rect(scarf, 10, 25, 21, 27, Color("#F2545B"))
	_rect(scarf, 10, 27, 21, 27, Color("#C83A44"))
	_rect(scarf, 18, 27, 20, 33, Color("#F2545B"))
	_rect(scarf, 18, 31, 20, 31, Color("#FFF4E8"))
	_outline_outside(scarf, Color("#6E1F28"))
	_blend_over(img, scarf)
	_rect(img, 14, 31, 15, 32, Color("#1E2233"))
	_rect(img, 14, 35, 15, 36, Color("#1E2233"))
	return img


const LIGHT_COLORS := [Color("#FF5A5F"), Color("#FFD84A"), Color("#5CD67A"), Color("#5AB8FF"), Color("#FF8DE0")]


## Fairy Lights: 4x4 pieces like the fence's, twice (the second set has the other bulbs lit).
func _make_fairy_lights() -> Image:
	var sheet := Image.create(ITEM_W * 4, ITEM_H * 8, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for blink in range(2):
		for mask in range(16):
			var img := _small_canvas()
			_draw_lights_piece(img, mask, blink)
			sheet.blit_rect(img, Rect2i(0, 0, ITEM_W, ITEM_H), Vector2i((mask % 4) * ITEM_W, (mask / 4 + blink * 4) * ITEM_H))
	return sheet


## A pole in the middle of the tile with a string of bulbs out to each connected side, sagging to
## where the next pole's string takes over. A lone pole has its strings pegged to the grass.
func _draw_lights_piece(img: Image, mask: int, blink: int) -> void:
	const TOP := 24.0
	var dirs := [[MASK_N, Vector2(0, -1)], [MASK_W, Vector2(-1, 0)], [MASK_E, Vector2(1, 0)], [MASK_S, Vector2(0, 1)]]
	for i in range(4):
		if i == 2:
			var pole := _empty_like(img)
			_box(pole, 0.0, 0.0, 0.0, 3.0, 3.0, 2, DOJO_STONE[0], DOJO_STONE[1], DOJO_STONE[2])
			_box(pole, 0.0, 0.0, 2.0, 1.2, 1.2, int(TOP) - 2, WOOD_TOP, WOOD_L, WOOD_R)
			_outline_outside(pole, FUN_LINE)
			_blend_over(img, pole)
		if mask == 0:
			if i < 2:
				_light_string(img, Vector2(1, -1) if i == 0 else Vector2(-1, 1), 3.0, TOP, 1.0, 5.0, i, blink)
		elif mask & int(dirs[i][0]):
			_light_string(img, dirs[i][1], 4.0, TOP, 15.0, 0.0, i, blink)
	# A star on top.
	var star := _empty_like(img)
	var t := _p(0.0, 0.0, TOP + 3.0)
	var sx := floori(t.x)
	var sy := floori(t.y)
	_rect(star, sx, sy - 3, sx, sy + 1, Color("#FFE066"))
	_rect(star, sx - 2, sy - 1, sx + 2, sy - 1, Color("#FFE066"))
	_rect(star, sx - 1, sy - 2, sx + 1, sy, Color("#FFE066") if blink == 0 else Color("#FFFBE0"))
	_outline_outside(star, Color("#8A5A10"))
	_blend_over(img, star)


func _light_string(img: Image, dir: Vector2, reach: float, z0: float, z1: float, sag: float, index: int, blink: int) -> void:
	var at := func(k: float) -> Vector2:
		# Joined strings level out half-way between two poles.
		var z := lerpf(z0, z1, 1.0 - (1.0 - k) * (1.0 - k)) if sag == 0.0 else lerpf(z0, z1, k) - sag * sin(k * PI)
		return _p(dir.x * reach * k, dir.y * reach * k, z)
	var k := 0.0
	while k <= 1.0:
		var pt: Vector2 = at.call(k)
		_put(img, floori(pt.x), floori(pt.y), Color("#3F5A46"))
		k += 0.04
	var spots := [0.3, 0.62, 0.94] if sag > 0.0 else [0.42, 0.86]
	for b in range(spots.size()):
		var pt: Vector2 = at.call(spots[b])
		var x := floori(pt.x)
		var y := floori(pt.y)
		var lit := (b + blink) % 2 == 0
		var col: Color = LIGHT_COLORS[(index * 2 + b) % LIGHT_COLORS.size()]
		if lit:  # A glow round a lit bulb.
			for o in [Vector2i(-1, 1), Vector2i(2, 1), Vector2i(-1, 2), Vector2i(2, 2), Vector2i(-1, 3), Vector2i(2, 3), Vector2i(0, 4), Vector2i(1, 4)]:
				if x + o.x >= 0 and x + o.x < ITEM_W and y + o.y < ITEM_H and img.get_pixel(x + o.x, y + o.y).a < 0.1:
					_put(img, x + o.x, y + o.y, Color(col, 0.45))
		var glass := col if lit else col.darkened(0.42)
		_rect(img, x, y, x + 1, y, Color("#2F4436"))
		_rect(img, x, y + 1, x + 1, y + 3, glass)
		if lit:
			_put(img, x, y + 1, Color.WHITE)


# cat_fun.png: cat poses for the cat furniture, laid out like cat_play.png. Columns: 0 peeking over
# the box's edge, 1 ducked down (ears only), 2 peeking with happy eyes, 3 spare (sitting); 4-7
# dancing; 8 and 9 scratching a post; 10 and 11 asleep on its back (breathing); 12 and 13 on the
# swing (leaning back, leaning forward).
# cat_fun_props.png: a marshmallow on a stick (white, toasted, half eaten), like cat_props.png.

func _make_cat_fun() -> Image:
	var sheet := Image.create(CAT_W * CAT_COLUMNS, CAT_H * CATS.size(), false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for row in range(CATS.size()):
		for col in range(CAT_COLUMNS):
			var img := Image.create(CAT_W, CAT_H, false, Image.FORMAT_RGBA8)
			img.fill(Color(0, 0, 0, 0))
			_cat_fun(img, _cat_palette(CATS[row]), col)
			if col >= 3 and col <= 9:
				img = _cat_finish(img)
			else:
				_outline_outside(img, Color("#2A1F1A"))  # No shadow: these aren't on the ground.
			sheet.blit_rect(img, Rect2i(0, 0, CAT_W, CAT_H), Vector2i(col * CAT_W, row * CAT_H))
	return sheet


func _cat_fun(img: Image, p: Dictionary, col: int) -> void:
	var fur: Color = p["fur"]
	var dark: Color = p["dark"]
	var pad: Color = Color(p["belly"]).lightened(0.25)
	match col:
		0, 2:
			_rect(img, 9, 12, 14, 14, fur)
			_cat_head(img, p, 9, 7, "open" if col == 0 else "smile")
		1:
			_rect(img, 9, 13, 14, 14, fur)
			_cat_head(img, p, 9, 10, "open")
		4, 5, 6, 7:
			_cat_dance(img, p, col - 4)
		8, 9:
			# Up against the post, front paws raking it in turn.
			for pt in [Vector2i(7, 15), Vector2i(6, 15), Vector2i(5, 14), Vector2i(4, 13), Vector2i(4, 12)]:
				_put(img, pt.x, pt.y, fur)
			_rect(img, 9, 8, 14, 14, fur)
			_rect(img, 8, 11, 14, 15, fur)
			_rect(img, 8, 16, 10, 16, dark)
			_rect(img, 12, 15, 14, 16, fur)
			_cat_marks(img, p, 8, 11)
			_cat_head(img, p, 10, 3, "open" if col == 8 else "shut")
			var a := 8 if col == 8 else 11
			var b := 11 if col == 8 else 8
			_rect(img, 15, a, 18, a, dark)
			_put(img, 18, a, pad)
			_rect(img, 15, b, 19, b + 1, fur)
			_rect(img, 19, b, 19, b + 1, pad)
		10, 11:
			var up := col - 10
			_rect(img, 5, 12, 16, 15, fur)
			_rect(img, 7, 11 - up, 14, 12, p["belly"])
			for x in [7, 9, 12, 14]:  # Paws curled on its tummy.
				_rect(img, x, 10 - up, x, 11 - up, fur)
				_put(img, x, 9 - up, pad)
			for pt in [Vector2i(4, 13), Vector2i(3, 12), Vector2i(2, 11), Vector2i(2, 10)]:
				_put(img, pt.x, pt.y, fur)
			_put(img, 2, 10, p["mark"] if p["style"] != "plain" else fur)
			_cat_marks(img, p, 7, 13)
			_cat_head(img, p, 15, 8, "shut")
		12, 13:
			_cat_sit_body(img, p, 1 if col == 12 else 2, false, false)
			_cat_head(img, p, 11 if col == 12 else 13, 4 if col == 12 else 5, "smile" if col == 12 else "open")
		_:
			_cat_sit_body(img, p, 0, false, false)
			_cat_head(img, p, 12, 4, "open")


## Dancing on the hind legs: both paws up, a step right, a hop, a step left.
func _cat_dance(img: Image, p: Dictionary, step: int) -> void:
	var fur: Color = p["fur"]
	var dark: Color = p["dark"]
	var pad: Color = Color(p["belly"]).lightened(0.25)
	var lean: int = [0, 1, 0, -1][step]
	var up := 2 if step == 2 else 0
	# Tail swishing the other way.
	var tx := 7 - lean
	_rect(img, tx, 13 - up, 8, 13 - up, fur)
	_rect(img, tx - 1, 10 - up, tx - 1, 13 - up, fur)
	_put(img, tx - 1, 9 - up, p["mark"] if p["style"] != "plain" else fur)
	_rect(img, 9, 9 - up, 14, 14 - up, fur)
	_rect(img, 11, 10 - up, 13, 13 - up, p["belly"])
	# Hind legs.
	_rect(img, 9 - (1 if step == 3 else 0), 15 - up, 10, 16 - up, dark if step == 3 else fur)
	_rect(img, 13, 15 - up, 14 + (1 if step == 1 else 0), 16 - up, fur)
	# Front legs, in the air.
	var l := 6 if step != 1 else 10
	var r := 6 if step != 3 else 10
	_rect(img, 7, l - up, 8, l + 3 - up, fur)
	_rect(img, 8, l + 3 - up, 9, l + 4 - up, fur)
	_rect(img, 7, l - up, 8, l - up, pad)
	_rect(img, 16, r - up, 17, r + 3 - up, fur)
	_rect(img, 14, r + 3 - up, 16, r + 4 - up, fur)
	_rect(img, 16, r - up, 17, r - up, pad)
	_cat_head(img, p, 9 + lean, 3 - up, "smile" if step % 2 == 0 else "open")


func _make_cat_fun_props() -> Image:
	var sheet := Image.create(CAT_W * 3, CAT_H, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for col in range(3):
		var img := Image.create(CAT_W, CAT_H, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		var puff := Color("#FFFFFF") if col == 0 else Color("#F0C078")
		_rect(img, 20, 5, 22, 7, puff)
		_put(img, 22, 7, puff.darkened(0.2))
		_put(img, 20, 5, puff.lightened(0.4))
		if col == 2:
			_rect(img, 20, 5, 20, 7, Color(0, 0, 0, 0))
			_rect(img, 21, 5, 21, 7, Color("#FFFFFF"))
		_outline_outside(img, Color("#2A1F1A"))
		_line(img, Vector2(17, 13), Vector2(20, 9), Color("#8A5A36"))
		sheet.blit_rect(img, Rect2i(0, 0, CAT_W, CAT_H), Vector2i(col * CAT_W, 0))
	return sheet
