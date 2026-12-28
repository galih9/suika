extends SceneTree

## Generates the decorations made for each land look of the Merge island (three per look), and the
## Pier, Boat Shop and Lifebuoy Ring Center that go with water. Also the Forest, the Pine Tree and the Apple Orchard.
## Run from the project folder:
##   godot --headless --path . --script res://tools/generate_land_decor.gd
## Output goes to res://assets/merge/. Files that already exist are left alone, so they can be
## touched up by hand; to draw some again: ... -- --only=decor_igloo.png,decor_cactus.png
##
## Same canvases as tools/generate_merge_assets.gd: 16 px wide per tile of the footprint's two sides
## together, with the footprint's front corner on the bottom edge. Positions are in iso units: one
## tile is 8 units along u (down-right, +x cell) and v (down-left, +y cell); z is height in px.
## Every part is drawn on a layer of its own, outlined, then laid over the ones behind it.

const DIR := "res://assets/merge/"

const WOOD := [Color("#C98E58"), Color("#A66F40"), Color("#7F5230")]  # Top, left, right.
const BARK := [Color("#B5784A"), Color("#875032"), Color("#5C3322")]  # Lit side, middle, dark side.
const WOOD_LINE := Color("#40261A")
const CYAN := Color("#7DF0FF")

var _only: PackedStringArray = []
var _c := Vector2.ZERO  # Footprint centre of the canvas being drawn.


func _init() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):
			_only = arg.substr(7).split(",", false)
	_save(_make_maple, "decor_maple.png")
	_save(_make_pumpkins, "decor_pumpkins.png")
	_save(_make_scarecrow, "decor_scarecrow.png")
	_save(_make_igloo, "decor_igloo.png")
	_save(_make_snowy_pine, "decor_snowy_pine.png")
	_save(_make_ice_cat, "decor_ice_cat.png")
	_save(_make_beach, "decor_beach.png")
	_save(_make_palm, "decor_palm.png")
	_save(_make_sandcastle, "decor_sandcastle.png")
	_save(_make_pyramid, "decor_pyramid.png")
	_save(_make_cactus, "decor_cactus.png")
	_save(_make_pots, "decor_pots.png")
	_save(_make_torii, "decor_torii.png")
	_save(_make_bonsai, "decor_bonsai.png")
	_save(_make_lanterns, "decor_lanterns.png")
	_save(_make_flower_arch, "decor_flower_arch.png")
	_save(_make_heart, "decor_heart.png")
	_save(_make_tulips, "decor_tulips.png")
	_save(_make_crypt, "decor_crypt.png")
	_save(_make_tombstone, "decor_tombstone.png")
	_save(_make_dead_tree, "decor_dead_tree.png")
	_save(_make_portal, "decor_portal.png")
	_save(_make_obelisk, "decor_obelisk.png")
	_save(_make_columns, "decor_columns.png")
	_save(_make_pier, "pier.png")
	_save(_make_boat_shop, "boat_shop.png")
	_save(_make_banana_boat, "banana_boat.png")
	_save(_make_ring_center, "ring_center.png")
	_save(_make_life_rings, "life_rings.png")
	_save(_make_forest, "forest.png")
	_save(_make_pine, "pine.png")
	_save(_make_orchard, "orchard.png")
	print("Land decorations written to ", DIR)
	quit()


func _save(draw: Callable, file_name: String) -> void:
	if _only.has(file_name) or (_only.is_empty() and not FileAccess.file_exists(DIR + file_name)):
		var img: Image = draw.call()
		var err := img.save_png(ProjectSettings.globalize_path(DIR + file_name))
		if err != OK:
			push_error("Could not save %s (%d)" % [file_name, err])


# --- Helpers -----------------------------------------------------------------------------------

## A canvas h px tall for a footprint of tw by th tiles.
func _canvas(tw: int, th: int, h: int) -> Image:
	var w := 16 * (tw + th)
	_c = Vector2(float(w) * 0.5, float(h) - float(w) * 0.25)
	return Image.create(w, h, false, Image.FORMAT_RGBA8)


static func _layer(img: Image) -> Image:
	return Image.create(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)


## Outlines a finished layer and lays it over the picture.
static func _add(img: Image, layer: Image, line: Color) -> void:
	_outline(layer, line)
	img.blend_rect(layer, Rect2i(Vector2i.ZERO, layer.get_size()), Vector2i.ZERO)


## Draws a line round the outside of everything on the layer.
static func _outline(img: Image, col: Color) -> void:
	var src := img.duplicate() as Image
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			if src.get_pixel(x, y).a > 0.5:
				continue
			for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var n := Vector2i(x, y) + (o as Vector2i)
				if Rect2i(Vector2i.ZERO, img.get_size()).has_point(n) and src.get_pixel(n.x, n.y).a > 0.5:
					img.set_pixel(x, y, col)
					break


static func _put(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)


static func _rect(img: Image, x0: int, y0: int, x1: int, y1: int, c: Color) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			_put(img, x, y, c)


static func _stamp(img: Image, pattern: Array, x0: int, y0: int, colors: Dictionary) -> void:
	for y in range(pattern.size()):
		var row := String(pattern[y])
		for x in range(row.length()):
			if colors.has(row[x]):
				_put(img, x0 + x, y0 + y, Color(colors[row[x]]))


static func _line(img: Image, a: Vector2, b: Vector2, col: Color, thick := 1) -> void:
	var n := maxi(ceili(maxf(absf(b.x - a.x), absf(b.y - a.y))), 1)
	for i in range(n + 1):
		var q := a.lerp(b, float(i) / float(n))
		_rect(img, floori(q.x), floori(q.y), floori(q.x) + thick - 1, floori(q.y), col)


static func _ellipse(img: Image, cx: float, cy: float, rx: float, ry: float, col: Color) -> void:
	for y in range(floori(cy - ry) - 1, ceili(cy + ry) + 1):
		for x in range(floori(cx - rx) - 1, ceili(cx + rx) + 1):
			if Vector2((float(x) + 0.5 - cx) / rx, (float(y) + 0.5 - cy) / ry).length() <= 1.0:
				_put(img, x, y, col)


## A rounded shape lit from the top left. pal: light, main, dark.
static func _ball(img: Image, cx: float, cy: float, rx: float, ry: float, pal: Array) -> void:
	for y in range(floori(cy - ry) - 1, ceili(cy + ry) + 1):
		for x in range(floori(cx - rx) - 1, ceili(cx + rx) + 1):
			var d := Vector2((float(x) + 0.5 - cx) / rx, (float(y) + 0.5 - cy) / ry)
			if d.length() > 1.0:
				continue
			var shade := d.dot(Vector2(0.65, 0.75))
			_put(img, x, y, pal[0] if shade < -0.42 else (pal[2] if shade > 0.38 else pal[1]))


## A clump of leaves lit from the top left, with scalloped shades and a dark rim that keeps it apart
## from the clumps behind it. pal: highlight, light, main, dark, deep.
static func _clump(img: Image, cx: float, cy: float, rx: float, ry: float, pal: Array) -> void:
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var px := float(x) + 0.5 - cx
			var py := float(y) + 0.5 - cy
			if Vector2(px / (rx + 1.0), py / (ry + 1.0)).length() > 0.97:
				continue
			if Vector2(px / rx, py / ry).length() > 0.97:
				if img.get_pixel(x, y).a > 0.5:
					img.set_pixel(x, y, pal[4])
				continue
			var t := (fposmod(px + 1.5, 4.0) - 2.0) / 2.0
			var shade := 0.4 * px / rx + 0.85 * py / ry + 0.26 * (t * t - 0.5)
			var k := 4
			for step in [[-0.68, 0], [-0.28, 1], [0.22, 2], [0.62, 3]]:
				if shade < step[0]:
					k = step[1]
					break
			img.set_pixel(x, y, pal[k])


## Screen position of iso point (u, v) at height z.
func _p(u: float, v: float, z: float = 0.0) -> Vector2:
	return _c + Vector2(2.0 * u - 2.0 * v, u + v - z)


## A box standing on ground point (u, v) at height z, ex by ey units across, h px tall. pal: top,
## left, right. top_fn(u, v) may recolour the top.
func _box(img: Image, u: float, v: float, z: float, ex: float, ey: float, h: int, pal: Array, top_fn := Callable()) -> void:
	var c := _p(u, v, z)
	for x in range(img.get_width()):
		var ymin := 1 << 20
		var ymax := -(1 << 20)
		for y in range(-8, img.get_height() + h + 8):
			var q := Vector2(float(x) + 0.5, float(y) + 0.5) - c
			if absf((q.x * 0.5 + q.y) * 0.5) <= ex * 0.5 and absf((q.y - q.x * 0.5) * 0.5) <= ey * 0.5:
				ymin = mini(ymin, y)
				ymax = maxi(ymax, y)
		if ymax < ymin:
			continue
		var qb := Vector2(float(x) + 0.5, float(ymax) + 0.5) - c
		var on_right := ex * 0.5 - (qb.x * 0.5 + qb.y) * 0.5 < ey * 0.5 - (qb.y - qb.x * 0.5) * 0.5
		for y in range(ymax - h + 1, ymax + 1):
			_put(img, x, y, pal[2] if on_right else pal[1])
		for y in range(ymin, ymax + 1):
			var col: Color = pal[0]
			if top_fn.is_valid():
				var q := Vector2(float(x) + 0.5, float(y) + 0.5) - c
				col = top_fn.call((q.x * 0.5 + q.y) * 0.5 + u, (q.y - q.x * 0.5) * 0.5 + v)
			_put(img, x, y - h, col)


## Paints a patch on a box's left face (v = fixed) or right face (u = fixed).
func _face(img: Image, on_left: bool, fixed: float, a0: float, a1: float, z0: int, z1: int, col: Color) -> void:
	var a := a0
	while a <= a1:
		for z in range(z0, z1 + 1):
			var pt := _p(a, fixed, float(z)) if on_left else _p(fixed, a, float(z))
			_put(img, floori(pt.x), floori(pt.y), col)
		a += 0.25


## A slab standing across u from v0 (back) to v1 (front), centred on `u`: an upright shape seen on
## its left face. height(a) is how tall it is `a` units from its middle, -1 for nothing. pal: top,
## front, side.
func _slab(img: Image, u: float, v0: float, v1: float, half: float, z: float, height: Callable, pal: Array) -> void:
	var v := v0
	while v <= v1 + 0.001:
		var front := v > v1 - 0.25
		var a := -half
		while a <= half + 0.001:
			var h: int = height.call(a)
			var next: int = height.call(a + 0.5) if a + 0.5 <= half else -1
			var col: Color = pal[1] if front else (pal[2] if next < h - 1 else pal[0])
			for k in range(h):
				var pt := _p(u + a, v, z + float(k))
				_put(img, floori(pt.x), floori(pt.y), col)
			a += 0.25
		v += 0.25


## An upright trunk in two tones from row y0 down to y1, `half` px to each side, flaring by `flare`
## into roots at the ground, where its foot is rounded.
static func _trunk(img: Image, cx: float, y0: int, y1: int, half: float, flare: float, light: Color, dark: Color) -> void:
	for y in range(y0, y1 + 1):
		var k := float(y - y0) / float(y1 - y0)
		var w := half * minf(0.6 + k, 1.0) + flare * pow(k, 5.0)
		for x in range(floori(cx - w), ceili(cx + w)):
			var d := (float(x) + 0.5 - cx) / w
			if float(y) > float(y1) - 3.0 * d * d:
				continue
			_put(img, x, y, light if d < 0.12 else dark)


## A trunk, root or branch curving from a towards c (b pulls it aside), w0 px to each side where it
## starts and w1 at its tip, lit from the left. pal: light, main, dark.
static func _limb(img: Image, a: Vector2, b: Vector2, c: Vector2, w0: float, w1: float, pal: Array) -> void:
	var steps := ceili(a.distance_to(b) + b.distance_to(c)) * 3
	for i in range(steps + 1):
		var k := float(i) / float(steps)
		var q := a.lerp(b, k).lerp(b.lerp(c, k), k)
		var along := (b - a).lerp(c - b, k).normalized()
		var side := Vector2(-along.y, along.x)
		if side.x + side.y * 0.5 < 0.0:  # Always from the lit side to the dark one.
			side = -side
		var w := lerpf(w0, w1, k)
		var d := -w
		while d <= w:
			var pt := q + side * d
			_put(img, floori(pt.x), floori(pt.y), pal[0] if d < -w * 0.35 else (pal[2] if d > w * 0.4 else pal[1]))
			d += 0.25


## Height of a round-topped shape `half` units to each side with straight sides `side` px tall.
static func _round_top(a: float, half: float, side: float) -> int:
	if absf(a) > half:
		return -1
	return int(floor(side + 2.0 * sqrt(maxf(half * half - a * a, 0.0))))


# --- Fall --------------------------------------------------------------------------------------

const PUMPKIN := [Color("#FFA83A"), Color("#F07A18"), Color("#C2500E")]
const FALL_LINE := Color("#4E1A12")


