extends SceneTree

## Generates the skewer mini-game pixel art into res://assets/skewer/. The game is seen from
## above: skewers stand up the screen (tip at the top, handle at the bottom) and lie on grill pots.
##   food.png      7 food pieces, 16x16 each, left to right in FOODS order
##   stick.png     a bare wooden skewer, 16x56, the stick running down columns 7-8
##   skewers.png   7 full skewers (stick + 3 pieces), 16x56 each, left to right in FOODS order
##   grill_pot.png a charcoal grill pot, 72x62, with room for 3 skewers side by side (POT_SLOTS)
## Run from the project folder:
##   godot --headless --path . --script res://tools/generate_skewer_assets.gd
## Pass `-- --only=food.png` (comma-separated) to redraw only some files, so PNGs touched up by
## hand stay as they are.

const OUT_DIR := "res://assets/skewer/"
const PIECE := 16
const STICK_H := 56
## Where the 3 pieces sit on a full skewer (top edge y of each 16 px piece).
const PIECE_YS := [3, 16, 29]
## Order of the foods in every sheet (same order as the food ids in the game).
const FOODS := ["shrimp", "lobster", "fish", "sausage", "broccoli", "pepper", "cucumber"]

const STICK_LIGHT := Color("#EED3A0")
const STICK_DARK := Color("#C49A62")
const STICK_LINE := Color("#7A5230")

## Grill pot: canvas size, and the top-left corner of each skewer's 16x56 spot on it.
const POT_W := 72
const POT_H := 62
const POT_SLOTS := [Vector2i(10, 4), Vector2i(28, 4), Vector2i(46, 4)]
const IRON_OUTLINE := Color("#15171B")
const IRON_TOP := Color("#4A505C")
const IRON_LIGHT := Color("#6E7684")
const IRON_FRONT := Color("#2A2D34")
const IRON_FRONT_LIGHT := Color("#3C4049")
const COAL_BED := Color("#4A1C16")
const COAL_RED := Color("#C8412A")
const COAL_ORANGE := Color("#FF8A2E")
const COAL_HOT := Color("#FFD84A")
const GRATE := Color("#23262C")
const GRATE_LIGHT := Color("#5A606C")

var _only: PackedStringArray = []


func _init() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):
			_only = arg.substr(7).split(",", false)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var pieces: Array[Image] = []
	for f in FOODS:
		pieces.append(_piece(f))
	var food := _blank(PIECE * FOODS.size(), PIECE)
	for i in range(pieces.size()):
		food.blend_rect(pieces[i], Rect2i(0, 0, PIECE, PIECE), Vector2i(i * PIECE, 0))
	_save(food, "food.png")
	var stick := _stick()
	_save(stick, "stick.png")
	var sheet := _blank(PIECE * FOODS.size(), STICK_H)
	for i in range(pieces.size()):
		sheet.blend_rect(_skewer(stick, pieces[i]), Rect2i(0, 0, PIECE, STICK_H), Vector2i(i * PIECE, 0))
	_save(sheet, "skewers.png")
	_save(_grill_pot(), "grill_pot.png")
	print("Skewer assets written to ", OUT_DIR)
	quit()


## A full skewer: the stick with 3 pieces threaded on it (lower pieces in front).
static func _skewer(stick: Image, piece: Image) -> Image:
	var img := stick.duplicate() as Image
	for y in PIECE_YS:
		img.blend_rect(piece, Rect2i(0, 0, PIECE, PIECE), Vector2i(0, y))
	return img


func _save(img: Image, file_name: String) -> void:
	if not _only.is_empty() and not _only.has(file_name):
		return
	var err := img.save_png(ProjectSettings.globalize_path(OUT_DIR + file_name))
	if err != OK:
		push_error("Could not save %s (%d)" % [file_name, err])


static func _blank(w: int, h: int) -> Image:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return img


## Outlines every opaque pixel that touches a transparent one in a darker shade of its own
## colour (a soft, coloured outline instead of black).
static func _outline(img: Image, amount := 0.55) -> void:
	var src := img.duplicate() as Image
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var c := src.get_pixel(x, y)
			if c.a < 0.5:
				continue
			for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx: int = x + o.x
				var ny: int = y + o.y
				if nx < 0 or ny < 0 or nx >= img.get_width() or ny >= img.get_height() or src.get_pixel(nx, ny).a < 0.5:
					img.set_pixel(x, y, c.darkened(amount))
					break


