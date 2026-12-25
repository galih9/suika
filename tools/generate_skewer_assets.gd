extends SceneTree

## Generates the skewer mini-game pixel art into res://assets/skewer/. The game is seen from
## above: skewers stand up the screen (tip at the top, handle at the bottom) and lie on grill pots.
##   food.png      8 food icons, 16x16 each, left to right in FOODS order
##   stick.png     a bare wooden skewer, 16x56, the stick running down columns 7-8
##   skewers.png   8 full skewers, 16x56 each, left to right in FOODS order: 3 pieces on a stick,
##                 or one big piece for the foods in WHOLE_FOODS
##   grill_pot.png a charcoal grill pot, 72x62, with room for 3 skewers side by side (POT_SLOTS)
##   plate.png     a wooden serving tray, 72x22, under each pot, holding the skewers that come next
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
const FOODS := ["shrimp", "lobster", "fish", "sausage", "broccoli", "pepper", "cucumber", "squid"]
## Foods served whole: one big piece fills the skewer (16 x WHOLE_H, from PIECE_YS[0] down).
const WHOLE_FOODS := ["lobster", "squid"]
const WHOLE_H := 42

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
		var sk := _skewer(stick, pieces[i])
		if WHOLE_FOODS.has(FOODS[i]):
			sk = stick.duplicate() as Image
			var big := _whole(FOODS[i], WHOLE_H)
			sk.blend_rect(big, Rect2i(0, 0, PIECE, WHOLE_H), Vector2i(0, PIECE_YS[0]))
		sheet.blend_rect(sk, Rect2i(0, 0, PIECE, STICK_H), Vector2i(i * PIECE, 0))
	_save(sheet, "skewers.png")
	_save(_grill_pot(), "grill_pot.png")
	_save(_plate(), "plate.png")
	_save(_gimmick_icons(), "gimmicks.png")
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
## colour (used for the grill pot).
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


# --- Food pieces ---------------------------------------------------------------------------------
# Cartoon style: chunky flat shapes that fill the piece, a light rim on the top-left edges and a
# shadow rim on the bottom-right (see _cel), one bold dark outline around everything (see _ink),
# and a white shine. Shapes stay inside pixels 1..14 so the outline fits.

const INK := Color("#3A1E16")
const SHINE := Color("#FFFFFF")


static func _transparent(src: Image, x: int, y: int) -> bool:
	return x < 0 or y < 0 or x >= src.get_width() or y >= src.get_height() or src.get_pixel(x, y).a < 0.5


## Cel shading: lightens pixels on the shape's top-left edges and darkens its bottom-right ones.
static func _cel(img: Image) -> void:
	var src := img.duplicate() as Image
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var c := src.get_pixel(x, y)
			if c.a < 0.5:
				continue
			if _transparent(src, x + 1, y + 1) or _transparent(src, x, y + 2) or _transparent(src, x + 2, y):
				img.set_pixel(x, y, c.darkened(0.22))
			elif _transparent(src, x - 1, y - 1) or _transparent(src, x, y - 1):
				img.set_pixel(x, y, c.lightened(0.22))


## A bold dark outline drawn just outside the shape.
static func _ink(img: Image) -> void:
	var src := img.duplicate() as Image
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			if not _transparent(src, x, y):
				continue
			for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if not _transparent(src, x + o.x, y + o.y):
					img.set_pixel(x, y, INK)
					break


static func _dots(img: Image, pts: Array, c: Color) -> void:
	for p in pts:
		img.set_pixel(p.x, p.y, c)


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
			return img  # Drawn pixel by pixel, outline included.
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
		"squid":
			return _whole("squid", PIECE)
	_cel(img)
	_ink(img)
	_shine(img, food)
	return img