## A maple with a curving trunk rooted in a dirt mound, under layered bunches of fall leaves.
## A maple with a curving trunk rooted in a dirt mound, under layered bunches of fall leaves.
## A maple with a curving trunk rooted in a dirt mound, under layered bunches of fall leaves.
## A maple with a curving trunk rooted in a dirt mound, under layered bunches of fall leaves.
func _make_maple() -> Image:
	var img := _canvas(2, 2, 78)
	var bark := BARK
	var mound := _layer(img)
	_ellipse(mound, 32.0, 64.5, 16.0, 6.5, Color("#6B4226"))
	_ellipse(mound, 32.0, 63.5, 15.5, 5.6, Color("#8A5A34"))
	_ellipse(mound, 30.0, 62.0, 11.0, 3.4, Color("#A3713F"))
	_add(img, mound, FALL_LINE)
	var wood := _layer(img)
	# Roots gripping the mound: thick at the trunk, thin at the tip.
	for root in [[Vector2(28, 60), Vector2(19, 64), 0], [Vector2(36, 60), Vector2(45, 63), 2], [Vector2(30, 61), Vector2(26, 68), 1], [Vector2(35, 61), Vector2(39, 68), 2]]:
		for k in range(13):
			var q := (root[0] as Vector2).lerp(root[1], float(k) / 12.0)
			var w := roundi(lerpf(2.0, 0.0, float(k) / 12.0))
			_rect(wood, floori(q.x) - w, floori(q.y) - 1, floori(q.x) + w, floori(q.y), bark[root[2]])
	# Boughs, then the trunk: it leans right and bends back to the left.
	for b in [[Vector2(35, 43), Vector2(46, 33), 2], [Vector2(32, 42), Vector2(17, 32), 1], [Vector2(32, 34), Vector2(33, 22), 1]]:
		_line(wood, b[0], b[1], bark[b[2]], 3)
		_line(wood, (b[0] as Vector2) + Vector2(0, 1), (b[1] as Vector2) + Vector2(0, 1), bark[2], 3)
	for y in range(30, 63):
		var t := float(62 - y) / 32.0
		var cx := 32.0 + 7.5 * sin(t * PI * 0.9) - 5.0 * t
		var w := 2.8 + 1.5 * (1.0 - t) + 3.0 * pow(1.0 - t, 6.0)
		for x in range(floori(cx - w), ceili(cx + w)):
			var f := (float(x) + 0.5 - cx + w) / (2.0 * w)
			_put(wood, x, y, bark[0] if f < 0.3 else (bark[2] if f > 0.68 else bark[1]))
	# Two grooves in the bark that follow the bend.
	for g in [[38, 47, -0.5], [48, 58, 1.0]]:
		for y in range(g[0], g[1]):
			var t := float(62 - y) / 32.0
			_put(wood, floori(32.0 + 7.5 * sin(t * PI * 0.9) - 5.0 * t + float(g[2])), y, bark[2])
	_add(img, wood, FALL_LINE)
	# The crown, back to front. Each bunch: centre, size, and which of the leaf colours it has.
	var red := [Color("#FF8A4A"), Color("#EE5130"), Color("#CF3327"), Color("#A32025"), Color("#741523")]
	var orange := [Color("#FFD061"), Color("#FF9C35"), Color("#F0701F"), Color("#C64A1B"), Color("#7E2218")]
	var deep := [Color("#A32025"), Color("#A32025"), Color("#8A1B25"), Color("#741523"), Color("#741523")]  # In the shade.
	var crown := _layer(img)
	for c in [
		[24.0, 32.0, 6.0, deep], [42.0, 32.0, 6.0, deep], [33.0, 12.0, 8.5, red], [22.0, 15.5, 7.5, orange], [43.5, 16.5, 7.5, red], [12.5, 23.0, 6.5, red], [53.0, 25.0, 6.0, red],
		[33.0, 21.5, 8.5, red], [22.5, 26.0, 7.0, red], [44.5, 26.5, 7.0, orange], [9.5, 31.5, 5.0, red], [54.5, 33.0, 4.5, red], [16.5, 33.0, 5.5, orange], [33.0, 31.0, 6.5, red], [46.0, 35.0, 5.0, red],
	]:
		_leaf_bunch(crown, Vector2(c[0], c[1]), c[2], c[3])
	_add(img, crown, FALL_LINE)
	# Fallen leaves, on the mound and round it.
	for l in [[11, 60, 0], [49, 61, 1], [21, 66, 1], [38, 68, 0], [51, 54, 0], [27, 70, 1]]:
		_stamp(img, ["..LL", ".LLD", "LLD.", "S..."], l[0], l[1], {"L": Color("#C8391F") if l[2] == 0 else Color("#FFDB4D"), "D": Color("#8E2018") if l[2] == 0 else Color("#F28B1E"), "S": bark[2]})
	return img


## A bunch of leaves with a pointed, leafy edge, lit from the top left. pal: highlight, light, main,
## dark, rim.
static func _leaf_bunch(img: Image, c: Vector2, r: float, pal: Array) -> void:
	for y in range(floori(c.y - r) - 2, ceili(c.y + r) + 2):
		for x in range(floori(c.x - r) - 2, ceili(c.x + r) + 2):
			var d := Vector2(float(x) + 0.5, float(y) + 0.5) - c
			var points := absf(fposmod(d.angle() / TAU * 9.0 + c.x * 0.3, 1.0) - 0.5) * 2.0
			var edge := r - 0.9 + 1.9 * points
			if d.length() > edge:
				continue
			var shade := d.dot(Vector2(0.55, 0.83)) / r
			# Leaves in staggered rows break up the shades.
			var row := floori(float(y) / 3.0)
			shade += 0.16 if posmod(x + row * 2, 4) == 0 or (posmod(x + row * 2, 4) == 1 and posmod(y, 3) == 2) else -0.05
			var k := 0 if shade < -0.55 else (1 if shade < -0.12 else (2 if shade < 0.38 else 3))
			if d.length() > edge - 1.0 and shade > 0.1:
				k = 4
			_put(img, x, y, pal[k])


## One ribbed pumpkin whose bottom is at (cx, by).
static func _pumpkin(img: Image, cx: float, by: float, rx: float, ry: float, pal: Array) -> void:
	var one := _layer(img)
	var cy := by - ry
	for s in [-1.0, 1.0]:
		_ball(one, cx + s * rx * 0.55, cy, rx * 0.45, ry * 0.92, [pal[1], pal[1], pal[2]] if s > 0.0 else pal)
	for s in [-1.0, 1.0]:
		_ellipse(one, cx + s * rx * 0.28, cy, rx * 0.42, ry, pal[2])
		_ellipse(one, cx + s * rx * 0.28 - 0.6, cy, rx * 0.34, ry * 0.95, pal[1])
	_ellipse(one, cx, cy + 0.3, rx * 0.36, ry, pal[2])
	_ellipse(one, cx - 0.4, cy + 0.3, rx * 0.27, ry * 0.92, pal[1])
	_rect(one, floori(cx) - 1, floori(cy - ry * 0.6), floori(cx) - 1, floori(cy), pal[0])
	_rect(one, floori(cx) - 1, floori(cy - ry) - 3, floori(cx), floori(cy - ry), Color("#6E9A34"))
	_rect(one, floori(cx), floori(cy - ry) - 4, floori(cx) + 2, floori(cy - ry) - 4, Color("#6E9A34"))
	_add(img, one, FALL_LINE)


func _make_pumpkins() -> Image:
	var img := _canvas(1, 1, 38)
	_pumpkin(img, 20.0, 29.0, 9.0, 7.0, PUMPKIN)
	_pumpkin(img, 9.0, 31.0, 6.0, 4.8, [Color("#FFFFFF"), Color("#F4E6C6"), Color("#CDB58A")])
	_pumpkin(img, 19.0, 35.0, 5.5, 4.2, [Color("#C5E07A"), Color("#8DB24A"), Color("#5E8230")])
	return img


func _make_scarecrow() -> Image:
	var img := _canvas(1, 1, 54)
	var post := _layer(img)
	_rect(post, 15, 30, 15, 46, WOOD[1])
	_rect(post, 16, 30, 16, 46, WOOD[2])
	_ellipse(post, 16.0, 46.5, 5.0, 2.4, Color("#8A5A36"))
	_add(img, post, FALL_LINE)
	var straw := {"Y": Color("#FFDD66"), "y": Color("#E0A92E")}
	var body := _layer(img)
	# Straw poking out of the sleeves and under the shirt.
	_stamp(body, ["Y.y", "YYy", "YyY", "YYy", "y.Y"], 2, 23, straw)
	_stamp(body, ["Y.y", "YYy", "YyY", "YYy", "y.Y"], 27, 23, straw)
	_stamp(body, ["YyYYyYYyYy", "Y.yY.Yy.Yy"], 11, 38, straw)
	_rect(body, 5, 23, 26, 27, Color("#3F74C4"))
	_rect(body, 5, 27, 26, 27, Color("#2C559A"))
	_rect(body, 10, 23, 21, 37, Color("#3F74C4"))
	_rect(body, 19, 27, 21, 37, Color("#2C559A"))
	for x in [8, 13, 18, 23]:
		_rect(body, x, 23, x, 27 if x < 10 or x > 21 else 37, Color("#86B4F0"))
	_rect(body, 10, 31, 21, 31, Color("#86B4F0"))
	_rect(body, 14, 33, 17, 36, Color("#E8423F"))  # A patch.
	_rect(body, 14, 33, 17, 33, Color("#FF8A72"))
	_add(img, body, Color("#1E2A4E"))
	var head := _layer(img)
	_ball(head, 16.0, 17.0, 6.0, 5.5, [Color("#FBE6BC"), Color("#EFCF98"), Color("#CFA468")])
	_rect(head, 11, 21, 20, 22, Color("#E8423F"))
	_rect(head, 12, 23, 14, 25, Color("#C22E30"))
	_add(img, head, FALL_LINE)
	_rect(img, 13, 16, 13, 17, FALL_LINE)
	_rect(img, 18, 16, 18, 17, FALL_LINE)
	_rect(img, 14, 19, 17, 19, FALL_LINE)
	var hat := _layer(img)
	_rect(hat, 7, 12, 24, 13, Color("#F2C14A"))
	_rect(hat, 9, 14, 22, 14, Color("#C98E22"))
	_rect(hat, 11, 7, 20, 11, Color("#F2C14A"))
	_rect(hat, 13, 5, 18, 6, Color("#F2C14A"))
	_rect(hat, 18, 7, 20, 11, Color("#C98E22"))
	_rect(hat, 12, 7, 13, 9, Color("#FFE690"))
	_rect(hat, 11, 11, 20, 11, Color("#A83A24"))
	_add(img, hat, FALL_LINE)
	return img


# --- Winter ------------------------------------------------------------------------------------

const ICE_LINE := Color("#3E6590")


func _make_igloo() -> Image:
	var img := _canvas(2, 2, 54)
	var light := Color("#FFFFFF")
	var mid := Color("#DCEBF8")
	var dark := Color("#AFCBE6")
	var joint := Color("#7FA6CC")
	# The dome, then the joints between its blocks: rings, and short lines between them that shift by
	# half a block from one row to the next.
	var dome := _layer(img)
	var cx := 33.0
	var cy := 35.0
	var r := 21.0
	var spot := func(up: float, round_it: float) -> Vector2:
		return Vector2(cx - r * cos(up) * cos(round_it), cy + r * 0.5 * cos(up) * sin(round_it) - r * 1.15 * sin(up))
	for y in range(54):
		for x in range(64):
			var dx := (float(x) + 0.5 - cx) / r
			var dy := (float(y) + 0.5 - cy) / r
			if absf(dx) >= 1.0 or dy > 0.5 * sqrt(1.0 - dx * dx) or dy < -1.15 * sqrt(1.0 - dx * dx):
				continue
			var shade := dx * 0.75 + dy * 0.55
			_put(dome, x, y, light if shade < -0.12 else (mid if shade < 0.42 else dark))
	var seams := _layer(img)
	var rows := [0.0, 0.3, 0.62, 0.96]
	var blocks := [7, 6, 5]
	for i in range(3):
		var top: float = rows[i + 1]
		for k in range(48):
			_line(seams, spot.call(top, PI * float(k) / 48.0), spot.call(top, PI * float(k + 1) / 48.0), joint)
		for k in range(blocks[i] + 1):
			var at := PI * (float(k) + (0.5 if i % 2 == 0 else 0.0)) / float(blocks[i])
			if at > 0.2 and at < PI - 0.2:
				_line(seams, spot.call(rows[i], at), spot.call(top, at), joint)
	for y in range(54):
		for x in range(64):
			if seams.get_pixel(x, y).a > 0.5 and dome.get_pixel(x, y).a > 0.5:
				dome.set_pixel(x, y, joint)
	_add(img, dome, ICE_LINE)
	# The entrance: a short tunnel towards the front left.
	var way := _layer(img)
	_slab(way, 0.0, 1.0, 6.5, 3.0, 0.0, func(a: float) -> int: return _round_top(a, 3.0, 5.0), [light, mid, dark])
	_add(img, way, ICE_LINE)
	_slab(img, 0.0, 6.5, 6.5, 2.0, 0.0, func(a: float) -> int: return _round_top(a, 2.0, 4.0), [ICE_LINE, Color("#2B466E"), ICE_LINE])
	_slab(img, 0.25, 6.5, 6.5, 1.5, 0.0, func(a: float) -> int: return _round_top(a, 1.5, 2.0), [ICE_LINE, Color("#1C2F50"), ICE_LINE])
	return img


func _make_snowy_pine() -> Image:
	var img := _canvas(1, 1, 60)
	var line := Color("#123F41")
	var foot := _layer(img)
	_ellipse(foot, 16.0, 53.0, 10.5, 4.0, Color("#B4CEE6"))
	_ellipse(foot, 15.5, 52.2, 9.5, 3.0, Color("#E4F0FA"))
	_add(img, foot, Color("#4A6E92"))
	var wood := _layer(img)
	_limb(wood, Vector2(16, 53), Vector2(17, 48), Vector2(16, 40), 3.0, 2.0, BARK)
	_add(img, wood, WOOD_LINE)
	# Boughs in rows from the bottom up; in each row the middle ones hang in front.
	var tree := _layer(img)
	for b in [
		[7.0, 41.5, 5.0], [25.0, 42.0, 5.0], [12.5, 43.5, 5.0], [20.0, 43.5, 5.0],
		[8.0, 35.0, 4.6], [24.0, 35.5, 4.6], [16.0, 37.0, 5.4],
		[10.0, 27.0, 4.2], [22.0, 27.5, 4.2], [16.0, 29.0, 4.8],
		[12.0, 19.5, 3.6], [20.0, 20.0, 3.6], [16.0, 21.0, 4.0],
		[16.0, 13.0, 3.4], [16.0, 7.5, 2.2],
	]:
		_snow_bough(tree, Vector2(b[0], b[1]), b[2])
	_add(img, tree, line)
	return img


