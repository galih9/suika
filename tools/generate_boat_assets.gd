extends SceneTree

## Generates the Banana Boat Dash mini-game's pixel art. Run from the project folder:
##   godot --headless --path . --script res://tools/generate_boat_assets.gd
## Files are drawn only when missing, so hand touch-ups stay: delete one to have it drawn again.
## Output, in assets/boat/ (the game shows it at 4x). Everything is seen from above, a little from
## behind, with the light from the top left:
##   boats.png   40x64 frames, 8 columns x 5 cats (as on the island). 0-1 going up the screen, 2
##               leaning left, 3 leaning right, 4-5 coming down it, 6 the same cat startled, 7 the
##               boat without its cat.
##   swim.png    40x40 frames, 5 columns x 5 cats: 0-3 panicking in the water, 4 flying through the air.
##   rocks.png   48x40 frames, 2 columns (the foam moves) x 3 rocks.
##   wake.png    32x24 frames, 2 columns: the foam behind a boat.
##   splash.png  56x48 frames, 5 columns.
##   sea.png     96x128, repeats both ways: the open sea.
##   lane.png    2x32, repeats downwards: the line between two lanes.
##   buoys.png   14x48, repeats downwards: the buoy line down each side of the track.
##   props.png   56x56 frames, out at sea: an islet with a palm tree, a swim ring, a turtle, fish.

const OUT_DIR := "res://assets/boat/"
const LINE := Color("#2A1F1A")
const WHITE := Color("#FFFFFF")
const CLEAR := Color(0, 0, 0, 0)
const PANIC := 1
const CALM := 0
## The same five cats as on the island (see CATS in generate_merge_assets.gd), in life vests.
const CATS := [
	{"fur": "#F2A24A", "shade": "#DB8636", "light": "#FFBE6E", "mark": "#C8742A", "belly": "#FFE3C2", "wear": "#4FA6E2", "wear_d": "#2F7DB8", "style": "tabby"},
	{"fur": "#4A4A5C", "shade": "#393948", "light": "#5E5E74", "mark": "#35353F", "belly": "#66667C", "wear": "#F2545B", "wear_d": "#B8323F", "style": "plain"},
	{"fur": "#F4F1EC", "shade": "#D8D0C8", "light": "#FFFFFF", "mark": "#D9D2C8", "belly": "#FFFFFF", "wear": "#5CBF4A", "wear_d": "#3E8F35", "style": "plain"},
	{"fur": "#9AA3B0", "shade": "#7E8896", "light": "#B4BCC8", "mark": "#6F7886", "belly": "#DDE2E9", "wear": "#B76CE0", "wear_d": "#8646AE", "style": "tabby"},
	{"fur": "#F4F1EC", "shade": "#D8D0C8", "light": "#FFFFFF", "mark": "#F2A24A", "belly": "#FFFFFF", "wear": "#FF7A3D", "wear_d": "#CC4F1E", "style": "calico"},
]
const PATCH := Color("#3A3A48")  # The calico's dark ear.
const EAR := Color("#F58CA6")
const CHEEK := Color("#FF9DB5")
# Shades run dark, middle, light.
const BANANA := [Color("#E8A91F"), Color("#FFD93B"), Color("#FFF08A")]
const BANANA_LINE := Color("#7A4A12")
const STEM := [Color("#6B4A1E"), Color("#8F6A2A")]
const ROCK := [Color("#6C7484"), Color("#9AA2AF"), Color("#C9CFD8"), Color("#E9EDF2")]
const ROCK_LINE := Color("#3E4654")
const MOSS := [Color("#3F8F3A"), Color("#62B84C"), Color("#93DB6B")]
const WATER := Color("#4DB4DE")
const WATER_LIGHT := Color("#6CC8E8")
const WATER_DEEP := Color("#3FA3D2")
const FOAM := Color("#E6F9FF")
const SEA := Color("#3F9FD6")  # Out here it's deeper than round the island.
const SEA_LIGHT := Color("#63B9E6")
const SEA_DEEP := Color("#358FC6")
const SAND := [Color("#DDB877"), Color("#F3D79B"), Color("#FBE8BD")]
const GRASS := [Color("#5AB043"), Color("#7ACB55"), Color("#96DE6C")]