## Light from the top left: returns light, mid or dark by where (dx, dy) sits from a shape's
## centre, relative to its size r.
static func _shade(dx: float, dy: float, r: float, light: Color, mid: Color, dark: Color) -> Color:
	var s := (dx + dy) / maxf(r, 0.001)
	if s < -0.75:
		return light
	if s > 0.7:
		return dark
	return mid


static func _in_ellipse(x: float, y: float, cx: float, cy: float, rx: float, ry: float) -> bool:
	var dx := (x - cx) / rx
	var dy := (y - cy) / ry
	return dx * dx + dy * dy <= 1.0


func _piece(food: String) -> Image:
	var img := _blank(PIECE, PIECE)
	match food:
		"shrimp":
			_draw_shrimp(img)
		"lobster":
			_draw_lobster(img)
		"fish":
			_draw_fish(img)
		"sausage":
			_draw_sausage(img)
		"broccoli":
			_draw_broccoli(img)
		"pepper":
			_draw_pepper(img)
		"cucumber":
			_draw_cucumber(img)
	return img


## Curled shrimp: a thick C of pink-orange segments with pale stripes, open to the right, and
## a fanned tail at the bottom end.
func _draw_shrimp(img: Image) -> void:
	var light := Color("#FFB59A")
	var mid := Color("#FF8A65")
	var dark := Color("#E0603F")
	var stripe := Color("#FFE0D2")
	var c := Vector2(8.0, 7.5)
	for y in range(PIECE):
		for x in range(PIECE):
			var d := Vector2(float(x) + 0.5, float(y) + 0.5) - c
			var r := d.length()
			var ang := rad_to_deg(atan2(d.y, d.x))  # 0 = right, 90 = down
			if r < 2.2 or r > 6.6:
				continue
			if ang > -40.0 and ang < 55.0:
				continue
			# Thinner towards the tail (bottom end of the C).
			if ang > 55.0 and ang < 110.0 and r < 3.4:
				continue
			var col := _shade(d.x, d.y, 6.0, light, mid, dark)
			if r > 3.2 and posmod(int(floor((ang + 180.0) / 38.0)), 2) == 0 and r < 5.8:
				col = stripe if col != dark else mid
			img.set_pixel(x, y, col)
	# Tail fan, hanging off the lower end.
	var tail := [Vector2i(11, 11), Vector2i(12, 11), Vector2i(13, 10), Vector2i(12, 12), Vector2i(13, 12), Vector2i(14, 12), Vector2i(13, 13), Vector2i(14, 11), Vector2i(11, 12)]
	for p in tail:
		img.set_pixel(p.x, p.y, Color("#E8503A"))
	img.set_pixel(13, 11, Color("#FF7A55"))
	# Head end: a dark eye dot.
	img.set_pixel(12, 3, Color("#3A1A14"))
	_outline(img)


## Small red lobster, drawn pixel by pixel: two open claws held up, eyes, a segmented tail.
const LOBSTER_MAP := [
	".oo.oo....oo.oo.",
	"oLMoLMo..oLMoMDo",
	"oLMMMMo..oMMMMDo",
	"oMMMMDo..oMMMMDo",
	".oMMDo....oMMDo.",
	"..oDDo....oDDo..",
	"...oDDooooDDo...",
	"....oMLMMMMo....",
	"....oLEMMEMo....",
	"....oLMMMMDo....",
	".....oDDDDo.....",
	".....oMMMDo.....",
	".....oDDDDo.....",
	".....oMMMDo.....",
	"....oMDDDDMo....",
	"....oooooooo....",
]


func _draw_lobster(img: Image) -> void:
	var pal := {"o": Color("#6A1414"), "L": Color("#FF7A6E"), "M": Color("#E8423F"), "D": Color("#B02A2A"), "E": Color("#1E1210")}
	for y in range(LOBSTER_MAP.size()):
		var row: String = LOBSTER_MAP[y]
		for x in range(row.length()):
			if pal.has(row[x]):
				img.set_pixel(x, y, pal[row[x]])