## A bough of needles that ends in points, with a lump of snow lying on it.
static func _snow_bough(img: Image, c: Vector2, r: float) -> void:
	for x in range(floori(c.x - r), ceili(c.x + r)):
		var dx := (float(x) + 0.5 - c.x) / r
		var bow := sqrt(maxf(1.0 - dx * dx, 0.0))
		var top := roundi(c.y - r * 0.95 * bow)
		var tip := roundi(c.y + r * 0.75 * bow) + (2 if posmod(x - floori(c.x), 3) == 0 else (1 if posmod(x - floori(c.x), 3) == 1 else 0))
		var snow := roundi(c.y - r * 0.95 * bow + r * (0.75 if posmod(x - floori(c.x), 4) < 2 else 0.5) * minf(bow + 0.25, 1.0))
		for y in range(top, tip + 1):
			var col := Color("#2F9270") if dx < 0.1 else Color("#227A60")
			if y <= snow:
				col = Color.WHITE if dx < 0.25 else Color("#CFE2F3")
			elif y == snow + 1:
				col = Color("#17584C")  # The shadow under the snow.
			elif y >= tip - 1:
				col = Color("#195E50")
			_put(img, x, y, col)


func _make_ice_cat() -> Image:
	var img := _canvas(1, 1, 50)
	var ice := [Color("#F4FDFF"), Color("#A9DDF7"), Color("#6DB4E4")]
	var line := Color("#2C628F")
	var base := _layer(img)
	_box(base, 0.0, 0.0, 0.0, 6.0, 6.0, 6, [Color("#E6F6FE"), Color("#9CC9E8"), Color("#6E9FCB")])
	_face(base, true, 2.99, -2.5, -1.0, 4, 4, Color("#E6F6FE"))
	_face(base, true, 2.99, 0.5, 1.5, 2, 2, Color("#E6F6FE"))
	_add(img, base, line)
	var tail := _layer(img)
	for i in range(14):
		var k := float(i) / 13.0
		_rect(tail, floori(21.0 + 4.5 * sin(k * PI * 0.8)), 35 - i, floori(23.0 + 4.5 * sin(k * PI * 0.8)), 35 - i, ice[2])
	_add(img, tail, line)
	var body := _layer(img)
	_ball(body, 16.0, 30.0, 7.0, 8.0, ice)
	_rect(body, 11, 33, 20, 37, ice[1])
	_rect(body, 18, 33, 20, 37, ice[2])
	_rect(body, 11, 33, 12, 36, ice[0])
	_add(img, body, line)
	_rect(img, 15, 33, 15, 37, line)
	var head := _layer(img)
	_stamp(head, ["L.........M", "LL.......MM", "LML.....MMD", "LMML...MMDD"], 11, 9, {"L": ice[0], "M": ice[1], "D": ice[2]})
	_ball(head, 16.5, 17.5, 7.0, 5.5, ice)
	_add(img, head, line)
	_rect(img, 13, 17, 13, 18, line)
	_rect(img, 19, 17, 19, 18, line)
	_rect(img, 16, 19, 16, 19, line)
	_line(img, Vector2(12, 26), Vector2(12, 31), Color.WHITE)
	# A sparkle.
	_stamp(img, ["..W..", "..W..", "WWWWW", "..W..", "..W.."], 24, 6, {"W": Color("#5CB2E8")})
	return img


# --- Summer ------------------------------------------------------------------------------------

func _make_beach() -> Image:
	var img := _canvas(2, 2, 66)
	# A striped towel with a pillow.
	var towel := _layer(img)
	_box(towel, 2.2, 1.0, 0.0, 6.0, 12.0, 1, [Color.WHITE, Color("#2FA5B8"), Color("#23869A")], func(_u: float, v: float) -> Color:
		return Color("#3CC4D4") if posmod(floori(v + 6.0), 4) < 2 else Color.WHITE
	)
	_add(img, towel, Color("#1C5A70"))
	var pillow := _layer(img)
	_box(pillow, 2.2, -3.4, 1.0, 4.6, 2.2, 3, [Color("#FFB26B"), Color("#F28A45"), Color("#CF6A2C")])
	_add(img, pillow, Color("#6E2F1C"))
	# The parasol, its foot in a little heap of sand.
	var pole := _layer(img)
	_ellipse(pole, 23.5, 47.0, 6.0, 3.0, Color("#EBC27A"))
	_rect(pole, 23, 20, 23, 46, Color.WHITE)
	_rect(pole, 24, 20, 24, 46, Color("#B9C6D2"))
	_add(img, pole, Color("#6B5A4E"))
	var shade := _layer(img)
	var red := [Color("#FF6A63"), Color("#E8443F"), Color("#B92C34")]
	var white := [Color("#FFFFFF"), Color("#FFF3E4"), Color("#DCC8B8")]
	var cx := 24.0
	for y in range(4, 32):
		for x in range(2, 46):
			var dx := (float(x) + 0.5 - cx) / 20.0
			if absf(dx) >= 1.0:
				continue
			var rim := 21.0 + 8.0 * sqrt(1.0 - dx * dx)
			var top := 21.0 - 15.0 * sqrt(1.0 - dx * dx)
			var py := float(y) + 0.5
			if py < top or py > rim:
				continue
			# Panels fan out from the tip: how far out this spot is, set against how low it is.
			var low := clampf((py - 6.0) / (rim - 6.0), 0.05, 1.0)
			var across := clampf(dx / sin(low * PI * 0.5), -1.0, 1.0)
			var panel := clampi(floori((asin(across) / PI + 0.5) * 7.0), 0, 6)
			var pal: Array = red if panel % 2 == 0 else white
			var tone := 0 if panel < 2 else (1 if panel < 5 else 2)
			_put(shade, x, y, pal[2] if py > rim - 2.0 and tone < 2 else pal[tone])
	_rect(shade, 23, 3, 24, 6, Color("#FFD84A"))
	_add(img, shade, Color("#5E1C2A"))
	# A beach ball at the front left.
	var ball := _layer(img)
	_ball(ball, 19.0, 53.0, 5.5, 5.5, [Color.WHITE, Color("#FFF6E8"), Color("#D8CDBE")])
	_stamp(ball, ["..RR.......", ".RRR..BB...", ".RRR..BBB..", "RRRR..BBBB.", "RRR...BBBB.", "RRR..BBBBB.", ".....BBBB..", "..YYYYBB...", "..YYYYYY...", "...YYYY...."], 14, 48, {"R": Color("#FF6A63"), "B": Color("#3F8FE0"), "Y": Color("#FFC93A")})
	_add(img, ball, Color("#3A2A4E"))
	return img


func _make_palm() -> Image:
	var img := _canvas(1, 1, 62)
	var line := Color("#472814")
	var sand := _layer(img)
	_ellipse(sand, 16.0, 55.5, 10.0, 4.0, Color("#D9A455"))
	_ellipse(sand, 15.5, 54.6, 9.0, 3.0, Color("#F6D58C"))
	_add(img, sand, Color("#7E5426"))
	# The trunk swings out to the left and back, ringed all the way up.
	var pal := [Color("#DDA468"), Color("#B77A46"), Color("#83502C")]
	var trunk := _layer(img)
	_limb(trunk, Vector2(18, 55), Vector2(8, 40), Vector2(17, 20), 2.6, 1.3, pal)
	_limb(trunk, Vector2(17, 53), Vector2(14, 54), Vector2(11, 56), 1.8, 0.6, pal)
	_limb(trunk, Vector2(19, 53), Vector2(21, 54), Vector2(23, 56), 1.8, 0.6, pal)
	for y in range(24, 52, 4):
		var bow := 0
		for x in range(32):
			if trunk.get_pixel(x, y).a > 0.5:
				_put(trunk, x, y + (1 if bow in [1, 2] else 0), Color("#6B3F22"))
				bow += 1
	_add(img, trunk, line)
	# Feathery fronds, the back ones first and darker: where each one ends, and how high it arches.
	var from := Vector2(17.0, 17.0)
	for f in [
		[Vector2(17, 9), Vector2(9, 4), 2], [Vector2(20, 7), Vector2(27, 6), 2], [Vector2(9, 5), Vector2(3, 17), 1], [Vector2(26, 6), Vector2(29, 18), 1],
		[Vector2(8, 12), Vector2(6, 28), 0], [Vector2(26, 13), Vector2(26, 29), 0],
	]:
		_frond(img, from, f[0], f[1], f[2])
	var nuts := _layer(img)
	for n in [Vector2(14, 21), Vector2(20, 21), Vector2(17, 23)]:
		_ball(nuts, n.x, n.y, 2.4, 2.4, [Color("#C08552"), Color("#8E5630"), Color("#5F3519")])
	_add(img, nuts, Color("#3A1E10"))
	return img


## A palm frond bending from `from` over `bend` down to `to`: a pale rib with notched leaflets.
static func _frond(img: Image, from: Vector2, bend: Vector2, to: Vector2, tone: int) -> void:
	var greens := [Color("#C2F272"), Color("#62C64C"), Color("#38A044"), Color("#23793C"), Color("#175C36")]
	var frond := _layer(img)
	var rib := _layer(img)
	var steps := 90
	var far := 0.0
	var before := from
	for i in range(steps + 1):
		var k := float(i) / float(steps)
		var q := from.lerp(bend, k).lerp(bend.lerp(to, k), k)
		far += q.distance_to(before)
		before = q
		var along := (bend - from).lerp(to - bend, k).normalized()
		var side := Vector2(-along.y, along.x)
		if side.y < 0.0 or (absf(side.y) < 0.2 and side.x * (to.x - from.x) > 0.0):
			side = -side  # Towards the ground, or the trunk.
		var w := 3.4 * sin((0.12 + 0.86 * k) * PI) * (0.45 if fposmod(far, 4.0) < 1.3 else 1.0) + 0.3
		var d := -w * 0.7
		while d <= w:
			var pt := q + side * d
			_put(frond, floori(pt.x), floori(pt.y), greens[tone + 1] if d <= 0.4 else greens[tone + 2])
			d += 0.25
		if k < 0.9:
			_put(rib, floori(q.x), floori(q.y), greens[tone])
	_add(img, frond, Color("#103F28"))
	img.blend_rect(rib, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ZERO)