var _img: Image


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	_save(_make_sheet(40, 64, 8, CATS.size(), _boat), "boats.png")
	_save(_make_sheet(40, 40, 5, CATS.size(), _swimmer), "swim.png")
	_save(_make_sheet(48, 40, 2, 3, _rock), "rocks.png")
	_save(_make_sheet(32, 24, 2, 1, _wake), "wake.png")
	_save(_make_sheet(56, 48, 5, 1, _splash), "splash.png")
	_save(_make_sea(), "sea.png")
	_save(_make_lane(), "lane.png")
	_save(_make_buoys(), "buoys.png")
	_save(_make_sheet(56, 56, 4, 1, _prop), "props.png")
	print("Banana Boat Dash art written to ", OUT_DIR)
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


## A sheet of w x h frames, each drawn by draw(column, row).
func _make_sheet(w: int, h: int, columns: int, rows: int, draw: Callable) -> Image:
	var sheet := Image.create(w * columns, h * rows, false, Image.FORMAT_RGBA8)
	for row in range(rows):
		for col in range(columns):
			_canvas(w, h)
			draw.call(col, row)
			sheet.blit_rect(_img, Rect2i(0, 0, w, h), Vector2i(col * w, row * h))
	return sheet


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


func _poly(points: Array, c: Color) -> void:
	var shape := PackedVector2Array()
	for p in points:
		shape.append(Vector2(float(p[0]), float(p[1])))
	for y in range(_img.get_height()):
		for x in range(_img.get_width()):
			if Geometry2D.is_point_in_polygon(Vector2(float(x) + 0.5, float(y) + 0.5), shape):
				_put(x, y, c)


## A round-ended stroke `w` px wide.
func _stroke(points: Array, w: float, c: Color) -> void:
	for i in range(points.size() - 1):
		var a := Vector2(points[i][0], points[i][1])
		var b := Vector2(points[i + 1][0], points[i + 1][1])
		var steps := ceili(a.distance_to(b) * 2.0)
		for k in range(steps + 1):
			var p := a.lerp(b, float(k) / float(steps))
			_ellipse(p.x, p.y, w * 0.5, w * 0.5, c)


## A dark line around everything drawn so far, tinted by what it goes around.
func _outline(col: Color, tint: float = 0.2) -> void:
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


## Draws `part` on a layer of its own, outlined, on top of what's there.
func _layer(part: Callable, line: Color = LINE) -> void:
	var under := _img
	_canvas(under.get_width(), under.get_height())
	part.call()
	_outline(line)
	under.blend_rect(_img, Rect2i(0, 0, under.get_width(), under.get_height()), Vector2i.ZERO)
	_img = under


## Moves the picture's rows sideways, the top row by `by` px and the bottom row the other way.
func _lean(by: float) -> void:
	var src := _img
	var h := src.get_height()
	_canvas(src.get_width(), h)
	for y in range(h):
		var off := roundi(by * (1.0 - 2.0 * float(y) / float(h - 1)))
		for x in range(src.get_width()):
			var c := src.get_pixel(x, y)
			if c.a > 0.0:
				_put(x + off, y, c)


# --- Boats ----------------------------------------------------------------------------------------

func _boat(col: int, row: int) -> void:
	var c: Dictionary = CATS[row]
	var down := col >= 4 and col <= 6
	_layer(_hull.bind(down), BANANA_LINE)
	_layer(_handle.bind(down))
	if col != 7:
		_layer(_rider_tail.bind(c, down, col % 2 == 1))
		_layer(_rider_body.bind(c, down))
		_layer(_head.bind(c, Vector2(20.0, 22.0 if down else 33.0), down, PANIC if col == 6 else CALM))
		if down:  # From behind its head hides them.
			_layer(_rider_paws.bind(c, col == 6))
	if col == 2 or col == 3:
		_lean(-3.4 if col == 2 else 3.4)
	_hull_foam(col % 2)