## White shine marks, added last so they stay bright.
static func _shine(img: Image, food: String) -> void:
	match food:
		"shrimp":
			_dots(img, [Vector2i(3, 5), Vector2i(3, 6), Vector2i(4, 4)], SHINE)
		"fish":
			_dots(img, [Vector2i(5, 4), Vector2i(6, 4), Vector2i(7, 4)], SHINE)
		"sausage":
			_dots(img, [Vector2i(3, 5), Vector2i(4, 5), Vector2i(5, 5)], SHINE)
		"broccoli":
			_dots(img, [Vector2i(6, 2), Vector2i(7, 2)], SHINE)
		"pepper":
			_dots(img, [Vector2i(3, 6), Vector2i(3, 7), Vector2i(4, 5)], SHINE)
		"cucumber":
			_dots(img, [Vector2i(4, 4), Vector2i(5, 3), Vector2i(3, 5)], SHINE)


## Curled shrimp: a fat C of pink-orange shell with pale bands, open to the right, a fanned
## tail at its lower end and a little eye at the top end.
func _draw_shrimp(img: Image) -> void:
	var shell := Color("#FF8A65")
	var band := Color("#FFD3C0")
	var c := Vector2(7.5, 7.0)
	for y in range(PIECE):
		for x in range(PIECE):
			var d := Vector2(float(x) + 0.5, float(y) + 0.5) - c
			var r := d.length()
			var ang := rad_to_deg(atan2(d.y, d.x))  # 0 = right, 90 = down
			if r < 2.0 or r > 6.3 or (ang > -30.0 and ang < 45.0):
				continue
			img.set_pixel(x, y, band if posmod(int(floor((ang + 200.0) / 45.0)), 2) == 0 else shell)
	# Tail fan off the lower end.
	for p in [Vector2i(11, 11), Vector2i(12, 11), Vector2i(12, 10), Vector2i(13, 10), Vector2i(11, 12), Vector2i(12, 12), Vector2i(13, 12), Vector2i(13, 11), Vector2i(12, 13), Vector2i(13, 13)]:
		img.set_pixel(p.x, p.y, Color("#F0603F"))


## Small red lobster, drawn pixel by pixel: two open claws held up, eyes, a segmented tail.
const LOBSTER_MAP := [
	".oo.oo....oo.oo.",
	"oLwoLMo..oLwoMDo",
	"oLMMMMo..oLMMMDo",
	"oMMMMDo..oMMMMDo",
	".oMMDo....oMMDo.",
	"..oDDoooooooDDo.",
	"...ooLLMMMMMoo..",
	"...oLwLMMMMMDo..",
	"...oLMEMMMEMDo..",
	"...oLMMMMMMMDo..",
	"....oDDDDDDDo...",
	"....oLMMMMMDo...",
	"....oDDDDDDDo...",
	".....oLMMMDo....",
	"....oMMDoDMMo...",
	"....ooooooooo...",
]


func _draw_lobster(img: Image) -> void:
	var pal := {"o": INK, "L": Color("#FF7A6E"), "M": Color("#E8423F"), "D": Color("#B02A2A"), "E": INK, "w": SHINE}
	for y in range(LOBSTER_MAP.size()):
		var row: String = LOBSTER_MAP[y]
		for x in range(row.length()):
			if pal.has(row[x]):
				img.set_pixel(x, y, pal[row[x]])


## Big red fish: a plump body with a pale belly, a forked tail, a big cartoon eye and one bold
## grill mark.
func _draw_fish(img: Image) -> void:
	var body := Color("#E8423F")
	var belly := Color("#FFC2B0")
	for y in range(PIECE):
		for x in range(PIECE):
			var fx := float(x) + 0.5
			var fy := float(y) + 0.5
			var col := Color(0, 0, 0, 0)
			if _in_ellipse(fx, fy, 6.5, 7.5, 5.6, 4.6):
				col = belly if fy > 9.4 and fx < 10.0 else body
				if absf(fx + fy * 0.7 - 15.0) < 0.6 and fy < 9.5 and fy > 4.0:
					col = Color("#8E2A20")
			var tx := fx - 11.0
			if tx > 0.0 and tx < 3.8 and absf(fy - 7.5) < 0.5 + tx * 1.0:
				col = body
			if col.a > 0.0:
				img.set_pixel(x, y, col)
	_cel(img)
	# Big eye: white with a dark pupil (after shading so it stays clean).
	_dots(img, [Vector2i(3, 6), Vector2i(4, 6), Vector2i(3, 7)], SHINE)
	_dots(img, [Vector2i(4, 7)], INK)