func _make_sandcastle() -> Image:
	var img := _canvas(1, 1, 48)
	var sand := [Color("#F7CD8C"), Color("#DE9F58"), Color("#B5753A")]
	var line := Color("#5E3516")
	# Two tiers, each with battlements all round; one box's corners and middles, back to front.
	for tier in [[6.6, 0, 8, 1.4], [3.8, 8, 12, 1.0]]:
		var t := _layer(img)
		var e: float = tier[0]
		var top_z := float(int(tier[1]) + int(tier[2]))
		var m: float = tier[3]
		_box(t, 0.0, 0.0, float(tier[1]), e, e, tier[2], sand)
		var r := (e - m) * 0.5
		for o in [Vector2(-1, -1), Vector2(0, -1), Vector2(-1, 0), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
			_box(t, o.x * r, o.y * r, top_z, m, m, 2, sand)
		_add(img, t, line)
	# A door in the wall and a window in each side of the keep.
	_slab(img, 0.0, 3.3, 3.3, 1.0, 0.0, func(a: float) -> int: return _round_top(a, 1.0, 4.0), [line, line, line])
	_face(img, true, 1.9, -0.5, 0.25, 12, 15, line)
	_face(img, false, 1.9, -0.25, 0.5, 12, 15, line)
	_face(img, false, 3.3, -0.25, 0.5, 2, 4, line)
	# A flag on top.
	var flag := _layer(img)
	var top := _p(0.0, 0.0, 20.0)
	_rect(flag, floori(top.x), floori(top.y) - 10, floori(top.x), floori(top.y), Color("#8A5A36"))
	_stamp(flag, ["RR....", "RRRR..", "RRRRRR", "RRRR..", "RR...."], floori(top.x) + 1, floori(top.y) - 10, {"R": Color("#F2454F")})
	_add(img, flag, Color("#6E1F28"))
	return img


# --- Desert ------------------------------------------------------------------------------------

func _make_pyramid() -> Image:
	var img := _canvas(2, 2, 62)
	var left := Color("#F0B75E")
	var right := Color("#B9773A")
	var line := Color("#5E3418")
	var p := _layer(img)
	var tall := 40
	for z in range(tall):
		var e := 14.4 * (1.0 - float(z) / float(tall))
		var seam := z % 5 == 4 and z < 31
		var cols := [left, Color("#CF9040") if seam else left, Color("#935A2A") if seam else right]
		if z >= 31:
			cols = [Color("#FFE27A"), Color("#FFE27A"), Color("#E0A428")]
		_box(p, 0.0, 0.0, float(z), e, e, 1, cols, func(u: float, v: float) -> Color: return cols[1] if v > u else cols[2])
	# Joints between the blocks, shifted from one course to the next.
	for course in range(6):
		var z0 := course * 5
		var half := 7.2 * (1.0 - float(z0 + 2) / float(tall))
		var a := -half + (1.5 if course % 2 == 0 else 3.0)
		while a < half - 0.8:
			for z in range(z0, z0 + 4):
				var h := 7.2 * (1.0 - float(z + 1) / float(tall))
				_face(p, true, h, a, a, z, z, Color("#CF9040"))
				_face(p, false, h, a, a, z, z, Color("#935A2A"))
			a += 3.0
	_add(img, p, line)
	# The way in, with a stone frame.
	var door := _layer(img)
	_slab(door, 0.0, 5.6, 7.0, 2.2, 0.0, func(_a: float) -> int: return 11, [Color("#FFD88E"), Color("#F7CB7C"), right])
	_add(img, door, line)
	_slab(img, 0.0, 7.0, 7.0, 1.25, 0.0, func(_a: float) -> int: return 8, [line, Color("#3E2010"), line])
	return img


func _make_cactus() -> Image:
	var img := _canvas(1, 1, 52)
	var green := [Color("#7FCB62"), Color("#3F9A4E"), Color("#2A713F")]
	var line := Color("#143F2A")
	var foot := _layer(img)
	_ellipse(foot, 16.0, 44.5, 8.5, 3.4, Color("#C08E4E"))
	_add(img, foot, Color("#7A5228"))
	# One stem, x0..x1, rounded at the top, with ribs.
	var stem := func(on: Image, x0: int, x1: int, y0: int, y1: int) -> void:
		for y in range(y0, y1 + 1):
			var cut := 2 if y == y0 else (1 if y == y0 + 1 else 0)
			for x in range(x0 + cut, x1 - cut + 1):
				var k := float(x - x0) / float(x1 - x0)
				_put(on, x, y, green[0] if k < 0.25 else (green[2] if k > 0.72 else green[1]))
	var arms := _layer(img)
	stem.call(arms, 3, 7, 20, 32)
	_rect(arms, 4, 30, 12, 33, green[1])
	_rect(arms, 5, 33, 12, 33, green[2])
	stem.call(arms, 24, 28, 14, 27)
	_rect(arms, 19, 25, 27, 28, green[1])
	_rect(arms, 19, 28, 26, 28, green[2])
	_add(img, arms, line)
	var body := _layer(img)
	stem.call(body, 11, 20, 9, 44)
	_add(img, body, line)
	for y in range(13, 43, 5):  # Spines, in neat rows.
		_put(img, 14, y, Color("#E9F7C8"))
		_put(img, 18, y + 2, Color("#E9F7C8"))
	for at in [Vector2i(5, 24), Vector2i(5, 28), Vector2i(26, 18), Vector2i(26, 22)]:
		_put(img, at.x, at.y, Color("#E9F7C8"))
	for at in [Vector2i(13, 4), Vector2i(23, 10)]:
		var bloom := _layer(img)
		_stamp(bloom, [".P.P.", "PPYPP", "PYYYP", ".PPP."], at.x, at.y, {"P": Color("#FF6FA0"), "Y": Color("#FFE07A")})
		_add(img, bloom, Color("#7A2450"))
	return img


## A pot turned on a wheel: half-widths from the top row down.
static func _pot(img: Image, cx: int, y0: int, halves: Array, pal: Array, bands: Dictionary, line: Color) -> void:
	var one := _layer(img)
	for i in range(halves.size()):
		var w: int = halves[i]
		for x in range(cx - w, cx + w):
			var k := float(x - cx + w) / float(2 * w)
			var c: Color = pal[0] if k < 0.22 else (pal[2] if k > 0.68 else pal[1])
			if bands.has(i):
				c = Color(bands[i]).darkened(0.22) if k > 0.68 else Color(bands[i])
			_put(one, x, y0 + i, c)
	_ellipse(one, float(cx), float(y0), float(halves[0]), 1.6, pal[1])
	_add(img, one, line)
	_ellipse(img, float(cx), float(y0) + 0.1, float(halves[0]) - 1.0, 1.0, Color("#4A2216"))


func _make_pots() -> Image:
	var img := _canvas(1, 1, 44)
	var clay := [Color("#F09A66"), Color("#D06E3E"), Color("#9C4826")]
	var line := Color("#4A2014")
	var teal := Color("#3FC1B4")
	# The tall jar has two handles, behind its neck.
	var ears := _layer(img)
	for s in [-1, 1]:
		for a in [[5, 10], [6, 11], [7, 12], [7, 13], [7, 14], [6, 15]]:
			_rect(ears, 19 + s * a[0] - 1, a[1] - 1, 19 + s * a[0], a[1] - 1, clay[1] if s < 0 else clay[2])
	_add(img, ears, line)
	_pot(img, 19, 7, [5, 5, 4, 3, 3, 3, 4, 5, 6, 7, 8, 8, 8, 8, 8, 8, 7, 7, 6, 6, 5, 4, 4], clay, {11: teal, 12: Color("#FFE9C4"), 13: Color("#FFE9C4"), 14: teal}, line)
	_pot(img, 9, 25, [4, 3, 4, 5, 6, 6, 6, 6, 5, 4], [Color("#FFF1D6"), Color("#EBCFA0"), Color("#BC9560")], {4: Color("#D8563A"), 6: Color("#D8563A")}, line)
	_pot(img, 20, 31, [4, 4, 5, 5, 5, 4, 4, 3], [Color("#6FDCCB"), Color("#35AFA5"), Color("#1F7E7C")], {3: Color("#FFE9C4")}, line)
	return img


# --- Oriental ----------------------------------------------------------------------------------

func _make_torii() -> Image:
	var img := _canvas(2, 1, 70)
	var red := [Color("#FF7A55"), Color("#E2412C"), Color("#A8261F")]
	var black := [Color("#565C70"), Color("#363B4C"), Color("#242835")]
	var stone := [Color("#D5DAE0"), Color("#A7AEB9"), Color("#7F8793")]
	var line := Color("#3E1018")
	for u in [-5.2, 5.2]:
		var post := _layer(img)
		_box(post, u, 0.0, 0.0, 3.2, 3.2, 3, stone)
		_box(post, u, 0.0, 3.0, 2.2, 2.2, 4, black)
		_box(post, u, 0.0, 7.0, 1.8, 1.8, 31, red)
		_add(img, post, line)
	var low := _layer(img)
	_box(low, 0.0, 0.0, 26.0, 13.0, 1.2, 4, red)
	_add(img, low, line)
	var sign := _layer(img)
	_box(sign, 0.0, 0.6, 27.0, 2.4, 0.8, 11, [Color("#FFE27A"), Color("#F2B632"), Color("#B97F18")])
	_add(img, sign, line)
	_face(img, true, 1.0, -0.5, 0.5, 29, 35, Color("#5A2A10"))
	var top := _layer(img)
	_box(top, 0.0, 0.0, 37.0, 13.8, 1.6, 4, red)
	# The black cap, its ends swept up.
	var u := -7.0
	while u <= 7.01:
		var lift := roundi(pow(absf(u) / 7.0, 3.0) * 3.0)
		_box(top, u, 0.0, 41.0 + float(lift), 1.5, 2.4, 3, black)
		u += 0.25
	_add(img, top, line)
	return img


func _make_bonsai() -> Image:
	var img := _canvas(1, 1, 54)
	var line := Color("#1C2A1E")
	var stand := _layer(img)
	for o in [Vector2(-2.6, 2.0), Vector2(2.6, -2.0), Vector2(2.6, 2.0)]:
		_box(stand, o.x, o.y, 0.0, 1.0, 1.0, 4, WOOD)
	_box(stand, 0.0, 0.0, 4.0, 6.8, 5.6, 2, WOOD)
	_add(img, stand, WOOD_LINE)
	var tray := _layer(img)
	_box(tray, 0.0, 0.0, 6.0, 5.2, 4.0, 5, [Color("#8FC4F0"), Color("#3F7FCB"), Color("#2A5A9C")], func(tu: float, tv: float) -> Color:
		return Color("#5E8E3A") if absf(tu) < 2.0 and absf(tv) < 1.4 else Color("#8FC4F0")
	)
	_face(tray, true, 1.99, -2.0, 2.0, 8, 8, Color("#E6F2FC"))
	_face(tray, false, 2.59, -1.5, 1.5, 8, 8, Color("#A9C8E6"))
	_add(img, tray, Color("#142C54"))
	# An old trunk in an S, gripping the moss with its roots.
	var pal := [Color("#C98C58"), Color("#96603A"), Color("#623A26")]
	var wood := _layer(img)
	_limb(wood, Vector2(16, 34), Vector2(12, 34), Vector2(10, 36), 1.8, 0.7, pal)
	_limb(wood, Vector2(17, 34), Vector2(20, 35), Vector2(22, 36), 1.8, 0.7, pal)
	_limb(wood, Vector2(18, 28), Vector2(23, 28), Vector2(25, 22), 1.8, 1.0, pal)
	_limb(wood, Vector2(13, 23), Vector2(9, 24), Vector2(7, 21), 1.5, 0.9, pal)
	_limb(wood, Vector2(16, 35), Vector2(23, 29), Vector2(15, 25), 2.4, 1.8, pal)
	_limb(wood, Vector2(15, 25), Vector2(10, 21), Vector2(16, 13), 1.8, 1.2, pal)
	_add(img, wood, line)
	# Pads of leaves, each made of a few small bunches.
	var leaf := [Color("#E0F48A"), Color("#ABDC56"), Color("#76B83C"), Color("#478832"), Color("#255A28")]
	for pad in [
		[[21.5, 21.5, 3.4], [26.0, 22.0, 3.0], [24.5, 19.5, 3.6]],
		[[5.0, 21.0, 3.0], [11.0, 21.5, 3.0], [8.0, 19.0, 3.6]],
		[[10.5, 11.5, 3.8], [22.0, 11.5, 3.8], [13.5, 7.5, 4.2], [19.5, 7.5, 4.0], [16.5, 11.5, 4.4]],
	]:
		var layer := _layer(img)
		for b in pad:
			_leaf_bunch(layer, Vector2(b[0], b[1]), b[2], leaf)
		_add(img, layer, line)
	return img


## A paper lantern hanging from (x, y).
static func _paper_lantern(img: Image, x: int, y: int) -> void:
	var one := _layer(img)
	var gold := Color("#FFD04A")
	_rect(one, x, y, x + 1, y + 1, gold)
	_ball(one, float(x) + 1.0, float(y) + 8.5, 5.0, 5.5, [Color("#FF8A62"), Color("#EE3E33"), Color("#B3222C")])
	for d in [6, 10]:
		for k in range(-5, 5):
			if one.get_pixel(clampi(x + 1 + k, 0, one.get_width() - 1), y + d).a > 0.5:
				_put(one, x + 1 + k, y + d, Color("#C42A2C"))
	_rect(one, x - 1, y + 2, x + 2, y + 3, gold)
	_rect(one, x - 1, y + 13, x + 2, y + 14, gold)
	_rect(one, x, y + 15, x + 1, y + 18, Color("#EE3E33"))
	_add(img, one, Color("#4A0F1A"))
	_rect(img, x, y + 7, x + 1, y + 9, Color("#FFE98A"))


func _make_lanterns() -> Image:
	var img := _canvas(1, 1, 60)
	var dark := [Color("#A8653C"), Color("#7E4527"), Color("#57301C")]
	var post := _layer(img)
	_box(post, 0.0, 0.0, 0.0, 4.0, 4.0, 3, [Color("#D5DAE0"), Color("#A7AEB9"), Color("#7F8793")])
	_box(post, 0.0, 0.0, 3.0, 1.6, 1.6, 43, dark)
	_add(img, post, Color("#2A1410"))
	var bar := _layer(img)
	_box(bar, 0.0, 0.0, 41.0, 11.0, 1.4, 3, dark)
	_add(img, bar, Color("#2A1410"))
	_paper_lantern(img, 6, 8)
	_paper_lantern(img, 23, 17)
	return img


# --- Blossom -----------------------------------------------------------------------------------

const LEAVES := [Color("#C6EE86"), Color("#86CE5A"), Color("#52A548"), Color("#35803F"), Color("#1F5A34")]


## A round bloom with a bright middle, centred on (x, y).
static func _bloom(img: Image, x: int, y: int, light: Color, dark: Color) -> void:
	_stamp(img, [".LL.", "LYYL", "DYYD", ".DD."], x - 2, y - 2, {"L": light, "D": dark, "Y": Color("#FFE07A")})


func _make_flower_arch() -> Image:
	var img := _canvas(2, 1, 66)
	var white := [Color("#FFFFFF"), Color("#F0E6EE"), Color("#C9B4C8")]
	for u in [-5.4, 5.4]:
		var post := _layer(img)
		_box(post, u, 0.0, 0.0, 2.6, 2.6, 3, white)
		_box(post, u, 0.0, 3.0, 1.6, 1.6, 28, white)
		_add(img, post, Color("#5E3A5C"))
	# Leaves up both posts and over the top, then the flowers on them.
	var path: Array[Vector2] = []
	for z in [16.0, 23.0]:
		path.append(_p(-5.4, 0.0, z))
	for i in range(9):
		var ang := PI - PI * float(i) / 8.0
		path.append(_p(cos(ang) * 5.4, 0.0, 30.0 + sin(ang) * 14.0))
	for z in [23.0, 16.0]:
		path.append(_p(5.4, 0.0, z))
	var green := _layer(img)
	for at in path:
		_clump(green, at.x, at.y, 4.6, 4.2, LEAVES)
	_add(img, green, Color("#163E2A"))
	for i in range(path.size()):
		var at := path[i]
		if i == 3:  # Too close to its neighbours there.
			continue
		if i % 2 == 0:
			_bloom(img, floori(at.x) - 1, floori(at.y), Color("#FF5C93"), Color("#CB2C68"))
		else:
			_bloom(img, floori(at.x) + 1, floori(at.y) - 1, Color("#FFFFFF"), Color("#F0BBD2"))
	return img


func _make_heart() -> Image:
	var img := _canvas(1, 1, 50)
	var pot := _layer(img)
	_box(pot, 0.0, 0.0, 0.0, 4.4, 4.4, 7, [Color("#7A5238"), Color("#F6F1F8"), Color("#C8BBD6")])
	_box(pot, 0.0, 0.0, 7.0, 5.4, 5.4, 2, [Color("#FFFFFF"), Color("#F6F1F8"), Color("#C8BBD6")], func(u: float, v: float) -> Color:
		return Color("#7A5238") if maxf(absf(u), absf(v)) < 1.9 else Color.WHITE
	)
	_add(img, pot, Color("#54406A"))
	var stem := _layer(img)
	_rect(stem, 15, 26, 15, 33, Color("#A06A42"))
	_rect(stem, 16, 26, 16, 33, Color("#74472A"))
	_add(img, stem, Color("#3E2016"))
	var pal := [Color("#FFB0CB"), Color("#FF6A9C"), Color("#EC3B78"), Color("#BE2260"), Color("#8E164A")]
	var heart := _layer(img)
	for y in range(3, 31):
		for x in range(2, 30):
			var hx := (float(x) + 0.5 - 16.0) / 11.0
			var hy := (18.0 - float(y) - 0.5) / 11.0 + 0.12
			var f := pow(hx * hx + hy * hy - 1.0, 3.0) - hx * hx * hy * hy * hy
			if f > 0.0:
				continue
			var t := (fposmod(float(x) + 0.5, 4.0) - 2.0) / 2.0
			var shade := 0.45 * hx - 0.75 * hy + 0.22 * (t * t - 0.5)
			var k := 0 if shade < -0.72 else (1 if shade < -0.3 else (2 if shade < 0.25 else (3 if shade < 0.62 else 4)))
			_put(heart, x, y, pal[k])
	_add(img, heart, Color("#5E0E38"))
	for at in [Vector2i(9, 12), Vector2i(21, 11), Vector2i(15, 18), Vector2i(23, 18), Vector2i(11, 20), Vector2i(17, 25)]:
		_stamp(img, [".W.", "WYW", ".W."], at.x - 1, at.y - 1, {"W": Color.WHITE, "Y": Color("#FFD84A")})
	return img


func _make_tulips() -> Image:
	var img := _canvas(1, 1, 46)
	# Tulips, back row first: x, height of the head, colours.
	var kinds := [
		[Color("#FF7A6E"), Color("#E5303C"), Color("#A81A34")], [Color("#FFF08A"), Color("#FFC92E"), Color("#D8921A")],
		[Color("#FFFFFF"), Color("#F3EAF6"), Color("#C4B2D6")], [Color("#C79AF2"), Color("#8E55D0"), Color("#5E349A")],
	]
	var stems := _layer(img)
	for s in [[8, 13], [16, 9], [24, 13], [11, 19], [20, 19]]:
		_rect(stems, s[0], s[1], s[0] + 1, 29, Color("#3F9A4E"))
	for l in [[6, 25, -1], [13, 24, 1], [18, 24, -1], [26, 25, 1], [16, 26, 1]]:
		for k in range(6):
			_rect(stems, l[0] + l[2] * (k / 3), 30 - k - 3, l[0] + l[2] * (k / 3) + 1, 30 - k, Color("#5FBF58"))
	_add(img, stems, Color("#1F5A34"))
	for f in [[8, 8, 0], [16, 4, 1], [24, 8, 3], [11, 14, 2], [20, 14, 0]]:
		var pal: Array = kinds[f[2]]
		var head := _layer(img)
		_stamp(head, ["L.MM.D", "LLMMDD", "LLMMDD", "LMMMDD", "LMMMDD", ".MMDD."], f[0] - 2, f[1], {"L": pal[0], "M": pal[1], "D": pal[2]})
		_add(img, head, (pal[2] as Color).darkened(0.5))
	# The half barrel.
	var tub := _layer(img)
	for y in range(28, 43):
		var k := float(y - 28) / 14.0
		var w := 10.0 - 1.6 * k
		for x in range(floori(16.0 - w), ceili(16.0 + w)):
			var d := (float(x) + 0.5 - 16.0) / w
			if float(y) + 0.5 > 39.5 + 3.4 * sqrt(maxf(1.0 - d * d, 0.0)):
				continue
			var bow := y - floori(3.0 * sqrt(maxf(1.0 - d * d, 0.0)))
			var plank := posmod(floori(asin(clampf(d, -1.0, 1.0)) / PI * 10.0 + 5.0), 2) == 0
			var c: Color = Color("#D9A066") if d < -0.3 else (Color("#96603A") if d > 0.45 else Color("#BC8250"))
			if plank:
				c = c.darkened(0.1)
			if bow == 28 or bow == 29 or bow == 35 or bow == 36:
				c = Color("#8D97A6") if d < 0.45 else Color("#626B7B")
			_put(tub, x, y, c)
	_ellipse(tub, 16.0, 28.0, 10.0, 3.0, Color("#E7B983"))
	_ellipse(tub, 16.0, 28.0, 8.5, 2.0, Color("#6A4630"))
	_add(img, tub, WOOD_LINE)
	# The leaves of the front row hang over the rim.
	for l in [[10, 24], [15, 25], [20, 24]]:
		var leaf := _layer(img)
		_stamp(leaf, ["GG.", "GGg", "GGg", ".Gg", ".gg"], l[0], l[1], {"G": Color("#5FBF58"), "g": Color("#3F9A4E")})
		_add(img, leaf, Color("#1F5A34"))
	return img


# --- Grave -------------------------------------------------------------------------------------

const PALE := [Color("#E4E6EE"), Color("#B9BDCC"), Color("#868BA0")]
const GRAVE_LINE := Color("#17161E")
const GHOST := Color("#A8FF7A")


func _make_crypt() -> Image:
	var img := _canvas(2, 2, 70)
	var roof := [Color("#8C7BB4"), Color("#6D5C98"), Color("#4B3E70")]
	var steps := _layer(img)
	_box(steps, 0.0, 0.0, 0.0, 14.4, 14.4, 2, PALE)
	_box(steps, 0.0, 0.0, 2.0, 12.6, 12.6, 2, PALE)
	_add(img, steps, GRAVE_LINE)
	var walls := _layer(img)
	_box(walls, 0.0, 0.0, 4.0, 10.4, 10.4, 21, PALE)
	# Courses of stone.
	for z in [9, 14, 19]:
		_face(walls, true, 5.19, -5.0, 5.0, z, z, Color("#9DA2B4"))
		_face(walls, false, 5.19, -5.0, 5.0, z, z, Color("#70758A"))
	_add(img, walls, GRAVE_LINE)
	# A square pillar at each corner that shows.
	for o in [Vector2(-4.9, 4.9), Vector2(4.9, -4.9), Vector2(4.9, 4.9)]:
		var pillar := _layer(img)
		_box(pillar, o.x, o.y, 4.0, 1.8, 1.8, 21, PALE)
		_add(img, pillar, GRAVE_LINE)
	var top := _layer(img)
	_box(top, 0.0, 0.0, 25.0, 13.0, 13.0, 3, PALE)
	_add(img, top, GRAVE_LINE)
	var tiles := _layer(img)
	for z in range(15):
		var e := 12.0 * (1.0 - float(z) / 17.0)
		var cols := [roof[1], roof[1] if z % 4 != 3 else roof[2], roof[2] if z % 4 != 3 else Color("#3A3058")]
		_box(tiles, 0.0, 0.0, 28.0 + float(z), e, e, 1, cols, func(u: float, v: float) -> Color: return cols[1] if v > u else cols[2])
	_add(img, tiles, GRAVE_LINE)
	var orb := _layer(img)
	_rect(orb, 31, 9, 32, 13, PALE[1])
	_ball(orb, 32.0, 7.0, 3.0, 3.0, [Color("#F2FFE2"), GHOST, Color("#5CC45A")])
	_add(img, orb, GRAVE_LINE)
	# The door on the left, ajar with a glow behind it, and a barred window on the right.
	var arch := _layer(img)
	_slab(arch, 0.0, 5.2, 5.8, 2.9, 4.0, func(a: float) -> int: return _round_top(a, 2.9, 9.0), PALE)
	_add(img, arch, GRAVE_LINE)
	_slab(img, 0.0, 5.8, 5.8, 2.0, 4.0, func(a: float) -> int: return _round_top(a, 2.0, 8.0), [GHOST, Color("#4A3A5C"), GHOST])
	_slab(img, 1.4, 5.8, 5.8, 0.5, 4.0, func(_a: float) -> int: return 9, [GHOST, GHOST, GHOST])
	_face(img, true, 5.8, -1.25, -1.0, 9, 10, Color("#FFD04A"))
	_face(img, false, 5.2, -2.0, 1.75, 11, 19, GRAVE_LINE)
	_face(img, false, 5.2, -1.5, 1.25, 12, 18, GHOST)
	_face(img, false, 5.2, -0.25, 0.0, 12, 18, GRAVE_LINE)
	_face(img, false, 5.2, -1.5, 1.25, 15, 15, GRAVE_LINE)
	return img


func _make_tombstone() -> Image:
	var img := _canvas(1, 1, 42)
	# The mound of earth in front, and the base.
	var mound := _layer(img)
	_box(mound, 0.6, 1.6, 0.0, 4.2, 4.4, 2, [Color("#8A6A58"), Color("#6A4E42"), Color("#4F3932")])
	_add(img, mound, GRAVE_LINE)
	var stone := _layer(img)
	_box(stone, 0.0, -1.8, 0.0, 6.8, 2.8, 3, PALE)
	_add(img, stone, GRAVE_LINE)
	var slab := _layer(img)
	_slab(slab, 0.0, -2.6, -1.0, 2.7, 3.0, func(a: float) -> int: return _round_top(a, 2.7, 14.0), PALE)
	_add(img, slab, GRAVE_LINE)
	# Lines of writing carved on the front.
	for row in [[-1.5, 1.25, 14], [-1.5, 1.25, 11], [-1.5, 0.0, 8]]:
		_face(img, true, -1.0, row[0], row[1], row[2], row[2], Color("#5C6076"))
	# A flower on the mound.
	var flower := _layer(img)
	var at := _p(0.6, 2.0, 2.0)
	_rect(flower, floori(at.x), floori(at.y) - 3, floori(at.x), floori(at.y), Color("#6FB04E"))
	_stamp(flower, [".W.W.", "WWYWW", ".WWW."], floori(at.x) - 2, floori(at.y) - 6, {"W": Color("#FFFFFF"), "Y": Color("#FFD84A")})
	_add(img, flower, GRAVE_LINE)
	return img


func _make_dead_tree() -> Image:
	var img := _canvas(1, 1, 62)
	var pal := [Color("#CDB9CC"), Color("#9C88A2"), Color("#66566F")]
	var mound := _layer(img)
	_ellipse(mound, 16.0, 54.6, 11.0, 4.2, Color("#4A3A3E"))
	_ellipse(mound, 15.5, 53.7, 10.0, 3.3, Color("#6E5650"))
	_add(img, mound, GRAVE_LINE)
	var tree := _layer(img)
	# Roots, then limbs from thick to thin: start, bend, tip, half-widths.
	for b in [
		[Vector2(14, 51), Vector2(10, 52), Vector2(7, 55), 2.0, 0.6], [Vector2(19, 51), Vector2(23, 52), Vector2(25, 55), 2.0, 0.6], [Vector2(16, 52), Vector2(15, 55), Vector2(14, 57), 1.8, 0.6],
		[Vector2(17, 34), Vector2(8, 31), Vector2(6, 19), 2.2, 0.8], [Vector2(8, 28), Vector2(3, 27), Vector2(3, 22), 1.0, 0.6], [Vector2(6, 23), Vector2(10, 20), Vector2(10, 16), 0.9, 0.6],
		[Vector2(16, 26), Vector2(25, 25), Vector2(26, 13), 2.0, 0.8], [Vector2(24, 21), Vector2(28, 21), Vector2(29, 17), 0.9, 0.6],
		[Vector2(17, 53), Vector2(23, 40), Vector2(16, 28), 4.6, 2.8], [Vector2(16, 28), Vector2(11, 18), Vector2(17, 5), 2.8, 0.8], [Vector2(15, 16), Vector2(20, 13), Vector2(21, 8), 0.9, 0.6],
	]:
		_limb(tree, b[0], b[1], b[2], b[3], b[4], pal)
	_add(img, tree, GRAVE_LINE)
	# Grooves in the bark.
	_line(img, Vector2(18, 47), Vector2(19, 51), pal[2])
	_line(img, Vector2(16, 26), Vector2(18, 31), pal[2])
	# A hollow with two eyes looking out.
	_ellipse(img, 19.0, 40.0, 2.7, 3.7, GRAVE_LINE)
	_rect(img, 17, 39, 17, 40, GHOST)
	_rect(img, 19, 39, 19, 40, GHOST)
	# A lantern hanging from the right limb.
	_rect(img, 26, 22, 26, 28, GRAVE_LINE)
	var lamp := _layer(img)
	_rect(lamp, 24, 29, 28, 29, Color("#8A90A6"))
	_rect(lamp, 24, 30, 28, 34, Color("#FFC94A"))
	_rect(lamp, 25, 31, 26, 33, Color("#FFF3B8"))
	_rect(lamp, 24, 35, 28, 35, Color("#8A90A6"))
	_add(img, lamp, GRAVE_LINE)
	return img


# --- Ancient -----------------------------------------------------------------------------------

const RUIN := [Color("#D6DEF2"), Color("#9FAFD6"), Color("#7285B4")]
const RUIN_LINE := Color("#0E1630")


## Four steps of the portal's glow turning round, side by side.
func _make_portal() -> Image:
	var sheet: Image = null
	for step in range(4):
		var img := _canvas(2, 1, 64)
		var base := _layer(img)
		_box(base, 0.0, 0.0, 0.0, 15.2, 7.0, 3, RUIN)
		_box(base, 0.0, 0.0, 3.0, 13.6, 5.0, 2, RUIN)
		_add(img, base, RUIN_LINE)
		var ring := _layer(img)
		_slab(ring, 0.0, -1.4, 1.4, 6.0, 5.0, func(a: float) -> int: return _round_top(a, 6.0, 20.0), RUIN)
		_add(img, ring, RUIN_LINE)
		# Joints between its stones, and a rune on each side.
		for z in [10, 17, 24]:
			_face(img, true, 1.4, -5.75, -4.5, z, z, RUIN[2])
			_face(img, true, 1.4, 4.5, 5.75, z, z, RUIN[2])
		for a in [-5.5, 4.75]:
			_face(img, true, 1.4, a, a + 0.5, 12, 15, CYAN)
			_face(img, true, 1.4, a, a + 0.5, 19, 22, CYAN)
		# The dark rim of the opening, then the light swirling inside it.
		_slab(img, 0.0, 1.4, 1.4, 4.25, 5.0, func(a: float) -> int: return _round_top(a, 4.25, 20.0), [RUIN_LINE, RUIN_LINE, RUIN_LINE])
		var a := -3.75
		while a <= 3.76:
			var tall := _round_top(a, 3.75, 20.0)
			for z in range(1, tall):
				var d := Vector2(a * 2.0, (float(z) - 14.0) * 0.62)
				var turn := fposmod(d.angle() / TAU * 2.0 + d.length() * 0.17 + float(step) * 0.25, 1.0)
				var col := Color("#2E6FD0") if turn < 0.4 else (Color("#3FB6EE") if turn < 0.75 else CYAN)
				if d.length() < 1.8:
					col = Color("#F0FFFF")
				var pt := _p(a, 1.4, 5.0 + float(z))
				_put(img, floori(pt.x), floori(pt.y), col)
			a += 0.25
		if sheet == null:
			sheet = Image.create(img.get_width() * 4, img.get_height(), false, Image.FORMAT_RGBA8)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(step * img.get_width(), 0))
	return sheet