static func _hull_half(y: float, down: bool) -> float:
	var t := (y - 32.0) / 27.0
	if absf(t) >= 1.0:
		return 0.0
	# The bow is a little slimmer than the stern.
	var bow := t > 0.0 if down else t < 0.0
	return (12.2 if bow else 12.6) * pow(1.0 - pow(absf(t), 2.2 if bow else 2.8), 0.62)


## A blow-up banana from above: lit along its left side, with the ridges a banana has.
func _hull(down: bool) -> void:
	for y in range(5, 59):
		var half := _hull_half(float(y) + 0.5, down)
		for x in range(40):
			var u := (float(x) + 0.5 - 20.0) / maxf(half, 0.01)
			if absf(u) > 1.0:
				continue
			var tone: Color = BANANA[1]
			if u > 0.55:
				tone = BANANA[0]
			elif u < -0.3 and u > -0.72:
				tone = BANANA[2]
			_put(x, y, tone)
	# The stem at the bow and the dark tip at the stern.
	var bow_y := 58 if down else 5
	var in_y := -1 if down else 1
	_rect(18, mini(bow_y, bow_y + in_y * 2), 21, maxi(bow_y, bow_y + in_y * 2), STEM[1])
	_rect(18, mini(bow_y, bow_y - in_y * 3), 20, maxi(bow_y, bow_y - in_y * 3), STEM[1])
	_rect(20, mini(bow_y, bow_y - in_y * 3), 20, maxi(bow_y, bow_y + in_y * 2), STEM[0])
	var stern := 5 if down else 58
	_rect(18, mini(stern, stern - in_y), 21, maxi(stern, stern - in_y), STEM[0])


## A rope across the boat to hold on to.
func _handle(down: bool) -> void:
	var y := 45 if down else 10
	_rect(14, y, 25, y + 1, Color("#F2545B"))
	_rect(14, y, 25, y, Color("#FF8A8A"))


func _rider_tail(c: Dictionary, down: bool, sway: bool) -> void:
	var x := 1.0 if sway else 0.0
	var y := -9.0 if down else 0.0
	_stroke([[23.0, 49.0 + y], [28.0, 52.0 + y], [30.5 + x, 48.0 + y], [30.0 + x, 43.0 + y]], 3.4, Color(c["fur"]))
	_stroke([[30.5 + x, 45.5 + y], [30.0 + x, 43.0 + y]], 3.4, Color(c["mark"]) if c["style"] != "plain" else Color(c["shade"]))


## Its back, or its tummy when it comes towards us, in a life vest.
func _rider_body(c: Dictionary, down: bool) -> void:
	var wear := Color(c["wear"])
	var dark := Color(c["wear_d"])
	var y := 31 if down else 42
	_ellipse(20.0, y + 6.0, 8.6, 7.6, Color(c["shade"]))
	_ellipse(19.6, y + 5.6, 8.0, 7.0, Color(c["fur"]))
	_rect(13, y, 26, y + 8, wear)
	_rect(25, y, 26, y + 8, dark)
	_rect(14, y + 9, 25, y + 9, dark)
	# One pale band all round.
	_rect(13, y + 5, 26, y + 6, Color("#FFF6D8"))
	if down:
		_rect(19, y, 20, y + 9, dark)


func _rider_paws(c: Dictionary, thrown_up: bool) -> void:
	var fur := Color(c["belly"]) if c["style"] != "plain" else Color(c["fur"])
	var y := 34.0 if thrown_up else 45.5
	for x in ([7.0, 33.0] if thrown_up else [14.5, 25.5]):
		_ellipse(x, y, 2.4, 2.2, fur)


## The foam along both sides, in dashes that move on with every frame.
func _hull_foam(step: int) -> void:
	var src := _img.duplicate() as Image
	for y in range(8, 60):
		if posmod(y + step * 5, 10) >= 6:
			continue
		var left := -1
		var right := -1
		for x in range(40):
			if src.get_pixel(x, y).a > 0.5 and src.get_pixel(x, y) != CLEAR:
				if left < 0:
					left = x
				right = x
		if left < 0:
			continue
		_rect(left - 3, y, left - 2, y, FOAM)
		_rect(right + 2, y, right + 3, y, FOAM)


