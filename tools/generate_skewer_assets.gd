extends SceneTree

## Generates the skewer mini-game pixel art (side view, not isometric) into res://assets/skewer/:
##   food.png     7 food pieces, 16x16 each, left to right in SKEWER_FOODS order
##   stick.png    a bare wooden skewer, 64x16, the stick running along row 7-8
##   skewers.png  7 full skewers (stick + 3 pieces), 64x16 each, top to bottom
## Run from the project folder:
##   godot --headless --path . --script res://tools/generate_skewer_assets.gd
## Pass `-- --only=food.png` (comma-separated) to redraw only some files, so PNGs touched up by
## hand stay as they are.

const OUT_DIR := "res://assets/skewer/"
const PIECE := 16
const STICK_W := 64
## Where the 3 pieces sit on a full skewer (left edge x of each 16 px piece).
const SLOTS := [5, 22, 39]
## Order of the foods in every sheet (same order as SkewerFood ids in the game).
const FOODS := ["shrimp", "lobster", "fish", "sausage", "broccoli", "pepper", "cucumber"]

const STICK_LIGHT := Color("#EED3A0")
const STICK_DARK := Color("#C49A62")
const STICK_LINE := Color("#7A5230")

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
	var sheet := _blank(STICK_W, PIECE * FOODS.size())
	for i in range(pieces.size()):
		sheet.blend_rect(stick, Rect2i(0, 0, STICK_W, PIECE), Vector2i(0, i * PIECE))
		for x in SLOTS:
			sheet.blend_rect(pieces[i], Rect2i(0, 0, PIECE, PIECE), Vector2i(x, i * PIECE))
	_save(sheet, "skewers.png")
	print("Skewer assets written to ", OUT_DIR)
	quit()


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


## Bare wooden skewer: a two-tone stick (rows 7-8) with a dark edge above and below, a pointed
## tip on the right and a knob on the left to hold it by.
func _stick() -> Image:
	var img := _blank(STICK_W, PIECE)
	for x in range(2, STICK_W - 3):
		img.set_pixel(x, 6, STICK_LINE)
		img.set_pixel(x, 7, STICK_LIGHT)
		img.set_pixel(x, 8, STICK_DARK)
		img.set_pixel(x, 9, STICK_LINE)
	# Pointed tip.
	img.set_pixel(STICK_W - 3, 7, STICK_LINE)
	img.set_pixel(STICK_W - 3, 8, STICK_DARK)
	img.set_pixel(STICK_W - 3, 9, STICK_LINE)
	img.set_pixel(STICK_W - 2, 8, STICK_LINE)
	# Knob.
	for y in range(5, 11):
		img.set_pixel(0, y, STICK_LINE)
		img.set_pixel(1, y, STICK_LIGHT if y < 8 else STICK_DARK)
		img.set_pixel(2, y, STICK_DARK)
	img.set_pixel(1, 5, STICK_LINE)
	img.set_pixel(1, 10, STICK_LINE)
	img.set_pixel(2, 5, STICK_LINE)
	img.set_pixel(2, 10, STICK_LINE)
	img.set_pixel(3, 6, STICK_LINE)
	img.set_pixel(3, 9, STICK_LINE)
	return img