func _make_obelisk() -> Image:
	var img := _canvas(1, 1, 62)
	var base := _layer(img)
	_box(base, 0.0, 0.0, 0.0, 6.6, 6.6, 3, RUIN)
	_box(base, 0.0, 0.0, 3.0, 5.0, 5.0, 2, RUIN)
	_add(img, base, RUIN_LINE)
	var shaft := _layer(img)
	for z in range(36):
		var e := 3.8 - 1.2 * float(z) / 36.0
		_box(shaft, 0.0, 0.0, 5.0 + float(z), e, e, 1, RUIN, func(u: float, v: float) -> Color: return RUIN[1] if v > u else RUIN[2])
	for z in range(8):
		var e := 2.6 * (1.0 - float(z) / 8.0)
		_box(shaft, 0.0, 0.0, 41.0 + float(z), e, e, 1, [Color("#FFE27A"), Color("#FFD04A"), Color("#C98A1C")], func(u: float, v: float) -> Color: return Color("#FFD04A") if v > u else Color("#C98A1C"))
	_add(img, shaft, RUIN_LINE)
	# Glowing strokes down both faces.
	for side in [true, false]:
		for r in [[9, 15], [18, 19], [22, 28], [31, 32], [35, 37]]:
			var half := (3.8 - 1.2 * float(int(r[0]) - 5) / 36.0) * 0.5
			_face(img, side, half, -0.5, 0.25, r[0], r[1], CYAN if side else Color("#4FC4E6"))
	return img