## A cat's head about 21 px wide: from behind, or with its face.
func _head(c: Dictionary, at: Vector2, face: bool, mood: int) -> void:
	var fur := Color(c["fur"])
	var shade := Color(c["shade"])
	var mark := Color(c["mark"])
	var style := String(c["style"])
	var x := int(at.x)
	var y := int(at.y)
	# Ears: pointed, or flat to the sides in a panic.
	for side: int in [-1, 1]:
		var outer := [[1.5, -6], [7.5, -14], [8.5, -14], [10.2, -3]]
		var inner := [[4.5, -6], [7.8, -11], [8.8, -4]]
		if mood == PANIC:
			outer = [[4, -7], [13.5, -9], [14, -8], [9.5, -1]]
			inner = [[7, -5.5], [12, -7.8], [9.5, -3]]
		var ear := fur if side < 0 else shade
		if style == "calico":
			ear = mark if side < 0 else PATCH
		_poly(outer.map(func(p: Array) -> Array: return [at.x + float(p[0]) * side, at.y + float(p[1])]), ear)
		if face:
			_poly(inner.map(func(p: Array) -> Array: return [at.x + float(p[0]) * side, at.y + float(p[1])]), EAR)
	_ellipse(at.x, at.y + 0.6, 10.4, 8.4, shade)
	_ellipse(at.x - 0.4, at.y - 0.2, 10.0, 7.8, fur)
	_ellipse(at.x - 3.5, at.y - 4.4, 4.2, 1.6, Color(c["light"]))
	if style == "calico":
		for py in range(y - 9, y + 1):
			for px in range(x - 11, x + 11):
				if _at(px, py).a < 0.5 or _at(px, py).is_equal_approx(EAR):
					continue
				if Vector2(px - (x - 8), py - (y - 7)).length() < 6.5:
					_put(px, py, mark)
				elif Vector2(px - (x + 8), py - (y - 7)).length() < 6.0:
					_put(px, py, PATCH)
	elif style == "tabby":
		_rect(x - 1, y - 8, x, y - 4 if face else y - 2, mark)
		_rect(x - 5, y - 7, x - 4, y - 5 if face else y - 3, mark)
		_rect(x + 3, y - 7, x + 4, y - 5 if face else y - 3, mark)
	if not face:
		return
	# The face. Eyes are 3 apart from the middle on both sides.
	_ellipse(at.x, at.y + 4.4, 4.6, 2.8, Color(c["belly"]))
	var ink := LINE if fur.get_luminance() > 0.35 else Color("#16161E")
	if mood == PANIC:
		for ex in [x - 7, x + 3]:
			if fur.get_luminance() > 0.8:  # A line round the eyes of white cats.
				_rect(ex - 1, y - 3, ex + 4, y + 3, Color("#CFC4B9"))
				_dots([[ex - 1, y - 3], [ex + 4, y - 3]], fur)
				_rect(ex, y - 4, ex + 3, y - 4, Color("#CFC4B9"))
			_rect(ex, y - 2, ex + 3, y + 2, WHITE)
			_rect(ex + 1, y - 3, ex + 2, y - 3, WHITE)
			_rect(ex + 1, y, ex + 2, y + 1, ink)
		_rect(x - 1, y + 2, x, y + 2, EAR)
		_rect(x - 2, y + 4, x + 1, y + 7, Color("#7A2436"))
		_rect(x - 1, y + 6, x, y + 7, CHEEK)
	else:
		for ex in [x - 6, x + 4]:
			if ink != LINE:
				_rect(ex - 1, y - 1, ex + 2, y + 2, Color("#FFD84A"))
			_rect(ex, y - 1, ex + 1, y + 2, ink)
			_put(ex, y - 1, WHITE)
		_rect(x - 1, y + 2, x, y + 2, EAR)
		_dots([[x - 2, y + 4], [x - 1, y + 5], [x, y + 5], [x + 1, y + 4]], ink)
		_rect(x - 9, y + 3, x - 8, y + 3, CHEEK)
		_rect(x + 7, y + 3, x + 8, y + 3, CHEEK)