## Sausage: a fat rounded log with two bold grill marks.
func _draw_sausage(img: Image) -> void:
	var skin := Color("#D0663E")
	var mark := Color("#7A3018")
	for y in range(PIECE):
		for x in range(PIECE):
			var fx := float(x) + 0.5
			var fy := float(y) + 0.5
			var px := clampf(fx, 4.6, 10.4)
			if Vector2(fx - px, fy - 7.5).length() > 3.7:
				continue
			var col := skin
			var g := fx - fy * 0.6
			if (absf(g - 1.0) < 0.6 or absf(g - 4.6) < 0.6 or absf(g - 8.2) < 0.6) and fy > 5.0 and fy < 10.5:
				col = mark
			img.set_pixel(x, y, col)


## Broccoli: a big puffy floret of three clumps on a thick pale stalk.
func _draw_broccoli(img: Image) -> void:
	var head := Color("#4CAF3A")
	var stem := Color("#BFE08A")
	for y in range(PIECE):
		for x in range(PIECE):
			var fx := float(x) + 0.5
			var fy := float(y) + 0.5
			var col := Color(0, 0, 0, 0)
			if fy > 8.0 and fy < 14.5 and absf(fx - 7.5) < 2.0:
				col = stem
			for blob in [Vector3(4.3, 6.5, 3.2), Vector3(10.7, 6.5, 3.2), Vector3(7.5, 4.6, 3.6)]:
				if Vector2(fx - blob.x, fy - blob.y).length() <= blob.z:
					col = head
			if col.a > 0.0:
				img.set_pixel(x, y, col)


## Green pepper: a chunky glossy bell pepper with three lobes and a short stalk.
func _draw_pepper(img: Image) -> void:
	var skin := Color("#43A83A")
	for y in range(PIECE):
		for x in range(PIECE):
			var fx := float(x) + 0.5
			var fy := float(y) + 0.5
			var inside := false
			for lobe in [Vector2(4.6, 8.6), Vector2(10.4, 8.6), Vector2(7.5, 9.0)]:
				if fy > 3.5 and _in_ellipse(fx, fy, lobe.x, lobe.y, 3.4, 5.2):
					inside = true
			if inside:
				img.set_pixel(x, y, skin)
	# Stalk.
	_dots(img, [Vector2i(7, 3), Vector2i(8, 3), Vector2i(7, 2), Vector2i(8, 2), Vector2i(8, 1)], Color("#6E8E2E"))


## Cucumber slice, face on: a thick dark green rind, pale flesh and a lighter middle.
func _draw_cucumber(img: Image) -> void:
	for y in range(PIECE):
		for x in range(PIECE):
			var r := Vector2(float(x) + 0.5 - 7.5, float(y) + 0.5 - 7.5).length()
			if r > 6.5:
				continue
			var col := Color("#C8EC8E")
			if r > 5.0:
				col = Color("#3E9A3A")
			elif r < 2.2:
				col = Color("#E6F8C0")
			img.set_pixel(x, y, col)
	# Seeds: three pale dots around the middle.
	_dots(img, [Vector2i(7, 4), Vector2i(10, 9), Vector2i(4, 9)], Color("#9CCB64"))


## One big food filling a whole skewer, 16 x h (h = PIECE gives the small icon).
func _whole(food: String, h: int) -> Image:
	var img := _blank(PIECE, h)
	var eyes: Array = []
	match food:
		"lobster":
			eyes = _draw_big_lobster(img, float(h) / float(WHOLE_H))
		"squid":
			eyes = _draw_squid(img, float(h) / float(WHOLE_H))
	_cel(img)
	_ink(img)
	for e in eyes:
		_dots(img, [e], INK)
		_dots(img, [e + Vector2i(0, -1)], SHINE)
	return img