## An upright fluted column standing on (cx, by), broken off at the top.
static func _column(img: Image, cx: int, by: int, half: int, h: int) -> void:
	var one := _layer(img)
	for x in range(cx - half, cx + half):
		var d := (float(x) + 0.5 - float(cx)) / float(half)
		var bow := roundi(float(half) * 0.45 * sqrt(1.0 - d * d))
		var jag: int = [0, 1, 3, 2, 4, 2, 1, 3, 5, 4, 2, 3, 1, 0][posmod(x - cx + half, 14)]
		var c: Color = PALE[0] if d < -0.3 else (PALE[2] if d > 0.45 else PALE[1])
		if posmod(x - cx + half, 3) == 2:
			c = c.darkened(0.18)
		for y in range(by - h + jag, by + bow):
			_put(one, x, y, c)
	_add(img, one, RUIN_LINE)


func _make_columns() -> Image:
	var img := _canvas(1, 1, 52)
	var base := _layer(img)
	_box(base, -0.2, -1.6, 0.0, 4.8, 4.8, 3, PALE)
	_add(img, base, RUIN_LINE)
	_column(img, 19, 37, 6, 31)
	# A vine winding up it.
	var vine := _layer(img)
	for i in range(23):
		var x := floori(19.0 + 5.0 * sin(float(i) * 0.42))
		if cos(float(i) * 0.42) > -0.2:
			_rect(vine, x, 35 - i, x + 1, 35 - i, Color("#4FD0A8"))
	_add(img, vine, Color("#14574E"))
	# The stump of another in front.
	_column(img, 9, 43, 5, 9)
	var cut := _layer(img)
	_ellipse(cut, 9.0, 36.0, 5.0, 2.4, PALE[0])
	_add(img, cut, RUIN_LINE)
	_ellipse(img, 9.0, 36.2, 3.0, 1.2, PALE[1])
	return img


# --- Water -------------------------------------------------------------------------------------

const DECK := [Color("#E3B57C"), Color("#D3A067"), Color("#B9834E")]  # Two board shades, the gaps.
const DECK_RIM := Color("#F2CD97")
const DECK_SIDE := [Color("#A66F40"), Color("#7F5230")]  # Left, right.
const SEA_SHADE := Color(0.06, 0.24, 0.46, 0.45)
const SEA_FOAM := Color("#E9FAFF")
const SEA_LINE := Color("#23406B")
const BANANA := [Color("#FFF3A0"), Color("#FFD93B"), Color("#E8A91F")]
const BANANA_LINE := Color("#7A4A12")


## Fills the slanted panel spanned by ex and ey from its corner `o` (all on screen).
## paint(s, t) gives the colour s (0..1) along ex and t along ey; a clear one leaves a gap.
static func _panel(img: Image, o: Vector2, ex: Vector2, ey: Vector2, paint: Callable) -> void:
	var det := ex.x * ey.y - ex.y * ey.x
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var q := Vector2(float(x) + 0.5, float(y) + 0.5) - o
			var s := (q.x * ey.y - q.y * ey.x) / det
			var t := (ex.x * q.y - ex.y * q.x) / det
			if s < 0.0 or s >= 1.0 or t < 0.0 or t >= 1.0:
				continue
			var col: Color = paint.call(s, t)
			if col.a > 0.0:
				_put(img, x, y, col)


## Sixteen 32x40 pieces in a 4x4 sheet, picked by which sides carry on as pier or land (north 1,
## east 2, south 4, west 8). The deck lies level with the land; its open front sides hang down to the
## water, over the tiles in front, so there are 8 px below the footprint (MergeBoard.PIER_DROP).
func _make_pier() -> Image:
	var sheet := Image.create(128, 160, false, Image.FORMAT_RGBA8)
	for mask in range(16):
		sheet.blit_rect(_pier_piece(mask), Rect2i(0, 0, 32, 40), Vector2i(mask % 4 * 32, mask / 4 * 40))
	return sheet


func _pier_piece(mask: int) -> Image:
	var img := Image.create(32, 40, false, Image.FORMAT_RGBA8)
	_c = Vector2(16.0, 24.0)
	var open_n := mask & 1 == 0
	var open_e := mask & 2 == 0
	var open_s := mask & 4 == 0
	var open_w := mask & 8 == 0
	# Boards lie across the way you walk: turned round where the pier only runs east to west.
	var turned := (not open_e or not open_w) and open_n and open_s
	# The open front sides: a beam under the deck, then posts standing in the water.
	for x in range(32):
		var left := x < 16
		if not (open_s if left else open_e):
			continue
		var along := x if left else 31 - x
		var edge := 23 + (along + 1) / 2  # The last deck row of this column.
		for k in range(1, 8):
			var col := Color(DECK_SIDE[0 if left else 1])
			if k == 3:
				col = WOOD_LINE
			elif k > 3:
				var post := along % 8 >= 2 and along % 8 <= 4
				if not post:
					if k > 5:
						continue
					col = SEA_SHADE
				elif k == 7:
					col = SEA_FOAM
				elif along % 8 == 4:
					col = col.darkened(0.25)
			_put(img, x, edge + k, col)
	for y in range(16, 32):
		for x in range(32):
			var q := Vector2(float(x) + 0.5, float(y) + 0.5) - _c
			var u := (q.x * 0.5 + q.y) * 0.5
			var v := (q.y - q.x * 0.5) * 0.5
			if absf(u) > 4.0 or absf(v) > 4.0:
				continue
			var w := (u if turned else v) + 4.0
			var board := int(w / 4.0)
			var col := Color(DECK[board])
			if fposmod(w, 4.0) >= 3.0:
				col = DECK[2]
			var d := 9.0  # To the nearest open side.
			for side in [[open_n, v + 4.0], [open_e, 4.0 - u], [open_s, 4.0 - v], [open_w, u + 4.0]]:
				if side[0]:
					d = minf(d, side[1])
			if d < 0.5:
				col = WOOD_LINE
			elif d < 1.5:
				col = DECK_RIM
			_put(img, x, y, col)
	# A mooring post in every outer corner, back to front.
	for corner in [[open_n and open_w, -3.2, -3.2], [open_s and open_w, -3.2, 3.2], [open_n and open_e, 3.2, -3.2], [open_s and open_e, 3.2, 3.2]]:
		if corner[0]:
			_post(img, _p(corner[1], corner[2]), 5)
	return img


## A round post h px tall standing at `at`, with a rope tied round it.
static func _post(img: Image, at: Vector2, h: int) -> void:
	var one := _layer(img)
	var x := floori(at.x) - 1
	var y := floori(at.y)
	_rect(one, x, y - h, x + 1, y, WOOD[1])
	_rect(one, x + 1, y - h + 1, x + 1, y, WOOD[2])
	_rect(one, x, y - h, x + 1, y - h, Color("#F2CD97"))
	_rect(one, x, y - 2, x + 1, y - 2, Color("#FFF6E0"))
	_add(img, one, WOOD_LINE)


## Four 64x80 pictures: water towards the lower left, then towards the lower right; with the banana
## boat at its jetty in the top row, without it (it's out) in the bottom one.
func _make_boat_shop() -> Image:
	var sheet := Image.create(128, 160, false, Image.FORMAT_RGBA8)
	for row in range(2):
		for side in range(2):
			var img := _boat_shop(side == 1, row == 0)
			if side == 1:
				img.flip_x()
			sheet.blit_rect(img, Rect2i(0, 0, 64, 80), Vector2i(side * 64, row * 80))
	return sheet


## Water is on the +v half here. A mirrored one is flipped afterwards, so its left and right shades
## trade places first and the light still comes from the left.
func _boat_shop(mirrored: bool, with_boat: bool) -> Image:
	var img := _canvas(2, 2, 80)
	var l := 1 if mirrored else 0  # Which shade a face on the left takes.
	var r := 1 - l
	var white := [Color("#FFF8E8"), Color("#DCD3C6")]
	var blue := [Color("#3E9BE0"), Color("#2A6FB4")]
	var trim := [Color("#2F6FB8"), Color("#214F8C")]
	var deck_pal := [DECK[0], DECK_SIDE[l], DECK_SIDE[r]]
	var boards := func(across: bool) -> Callable:
		return func(u: float, v: float) -> Color:
			var w := fposmod(u if across else v, 3.0)
			return DECK[2] if w >= 2.25 else DECK[0]

	# The jetty on its posts, then the floor of the land half, in one piece with it.
	var deck := _layer(img)
	for leg in [[4.6, 6.6], [7.2, 6.6], [7.2, 2.4]]:
		var at := _p(leg[0], leg[1], -2.0)
		_rect(deck, floori(at.x) - 1, floori(at.y) - 3, floori(at.x), mini(floori(at.y), 78), WOOD[2])
	_box(deck, 6.0, 3.5, 0.0, 3.4, 7.4, 2, deck_pal, boards.call(false))
	_box(deck, 0.0, -4.0, 0.0, 15.4, 7.6, 2, deck_pal, boards.call(true))
	_add(img, deck, WOOD_LINE)

	# A surfboard standing at the back of the porch.
	var gear := _layer(img)
	var g := _p(5.2, -6.0, 2.0)
	_ball(gear, g.x + 3.0, g.y - 8.0, 2.6, 8.5, [Color("#FF9A8A"), Color("#F2584E"), Color("#C23A3E")])
	_rect(gear, floori(g.x) + 2, floori(g.y) - 15, floori(g.x) + 2, floori(g.y) - 2, Color("#FFF3D8"))
	_add(img, gear, SEA_LINE)

	# The hut: closed walls all round, a window and a life ring towards the water, the door on the porch.
	var u0 := -7.0
	var u1 := 3.4
	var v0 := -7.2
	var v1 := -0.8
	var h := 17.0
	var hut := _layer(img)
	var up := Vector2(0.0, -h)
	_panel(hut, _p(u0, v1, 2.0), _p(u1, v1) - _p(u0, v1), up, func(_s: float, t: float) -> Color:
		return trim[l] if t < 0.14 else (Color(white[l]).darkened(0.09) if fposmod(t * h, 4.0) < 1.0 else white[l]))
	_panel(hut, _p(u1, v1, 2.0), _p(u1, v0) - _p(u1, v1), up, func(_s: float, t: float) -> Color:
		return trim[r] if t < 0.14 else (Color(white[r]).darkened(0.09) if fposmod(t * h, 4.0) < 1.0 else white[r]))
	# The gable over the door.
	var rise := 8.0
	_panel(hut, _p(u1, v1, 2.0 + h), _p(u1, v0) - _p(u1, v1), Vector2(0.0, -rise), func(s: float, t: float) -> Color:
		return white[r] if t < 1.0 - absf(s - 0.5) * 2.0 else Color.TRANSPARENT)
	_add(img, hut, SEA_LINE)
	var front := _p(u1, v1) - _p(u0, v1)
	var glass := func(s: float, t: float) -> Color:
		if s < 0.12 or s > 0.88 or t < 0.12 or t > 0.88:
			return trim[l]
		if absf(s - 0.5) < 0.06:
			return trim[l]
		return Color("#D8F6FF") if fposmod(s * 2.0 + t, 1.0) < 0.35 else Color("#86D3F2")
	_panel(img, _p(u0, v1, 7.0) + front * 0.09, front * 0.42, Vector2(0.0, -9.0), glass)
	var sill := _p(u0, v1, 6.0) + front * 0.06
	_panel(img, sill, front * 0.48, Vector2(0.0, -2.0), func(_s: float, _t: float) -> Color: return DECK_RIM)
	# The ring hangs flat on the slanted wall: each pair of columns sits a pixel lower.
	var ring := _p(u0, v1, 9.0) + front * 0.77 - Vector2(4.0, 6.0)
	var ring_colors := {"K": SEA_LINE, "R": Color("#F2584E"), "W": Color("#FFFFFF")}
	var ring_rows := ["..KKKK..", ".KRRWWK.", "KRRKKWWK", "KRK..KWK", "KWK..KRK", "KWWKKRRK", ".KWWRRK.", "..KKKK.."]
	for x in range(8):
		_stamp(img, ring_rows.map(func(row: String) -> String: return row[x]), floori(ring.x) + x, floori(ring.y) + x / 2, ring_colors)
	var side_wall := _p(u1, v0) - _p(u1, v1)
	_panel(img, _p(u1, v1, 2.0) + side_wall * 0.24, side_wall * 0.54, Vector2(0.0, -13.0), func(s: float, t: float) -> Color:
		if s < 0.15 or s > 0.85 or t > 0.92:
			return SEA_LINE
		if t > 0.5 and t < 0.8 and s > 0.32 and s < 0.7:
			return Color("#BDEBFA")
		if t > 0.36 and t < 0.46 and s < 0.35:
			return Color("#FFD93B")
		return Color("#F2584E") if r == 0 else Color("#D8443F"))

	# A striped gable roof: only the slope towards the water shows.
	var roof := _layer(img)
	var ridge := (v0 + v1) * 0.5
	var out := 0.9  # How far the roof sticks out.
	var top := _p(u0 - out, ridge, 2.0 + h + rise + 1.5)
	var eave := _p(u0 - out, v1 + out, 1.5 + h - 1.0)
	var along := _p(u1 + out, 0.0) - _p(u0 - out, 0.0)
	_panel(roof, top, along, eave - top, func(s: float, t: float) -> Color:
		var stripe := int(s * 7.0) % 2 == 0
		var col: Color = blue[l] if stripe else white[l]
		return col.lightened(0.25) if t < 0.12 else (col.darkened(0.12) if t > 0.8 else col))
	# The edge of the far slope, seen from the gable end.
	var tip := top + along
	var back := _p(u1 + out, v0 - 0.2, 3.0 + h)
	_line(roof, tip, back, blue[r], 2)
	_line(roof, tip + Vector2(0, 1), back + Vector2(0, 1), blue[r], 2)
	_line(roof, tip, eave + along, blue[r], 2)
	_add(img, roof, SEA_LINE)

	# The sign: a big banana on a little stand on the ridge.
	var mid := top + along * 0.5
	var sign_layer := _layer(img)
	_rect(sign_layer, floori(mid.x) - 3, floori(mid.y) - 3, floori(mid.x) - 2, floori(mid.y) + 1, WOOD[1])
	_rect(sign_layer, floori(mid.x) + 2, floori(mid.y) - 1, floori(mid.x) + 3, floori(mid.y) + 3, WOOD[2])
	_add(img, sign_layer, SEA_LINE)
	_banana(img, mid + Vector2(0.0, -17.0), 12.5, 0.12 * PI, 0.88 * PI, 4.0)

	# Mooring posts at the end of the jetty.
	if with_boat:
		var at := _p(-1.8, 4.6) - Vector2(24.0, 24.0)
		img.blend_rect(_boat_frame(true, 0), Rect2i(0, 0, 48, 36), Vector2i(at.round()))
	_post(img, _p(4.9, 6.6, 2.0), 5)
	_post(img, _p(7.1, 6.6, 2.0), 5)
	return img