# --- Overboard ------------------------------------------------------------------------------------

func _swimmer(col: int, row: int) -> void:
	var c: Dictionary = CATS[row]
	if col == 4:
		_flying(c)
		return
	var bob := col % 2
	var left_up := col < 2
	var water := 27 + bob  # Where it comes out of the water.
	# The ring of water it churns up.
	_ellipse(20.0, 28.5, 17.5 - bob, 7.5, FOAM)
	_ellipse(20.0, 28.5, 15.5 - bob, 5.9, WATER_LIGHT)
	_ellipse(20.0, 29.0, 12.0, 4.6, WATER_DEEP)
	_layer(func() -> void:
		# The vest just shows; everything lower is under water.
		_rect(12, 24, 27, water + 1, Color(c["wear"]))
		_rect(26, 24, 27, water + 1, Color(c["wear_d"])))
	_layer(_head.bind(c, Vector2(20.0, 17.0 + bob), true, PANIC))
	# One paw up, the other one slapping the water.
	var fur := Color(c["fur"])
	for side: int in [-1, 1]:
		var up: bool = (side < 0) == left_up
		_layer(func() -> void:
			var hand := Vector2(20.0 + 15.5 * side, 12.0 if up else 24.0)
			_stroke([[20.0 + 9.0 * side, 26.0], [20.0 + 14.0 * side, 21.0], [hand.x, hand.y]], 4.2, fur if side < 0 else Color(c["shade"]))
			_ellipse(hand.x, hand.y, 2.8, 2.6, Color(c["belly"]) if c["style"] != "plain" else fur))
		if not up:
			var hx := 20 + 15 * side
			_rect(hx - 4, 27, hx + 3, 28, FOAM)
			_rect(hx + 4 * side - 1, 21, hx + 4 * side, 22, FOAM)
			_rect(hx + 2 * side - 1, 18, hx + 2 * side, 19, FOAM)
	# The water in front of it.
	_rect(11, water + 1, 28, water + 2, WATER_DEEP)
	_rect(12, water + 1, 17, water + 1, FOAM)
	_rect(21, water + 1, 27, water + 1, FOAM)


## Arms and legs out, on its way into the water.
func _flying(c: Dictionary) -> void:
	var fur := Color(c["fur"])
	var paw := Color(c["belly"]) if c["style"] != "plain" else fur
	_layer(func() -> void:
		_stroke([[24.0, 30.0], [31.0, 34.0], [35.0, 31.0]], 3.4, Color(c["mark"])))
	_layer(func() -> void:
		for limb in [[13.0, 24.0, 4.5, 19.0], [27.0, 24.0, 35.5, 19.0], [15.0, 31.0, 9.0, 36.5], [25.0, 31.0, 30.0, 36.5]]:
			_stroke([[limb[0], limb[1]], [limb[2], limb[3]]], 4.4, fur)
			_ellipse(limb[2], limb[3], 2.8, 2.6, paw))
	_layer(func() -> void:
		_ellipse(20.0, 27.5, 8.4, 7.4, Color(c["wear"]))
		_ellipse(25.0, 28.0, 3.0, 5.6, Color(c["wear_d"]))
		_rect(13, 28, 26, 29, Color("#FFF6D8")))
	_layer(_head.bind(c, Vector2(20.0, 15.0), true, PANIC))


# --- Rocks and water ------------------------------------------------------------------------------