## Big red fish: a plump body with a pale belly, a forked tail, a fin, an eye and grill marks.
func _draw_fish(img: Image) -> void:
	var light := Color("#FF6F5E")
	var mid := Color("#E23B36")
	var dark := Color("#A82828")
	var belly := Color("#FFC2B0")
	for y in range(PIECE):
		for x in range(PIECE):
			var fx := float(x) + 0.5
			var fy := float(y) + 0.5
			var col := Color(0, 0, 0, 0)
			if _in_ellipse(fx, fy, 6.5, 8.0, 5.8, 4.4):
				col = _shade(fx - 6.5, fy - 8.0, 4.5, light, mid, dark)
				if fy > 9.6 and fx < 10.0:
					col = belly
				# Two grill marks across the side.
				var g := fx + fy * 0.6
				if (absf(g - 12.6) < 0.6 or absf(g - 16.4) < 0.6) and fy < 10.5:
					col = Color("#6A2418")
			# Forked tail on the right.
			var tx := fx - 11.5
			if tx > 0.0 and tx < 4.2 and absf(fy - 8.0) < 0.6 + tx * 0.9 and not (tx > 2.6 and absf(fy - 8.0) < 1.2):
				col = mid if absf(fy - 8.0) < 1.8 else dark
			# Top fin.
			if fy > 2.5 and fy < 4.5 and fx > 5.0 and fx < 9.0 - (4.5 - fy):
				col = dark
			if col.a > 0.0:
				img.set_pixel(x, y, col)
	img.set_pixel(3, 7, Color.WHITE)
	img.set_pixel(3, 6, Color.WHITE)
	img.set_pixel(4, 7, Color("#1E1210"))
	_outline(img)


## Sausage chunk: a rounded log with a shine along the top and dark grill marks.
func _draw_sausage(img: Image) -> void:
	var light := Color("#E89070")
	var mid := Color("#C0603E")
	var dark := Color("#8E3E26")
	for y in range(PIECE):
		for x in range(PIECE):
			var fx := float(x) + 0.5
			var fy := float(y) + 0.5
			# Capsule: a box with round ends.
			var px := clampf(fx, 4.5, 11.5)
			if Vector2(fx - px, fy - 8.0).length() > 4.2:
				continue
			var col := mid
			if fy < 6.2:
				col = light
			elif fy > 10.2:
				col = dark
			var g := fx - fy * 0.5
			if absf(g - 2.6) < 0.55 or absf(g - 6.6) < 0.55 or absf(g - 10.6) < 0.55:
				if fy > 5.0 and fy < 11.0:
					col = Color("#5A2414")
			img.set_pixel(x, y, col)
	img.set_pixel(5, 5, Color("#FFC8B0"))
	img.set_pixel(6, 5, Color("#FFC8B0"))
	_outline(img)


## Broccoli: a bumpy floret of three clumps on a pale stalk.
func _draw_broccoli(img: Image) -> void:
	var light := Color("#7ED35E")
	var mid := Color("#4CAF3A")
	var dark := Color("#2E7A32")
	var stem := Color("#C8E68E")
	var stem_dark := Color("#9CC46A")
	for y in range(PIECE):
		for x in range(PIECE):
			var fx := float(x) + 0.5
			var fy := float(y) + 0.5
			var col := Color(0, 0, 0, 0)
			if fy > 8.5 and fy < 15.0 and absf(fx - 8.0) < 1.8 + (fy - 8.5) * 0.05:
				col = stem if fx < 8.5 else stem_dark
			for blob in [Vector3(4.6, 7.0, 3.4), Vector3(11.4, 7.0, 3.4), Vector3(8.0, 4.8, 4.2)]:
				if Vector2(fx - blob.x, fy - blob.y).length() <= blob.z:
					col = _shade(fx - blob.x, fy - blob.y, blob.z, light, mid, dark)
			if col.a > 0.0:
				img.set_pixel(x, y, col)
	# Little bud dots.
	for p in [Vector2i(6, 3), Vector2i(9, 2), Vector2i(3, 6), Vector2i(12, 5), Vector2i(8, 6), Vector2i(5, 8), Vector2i(11, 8)]:
		img.set_pixel(p.x, p.y, Color("#A8E67C") if (p.x + p.y) % 2 == 0 else dark)
	_outline(img)