## A banana lying along an arc of radius `rad` round `c`, from angle a0 to a1, w px thick each side
## in the middle.
static func _banana(img: Image, c: Vector2, rad: float, a0: float, a1: float, w: float) -> void:
	var one := _layer(img)
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var q := Vector2(float(x) + 0.5, float(y) + 0.5) - c
			var a := q.angle()
			if a < a0 or a > a1:
				continue
			var k := (a - a0) / (a1 - a0) * 2.0 - 1.0
			var half := w * sqrt(maxf(1.0 - pow(absf(k), 2.6), 0.0)) + 0.6
			var d := (q.length() - rad) / half
			if absf(d) > 1.0:
				continue
			var col: Color = BANANA[0] if d < -0.45 else (BANANA[2] if d > 0.4 else BANANA[1])
			if absf(k) > 0.93:
				col = Color("#6E8B2E") if k < 0.0 else Color("#7A4A12")
			_put(one, x, y, col)
	_add(img, one, BANANA_LINE)


## Four 48x36 pictures: coming towards the lower right (2 frames of ripples), then going towards the
## upper left. The boat floats on pixel (24, 24).
func _make_banana_boat() -> Image:
	var sheet := Image.create(192, 36, false, Image.FORMAT_RGBA8)
	for i in range(4):
		sheet.blit_rect(_boat_frame(i < 2, i % 2), Rect2i(0, 0, 48, 36), Vector2i(i * 48, 0))
	return sheet


## A blow-up banana lying along u with both ends curling up. Its stem is the bow.
static func _boat_frame(coming: bool, ripple: int) -> Image:
	var img := Image.create(48, 36, false, Image.FORMAT_RGBA8)
	var c := Vector2(24.0, 24.0)
	var bow := 1.0 if coming else -1.0
	# Its shade on the water, with foam round it and a wake behind.
	var steps := 160
	for i in range(steps + 1):
		var k := float(i) / float(steps) * 2.0 - 1.0
		var at := c + Vector2(2.0, 1.0) * 5.0 * k + Vector2(0.0, 2.0)
		var half := 4.6 * sqrt(maxf(1.0 - pow(absf(k), 3.0), 0.0))
		for y in range(floori(at.y - half * 0.6), ceili(at.y + half * 0.75)):
			_put(img, floori(at.x), y, Color(0.05, 0.25, 0.5, 0.4))
	for i in range(9):
		var k := (float(i) - 4.0) / 4.0
		if (i + ripple) % 3 == 0:
			continue
		var at := c + Vector2(2.0, 1.0) * 4.6 * k + Vector2(-3.0, 5.0 - absf(k))
		_rect(img, floori(at.x), floori(at.y), floori(at.x) + 1, floori(at.y), SEA_FOAM)
	for i in range(3):
		var at := c - Vector2(2.0, 1.0) * bow * (6.2 + 1.2 * float(i) + 0.6 * float(ripple)) + Vector2(0.0, 2.0)
		for s in [-1.0, 1.0]:
			var p: Vector2 = at + Vector2(-2.0, 1.0) * s * (0.8 + 0.7 * float(i))
			if (i + ripple) % 2 == 0 or i == 0:
				_rect(img, floori(p.x), floori(p.y), floori(p.x) + 1, floori(p.y), SEA_FOAM)
	# The banana, drawn as discs from the far end to the near one.
	var one := _layer(img)
	for shade in range(3):
		for i in range(steps + 1):
			var k := float(i) / float(steps) * 2.0 - 1.0
			var at := c + Vector2(2.0, 1.0) * 5.6 * k + Vector2(0.0, -1.0 - 6.0 * pow(absf(k), 2.6))
			var rad := 4.2 * sqrt(maxf(1.0 - pow(absf(k), 3.2), 0.0)) + 0.9
			match shade:
				0: _ellipse(one, at.x, at.y, rad, rad, BANANA[2])
				1: _ellipse(one, at.x - 0.2, at.y - 0.9, rad * 0.95, maxf(rad - 1.0, 0.8), BANANA[1])
				2:
					if absf(k) < 0.8:
						_ellipse(one, at.x - 0.6, at.y - rad * 0.55, rad * 0.5, 0.9, BANANA[0])
	for end in [-1.0, 1.0]:
		var at: Vector2 = c + Vector2(2.0, 1.0) * 5.8 * end + Vector2(0.0, -7.5)
		var col := Color("#7FA23A") if end == bow else Color("#7A4A12")
		_rect(one, floori(at.x) - 1, floori(at.y) - (3 if end == bow else 1), floori(at.x), floori(at.y), col)
	_add(img, one, BANANA_LINE)
	return img


## The life rings cats take from the Lifebuoy Ring Center, in the order of the rows of life_rings.png: red
## and white, a slice of watermelon, yellow and blue. Each is light, main, dark, then the same for the patches
## in between.
const RINGS := [
	[Color("#FF8A7D"), Color("#F2584E"), Color("#C23A3E"), Color("#FFFFFF"), Color("#FFF6EA"), Color("#D8CEC8")],
	[Color("#FF8C9C"), Color("#F9566F"), Color("#CF3553"), Color("#8FDB62"), Color("#4DAF4A"), Color("#2C7F3C")],
	[Color("#FFF08A"), Color("#FFD23B"), Color("#E09A1F"), Color("#7CCBF5"), Color("#3E9BE0"), Color("#2A6FB4")],
]
const RING_LINE := Color("#4A2530")


## A life ring `rx` by `ry` px to its outer edge round `c`, with a hole `hole` times as big. `slope` hangs it
## flat on a wall that goes down by that much per pixel. `part`: 0 all of it, -1 the far half, 1 the near half.
static func _life_ring(img: Image, c: Vector2, rx: float, ry: float, hole: float, ring: int, slope := 0.0, part := 0) -> void:
	var pal: Array = RINGS[ring]
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var q := Vector2(float(x) + 0.5, float(y) + 0.5) - c
			q.y -= floorf(q.x * slope)
			if (part < 0 and q.y >= 0.0) or (part > 0 and q.y < 0.0):
				continue
			var d := Vector2(q.x / rx, q.y / ry)
			if d.length() > 1.0 or Vector2(q.x / (rx * hole), q.y / (ry * hole)).length() < 1.0:
				continue
			var patch := posmod(roundi(d.angle() / (PI * 0.25)), 2) == 0
			var lit := d.dot(Vector2(0.5, 0.85))
			# The tube is round: bright along the top of its outside, dark underneath.
			var tone := 0 if lit < -0.45 else (2 if lit > 0.8 else 1)
			_put(img, x, y, pal[tone + (3 if patch else 0)])


## The Lifebuoy Ring Center (2x1): a closed little beach hut with rings hanging on the long front wall, the
## door in the gable end, a big ring on the roof and more rings lying ready on the deck.
func _make_ring_center() -> Image:
	var img := _canvas(2, 1, 72)
	var white := [Color("#FFF8E8"), Color("#DCD3C6")]
	var teal := [Color("#35B8A8"), Color("#23897F")]
	var deck := _layer(img)
	_box(deck, 0.0, 0.0, 0.0, 15.0, 7.0, 2, [DECK[0], DECK_SIDE[0], DECK_SIDE[1]], func(u: float, _v: float) -> Color:
		return DECK[2] if fposmod(u, 3.0) >= 2.25 else DECK[0])
	_add(img, deck, WOOD_LINE)

	var u0 := -7.0
	var u1 := 3.4
	var v0 := -3.2
	var v1 := 1.5
	var h := 18.0
	var hut := _layer(img)
	var up := Vector2(0.0, -h)
	var boards := func(side: int) -> Callable:
		return func(_s: float, t: float) -> Color:
			if t < 0.13:
				return teal[side]
			return Color(white[side]).darkened(0.07) if fposmod(t * h, 4.0) < 1.0 else white[side]
	_panel(hut, _p(u0, v1, 2.0), _p(u1, v1) - _p(u0, v1), up, boards.call(0))
	_panel(hut, _p(u1, v1, 2.0), _p(u1, v0) - _p(u1, v1), up, boards.call(1))
	var rise := 6.0
	_panel(hut, _p(u1, v1, 2.0 + h), _p(u1, v0) - _p(u1, v1), Vector2(0.0, -rise), func(s: float, t: float) -> Color:
		return white[1] if t < 1.0 - absf(s - 0.5) * 2.0 else Color.TRANSPARENT)
	_add(img, hut, SEA_LINE)

	# Two rings on their pegs.
	var front := _p(u1, v1) - _p(u0, v1)
	for i in range(2):
		var one := _layer(img)
		var at := (_p(u0, v1, 9.0) + front * (0.23 + 0.46 * float(i))).floor()
		_life_ring(one, at, 4.7, 4.9, 0.5, i, 0.5)
		_add(img, one, RING_LINE)
	var wall := _p(u1, v0) - _p(u1, v1)
	_panel(img, _p(u1, v1, 2.0) + wall * 0.3, wall * 0.6, Vector2(0.0, -13.0), func(s: float, t: float) -> Color:
		if s < 0.17 or s > 0.83 or t > 0.92:
			return SEA_LINE
		return Color("#BDEBFA") if t > 0.52 and t < 0.8 and s > 0.32 and s < 0.7 else Color("#FF9A3D"))

	# The striped roof: only the slope over the rings shows.
	var roof := _layer(img)
	var out := 0.8
	var top := _p(u0 - out, (v0 + v1) * 0.5, 2.0 + h + rise + 1.5)
	var eave := _p(u0 - out, v1 + out, h + 0.5)
	var along := _p(u1 + out, 0.0) - _p(u0 - out, 0.0)
	_panel(roof, top, along, eave - top, func(s: float, t: float) -> Color:
		var col: Color = teal[0] if int(s * 7.0) % 2 == 0 else white[0]
		return col.lightened(0.25) if t < 0.14 else (col.darkened(0.12) if t > 0.8 else col))
	var tip := top + along
	var back := _p(u1 + out, v0 - 0.2, 2.5 + h)
	for k in range(2):
		_line(roof, tip + Vector2(0, k), back + Vector2(0, k), teal[1], 2)
	_line(roof, tip, eave + along, teal[1], 2)
	_add(img, roof, SEA_LINE)

	# The sign: a big ring standing on the ridge.
	var mid := top + along * 0.5
	var peg := _layer(img)
	_rect(peg, floori(mid.x) - 3, floori(mid.y) - 4, floori(mid.x) - 2, floori(mid.y) - 1, WOOD[1])
	_rect(peg, floori(mid.x) + 2, floori(mid.y) - 2, floori(mid.x) + 3, floori(mid.y) + 1, WOOD[2])
	_add(img, peg, SEA_LINE)
	var big := _layer(img)
	_life_ring(big, (mid + Vector2(0.0, -9.0)).floor(), 8.0, 7.6, 0.42, 0, 0.5)
	_add(img, big, RING_LINE)

	# Two rings lying ready on the porch.
	for i in range(2):
		var one := _layer(img)
		_life_ring(one, _p(5.9, 0.9, 3.6 + 3.0 * float(i)).floor(), 5.0, 2.7, 0.4, 2 - 2 * i)
		_add(img, one, RING_LINE)
	return img