func _rock(col: int, row: int) -> void:
	# Foam round the foot, breathing in and out.
	var wide := 21.5 - float(col)
	_ellipse(24.0, 27.0, wide, 11.0 - 0.5 * float(col), FOAM)
	_ellipse(24.0, 27.0, wide - 2.0, 9.2 - 0.5 * float(col), WATER_LIGHT)
	_ellipse(24.0, 28.0, 17.5, 8.6, WATER_DEEP)
	match row:
		0:  # One big boulder.
			_boulder([[7, 26], [10, 14], [17, 6], [27, 4], [36, 9], [41, 20], [40, 29], [31, 34], [16, 34]],
				[[10, 14], [17, 6], [27, 4], [33, 8], [27, 15], [15, 17]],
				[[33, 8], [36, 9], [41, 20], [40, 29], [31, 34], [28, 25], [27, 15]])
			_rect(15, 23, 16, 27, ROCK[0])
			_rect(17, 27, 18, 29, ROCK[0])
		1:  # A tall one with a small one leaning on it.
			_boulder([[22, 27], [23, 12], [28, 5], [35, 4], [41, 12], [42, 27], [36, 33], [26, 33]],
				[[23, 12], [28, 5], [35, 4], [38, 8], [34, 13], [26, 15]],
				[[38, 8], [41, 12], [42, 27], [36, 33], [34, 24], [34, 13]])
			_boulder([[6, 29], [8, 20], [14, 15], [21, 16], [26, 23], [26, 31], [20, 35], [10, 34]],
				[[8, 20], [14, 15], [21, 16], [23, 19], [18, 23], [11, 23]],
				[[23, 19], [26, 23], [26, 31], [20, 35], [18, 29], [18, 23]])
		2:  # A flat one with moss on top and a starfish.
			_boulder([[6, 28], [8, 18], [15, 11], [29, 9], [39, 14], [42, 24], [39, 31], [28, 35], [14, 34]],
				[[8, 18], [15, 11], [29, 9], [37, 13], [30, 19], [14, 21]],
				[[37, 13], [39, 14], [42, 24], [39, 31], [28, 35], [28, 27], [30, 19]])
			_poly([[10, 17], [15, 11], [29, 9], [34, 12], [28, 16], [24, 16], [21, 19], [17, 17], [13, 20]], MOSS[1])
			_poly([[13, 15], [16, 12], [25, 10.5], [22, 13], [16, 15]], MOSS[2])
			_star(19.0, 27.5, 5.0)


## A rock with a flat lit top, a front and a shaded right side.
func _boulder(shape: Array, top: Array, side: Array) -> void:
	_layer(func() -> void:
		_poly(shape, ROCK[1])
		_poly(side, ROCK[0])
		_poly(top, ROCK[2])
		# The edge that catches the light.
		var a := Vector2(top[0][0], top[0][1])
		var b := Vector2(top[1][0], top[1][1])
		_stroke([[a.x + 1.5, a.y + 0.5], [b.x + 1.0, b.y + 1.5]], 1.4, ROCK[3]),
		ROCK_LINE)


## A starfish.
func _star(cx: float, cy: float, r: float) -> void:
	var points := []
	for k in range(10):
		var v := Vector2.from_angle(-PI * 0.5 + TAU * float(k) / 10.0) * (r if k % 2 == 0 else r * 0.5)
		points.append([cx + v.x, cy + v.y])
	_poly(points, Color("#FF7E5E"))
	_rect(int(cx) - 1, int(cy) - 1, int(cx), int(cy), Color("#FFC9A3"))


## Two lines of foam spreading out behind the stern (at the top of the picture).
func _wake(col: int, _row: int) -> void:
	for y in range(24):
		if posmod(y + col * 4, 8) >= 6:
			continue
		var out := 5 + y * 9 / 24
		var w := 2 if y < 14 else 1
		_rect(16 - out - w, y, 16 - out - 1, y, FOAM)
		_rect(15 + out + 1, y, 15 + out + w, y, FOAM)
	for y in range(0, 14):
		if posmod(y + col * 3, 6) < 3:
			_rect(14 + (y / 6 % 2) * 2, y, 15 + (y / 6 % 2) * 2, y, WATER_LIGHT if y > 8 else FOAM)