## Green pepper: a small glossy bell pepper with three lobes at the bottom and a stalk on top.
func _draw_pepper(img: Image) -> void:
	var light := Color("#6CCB4A")
	var mid := Color("#3E9A3A")
	var dark := Color("#2A6E2A")
	for y in range(PIECE):
		for x in range(PIECE):
			var fx := float(x) + 0.5
			var fy := float(y) + 0.5
			var col := Color(0, 0, 0, 0)
			for lobe in [Vector2(4.8, 9.0), Vector2(11.2, 9.0), Vector2(8.0, 9.6)]:
				if fy > 3.4 and _in_ellipse(fx, fy, lobe.x, lobe.y, 3.1, 5.4):
					col = _shade(fx - lobe.x, fy - lobe.y, 3.6, light, mid, dark)
			# Creases between the lobes.
			if col.a > 0.0 and fy > 9.0 and (absf(fx - 6.4) < 0.5 or absf(fx - 9.6) < 0.5):
				col = dark
			if col.a > 0.0:
				img.set_pixel(x, y, col)
	# Stalk: a little cap and a bent stem.
	for p in [Vector2i(6, 3), Vector2i(7, 3), Vector2i(8, 3), Vector2i(9, 3), Vector2i(7, 2), Vector2i(8, 2), Vector2i(8, 1), Vector2i(9, 0)]:
		img.set_pixel(p.x, p.y, Color("#7A9A3A") if p.y < 3 else Color("#2E5A24"))
	# Shine on the left lobe.
	for p in [Vector2i(3, 6), Vector2i(3, 7), Vector2i(3, 8), Vector2i(4, 5)]:
		img.set_pixel(p.x, p.y, Color("#E8FFD8"))
	_outline(img)


## Cucumber slice, seen face on: a dark green rind, pale flesh and a ring of seeds.
func _draw_cucumber(img: Image) -> void:
	var rind := Color("#2E7A32")
	var flesh := Color("#C8EC8E")
	var flesh_edge := Color("#9ED46A")
	var core := Color("#9ACB66")
	var seed := Color("#F4F8D8")
	for y in range(PIECE):
		for x in range(PIECE):
			var d := Vector2(float(x) + 0.5 - 8.0, float(y) + 0.5 - 8.0)
			var r := d.length()
			if r > 6.8:
				continue
			var col := flesh
			if r > 5.6:
				col = rind
			elif r > 4.6:
				col = flesh_edge
			elif r < 4.3 and r > 2.4:
				col = core
			img.set_pixel(x, y, col)
	for k in range(6):
		var a := TAU * float(k) / 6.0 + 0.3
		var p := Vector2(8.0, 8.0) + Vector2(cos(a), sin(a)) * 3.4
		img.set_pixel(floori(p.x), floori(p.y), seed)
		img.set_pixel(floori(p.x), floori(p.y) + 1, seed.darkened(0.2))
	img.set_pixel(5, 4, Color("#F2FFE0"))
	img.set_pixel(4, 5, Color("#F2FFE0"))
	_outline(img, 0.35)


## Bare wooden skewer, standing up: a two-tone stick (columns 7-8) with a dark edge either side,
## a pointed tip at the top and a knob at the bottom to hold it by.
func _stick() -> Image:
	var img := _blank(PIECE, STICK_H)
	for y in range(2, STICK_H - 3):
		img.set_pixel(6, y, STICK_LINE)
		img.set_pixel(7, y, STICK_LIGHT)
		img.set_pixel(8, y, STICK_DARK)
		img.set_pixel(9, y, STICK_LINE)
	# Pointed tip.
	img.set_pixel(7, 1, STICK_LINE)
	img.set_pixel(8, 1, STICK_LINE)
	img.set_pixel(7, 0, STICK_LINE)
	img.set_pixel(7, 2, STICK_LIGHT)
	img.set_pixel(8, 2, STICK_DARK)
	# Knob.
	var b := STICK_H - 1
	for x in range(5, 11):
		img.set_pixel(x, b, STICK_LINE)
		img.set_pixel(x, b - 1, STICK_DARK)
		img.set_pixel(x, b - 2, STICK_LIGHT if x < 8 else STICK_DARK)
	img.set_pixel(5, b - 1, STICK_LINE)
	img.set_pixel(5, b - 2, STICK_LINE)
	img.set_pixel(10, b - 1, STICK_LINE)
	img.set_pixel(10, b - 2, STICK_LINE)
	for x in range(5, 11):
		img.set_pixel(x, b - 3, STICK_LINE)
	img.set_pixel(7, b - 3, STICK_LIGHT)
	img.set_pixel(8, b - 3, STICK_DARK)
	return img