## The rings as cats wear them, in 24x20 frames like theirs (see MergeRings, which puts the two together): the
## far half (behind the cat), the near half (in front of it) and two frames of ripples. A row for each of RINGS.
func _make_life_rings() -> Image:
	var sheet := Image.create(96, 20 * RINGS.size(), false, Image.FORMAT_RGBA8)
	var at := Vector2(11.0, 12.0)
	for ring in range(RINGS.size()):
		var whole := Image.create(24, 20, false, Image.FORMAT_RGBA8)
		_life_ring(whole, at, 8.6, 4.4, 0.55, ring)
		_outline(whole, RING_LINE)
		for y in range(20):
			for x in range(24):
				var col := whole.get_pixel(x, y)
				if col.a > 0.0:
					sheet.set_pixel(x + (0 if y < int(at.y) else 24), y + ring * 20, col)
		for i in range(2):
			for spot in [[2, 16, 3], [7, 18, 4], [14, 18, 3], [19, 16, 2], [0, 13, 2], [22, 13, 2]]:
				var x: int = int(spot[0]) + (i if int(spot[0]) > 10 else -i)
				for k in range(int(spot[2]) - i):
					if x + k >= 0 and x + k < 24:
						sheet.set_pixel(48 + i * 24 + x + k, ring * 20 + int(spot[1]), SEA_FOAM)
	return sheet


# --- Forest, Pine Tree and Apple Orchard -------------------------------------------------------

const TREE_LINE := Color("#173A26")
const EARTH := [Color("#A3713F"), Color("#8A5A34"), Color("#6B4226")]
## Needles, lit side and dark side: highlight, light, main, tips.
const NEEDLES := [Color("#7CCB58"), Color("#4DA548"), Color("#33853F"), Color("#1F5E38")]
const NEEDLES_BLUE := [Color("#6CC48C"), Color("#3C9A6C"), Color("#28785A"), Color("#194F43")]
## Leaves, as _leaf_bunch wants them.
const OAK := [Color("#D2F07C"), Color("#93D354"), Color("#5DB046"), Color("#38853C"), Color("#1D5533")]
const BEECH := [Color("#B4EC86"), Color("#6CC65C"), Color("#409E4C"), Color("#297540"), Color("#184A34")]


## One tier of a pine: a skirt of boughs from its tip at (x, top) to `half` px wide at `low`, its
## hem drooping in points. Lit from the left, shaded under the tier above.
static func _tier(img: Image, x: float, top: float, low: float, half: float, pal: Array) -> void:
	for px in range(floori(x - half) - 1, ceili(x + half) + 1):
		var dx := (float(px) + 0.5 - x) / half
		if absf(dx) > 1.0:
			continue
		var comb := posmod(px - floori(x) + 1, 4)
		var tooth: int = [0, 1, 3, 1][comb]
		var from := roundi(top + (low - top) * pow(absf(dx), 0.9) * 0.8)
		# The hem sweeps up a little toward the outer tips.
		var to := roundi(low - 2.6 * dx * dx) + (tooth if absf(dx) < 0.86 else 0)
		for y in range(from, to + 1):
			var k := 1 if dx < -0.2 else (2 if dx < 0.55 else 3)
			var up := to - y
			if up < 1:
				k = 3
			elif comb == 2 and up < 5 and dx < 0.6:
				k = 0 if dx < 0.1 else 1  # Light along each bough.
			elif comb == 0 and up < 4:
				k = mini(k + 1, 3)
			_put(img, px, y, pal[k])


## A pine standing at (x, y), `tall` px high and `half` px wide to each side at the bottom.
func _fir(img: Image, x: float, y: float, tall: float, half: float, pal: Array) -> void:
	var wood := _layer(img)
	_limb(wood, Vector2(x, y), Vector2(x + 1.0, y - 5.0), Vector2(x, y - tall * 0.4), 2.6, 1.2, BARK)
	_add(img, wood, WOOD_LINE)
	# Tiers from the ground up, each over the one below with its shadow on it.
	var tree := _layer(img)
	var rows := clampi(roundi(tall / 9.0), 4, 6)
	var step := (tall - 9.0) / (float(rows) + 0.5)
	for i in range(rows):
		var low := y - 6.0 - step * float(i)
		var wide := half * (1.0 - 0.62 * float(i) / float(rows - 1))
		if i > 0:
			for px in range(floori(x - wide) + 1, ceili(x + wide) - 1):
				var dx := (float(px) + 0.5 - x) / wide
				for y1 in range(roundi(low - 2.0), roundi(low - 2.6 * dx * dx) + 4):
					if tree.get_pixel(px, y1).a > 0.5:
						tree.set_pixel(px, y1, pal[3])
		_tier(tree, x, low - step * 1.5, low, wide, pal)
	_add(img, tree, TREE_LINE)


## A broadleaf tree rooted at (x, y): a bending trunk under bunches of leaves [dx, dy, size].
func _leafy(img: Image, x: float, y: float, lean: float, tall: float, bunches: Array, pal: Array, thick: float = 2.6) -> void:
	var wood := _layer(img)
	var top := Vector2(x + lean * 0.3, y - tall)
	_limb(wood, Vector2(x - 1.0, y - 2.0), Vector2(x - 3.5, y - 1.0), Vector2(x - 6.0, y + 1.0), 1.4, 0.5, BARK)
	_limb(wood, Vector2(x + 1.0, y - 2.0), Vector2(x + 3.5, y - 1.0), Vector2(x + 6.0, y + 1.0), 1.4, 0.5, BARK)
	_limb(wood, Vector2(x, y), Vector2(x + lean, y - tall * 0.5), top, thick, thick * 0.6, BARK)
	_add(img, wood, WOOD_LINE)
	var crown := _layer(img)
	for b in bunches:
		_leaf_bunch(crown, Vector2(x + float(b[0]), y + float(b[1])), b[2], pal)
	_add(img, crown, TREE_LINE)


## A low fern or shrub.
static func _shrub(img: Image, x: float, y: float, r: float, pal: Array) -> void:
	var one := _layer(img)
	for o in [[-r * 0.8, 0.0, r * 0.75], [r * 0.8, 0.3, r * 0.75], [0.0, -r * 0.35, r]]:
		_leaf_bunch(one, Vector2(x + float(o[0]), y + float(o[1])), o[2], pal)
	_add(img, one, TREE_LINE)


## A toadstool standing at (x, y).
static func _toadstool(img: Image, x: int, y: int) -> void:
	var one := _layer(img)
	_stamp(one, [".RRR.", "RWRRr", "RRRWr", ".cCc.", "..Cc."], x - 2, y - 4, {"R": Color("#F2524A"), "r": Color("#B92C34"), "W": Color.WHITE, "C": Color("#FFF1DA"), "c": Color("#D8BE9C")})
	_add(img, one, WOOD_LINE)


## The Forest (2x2): tall pines and leafy trees crowded together over mossy ground.
func _make_forest() -> Image:
	var img := _canvas(2, 2, 84)
	var ground := _layer(img)
	_box(ground, 0.0, 0.0, 0.0, 14.8, 14.8, 2, [Color("#4E8F3E"), EARTH[1], EARTH[2]], func(u: float, v: float) -> Color:
		# Patches of moss on the dark forest floor.
		return Color("#64A848") if sin(u * 1.3 + 0.6) * cos(v * 1.1 - 0.4) > 0.3 else Color("#4E8F3E")
	)
	_add(img, ground, TREE_LINE)
	_fir(img, 33.0, 54.0, 50.0, 12.5, NEEDLES_BLUE)
	_leafy(img, 14.0, 64.0, -4.0, 18.0, [[4.0, -34.0, 6.5], [-3.0, -31.0, 6.5], [9.0, -27.0, 6.0], [-6.0, -23.0, 5.5], [3.0, -24.0, 7.0], [8.0, -19.0, 5.0], [-1.0, -18.0, 5.5]], OAK)
	_leafy(img, 50.0, 64.0, 4.0, 18.0, [[-3.0, -35.0, 6.5], [4.0, -31.0, 6.5], [-8.0, -27.0, 6.0], [6.0, -23.0, 5.5], [-3.0, -25.0, 7.0], [-8.0, -19.0, 5.0], [1.0, -18.0, 5.5]], BEECH)
	_shrub(img, 33.0, 60.0, 4.4, LEAVES)
	_fir(img, 24.0, 72.0, 38.0, 10.0, NEEDLES)
	_fir(img, 42.0, 72.5, 33.0, 9.5, NEEDLES_BLUE)
	_shrub(img, 11.0, 67.5, 3.0, BEECH)
	_shrub(img, 53.5, 67.5, 3.0, OAK)
	_shrub(img, 34.0, 76.5, 3.0, OAK)
	# Ferns and grass break up the edge of the ground.
	for f in [[5.5, 65.5, 2.0], [19.0, 73.0, 2.4], [46.0, 73.5, 2.2], [58.0, 65.5, 2.0]]:
		_shrub(img, f[0], f[1], f[2], LEAVES)
	_toadstool(img, 28, 79)
	_toadstool(img, 40, 78)
	return img


func _make_pine() -> Image:
	var img := _canvas(1, 1, 60)
	var mound := _layer(img)
	_ellipse(mound, 16.0, 53.3, 8.5, 3.6, EARTH[1])
	_ellipse(mound, 15.5, 52.6, 7.6, 2.8, EARTH[0])
	_add(img, mound, WOOD_LINE)
	_fir(img, 16.0, 53.0, 47.0, 14.0, NEEDLES)
	return img


## Where each tree of the orchard stands, how it leans, its bunches of leaves [dx, dy, size] from
## the foot of its trunk and its apples [dx, dy]: back, left, right, front.
const ORCHARD_TREES := [
	{"at": Vector2(-4.5, -4.5), "lean": 2.0, "bunches": [[-1.0, -27.0, 5.0], [-6.5, -22.0, 4.2], [6.0, -22.5, 4.4], [0.5, -20.5, 5.0], [-5.0, -16.5, 4.0], [5.5, -16.5, 4.0], [0.0, -14.5, 4.0]],
		"apples": [[-2, -27], [-7, -21], [6, -23], [1, -19], [-4, -15], [6, -15]]},
	{"at": Vector2(-4.5, 3.75), "lean": -3.0, "bunches": [[1.0, -25.5, 4.8], [-5.0, -21.5, 4.4], [6.0, -20.0, 4.2], [0.5, -18.5, 5.0], [-5.5, -15.0, 3.6], [4.5, -14.5, 4.0]],
		"apples": [[2, -26], [-6, -21], [6, -19], [0, -17], [-6, -14]]},
	{"at": Vector2(3.75, -4.5), "lean": 3.0, "bunches": [[-1.0, -25.5, 4.8], [5.0, -21.5, 4.4], [-6.0, -20.0, 4.2], [-0.5, -18.5, 5.0], [5.5, -15.0, 3.6], [-4.5, -14.5, 4.0]],
		"apples": [[-2, -26], [5, -22], [-6, -19], [0, -17], [5, -14]]},
	{"at": Vector2(3.75, 3.75), "lean": 2.5, "bunches": [[0.0, -25.5, 5.0], [-5.5, -20.5, 4.4], [5.5, -21.0, 4.4], [0.0, -18.5, 5.0], [-4.5, -14.5, 3.8], [4.5, -14.5, 3.8]],
		"apples": [[-1, -26], [-6, -20], [6, -21], [1, -18], [-4, -14], [5, -13]]},
]


## Four apple trees, one on each tile, on a mown lawn with a low fence along the two back edges.
## The front edges stay open: that's where the cats stand and catch apples.
func _make_orchard() -> Image:
	var img := _canvas(2, 2, 62)
	var lawn := _layer(img)
	_box(lawn, 0.0, 0.0, 0.0, 14.6, 14.6, 1, [Color("#A6E873"), Color("#4E9A3C"), Color("#3E8233")], func(u: float, _v: float) -> Color:
		return Color("#A6E873") if posmod(floori((u + 7.5) / 2.5), 2) == 0 else Color("#93DB62")
	)
	_add(img, lawn, Color("#2B7440"))
	var fence := _layer(img)
	var white := [Color("#FFF4E8"), Color("#E6D9C6"), Color("#C9B9A2")]
	for a in [-6.5, 0.0, 6.5]:
		_box(fence, a, -6.75, 1.0, 1.2, 1.2, 9, white)
		_box(fence, -6.75, a, 1.0, 1.2, 1.2, 9, white)
	for z in [[5, 6, 1], [7, 7, 0]]:
		_face(fence, true, -6.75, -6.5, 6.5, z[0], z[1], white[z[2]])
		_face(fence, false, -6.75, -6.5, 6.5, z[0], z[1], white[z[2] * 2])
	_add(img, fence, Color("#5A3420"))
	for t in ORCHARD_TREES:
		var c := _p((t["at"] as Vector2).x, (t["at"] as Vector2).y, 1.0)
		var soil := _layer(img)
		_ellipse(soil, c.x, c.y, 7.6, 3.4, EARTH[1])
		_ellipse(soil, c.x - 0.5, c.y - 0.6, 6.8, 2.6, EARTH[0])
		img.blend_rect(soil, Rect2i(Vector2i.ZERO, soil.get_size()), Vector2i.ZERO)
	for t in ORCHARD_TREES:
		var c := _p((t["at"] as Vector2).x, (t["at"] as Vector2).y, 1.0)
		_leafy(img, c.x, c.y, t["lean"], 14.0, t["bunches"], LEAVES, 2.1)
		for a in t["apples"]:
			_apple(img, floori(c.x) + int(a[0]), floori(c.y) + int(a[1]))
	return img


## A little apple: a 3x3 with a shine, a dark underside and a stalk.
static func _apple(img: Image, x: int, y: int) -> void:
	_rect(img, x - 1, y - 1, x + 1, y + 1, Color("#E8404A"))
	_put(img, x - 1, y - 1, Color("#FFA39B"))
	_rect(img, x, y + 1, x + 1, y + 1, Color("#B3283A"))
	_put(img, x + 1, y, Color("#B3283A"))
	_put(img, x, y - 2, TREE_LINE)