## A crown of water: up, out and gone.
func _splash(col: int, _row: int) -> void:
	var t := float(col) / 4.0
	var rx := 9.0 + 16.0 * t
	var ry := rx * 0.42
	_ellipse(28.0, 34.0, rx + 2.0, ry + 1.5, FOAM)
	_ellipse(28.0, 34.0, rx, ry, WATER_LIGHT if col < 3 else CLEAR)
	if col >= 3:
		_ellipse(28.0, 34.0, rx, ry, CLEAR)
	var rise: float = [12.0, 22.0, 25.0, 20.0, 9.0][col]
	for k in range(7):
		var side := (float(k) - 3.0) / 3.0
		var foot := Vector2(28.0 + side * rx * 0.9, 34.0 - (1.0 - absf(side)) * ry * 0.4)
		var tip := foot + Vector2(side * (3.0 + 7.0 * t), -rise * (1.0 - 0.45 * absf(side)) * (1.0 if k % 2 == 1 else 0.75))
		if col < 3:
			_poly([[foot.x - 2.5, foot.y], [tip.x - 0.5, tip.y], [tip.x + 1.0, tip.y], [foot.x + 2.5, foot.y]], FOAM)
		var drop := 1 if col == 4 else 2
		_rect(roundi(tip.x) - 1, roundi(tip.y) - 3, roundi(tip.x) - 2 + drop, roundi(tip.y) - 4 + drop, WHITE)


func _make_sea() -> Image:
	_canvas(96, 128)
	_img.fill(SEA)
	# Long swells: a light crest with a darker trough under it.
	for w in [[6, 10, 14], [56, 22, 20], [30, 46, 10], [70, 62, 14], [10, 78, 20], [50, 96, 14], [80, 112, 10], [22, 118, 12]]:
		_swell(int(w[0]), int(w[1]), int(w[2]))
	# Two small whitecaps.
	for w in [[40, 72], [84, 36]]:
		_rect(w[0], w[1], w[0] + 4, w[1], FOAM)
		_dots([[w[0] - 1, w[1] + 1], [w[0] + 5, w[1] + 1]], FOAM)
	return _img


func _swell(x: int, y: int, w: int) -> void:
	for i in range(w):
		var drop := 1 if i < 2 or i >= w - 2 else 0
		_put(posmod(x + i, 96), y + drop, SEA_LIGHT)
		if i >= 2 and i < w - 2:
			_put(posmod(x + i, 96), y + 2, SEA_DEEP)
			_put(posmod(x + i, 96), y + 3, SEA_DEEP)


func _make_lane() -> Image:
	_canvas(2, 32)
	_rect(0, 0, 1, 13, SEA_LIGHT)
	return _img


## A red and white buoy, then small floats along the rope to the next one.
func _make_buoys() -> Image:
	_canvas(14, 48)
	_rect(6, 0, 7, 47, Color("#2B78AC"))
	for y in [22, 32, 42]:
		_rect(5, y, 8, y + 3, WHITE)
		_rect(5, y + 3, 8, y + 3, Color("#C6DCEA"))
	_ellipse(7.0, 9.0, 7.0, 7.0, FOAM)
	_ellipse(7.0, 9.0, 6.0, 6.0, SEA_DEEP)
	_ellipse(7.0, 8.0, 5.5, 5.5, Color("#8E2430"))
	_ellipse(7.0, 8.0, 4.5, 4.5, Color("#F2545B"))
	_ellipse(7.0, 8.0, 2.5, 2.5, Color("#B8323F"))
	_ellipse(7.0, 7.5, 2.0, 2.0, WHITE)
	_dots([[4, 6], [5, 5], [4, 7]], Color("#FF9A9E"))
	return _img