static func _rect(img: Image, x0: int, y0: int, x1: int, y1: int, c: Color) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
				img.set_pixel(x, y, c)


## Whether (x, y) is inside a rectangle with corners cut round by radius r.
static func _in_round_rect(x: int, y: int, x0: int, y0: int, x1: int, y1: int, r: int) -> bool:
	if x < x0 or x > x1 or y < y0 or y > y1:
		return false
	var cx := clampi(x, x0 + r, x1 - r)
	var cy := clampi(y, y0 + r, y1 - r)
	return Vector2(x - cx, y - cy).length() <= float(r) + 0.3


## Charcoal grill pot seen from above with a little of its front showing: an iron rim with
## handles on both sides, glowing coals inside and a grate of bars the skewers lie across.
func _grill_pot() -> Image:
	var img := _blank(POT_W, POT_H)
	var x0 := 4
	var x1 := POT_W - 5
	var top := 0
	var rim_bottom := POT_H - 8  # Last row of the top (rim) face.
	var bottom := POT_H - 1
	# Front face (below the rim), then the top face over it.
	for y in range(top, bottom + 1):
		for x in range(x0, x1 + 1):
			if _in_round_rect(x, y, x0, top, x1, bottom, 5):
				img.set_pixel(x, y, IRON_FRONT if y > rim_bottom else IRON_TOP)
	# A lighter band along the front face, and two little feet.
	_rect(img, x0 + 2, rim_bottom + 3, x1 - 2, rim_bottom + 3, IRON_FRONT_LIGHT)
	# Rim highlight along the top and left edges.
	for x in range(x0 + 5, x1 - 4):
		img.set_pixel(x, top + 1, IRON_LIGHT)
	for y in range(top + 5, rim_bottom - 4):
		img.set_pixel(x0 + 1, y, IRON_LIGHT)
	# Coal bed inside the rim.
	var ix0 := x0 + 4
	var ix1 := x1 - 4
	var iy0 := top + 4
	var iy1 := rim_bottom - 4
	for y in range(iy0, iy1 + 1):
		for x in range(ix0, ix1 + 1):
			if not _in_round_rect(x, y, ix0, iy0, ix1, iy1, 2):
				continue
			# A deep red bed glowing brighter towards the middle, with a few scattered embers.
			var mid := 1.0 - absf(float(y - iy0) / float(iy1 - iy0) - 0.5) * 2.0
			var col := COAL_BED.lerp(COAL_RED, clampf(mid * 0.8 + 0.1, 0.0, 1.0))
			if (x * 7 + y * 13) % 23 == 0:
				col = COAL_ORANGE
			elif (x * 5 + y * 11) % 61 == 0:
				col = COAL_HOT
			img.set_pixel(x, y, col)
	# Inner shadow under the rim's top and left edges.
	for x in range(ix0, ix1 + 1):
		img.set_pixel(x, iy0, Color("#2A100C"))
	for y in range(iy0, iy1 + 1):
		img.set_pixel(ix0, y, Color("#2A100C"))
	# Grate: bars across the pot, each with a highlight on top.
	var y := iy0 + 4
	while y < iy1 - 1:
		_rect(img, ix0, y, ix1, y + 1, GRATE)
		_rect(img, ix0, y, ix1, y, GRATE_LIGHT)
		y += 6
	# Handles on both sides.
	for hx in [0, POT_W - 4]:
		_rect(img, hx, 18, hx + 3, 19, IRON_FRONT)
		_rect(img, hx, 30, hx + 3, 31, IRON_FRONT)
		var outer: int = hx if hx == 0 else hx + 3
		_rect(img, outer, 18, outer, 31, IRON_FRONT)
		_rect(img, outer, 20, outer, 29, IRON_TOP)
	_outline(img, 0.6)
	return img