## Whole lobster, head up: two big claws with a pincer notch, a round head, a segmented tail and a
## fanned tail end. k scales it vertically. Returns its eye pixels.
func _draw_big_lobster(img: Image, k: float) -> Array:
	var shell := Color("#E8423F")
	var seam := Color("#A82828")
	for y in range(img.get_height()):
		for x in range(PIECE):
			var fx := float(x) + 0.5
			var fy := (float(y) + 0.5) / k
			var col := Color(0, 0, 0, 0)
			for side in [-1.0, 1.0]:
				var cx: float = 7.5 + side * 4.1
				if _in_ellipse(fx, fy, cx, 6.0, 3.3, 5.2):
					var tip: float = cx - side * 0.5
					if not (fy < 4.5 and absf(fx - tip) < (4.5 - fy) * 0.55 + 0.3):
						col = shell
				# Arms down to the head.
				var ax: float = cx - side * (fy - 10.0) * 0.6
				if fy > 10.0 and fy < 15.0 and absf(fx - ax) < 1.0:
					col = shell
			if _in_ellipse(fx, fy, 7.5, 18.5, 5.4, 5.8):
				col = shell
			for s in range(4):
				var sy := 25.0 + float(s) * 3.0
				if _in_ellipse(fx, fy, 7.5, sy, 4.6 - float(s) * 0.45, 2.0):
					col = seam if absf(fy - (sy - 1.6)) < 0.5 / k and s > 0 else shell
			if fy > 35.0 and fy < 41.0 and absf(fx - 7.5) < (fy - 35.0) * 0.9 + 0.8:
				col = shell
			if col.a > 0.0:
				img.set_pixel(x, y, col)
	return [Vector2i(6, int(16.0 * k)), Vector2i(9, int(16.0 * k))]


## Whole squid, mantle up: a pointed mantle with fins, a few spots, a head with big eyes and
## wavy tentacles hanging down. k scales it vertically. Returns its eye pixels.
func _draw_squid(img: Image, k: float) -> Array:
	var skin := Color("#EE7FB6")
	var spot := Color("#C24E8A")
	for y in range(img.get_height()):
		for x in range(PIECE):
			var fx := float(x) + 0.5
			var fy := (float(y) + 0.5) / k
			var col := Color(0, 0, 0, 0)
			# Fins: a wide arrowhead at the top, sticking out past the mantle.
			if fy > 1.0 and fy < 10.0 and absf(fx - 7.5) < (fy - 1.0) * 1.1 + 0.5 and absf(fx - 7.5) < 7.0 - maxf(fy - 6.0, 0.0) * 1.6:
				col = skin
			# Mantle: a long body narrower than the fins.
			if fy > 3.0 and fy < 23.0 and absf(fx - 7.5) < 3.8:
				col = skin
			# Head with the eyes.
			if _in_ellipse(fx, fy, 7.5, 24.5, 5.2, 3.0):
				col = skin
			# Tentacles: three thick wavy strands, the middle one longest.
			for i in range(3):
				var tx := 4.0 + float(i) * 3.5 + sin(fy * 0.5 + float(i) * 1.7) * 0.7
				var end := 41.0 if i == 1 else 37.0
				if fy > 26.0 and fy < end and absf(fx - tx) < 1.1:
					col = skin
			if col.a > 0.0:
				img.set_pixel(x, y, col)
	# Spots on the mantle.
	for p in [Vector2(6.0, 11.0), Vector2(9.0, 14.0), Vector2(6.0, 18.0), Vector2(9.0, 8.0)]:
		var y := int(p.y * k)
		for d in [Vector2i(0, 0), Vector2i(1, 0)]:
			if y < img.get_height() and img.get_pixel(int(p.x) + d.x, y).a > 0.5:
				img.set_pixel(int(p.x) + d.x, y, spot)
	return [Vector2i(5, int(25.0 * k)), Vector2i(10, int(25.0 * k))]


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