func _prop(col: int, _row: int) -> void:
	if col == 0:  # An islet, all sand, with a palm tree: eight fronds round the coconuts.
		_ellipse(28.0, 30.0, 27.0, 24.0, FOAM)
		_ellipse(28.0, 30.0, 25.5, 22.5, WATER_LIGHT)
		_ellipse(28.0, 30.0, 23.0, 20.0, SAND[0])
		_ellipse(28.0, 29.0, 22.0, 18.5, SAND[1])
		for lower in [true, false]:
			_layer(func() -> void:
				for k in range(4):
					var a := TAU * (float(k) + (0.5 if lower else 0.0)) / 4.0 + 0.35
					var dir := Vector2.from_angle(a)
					var side := dir.orthogonal()
					var mid := Vector2(28, 26)
					var points := []
					for p in [[0.0, 1.5], [6.0, 4.0], [12.0, 3.8], [18.5, 0.3]]:
						points.append(mid + dir * float(p[0]) + side * float(p[1]))
					for p in [[18.5, -0.3], [12.0, -3.8], [6.0, -4.0], [0.0, -1.5]]:
						points.append(mid + dir * float(p[0]) + side * float(p[1]))
					_poly(points.map(func(v: Vector2) -> Array: return [v.x, v.y]), GRASS[0] if lower else GRASS[1])
					_stroke([[mid.x + dir.x * 3.0, mid.y + dir.y * 3.0], [mid.x + dir.x * 16.0, mid.y + dir.y * 16.0]], 1.2, GRASS[1] if lower else GRASS[2]),
				Color("#1F5A2C"))
		_layer(func() -> void:
			for p in [[26.0, 25.0], [30.5, 25.0], [28.0, 28.5]]:
				_ellipse(p[0], p[1], 2.4, 2.4, Color("#8A5A36"))
				_put(int(p[0]) - 1, int(p[1]) - 1, Color("#C48A64")))
	elif col == 1:  # A swim ring, adrift.
		_ellipse(28.0, 29.0, 12.0, 11.5, FOAM)
		_ellipse(28.0, 29.0, 10.8, 10.3, SEA_DEEP)
		_layer(func() -> void:
			_ellipse(28.0, 28.0, 9.0, 9.0, WHITE)
			for y in range(18, 38):
				for x in range(18, 38):
					var to := Vector2(float(x) + 0.5 - 28.0, float(y) + 0.5 - 28.0)
					if to.length() <= 9.0 and posmod(floori((to.angle() + PI / 8.0) / (PI / 4.0)), 2) == 0:
						_put(x, y, Color("#FF6B70") if to.y < 3.0 else Color("#D9434B"))
			_ellipse(28.0, 28.0, 4.0, 4.0, SEA_DEEP))
		_ellipse(28.0, 28.0, 3.4, 3.4, SEA)
	elif col == 2:  # A sea turtle, swimming up the screen.
		_layer(func() -> void:
			for side: float in [-1.0, 1.0]:
				_poly([[28.0 + side * 5.0, 22], [28.0 + side * 13.0, 24], [28.0 + side * 15.0, 30], [28.0 + side * 10.0, 27.5], [28.0 + side * 5.0, 27]], MOSS[1])
				_poly([[28.0 + side * 4.0, 34], [28.0 + side * 9.0, 38], [28.0 + side * 6.0, 40], [28.0 + side * 2.0, 37]], MOSS[1])
			_ellipse(28.0, 18.0, 3.2, 4.0, MOSS[2]))
		_layer(func() -> void:
			_ellipse(28.0, 29.0, 7.5, 9.0, Color("#A8743C"))
			_ellipse(28.0, 28.5, 6.0, 7.5, Color("#C9944F"))
			# The plates: one down the middle and three lines out to each side.
			for y: int in [23, 28, 33]:
				_rect(22, y, 33, y, Color("#8A5A2C"))
			_rect(26, 23, 26, 33, Color("#8A5A2C"))
			_rect(29, 23, 29, 33, Color("#8A5A2C")))
		_dots([[26, 17], [29, 17]], LINE)
	else:  # Three fish, down below: only their shadows show.
		for f in [[22, 18], [32, 26], [23, 36]]:
			var x := float(f[0])
			var y := float(f[1])
			_ellipse(x, y, 2.6, 5.5, SEA_DEEP.darkened(0.12))
			_poly([[x - 1.0, y + 3.5], [x + 1.0, y + 3.5], [x + 3.0, y + 9.0], [x - 3.0, y + 9.0]], SEA_DEEP.darkened(0.12))