## Wooden serving tray seen from above with its front edge showing: light planks, a raised rim
## and a darker front face.
func _plate() -> Image:
	var w := POT_W
	var h := 22
	var img := _blank(w, h)
	var top := Color("#E9B57C")
	var plank := Color("#D29A60")
	var rim := Color("#C98E58")
	var front := Color("#A66F40")
	for y in range(h):
		for x in range(2, w - 2):
			if not _in_round_rect(x, y, 2, 0, w - 3, h - 1, 4):
				continue
			var col := top
			if y >= h - 6:
				col = front
			elif y <= 1 or y >= h - 8 or x <= 3 or x >= w - 5:
				col = rim
			elif y % 4 == 3:
				col = plank
			img.set_pixel(x, y, col)
	for x in range(6, w - 6):
		img.set_pixel(x, h - 4, front.lightened(0.15))
	_outline(img, 0.55)
	return img


# --- Gimmick badges ----------------------------------------------------------------------------

## Little 11x11 logos for Skewer Sizzle's gimmick skewers, side by side in SkewerPuzzle.GIMMICKS
## order: jumping (a green arrow on a spring), shy (a blushing face), bomb, heavy (an iron
## weight). The game draws them in a round badge with the countdown ring.
const GIMMICK_ICON := 11
const GIMMICK_MAPS := [
	[
		".....o.....",
		"....oGo....",
		"...oLGGo...",
		"..oLGGGGo..",
		".oLGGGGGGo.",
		".ooooGGooo.",
		"....oGGo...",
		"...ooooooo.",
		"..o......o.",
		"...ooooooo.",
		"..o......o.",
	],
	[
		"...ooooo...",
		".ooFFFFFoo.",
		".oFFFFFFFo.",
		"oFFoFFFoFFo",
		"oFoFoFoFoFo",
		"oFFFFFFFFFo",
		"oFRRFFFRRFo",
		"oFFFFoFFFFo",
		".oFFFFFFFo.",
		".ooFFFFFoo.",
		"...ooooo...",
	],
	[
		"........Y..",
		".......YoY.",
		"......o.Y..",
		"....oooo...",
		"..ooBBBBo..",
		".oBWBBBBBo.",
		".oBWBBBBBo.",
		".oBBBBBBBo.",
		".oBBBBBBBo.",
		"..oBBBBBo..",
		"...ooooo...",
	],
	[
		"...ooooo...",
		"..oo...oo..",
		"..o.....o..",
		".ooooooooo.",
		".oSHSSSSSo.",
		"oSHSSSSSSSo",
		"oSHSSSSSSSo",
		"oSSSSSSSSSo",
		"oSSSSSSSDSo",
		"oDDDDDDDDDo",
		"ooooooooooo",
	],
	[
		"....ooo....",
		"....oyo....",
		"...oyyyo...",
		"...oyyyo...",
		"..oyyyyyo..",
		".oylyyyyyo.",
		".oylyyyydo.",
		".oylyyyydo.",
		".oyyyyyddo.",
		"..oyydddo..",
		"...ooooo...",
	],
]


func _gimmick_icons() -> Image:
	var pal := {
		"o": INK, "G": Color("#5BC85A"), "L": Color("#B8F08A"), "F": Color("#FFE3B0"),
		"R": Color("#FF7E9A"), "B": Color("#3B3F4A"), "W": Color("#9AA0AE"), "Y": Color("#FFC83A"),
		"S": Color("#8A919E"), "D": Color("#5B616C"), "H": Color("#C3C8D2"),
		"y": Color("#FFB52E"), "l": Color("#FFF0A8"), "d": Color("#D97F14"),
	}
	var img := _blank(GIMMICK_ICON * GIMMICK_MAPS.size(), GIMMICK_ICON)
	for i in range(GIMMICK_MAPS.size()):
		var rows: Array = GIMMICK_MAPS[i]
		for y in range(rows.size()):
			var row: String = rows[y]
			for x in range(row.length()):
				if pal.has(row[x]):
					img.set_pixel(i * GIMMICK_ICON + x, y, pal[row[x]])
	return img
