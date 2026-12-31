extends SceneTree

## Generates the pixel art of the Cat Music Festival's three mini-games. Run from the project folder:
##   godot --headless --path . --script res://tools/generate_festival_games_assets.gd
## Files are drawn only when missing, so hand touch-ups stay. To draw some again:
##   ... -- --only=cats.png,tiles.png
## Output, in assets/festival/ (shown at 4x). Backgrounds are 240 wide: a phone shows the middle 180.
##
## All three games
##   cats.png        64x72 frames, 14 columns x 5 cats (as on the island), feet at (32, 68).
##                   Facing us: 0-1 groove left and right, 2 paws up, 3 clap, 4 disco point, 5 jump,
##                   6 worn out, 7 waving a glow stick, 8 angry. 9-10 stomping off, seen from behind.
##                   11 watching, 12 watching and nodding, 13 on the way in.
##   fx.png          24x24: anger mark, heart, pink note, blue note, star, sparkle, happy, bored and
##                   angry face, sigh.
##   shadow.png      40x8, under a cat.
## Dance floor
##   dancers.png     80x80 frames, 8 columns (one round of a move) x 35 rows: the 7 moves of DANCES for
##                   the first cat, then for the next. Feet at (40, 76). Made to run at 10 frames a
##                   second; every move ends where the others can start.
##   club.png        240x176, two rows of lights: the disco behind the board.
##   floor.png       184x188, two columns of blinking bulbs: the frame, its tiles start at (8, 8).
##   tiles.png       24x24, 3 columns x 4 colours: idle, held, coming up out of the white. Plain
##                   colours, no signs on them (kiki's choice).
##   tiles_fx.png    32x32, tile at (4, 4): white flash, flash with sparks, and the white outline of
##                   a held tile. Draw the outlines of all held tiles first, then those tiles: the
##                   outlines run together into one.
##   tiles_move.png  32x32, tile at (4, 4), 20 columns x 4 colours: 0-5 being connected (pushed in, up,
##                   settling), 6-13 held with a glint going over it, 14-19 its new colour spreading.
##   tiles_pop.png   40x40, tile at (8, 8), 8 columns x 4 colours: flashing and turning over to white.
##   tiles_ring.png  48x48, tile at (12, 12), 8 columns x 4 colours: a ring and sparks around a tile that
##                   was just connected or turned over.
## DJ cats
##   field.png       240x176, two rows of lights: the festival ground seen from the stage.
##   lanes.png       240x24, repeats downwards: the stage floor with the four lanes.
##   stage_edge.png  240x16, two rows of lights: the front of the stage, over the crowd's feet.
##   beats.png       40x32, 3 columns x 4 lanes: coming, hit, missed.
##   desk.png        240x72: the DJ's desk; pads go at x 40, 80, 120 and 160, y 6.
##   pads.png        40x24, 3 columns x 4 lanes: idle, pressed, hit.
##   paws.png        32x80, 5 cats: the DJ's paw, its tip at (16, 6).
## Cat band
##   stage.png       240x208, two rows of lights: the stage seen from the crowd, its deck at y 172.
##   band.png        96x80, 5 columns x 3 (guitar, drums, bass), feet at (48, 76): 0-1 playing,
##                   2 solo, 3 hit by a fruit, 4 sorry.
##   fans.png        64x72, 6 columns x 5 cats, from behind: 0-1 nodding, 2 cheering, 3 booing,
##                   4 about to throw, 5 thrown. A held fruit goes at (53, 25) in 4.
##   neck.png        180x184: the guitar neck with its three strings.
##   notes.png       40x28, 5 sizes (far to near) x 3 strings.
##   targets.png     48x32, 3 columns x 3 strings: idle, pressed, hit.
##   splats.png      32x32, 3 columns x 4 fruits: burst, splat, running down.
##   bubble.png      40x26: a shout; the game writes the word in it.
## Menu
##   menu.png        140x56, one picture per game.

const DIR := "res://assets/festival/"
const LINE := Color("#2A1F1A")
const DARK := Color("#24143C")
const WHITE := Color("#FFFFFF")
const CLEAR := Color(0, 0, 0, 0)
const GOLD := Color("#FFD04A")
const GLOW := Color("#FFF6C0")
const PATCH := Color("#3A3A48")
const CHEEK := Color("#FF9DB5")
const PURPLE := [Color("#4C2B78"), Color("#653A98"), Color("#8450BC"), Color("#A06BD6")]
## The five cats of Cafe Rush (see tools/generate_cafe_assets.gd).
const CATS := [
	{"fur": "#F2A24A", "shade": "#DB8636", "light": "#FFBE6E", "mark": "#C8742A", "belly": "#FFE3C2", "wear": "#4FA6E2", "wear_d": "#2F7DB8", "eyes": "#5FA83C", "eyes_d": "#3B7A2A", "style": "tabby", "outfit": "bandana"},
	{"fur": "#4A4A5C", "shade": "#393948", "light": "#5E5E74", "mark": "#35353F", "belly": "#66667C", "wear": "#F2545B", "wear_d": "#B8323F", "eyes": "#FFD84A", "eyes_d": "#E09A20", "style": "plain", "outfit": "bow"},
	{"fur": "#F4F1EC", "shade": "#D8D0C8", "light": "#FFFFFF", "mark": "#D9D2C8", "belly": "#FFFFFF", "wear": "#8CD14A", "wear_d": "#5E9E2C", "eyes": "#5CB2F0", "eyes_d": "#2C74B8", "style": "plain", "outfit": "collar"},
	{"fur": "#9AA3B0", "shade": "#7E8896", "light": "#B4BCC8", "mark": "#6F7886", "belly": "#DDE2E9", "wear": "#B76CE0", "wear_d": "#8646AE", "eyes": "#F0B040", "eyes_d": "#C07820", "style": "tabby", "outfit": "scarf"},
	{"fur": "#F4F1EC", "shade": "#D8D0C8", "light": "#FFFFFF", "mark": "#F2A24A", "belly": "#FFFFFF", "wear": "#FFD04A", "wear_d": "#D89A20", "eyes": "#6FBF5A", "eyes_d": "#3F8A3A", "style": "calico", "outfit": "ribbon"},
]
enum {CALM, BLINK, BORED, ANGRY, JOY, SING, SHOCK, SAD}
## Tiles of the dance floor: dark, middle, light.
const TILES := [
	[Color("#B8285E"), Color("#FF4F8B"), Color("#FF9CC0")],
	[Color("#CC8410"), Color("#FFC428"), Color("#FFE684")],
	[Color("#2464BC"), Color("#3FA2F8"), Color("#98D4FF")],
	[Color("#24883E"), Color("#48CC5C"), Color("#A4F09A")],
]
const LANES := [
	[Color("#C2306E"), Color("#FF5C9A"), Color("#FF9CC4")],
	[Color("#2C6FC4"), Color("#48A8F8"), Color("#98D4FF")],
	[Color("#C98312"), Color("#FFC22E"), Color("#FFE27A")],
	[Color("#6A36B4"), Color("#A066F0"), Color("#CEA6FF")],
]
const STRINGS := [
	[Color("#B8283E"), Color("#FF5468"), Color("#FF9CA2")],
	[Color("#C98312"), Color("#FFC22E"), Color("#FFE27A")],
	[Color("#2C6FC4"), Color("#48A8F8"), Color("#98D4FF")],
]
const PAW := ["..##..##..", "..##..##..", "#.##..##.#", "##......##", "##.####.##", "..######..", ".########.", ".########.", "..######.."]

var _img: Image
var _only := PackedStringArray()
var _dir := DIR


func _init() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):
			_only = arg.substr(7).split(",", false)
	_draw_all()
	print("Mini-game art written to ", _dir)
	quit()


## Everything this tool draws. tools/generate_harvest_games_assets.gd builds on this script and has its own.
func _draw_all() -> void:
	_save("cats.png", _sheet.bind(64, 72, 14, 5, _cat_frame))
	_save("dancers.png", _sheet.bind(80, 80, 8, 35, _dancer))
	_save("fx.png", _sheet.bind(24, 24, 10, 1, _fx))
	_save("shadow.png", _sheet.bind(40, 8, 1, 1, _shadow))
	_save("club.png", _sheet.bind(240, 176, 1, 2, _club))
	_save("floor.png", _sheet.bind(184, 188, 2, 1, _floor))
	_save("tiles.png", _sheet.bind(24, 24, 3, 4, _tile))
	_save("tiles_fx.png", _sheet.bind(32, 32, 3, 1, _tile_fx))
	_save("tiles_move.png", _sheet.bind(32, 32, 20, 4, _tile_move))
	_save("tiles_pop.png", _sheet.bind(40, 40, 8, 4, _tile_pop))
	_save("tiles_ring.png", _sheet.bind(48, 48, 8, 4, _tile_ring))
	_save("field.png", _sheet.bind(240, 176, 1, 2, _field))
	_save("lanes.png", _sheet.bind(240, 24, 1, 1, _lanes))
	_save("stage_edge.png", _sheet.bind(240, 16, 1, 2, _stage_edge))
	_save("beats.png", _sheet.bind(40, 32, 3, 4, _beat))
	_save("desk.png", _sheet.bind(240, 72, 1, 1, _desk))
	_save("pads.png", _sheet.bind(40, 24, 3, 4, _pad))
	_save("paws.png", _sheet.bind(32, 80, 5, 1, _dj_paw))
	_save("stage.png", _sheet.bind(240, 208, 1, 2, _stage))
	_save("band.png", _sheet.bind(96, 80, 5, 3, _band))
	_save("fans.png", _sheet.bind(64, 72, 6, 5, _fan))
	_save("neck.png", _sheet.bind(180, 184, 1, 1, _neck))
	_save("notes.png", _sheet.bind(40, 28, 5, 3, _note))
	_save("targets.png", _sheet.bind(48, 32, 3, 3, _target))
	_save("splats.png", _sheet.bind(32, 32, 3, 4, _splat))
	_save("bubble.png", _sheet.bind(40, 26, 1, 1, _bubble))
	_save("menu.png", _sheet.bind(140, 56, 1, 3, _menu))


func _save(file_name: String, draw: Callable) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_dir))
	if _only.has(file_name) or (_only.is_empty() and not FileAccess.file_exists(_dir + file_name)):
		var img: Image = draw.call()
		var err := img.save_png(ProjectSettings.globalize_path(_dir + file_name))
		if err != OK:
			push_error("Could not save %s (%d)" % [file_name, err])


# --- Helpers (all draw on _img) ------------------------------------------------------------------

func _canvas(w: int, h: int) -> void:
	_img = Image.create(w, h, false, Image.FORMAT_RGBA8)


## A sheet of w x h frames, each drawn by draw(column, row).
func _sheet(w: int, h: int, columns: int, rows: int, draw: Callable) -> Image:
	var sheet := Image.create(w * columns, h * rows, false, Image.FORMAT_RGBA8)
	for row in range(rows):
		for col in range(columns):
			_canvas(w, h)
			draw.call(col, row)
			sheet.blit_rect(_img, Rect2i(0, 0, w, h), Vector2i(col * w, row * h))
	return sheet


func _put(x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < _img.get_width() and y < _img.get_height():
		_img.set_pixel(x, y, c if c.a >= 1.0 or c.a <= 0.0 else _img.get_pixel(x, y).blend(c))


func _at(x: int, y: int) -> Color:
	if x >= 0 and y >= 0 and x < _img.get_width() and y < _img.get_height():
		return _img.get_pixel(x, y)
	return CLEAR


func _rect(x0: int, y0: int, x1: int, y1: int, c: Color) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			_put(x, y, c)


## A rectangle without its corner pixels.
func _slab(x0: int, y0: int, x1: int, y1: int, c: Color) -> void:
	_rect(x0 + 1, y0, x1 - 1, y1, c)
	_rect(x0, y0 + 1, x0, y1 - 1, c)
	_rect(x1, y0 + 1, x1, y1 - 1, c)


func _both(x0: int, y0: int, x1: int, y1: int, c: Color) -> void:
	_rect(x0, y0, x1, y1, c)
	_rect(47 - x1, y0, 47 - x0, y1, c)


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
	var box := Rect2(float(points[0][0]), float(points[0][1]), 0.0, 0.0)
	for p in points:
		shape.append(Vector2(float(p[0]), float(p[1])))
		box = box.expand(shape[-1])
	for y in range(maxi(floori(box.position.y), 0), mini(ceili(box.end.y) + 1, _img.get_height())):
		for x in range(maxi(floori(box.position.x), 0), mini(ceili(box.end.x) + 1, _img.get_width())):
			if Geometry2D.is_point_in_polygon(Vector2(float(x) + 0.5, float(y) + 0.5), shape):
				_put(x, y, c)


## A round-ended stroke `w` px wide.
func _stroke(points: Array, w: float, c: Color) -> void:
	for i in range(points.size() - 1):
		var a := Vector2(points[i][0], points[i][1])
		var b := Vector2(points[i + 1][0], points[i + 1][1])
		var steps := maxi(ceili(a.distance_to(b) * 2.0), 1)
		for k in range(steps + 1):
			var p := a.lerp(b, float(k) / float(steps))
			_ellipse(p.x, p.y, w * 0.5, w * 0.5, c)


func _stamp(pattern: Array, x0: int, y0: int, c: Color) -> void:
	for y in range(pattern.size()):
		var row := String(pattern[y])
		for x in range(row.length()):
			if row[x] == "#":
				_put(x0 + x, y0 + y, c)


func _outline(col: Color, tint: float = 0.2) -> void:
	var src := _img.duplicate() as Image
	var w := src.get_width()
	var h := src.get_height()
	for y in range(h):
		for x in range(w):
			if src.get_pixel(x, y).a > 0.5:
				continue
			for o: Vector2i in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]:
				var n := Vector2i(x, y) + o
				if n.x >= 0 and n.y >= 0 and n.x < w and n.y < h and src.get_pixelv(n).a > 0.5:
					_img.set_pixel(x, y, col.lerp(src.get_pixelv(n).darkened(0.6), tint))
					break


## Draws `part` on a layer of its own, outlined, on top of what's there.
func _layer(part: Callable, line: Color = LINE) -> void:
	var under := _img
	_canvas(under.get_width(), under.get_height())
	part.call()
	_outline(line)
	under.blend_rect(_img, Rect2i(Vector2i.ZERO, under.get_size()), Vector2i.ZERO)
	_img = under


func _recolor(box: Rect2i, from: Color, to: Color, inside: Callable) -> void:
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			if _at(x, y).is_equal_approx(from) and inside.call(x, y):
				_put(x, y, to)


## A bulb of a string of lights, lit every other blink.
func _bulb(x: int, y: int, i: int, blink: int) -> void:
	var lit := posmod(i, 2) == blink
	_slab(x - 1, y - 1, x + 2, y + 2, GOLD if lit else Color("#B0466E"))
	_rect(x, y, x + 1, y + 1, GLOW if lit else Color("#E88A9A"))


# --- Cats -----------------------------------------------------------------------------------------

## A whole cat on its hind legs. `cx` is its middle and `hy` the top of its 48x48 head picture; its
## feet are 58 below that. Everything in `pose` is counted from (cx, hy):
## mood, back, dx (head and body lean), arms and front_arms (lists of strokes), feet, tail (side).
func _cat(c: Dictionary, cx: int, hy: int, pose: Dictionary) -> void:
	var fur := Color(c["fur"])
	var shade := Color(c["shade"])
	var belly := Color(c["belly"])
	var tip := Color(c["mark"]) if c["style"] != "plain" else shade
	var back: bool = pose.get("back", false)
	var dx := int(pose.get("dx", 0))
	var side := float(pose.get("tail", 1))
	var x := float(cx)
	var y := float(hy)
	var tail := func() -> void:
		if back:
			_stroke([[x + dx, y + 52], [x + side * 9.0, y + 54], [x + side * 14.0, y + 48], [x + side * 13.0, y + 41]], 4.4, fur)
			_stroke([[x + side * 14.0, y + 45], [x + side * 13.0, y + 41]], 4.4, tip)
		else:
			_stroke([[x + side * 8.0, y + 54], [x + side * 15.0, y + 55], [x + side * 18.0, y + 49], [x + side * 16.0, y + 43]], 4.4, fur)
			_stroke([[x + side * 17.6, y + 47], [x + side * 16.0, y + 43]], 4.4, tip)
	if not back:
		_layer(tail)
	# Legs, with the foot a little ahead.
	for f in pose.get("feet", [[-6, 56], [6, 56]]):
		_layer(func() -> void:
			var s := -1.0 if float(f[0]) < 0.0 else 1.0
			_stroke([[x + dx + s * 5.5, y + 49.0], [x + float(f[0]), y + float(f[1]) - 1.0]], 7.0, shade if s > 0.0 else fur)
			_ellipse(x + float(f[0]) + s * 0.5, y + float(f[1]) + 0.3, 5.0, 2.7, shade if back else belly))
	# Body.
	_layer(func() -> void:
		_ellipse(x + dx, y + 43.0, 11.5, 12.0, shade)
		_ellipse(x + dx - 0.8, y + 42.6, 10.6, 11.4, fur)
		if not back:
			_ellipse(x + dx, y + 44.0, 6.4, 8.6, belly)
		if c["style"] == "tabby":
			for k in [38, 42, 46]:
				if back:
					_rect(cx + dx - 5, hy + k, cx + dx + 4, hy + k, Color(c["mark"]))
				else:
					_rect(cx + dx - 11, hy + k, cx + dx - 8, hy + k, Color(c["mark"]))
					_rect(cx + dx + 7, hy + k, cx + dx + 10, hy + k, Color(c["mark"]))
		elif c["style"] == "calico":
			_ellipse(x + dx + (5.0 if back else 9.0), y + 45.0, 3.4, 4.6, Color(c["mark"])))
	if back:
		_layer(tail)
	for arm in pose.get("arms", []):
		_arm(c, x, y, arm)
	_head(c, cx - 24 + dx + int(pose.get("nod_x", 0)), hy + int(pose.get("nod", 0)), int(pose.get("mood", CALM)), back)
	for arm in pose.get("front_arms", []):
		_arm(c, x, y, arm)


## kiki's rule: cats have SHORT, chubby paws, never long thin arms. A paw stays within about 14 px of its
## shoulder, so one that's up is beside the cheek and never over the head.
func _arm(c: Dictionary, x: float, y: float, arm: Array) -> void:
	_layer(func() -> void:
		var points := arm.map(func(p: Array) -> Array: return [x + float(p[0]), y + float(p[1])])
		_stroke(points, 6.6, Color(c["fur"]) if float(arm[-1][0]) < 0.0 else Color(c["shade"]))
		var hand: Array = points[-1]
		_ellipse(hand[0], hand[1], 4.0, 3.8, Color(c["belly"]) if c["style"] != "plain" else Color(c["fur"])))


## The head of Cafe Rush's guests with its scarf or collar, on a 48x48 picture laid down at (x, y).
func _head(c: Dictionary, at_x: int, at_y: int, mood: int, back: bool, look := 0, tilt := 0) -> void:
	var under := _img
	var fur := Color(c["fur"])
	var shade := Color(c["shade"])
	var light := Color(c["light"])
	var mark := Color(c["mark"])
	var belly := Color(c["belly"])
	var style := String(c["style"])
	_canvas(48, 48)
	if back:  # From behind the scarf goes under the head.
		_rect(15, 31, 32, 35, Color(c["wear"]))
		_rect(15, 35, 32, 35, Color(c["wear_d"]))
	_ears(c, mood, back)
	_ellipse(24.0, 20.0, 16.5, 12.5, shade)
	_ellipse(24.0, 23.5, 18.5, 10.0, shade)
	_ellipse(24.0, 19.0, 16.5, 12.0, fur)
	_ellipse(24.0, 22.0, 18.0, 9.8, fur)
	_ellipse(20.0, 13.5, 9.0, 4.2, light)
	_ellipse(20.5, 14.8, 9.6, 4.2, fur)
	if style == "tabby":
		_rect(23, 8, 24, 20 if back else 13, mark)
		_both(19, 9, 20, 17 if back else 12, mark)
		_both(16, 10, 16, 14 if back else 11, mark)
		_both(6, 20, 9, 20, mark)
		_both(6, 23, 8, 23, mark)
	elif style == "calico":
		# Seen from behind its patches change sides.
		var ox := 37.0 if back else 11.0
		var px := 10.0 if back else 38.0
		var orange := func(x: int, y: int) -> bool: return Vector2(float(x) - ox, (float(y) - 11.0) * 1.1).length() < 11.0
		var dark := func(x: int, y: int) -> bool: return Vector2(float(x) - px, float(y) - 7.0).length() < 9.0
		var all := Rect2i(0, 0, 48, 30)
		_recolor(all, fur, mark, orange)
		_recolor(all, light, Color("#FFBE6E"), orange)
		_recolor(all, shade, Color("#DB8636"), orange)
		for from in [fur, light, shade]:
			_recolor(all, from, PATCH, dark)
	var bare := _img.duplicate() as Image
	if not back:
		_ellipse(20.8, 26.6, 4.2, 3.4, belly)
		_ellipse(27.2, 26.6, 4.2, 3.4, belly)
		_ellipse(24.0, 28.6, 3.6, 2.6, belly)
		_face(c, mood)
	if look != 0:  # Turned a little: the whole face slides over.
		var faced := _img
		_img = bare.duplicate() as Image
		for y in range(48):
			for x in range(48):
				if faced.get_pixel(x, y) != bare.get_pixel(x, y) and _at(x + look, y).a > 0.5:
					_put(x + look, y, faced.get_pixel(x, y))
	_outline(LINE)
	if not back:
		var hair := Color("#A9A9BC") if fur.get_luminance() < 0.35 else Color("#7A6A62")
		var lift := 1 if mood == ANGRY else 0
		_both(3, 24 - lift, 7, 24 - lift, hair)
		_both(4, 27, 8, 27, hair)
		_wear(String(c["outfit"]), Color(c["wear"]), Color(c["wear_d"]))
	# Tilted: the ears slide sideways by `tilt` px, the eyes less and the chin not at all. In three
	# whole pieces, so the eyes keep their shape.
	for part: Array in [[0, 13, 1.0], [13, 11, 0.5], [24, 24, 0.0]]:
		under.blend_rect(_img, Rect2i(0, part[0], 48, part[1]), Vector2i(at_x + roundi(tilt * float(part[2])), at_y + int(part[0])))
	_img = under


func _ears(c: Dictionary, mood: int, back: bool) -> void:
	var fur := Color(c["fur"])
	var shade := Color(c["shade"])
	var flat := mood in [ANGRY, SHOCK, SAD]
	for mirror in [false, true]:
		var outer := [[6, 18], [7, 5], [8, 2], [10, 2], [13, 5], [21, 10]]
		var pink := [[9.5, 14], [9.5, 6], [10.5, 5.5], [17, 10.5]]
		if flat:
			outer = [[7, 20], [1.5, 10], [2, 8], [4, 7.5], [19, 9]]
			pink = [[9, 16], [5, 10.5], [6, 10], [15, 11]]
		if mirror:
			outer = outer.map(func(p: Array) -> Array: return [48.0 - float(p[0]), p[1]])
			pink = pink.map(func(p: Array) -> Array: return [48.0 - float(p[0]), p[1]])
		_poly(outer, fur)
		if mirror:
			for y in range(24):
				for x in range(47, 24, -1):
					if _at(x, y).a > 0.5:
						_rect(x - 1, y, x, y, shade)
						break
		if not back:
			_poly(pink, Color("#F58CA6"))


func _face(c: Dictionary, mood: int) -> void:
	var fur := Color(c["fur"])
	var ink := Color("#1E1E26")
	var lid := ink if fur.get_luminance() > 0.35 else Color("#F5F1E8")
	var iris := Color(c["eyes"])
	var iris_d := Color(c["eyes_d"])
	_both(8, 25, 11, 26, CHEEK)
	if mood == JOY or mood == SING:
		_both(7, 25, 12, 26, CHEEK)
		_both(8, 27, 11, 27, CHEEK)
	var behind := _img.duplicate() as Image
	for ex in [12, 30]:
		match mood:
			BLINK:
				_dots([[ex, 20], [ex + 5, 20]], lid)
				_rect(ex + 1, 21, ex + 4, 21, lid)
			JOY, SING:
				_rect(ex + 1, 17, ex + 4, 17, lid)
				_dots([[ex, 18], [ex + 1, 18], [ex + 4, 18], [ex + 5, 18], [ex, 19], [ex + 5, 19], [ex, 20], [ex + 5, 20]], lid)
			BORED:
				_rect(ex, 18, ex + 5, 18, lid)
				_rect(ex, 19, ex + 5, 21, ink)
				_rect(ex + 1, 22, ex + 4, 22, ink)
				_rect(ex + 1, 19, ex + 4, 21, iris)
				_rect(ex + 2, 19, ex + 3, 20, ink)
				_put(ex + 1, 19, WHITE)
			SHOCK:
				_slab(ex - 1, 13, ex + 6, 22, ink)
				_slab(ex, 14, ex + 5, 21, WHITE)
				_rect(ex + 2, 17, ex + 3, 18, ink)
			_:
				_rect(ex + 1, 15, ex + 4, 22, ink)
				_rect(ex, 16, ex + 5, 21, ink)
				_rect(ex + 1, 16, ex + 4, 21, iris_d)
				_rect(ex + 1, 19, ex + 4, 21, iris)
				_rect(ex + 2, 16, ex + 3, 20, ink)
				_rect(ex + 1, 16, ex + 2, 17, WHITE)
				_put(ex + 4, 20, WHITE)
				if mood == ANGRY or mood == SAD:  # The brow hides what's above it: down to the nose, or up.
					for k in range(8):
						var n := k if mood == ANGRY else 7 - k
						var x: int = ex - 1 + k if ex < 24 else ex + 6 - k
						var y := 14 + n / 2
						for above in range(14, y):
							_put(x, above, behind.get_pixel(x, above))
						_rect(x, y, x, y + 1, lid)
				if mood == SAD:  # A tear.
					_rect(ex + 1, 23, ex + 2, 25, Color("#8CD8FF"))
					_put(ex + 1, 23, WHITE)
	_rect(22, 23, 25, 23, Color("#F27A94"))
	_rect(23, 24, 24, 24, Color("#D95A78"))
	match mood:
		JOY:
			_rect(20, 26, 27, 26, ink)
			_rect(21, 27, 26, 28, Color("#A82E48"))
			_rect(22, 28, 25, 29, Color("#FF7F98"))
			_dots([[19, 25], [28, 25]], ink)
		SING, SHOCK:
			_slab(20, 25, 27, 31, ink)
			_slab(21, 26, 26, 30, Color("#A82E48"))
			_rect(22, 29, 25, 30, Color("#FF7F98"))
		BORED:
			_rect(21, 27, 26, 27, ink)
			_put(27, 28, ink)
		ANGRY, SAD:
			_rect(22, 26, 25, 26, ink)
			_dots([[21, 27], [26, 27], [20, 28], [27, 28]], ink)
		_:
			_rect(23, 25, 24, 25, ink)
			_dots([[22, 26], [25, 26], [18, 25], [29, 25]], ink)
			_rect(19, 26, 21, 26, ink)
			_rect(26, 26, 28, 26, ink)


func _wear(outfit: String, col: Color, dark: Color) -> void:
	var under := _img
	_canvas(48, 48)
	match outfit:
		"bandana":
			_rect(14, 33, 33, 34, col)
			_poly([[15, 35], [33, 35], [24, 43]], col)
			_rect(14, 34, 33, 34, dark)
			_dots([[20, 36], [24, 37], [28, 36], [23, 40]], WHITE)
		"bow":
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
			_ellipse(24.0, 36.0, 2.2, 2.2, Color("#FFD84A"))
			_rect(23, 37, 24, 37, Color("#A87414"))
			_put(23, 35, WHITE)
	if outfit == "ribbon":
		_poly([[8, 5], [13, 8], [13, 10], [8, 13]], Color("#F2545B"))
		_poly([[19, 5], [14, 8], [14, 10], [19, 13]], Color("#F2545B"))
		_rect(12, 8, 14, 10, Color("#B8323F"))
	_outline(LINE)
	under.blend_rect(_img, Rect2i(0, 0, 48, 48), Vector2i.ZERO)
	_img = under


## Arms: up beside the cheek, on the hip, or hanging. s: -1 left, 1 right.
static func _up(s: float) -> Array:
	return [[s * 8, 38], [s * 15, 36], [s * 19, 30]]


static func _hip(s: float) -> Array:
	return [[s * 8, 38], [s * 13, 41], [s * 10, 45]]


static func _down(s: float) -> Array:
	return [[s * 8, 38], [s * 12, 45]]


static func _out(s: float) -> Array:
	return [[s * 8, 38], [s * 19, 34]]


func _cat_frame(col: int, row: int) -> void:
	var c: Dictionary = CATS[row]
	match col:
		0:
			_cat(c, 32, 10, {"dx": -2, "arms": [_up(-1.0), _hip(1.0)], "feet": [[-8, 56], [6, 56]], "tail": 1})
		1:
			_cat(c, 32, 10, {"dx": 2, "arms": [_hip(-1.0), _up(1.0)], "feet": [[-6, 56], [8, 56]], "tail": -1})
		2:
			_cat(c, 32, 10, {"mood": JOY, "arms": [_up(-1.0), _up(1.0)]})
		3:
			_cat(c, 32, 12, {"mood": BLINK, "feet": [[-7, 54], [7, 54]], "front_arms": [[[-8, 40], [-12, 45], [-3, 42]], [[8, 40], [12, 45], [3, 42]]]})
		4:
			_cat(c, 32, 10, {"mood": JOY, "dx": -2, "arms": [_hip(-1.0), [[8, 38], [16, 35], [21, 29]]], "feet": [[-6, 56], [13, 54]], "tail": -1})
		5:
			_cat(c, 32, 4, {"mood": JOY, "arms": [_out(-1.0), _out(1.0)], "feet": [[-10, 54], [10, 54]]})
		6:
			_cat(c, 32, 11, {"mood": BORED, "arms": [_down(-1.0), _down(1.0)], "feet": [[-6, 55], [6, 55]], "nod": 2})
		7:
			_layer(func() -> void: _stroke([[52, 36], [56, 17]], 3.0, Color("#6FF0E0")))
			_stroke([[52, 34], [56, 17]], 1.0, WHITE)
			_cat(c, 32, 10, {"mood": JOY, "dx": 1, "arms": [_down(-1.0), _up(1.0)]})
		8:
			_cat(c, 32, 10, {"mood": ANGRY, "feet": [[-7, 56], [7, 56]], "front_arms": [[[8, 39], [13, 44], [-4, 43]], [[-8, 39], [-13, 45], [4, 46]]]})
		9:
			_cat(c, 32, 10, {"mood": ANGRY, "back": true, "dx": -1, "arms": [[[-8, 38], [-13, 42], [-12, 45]], [[8, 38], [14, 41], [17, 36]]], "feet": [[-6, 56], [6, 52]], "tail": 1})
		10:
			_cat(c, 32, 10, {"mood": ANGRY, "back": true, "dx": 1, "arms": [[[-8, 38], [-14, 41], [-17, 36]], [[8, 38], [13, 42], [12, 45]]], "feet": [[-6, 52], [6, 56]], "tail": -1})
		11:
			_cat(c, 32, 10, {"arms": [_down(-1.0), _down(1.0)]})
		12:
			_cat(c, 32, 10, {"mood": BLINK, "nod": 2, "arms": [_down(-1.0), _down(1.0)]})
		13:
			_cat(c, 32, 9, {"mood": JOY, "arms": [_out(-1.0), _down(1.0)], "feet": [[-6, 57], [7, 53]]})


## The moves, after a video of dancing kittens that kiki picked. Four poses each; the other half of a
## round is the same four mirrored. In a pose: hip, chest and head are offsets from standing straight,
## lh and rh the left and right hand from the chest, lf and rf the feet from the middle of the ground,
## (it only gets as far as REACH from the shoulder), front the hands drawn over the head and body ("l", "r"), look where the face turns to.
const REACH := 12.0  # How far a dancer's paw gets from its shoulder: short paws, no long arms.
const DANCES := [
	[  # Strut: paws held out to the sides, rocking from leg to leg and kicking one out.
		{"hip": [-2, 0], "chest": [-3, 0], "head": [-3, 0], "tilt": -2, "lh": [-18, -3], "rh": [18, 3], "lf": [-7, 0], "rf": [15, -3], "look": -1},
		{"hip": [-1, 2], "chest": [-1, 2], "head": [-1, 3], "lh": [-18, 0], "rh": [18, 1], "lf": [-8, 0], "rf": [10, 0]},
		{"hip": [0, -1], "chest": [0, -1], "head": [0, -1], "lh": [-18, -2], "rh": [18, -2], "lf": [-7, 0], "rf": [7, 0]},
		{"hip": [1, 1], "chest": [2, 1], "head": [2, 2], "tilt": 1, "lh": [-18, 1], "rh": [18, 0], "lf": [-10, -2], "rf": [7, 0]},
	],
	[  # Arm swing: both arms sweep to one side, one of them right across the chest.
		{"hip": [-1, 0], "chest": [1, 0], "head": [1, 0], "tilt": 1, "lh": [9, 1], "rh": [15, 9], "front": "l", "look": 1},
		{"hip": [-2, 1], "chest": [2, 1], "head": [3, 1], "tilt": 2, "lh": [15, -2], "rh": [18, 6], "front": "l", "look": 2},
		{"hip": [-1, 0], "chest": [1, 0], "head": [2, 1], "tilt": 1, "lh": [7, 5], "rh": [13, 12], "front": "l", "look": 1},
		{"hip": [0, -1], "chest": [0, -1], "head": [0, -1], "lh": [-10, 16], "rh": [10, 16]},
	],
	[  # Paw pump: one paw up by the cheek and down again, the other arm hanging.
		{"hip": [1, 0], "chest": [-1, 0], "head": [-1, 0], "tilt": -1, "lh": [-12, -4], "rh": [12, 12], "front": "l", "look": -1},
		{"hip": [2, -1], "chest": [-2, -1], "head": [-3, -1], "tilt": -3, "lh": [-14, -13], "rh": [13, 11], "front": "l", "look": -2},
		{"hip": [1, 1], "chest": [-1, 1], "head": [-2, 2], "tilt": -2, "lh": [-6, 1], "rh": [12, 12], "front": "l", "look": -1},
		{"hip": [0, 2], "chest": [0, 2], "head": [0, 3], "lh": [-7, 6], "rh": [7, 6], "front": "lr"},
	],
	[  # Side lean: a leg stretched far out, the body leaning away from it, a paw on the chest.
		{"hip": [2, 2], "chest": [5, 3], "head": [7, 4], "tilt": 2, "lh": [3, 4], "rh": [16, 6], "lf": [-15, 0], "rf": [7, 0], "front": "l", "look": 1},
		{"hip": [4, 4], "chest": [8, 5], "head": [11, 7], "tilt": 3, "lh": [4, 3], "rh": [17, 3], "lf": [-19, 0], "rf": [8, 0], "front": "l", "look": 2},
		{"hip": [2, 1], "chest": [4, 2], "head": [5, 3], "tilt": 1, "lh": [0, 4], "rh": [14, 9], "lf": [-12, 0], "rf": [7, 0], "front": "l", "look": 1},
		{"hip": [0, -1], "chest": [0, -1], "head": [0, -1], "lh": [-5, 4], "rh": [5, 4], "front": "lr"},
	],
	[  # Shuffle: a knee up with the other paw swinging, then a wide step down.
		{"hip": [-2, -2], "chest": [-1, -2], "head": [-1, -2], "tilt": -1, "lh": [-7, 0], "rh": [17, 7], "lf": [-5, 0], "rf": [8, -9], "front": "l", "look": -1},
		{"hip": [0, 0], "chest": [0, 0], "head": [0, 1], "lh": [-12, 7], "rh": [16, 5], "lf": [-6, 0], "rf": [12, -2]},
		{"hip": [1, 3], "chest": [1, 3], "head": [1, 4], "tilt": 1, "lh": [-16, 6], "rh": [16, 6], "lf": [-11, 0], "rf": [12, 0]},
		{"hip": [1, -2], "chest": [1, -2], "head": [1, -3], "lh": [-15, 8], "rh": [8, 4], "lf": [-8, -4], "rf": [5, -1], "front": "r"},
	],
	[  # Cheer: down, then up in the air with both paws by the cheeks. Not mirrored, see _dancer().
		{"hip": [0, 5], "chest": [0, 6], "head": [0, 7], "lh": [-15, 9], "rh": [15, 9], "lf": [-8, 0], "rf": [8, 0], "mood": BLINK},
		{"hip": [0, -4], "chest": [0, -4], "head": [0, -4], "lh": [-17, -6], "rh": [17, -6], "lf": [-6, -1], "rf": [6, -1], "mood": JOY},
		{"hip": [0, -4], "chest": [0, -4], "head": [0, -4], "lh": [-18, -9], "rh": [18, -9], "lf": [-10, -8], "rf": [10, -8], "mood": JOY},
		{"hip": [0, 2], "chest": [0, 2], "head": [0, 3], "lh": [-18, -7], "rh": [18, -7], "lf": [-9, 0], "rf": [9, 0], "mood": JOY},
	],
	[  # Worn out: arms hanging, puffing.
		{"hip": [0, 2], "chest": [0, 3], "head": [0, 5], "lh": [-10, 17], "rh": [10, 17], "mood": BORED},
		{"hip": [0, 2], "chest": [0, 3], "head": [0, 6], "lh": [-10, 17], "rh": [10, 17], "mood": BORED},
		{"hip": [0, 3], "chest": [0, 4], "head": [0, 7], "lh": [-10, 17], "rh": [10, 17], "mood": BLINK},
		{"hip": [0, 2], "chest": [0, 3], "head": [0, 6], "lh": [-10, 17], "rh": [10, 17], "mood": BLINK},
	],
]


static func _mirrored(pose: Dictionary) -> Dictionary:
	var out := pose.duplicate()
	for pair in [["hip", "hip"], ["chest", "chest"], ["head", "head"], ["lh", "rh"], ["rh", "lh"], ["lf", "rf"], ["rf", "lf"]]:
		out.erase(pair[1])
	for pair in [["hip", "hip"], ["chest", "chest"], ["head", "head"], ["lh", "rh"], ["rh", "lh"], ["lf", "rf"], ["rf", "lf"]]:
		if pose.has(pair[0]):
			out[pair[1]] = [-int(pose[pair[0]][0]), pose[pair[0]][1]]
	out["tilt"] = -int(pose.get("tilt", 0))
	out["look"] = -int(pose.get("look", 0))
	out["front"] = {"l": "r", "r": "l"}.get(pose.get("front", ""), pose.get("front", ""))
	return out


func _dancer(col: int, row: int) -> void:
	var c: Dictionary = CATS[row / 7]
	var move := row % 7
	var pose: Dictionary = DANCES[move][col % 4]
	if col >= 4 and move != 5:
		pose = _mirrored(pose)
	var ground := Vector2(40.0, 76.0)
	var hip := ground + Vector2(0, -15) + _v(pose, "hip", [0, 0])
	var chest := ground + Vector2(0, -29) + _v(pose, "chest", [0, 0])
	var head := Vector2i(16, 7) + Vector2i(_v(pose, "head", [0, 0]))
	var fur := Color(c["fur"])
	var shade := Color(c["shade"])
	var belly := Color(c["belly"])
	var mark := Color(c["mark"])
	var plain: bool = c["style"] == "plain"
	# The tail swings against the hips.
	var sway := sin(TAU * float(col) / 8.0) * 3.0
	_layer(func() -> void:
		var tail := [[hip.x + 7.0, hip.y + 5.0], [hip.x + 15.0, hip.y + 6.0], [hip.x + 19.0 + sway * 0.5, hip.y], [hip.x + 18.0 + sway, hip.y - 7.0]]
		_stroke(tail, 4.4, fur)
		_stroke([[tail[2][0] * 0.5 + tail[3][0] * 0.5, hip.y - 3.5], tail[3]], 4.4, shade if plain else mark))
	for side in [-1.0, 1.0]:
		if _v(pose, "lf" if side < 0.0 else "rf", [0, 0]).y > -6.0 or move == 5:
			_dancer_leg(c, pose, hip, side)
	# The body, a pear between chest and hips, with a pale tummy.
	_layer(func() -> void:
		for k in range(13):
			var t := float(k) / 12.0
			var at := chest.lerp(hip, t)
			_ellipse(at.x, at.y, 9.0 + 2.4 * t, 9.0, shade)
		for k in range(13):
			var t := float(k) / 12.0
			var at := chest.lerp(hip, t)
			_ellipse(at.x - 1.2, at.y - 0.4, 7.8 + 2.4 * t, 8.4, fur)
		if c["style"] == "tabby":
			for t: float in [0.35, 0.7, 1.05]:
				var at := chest.lerp(hip, t)
				var wide := 9.0 + 2.4 * minf(t, 1.0)
				_rect(roundi(at.x - wide), roundi(at.y), roundi(at.x - wide) + 3, roundi(at.y), mark)
				_rect(roundi(at.x + wide) - 4, roundi(at.y), roundi(at.x + wide) - 1, roundi(at.y), mark)
		elif c["style"] == "calico":
			_ellipse(hip.x + 8.0, hip.y - 1.0, 3.4, 5.0, mark)
		for k in range(9):
			var at := chest.lerp(hip, 0.15 + 0.85 * float(k) / 8.0)
			_ellipse(at.x, at.y + 1.0, 4.6 + 0.2 * k, 6.0, belly))
	for side in [-1.0, 1.0]:  # A lifted knee comes in front.
		if _v(pose, "lf" if side < 0.0 else "rf", [0, 0]).y <= -6.0 and move != 5:
			_dancer_leg(c, pose, hip, side)
	var front := String(pose.get("front", ""))
	for over in [false, true]:
		for side in [-1.0, 1.0]:
			if front.contains("l" if side < 0.0 else "r") != over:
				continue
			var hand := chest + _v(pose, "lh" if side < 0.0 else "rh", [side * 11.0, 13.0])
			var top := chest + Vector2(side * 7.5, -1.0)
			hand = top + (hand - top).limit_length(REACH)
			_layer(func() -> void:
				var elbow := _bend(top, hand, REACH * 0.5, Vector2(side * 0.7, 1.0))
				_stroke([[top.x, top.y], [elbow.x, elbow.y], [hand.x, hand.y]], 6.8, fur if side < 0.0 else shade)
				_ellipse(hand.x, hand.y, 4.1, 3.9, belly if not plain else fur))
		if not over:
			_head(c, head.x, head.y, int(pose.get("mood", BLINK if col % 4 == 3 and move == 2 else CALM)), false, int(pose.get("look", 0)), int(pose.get("tilt", 0)))


func _dancer_leg(c: Dictionary, pose: Dictionary, hip: Vector2, side: float) -> void:
	var foot := Vector2(40.0, 76.0) + _v(pose, "lf" if side < 0.0 else "rf", [side * 6.0, 0])
	_layer(func() -> void:
		var top := hip + Vector2(side * 5.0, 3.0)
		var ankle := foot + Vector2(0, -3.0)
		var knee := _bend(top, ankle, 7.0, Vector2(side, -0.6))
		_stroke([[top.x, top.y], [knee.x, knee.y], [ankle.x, ankle.y]], 7.4, Color(c["fur"]) if side < 0.0 else Color(c["shade"]))
		_ellipse(foot.x + side, foot.y - 1.6, 5.2, 2.9, Color(c["belly"]) if c["style"] != "plain" else Color(c["fur"])))


static func _v(pose: Dictionary, key: String, normal: Array) -> Vector2:
	var p: Array = pose.get(key, normal)
	return Vector2(float(p[0]), float(p[1]))


## The elbow or knee between two ends, each half `half` px long, bent towards `way`.
static func _bend(a: Vector2, b: Vector2, half: float, way: Vector2) -> Vector2:
	var mid := (a + b) * 0.5
	var short := a.distance_to(b) * 0.5
	if short >= half:
		return mid
	var side := (b - a).orthogonal().normalized()
	if side == Vector2.ZERO:
		side = way.normalized()
	return mid + side * sqrt(half * half - short * short) * (1.0 if side.dot(way) >= 0.0 else -1.0)


func _fan(col: int, row: int) -> void:
	var c: Dictionary = CATS[row]
	match col:
		0, 1:
			_cat(c, 32, 10 + col, {"back": true, "nod": col, "arms": [_down(-1.0), _down(1.0)], "feet": [[-6, 56 - col], [6, 56 - col]], "tail": 1 - 2 * col})
		2:
			_cat(c, 32, 10, {"back": true, "arms": [_up(-1.0), _up(1.0)]})
		3:  # A fist in the air, ears flat.
			_cat(c, 32, 10, {"back": true, "mood": ANGRY, "arms": [_up(-1.0), _hip(1.0)], "tail": 1})
		4:
			_cat(c, 32, 10, {"back": true, "mood": ANGRY, "dx": 1, "arms": [_hip(-1.0), [[8, 38], [15, 37], [19, 31]]], "tail": -1})
		5:
			_cat(c, 32, 10, {"back": true, "mood": ANGRY, "dx": -1, "arms": [_hip(-1.0), [[8, 38], [16, 34], [20, 27]]], "tail": -1})


func _shadow(_col: int, _row: int) -> void:
	_ellipse(20.0, 4.0, 18.0, 3.6, Color(0.1, 0.04, 0.2, 0.35))


# --- Band -----------------------------------------------------------------------------------------

func _band(col: int, row: int) -> void:
	var mood: int = [CALM, SING, JOY, SHOCK, SAD][col]
	if row == 1:
		_drummer(CATS[0], col, mood)
	else:
		_guitarist(CATS[1] if row == 0 else CATS[4], col, mood, row == 2)


func _guitarist(c: Dictionary, col: int, mood: int, bass: bool) -> void:
	# The bass player stands the other way round, with a longer neck.
	var s := -1.0 if bass else 1.0
	var hy := 18
	var feet := [[-7, 56], [7, 56]]
	if col == 2:
		hy = 14
		feet = [[-10, 57], [11, 54]]
	_cat(c, 48, hy, {"mood": mood, "feet": feet, "tail": -s, "dx": 0 if col != 3 else int(-s) * 2})
	if col == 3:  # It lets go of the strings.
		_axe(48.0, float(hy), s, bass)
		_arm(c, 48.0, float(hy), _up(-1.0))
		_arm(c, 48.0, float(hy), _up(1.0))
		return
	_axe(48.0, float(hy), s, bass)
	var strum: float = [44.0, 48.0, 43.0, 0.0, 49.0][col]
	_arm(c, 48.0, float(hy), [[-s * 9, 39], [-s * 12, 43], [-s * 6, strum]])
	_arm(c, 48.0, float(hy), [[s * 9, 39], [s * 13, 40], [s * (18 if col % 2 == 0 else 15), 34 if col % 2 == 0 else 36]])


## An electric guitar across the tummy, its neck pointing to side `s`.
func _axe(x: float, y: float, s: float, bass: bool) -> void:
	var body: Array = STRINGS[2] if bass else STRINGS[0]
	var far := 29.0 if bass else 26.0
	var top := 21.0 if bass else 25.0
	_layer(func() -> void:
		_stroke([[x, y + 47.5], [x + s * far, y + top]], 3.4, Color("#8A5230"))
		_stroke([[x + s * far, y + top], [x + s * (far + 2.5), y + top - 3.0]], 6.0, body[0]))
	_stroke([[x, y + 46.8], [x + s * far, y + top - 0.8]], 1.0, Color("#F0D8A8"))
	_layer(func() -> void:
		_ellipse(x - s * 9.0, y + 50.5, 9.0, 7.6, body[0])
		_ellipse(x + s * 1.5, y + 47.0, 7.0, 6.4, body[0])
		_ellipse(x - s * 9.0, y + 49.6, 8.4, 6.6, body[1])
		_ellipse(x + s * 1.5, y + 46.2, 6.4, 5.4, body[1])
		_poly([[x + s * 3.0, y + 43], [x + s * 10.0, y + 37], [x + s * 7.0, y + 45]], body[1])
		_ellipse(x - s * 11.0, y + 46.5, 3.6, 1.5, body[2]))
	_slab(int(x - s * 4.0) - 5, int(y) + 47, int(x - s * 4.0) + 4, int(y) + 51, WHITE)
	_rect(int(x - s * 4.0) - 3, int(y) + 48, int(x - s * 4.0) - 2, int(y) + 50, LINE)
	_rect(int(x - s * 4.0) + 1, int(y) + 48, int(x - s * 4.0) + 2, int(y) + 50, LINE)


func _drummer(c: Dictionary, col: int, mood: int) -> void:
	var red: Array = STRINGS[0]
	var steel := Color("#A9B4C4")
	# Cymbal stands behind.
	for s in [-1, 1]:
		var tilt := 1 if (col == 0 and s < 0) or (col == 1 and s > 0) else 0
		_layer(func() -> void:
			_rect(47 + s * 36, 36, 48 + s * 36, 74, steel)
			_rect(44 + s * 36, 74, 51 + s * 36, 75, steel))
		_layer(func() -> void:
			_poly([[48 + s * 36 - 11, 34 + tilt * 2], [48 + s * 36, 31], [48 + s * 36 + 11, 34 - tilt * 2], [48 + s * 36, 37]], GOLD)
			_rect(47 + s * 36, 30, 48 + s * 36, 31, GLOW))
		_rect(41 + s * 36, 33, 47 + s * 36, 33, GLOW)
	_cat(c, 48, 6 if col != 2 else 4, {"mood": mood})
	var hy := 6 if col != 2 else 4
	# Floor toms, then the two small ones, then the big drum in front.
	for s in [-1, 1]:
		_tom(48 + s * 27, 54, 9, 17, red)
	for s in [-1, 1]:
		_tom(48 + s * 11, 45, 9, 10, red)
	_layer(func() -> void: _ellipse(48.0, 63.0, 14.5, 13.0, red[0]))
	_ellipse(48.0, 63.0, 13.5, 12.0, red[1])
	_ellipse(48.0, 63.0, 11.5, 10.0, Color("#D8D0E0"))
	_ellipse(48.0, 62.6, 11.0, 9.4, WHITE)
	_stamp(PAW, 43, 58, PURPLE[2])
	# Arms and sticks.
	var ends := [[-20, 34, 17, 41], [-17, 41, 20, 34], [-19, 30, 19, 30], [-19, 30, 19, 30], [-14, 42, 14, 42]]
	var e: Array = ends[col]
	for s: float in [-1.0, 1.0]:
		var hand := Vector2(float(e[0 if s < 0.0 else 2]), float(e[1 if s < 0.0 else 3]))
		if col < 3:
			var way := Vector2(s * (7.0 if col == 2 else 11.0), -14.0 if col == 2 else -7.0) if hand.y < 38.0 else Vector2(s * 9.0, 6.0)
			_layer(func() -> void: _stroke([[48.0 + hand.x, hy + hand.y], [48.0 + hand.x + way.x, hy + hand.y + way.y]], 2.4, Color("#F0CB92")))
		_arm(c, 48.0, float(hy), [[s * 9.0, 36], [s * 14.0, 39 if hand.y > 38.0 else 36], [hand.x, hand.y]])


## A drum seen from the front, a little from above: `r` wide to each side, top skin at y.
func _tom(cx: int, y: int, r: int, h: int, tones: Array) -> void:
	_layer(func() -> void:
		_ellipse(float(cx), float(y + h), float(r), 3.0, tones[0])
		_rect(cx - r, y, cx + r - 1, y + h, tones[1])
		_rect(cx + r - 4, y, cx + r - 1, y + h, tones[0])
		_rect(cx - r + 2, y, cx - r + 3, y + h, tones[2])
		_ellipse(float(cx), float(y), float(r), 3.4, Color("#C9C2D4"))
		_ellipse(float(cx), float(y) - 0.4, float(r) - 1.0, 2.6, WHITE))


# --- Small signs ----------------------------------------------------------------------------------

func _fx(col: int, _row: int) -> void:
	match col:
		0:  # The mark of anger: four bent strokes.
			var red := Color("#FF4056")
			_layer(func() -> void:
				for mx in [false, true]:
					for my in [false, true]:
						for p in [[9, 4], [10, 4], [9, 5], [10, 5], [9, 6], [10, 6], [9, 7], [10, 7], [8, 8], [9, 8], [8, 9], [9, 9], [4, 9], [5, 9], [6, 9], [7, 9], [4, 10], [5, 10], [6, 10], [7, 10], [8, 10]]:
							_put(23 - int(p[0]) if mx else int(p[0]), 23 - int(p[1]) if my else int(p[1]), red),
				Color("#7A1226"))
		1:
			_layer(func() -> void:
				_ellipse(8.5, 9.0, 4.8, 4.6, Color("#FF5C8A"))
				_ellipse(15.5, 9.0, 4.8, 4.6, Color("#FF5C8A"))
				_poly([[4.0, 10.5], [20.0, 10.5], [12.0, 19.5]], Color("#FF5C8A"))
				_rect(6, 7, 7, 8, WHITE), Color("#8A1C46"))
		2, 3:
			var tone := Color("#FF7FB8") if col == 2 else Color("#6FD8FF")
			_layer(func() -> void:
				if col == 2:
					_rect(9, 4, 10, 17, tone)
					_rect(17, 4, 18, 15, tone)
					_rect(9, 4, 18, 7, tone)
					_ellipse(8.0, 18.0, 3.4, 2.8, tone)
					_ellipse(16.0, 16.0, 3.4, 2.8, tone)
				else:
					_rect(12, 4, 13, 17, tone)
					_poly([[14, 4], [19, 9], [19, 13], [14, 9]], tone)
					_ellipse(11.0, 18.0, 3.4, 2.8, tone), DARK)
		4:
			_layer(func() -> void:
				var points := []
				for k in range(10):
					var v := Vector2.from_angle(-PI * 0.5 + TAU * float(k) / 10.0) * (9.0 if k % 2 == 0 else 4.4)
					points.append([12.0 + v.x, 12.5 + v.y])
				_poly(points, GOLD)
				_rect(10, 9, 11, 10, WHITE), Color("#8A5A12"))
		5:
			_poly([[12, 3], [13.6, 10.4], [21, 12], [13.6, 13.6], [12, 21], [10.4, 13.6], [3, 12], [10.4, 10.4]], WHITE)
		6, 7, 8:  # Faces for the crowd's mood.
			var fur: Color = [Color("#8CE06A"), Color("#FFC94A"), Color("#FF6B70")][col - 6]
			_layer(func() -> void:
				for s in [false, true]:
					var ear := [[3, 12], [3.5, 3], [5, 3], [11, 8]]
					if s:
						ear = ear.map(func(p: Array) -> Array: return [24.0 - float(p[0]), p[1]])
					_poly(ear, fur)
				_ellipse(12.0, 13.5, 9.6, 7.6, fur))
			if col == 6:
				for x in [7, 14]:
					_dots([[x, 13], [x + 1, 12], [x + 2, 13]], LINE)
				_rect(10, 15, 13, 17, Color("#A82E48"))
			elif col == 7:
				_rect(7, 12, 9, 12, LINE)
				_rect(14, 12, 16, 12, LINE)
				_rect(10, 16, 13, 16, LINE)
			else:
				_dots([[6, 10], [7, 11], [8, 12], [17, 10], [16, 11], [15, 12]], LINE)
				_rect(7, 13, 8, 13, LINE)
				_rect(15, 13, 16, 13, LINE)
				_rect(10, 16, 13, 16, LINE)
				_dots([[9, 17], [14, 17]], LINE)
		9:  # A sigh: a small puff.
			_layer(func() -> void:
				_ellipse(9.0, 13.0, 4.0, 3.6, WHITE)
				_ellipse(14.5, 11.5, 4.6, 4.4, WHITE)
				_ellipse(12.0, 15.5, 5.4, 3.0, Color("#DCE4F4")), Color("#6A6A90"))


func _splat(col: int, row: int) -> void:
	# Strawberry, orange, lime, blueberry.
	var tones: Array = [[Color("#B3283A"), Color("#F0444E"), Color("#FF9A90")], [Color("#D06A10"), Color("#FFA02E"), Color("#FFD08A")],
		[Color("#4F9A20"), Color("#8CD83C"), Color("#D0F59A")], [Color("#3A3FA8"), Color("#5F78E8"), Color("#A8B8FF")]][row]
	_layer(func() -> void:
		var spots := [[16, 5], [26, 10], [27, 20], [17, 27], [6, 22], [5, 10]]
		if col == 0:
			for p in spots:
				_ellipse(float(p[0]), float(p[1]), 2.4, 2.4, tones[1])
			_ellipse(16.0, 15.5, 7.5, 7.0, tones[1])
			_ellipse(16.0, 15.5, 4.0, 3.6, tones[2])
			return
		for p in spots:
			_stroke([[16, 15], [16.0 + (float(p[0]) - 16.0) * 0.8, 15.0 + (float(p[1]) - 15.0) * 0.8]], 5.0, tones[1])
		_ellipse(16.0, 15.5, 8.6, 7.6, tones[1])
		_ellipse(17.0, 18.0, 6.4, 4.0, tones[0])
		_ellipse(15.6, 15.4, 6.6, 5.0, tones[1])
		_ellipse(12.5, 12.0, 2.6, 1.8, tones[2])
		if col == 2:
			_stroke([[11, 20], [11, 28]], 3.4, tones[1])
			_stroke([[20, 20], [20, 26]], 3.4, tones[1])
			_ellipse(11.0, 28.5, 2.2, 2.2, tones[0]))


func _bubble(_col: int, _row: int) -> void:
	_layer(func() -> void:
		_slab(1, 1, 38, 18, WHITE)
		_slab(2, 2, 37, 17, WHITE)
		_poly([[14, 18], [22, 18], [15, 25]], WHITE))


# --- Dance floor ----------------------------------------------------------------------------------

## A wall of light panels, a mirror ball, speakers down both sides and the floor the cats dance on.
func _club(_col: int, blink: int) -> void:
	_img.fill(Color("#2A1846"))
	# The panels: dim, so the cats stand out, a few of them lit.
	for gy in range(5):
		for gx in range(15):
			var x := gx * 16
			var y := 34 + gy * 16
			var n := absi(hash(Vector2i(gx * 7 + 3, gy * 13 + 5)))
			var tone: Color = Color("#3E2468") if (gx + gy) % 2 == 0 else Color("#472A76")
			if (n / 7) % 5 == blink * 2:
				tone = [Color("#8A3A86"), Color("#34609E"), Color("#6A3FB0"), Color("#2F7C86")][n % 4]
			_rect(x + 1, y + 1, x + 14, y + 14, tone)
			_rect(x + 1, y + 1, x + 14, y + 1, tone.lightened(0.18))
			_rect(x + 1, y + 14, x + 14, y + 14, tone.darkened(0.25))
	# Beams from the lamps under the ceiling.
	var beams := [[50, 96, Color("#FF7FB8")], [92, 40, Color("#6FE8FF")], [148, 200, Color("#FFE27A")], [190, 142, Color("#B48AFF")]]
	for b in beams:
		var foot: float = float(b[1]) + (6.0 if blink == 1 else -6.0)
		var glow: Color = b[2]
		glow.a = 0.16
		_poly([[b[0] - 3, 30], [b[0] + 3, 30], [foot + 20.0, 150], [foot - 20.0, 150]], glow)
	# The ceiling and a scalloped curtain along it.
	_rect(0, 0, 239, 21, Color("#1E1034"))
	for i in range(15):
		var x := i * 16
		_ellipse(x + 8.0, 22.0, 8.0, 7.0, LINE)
		_rect(x, 14, x + 15, 21, Color("#C2305E"))
		_ellipse(x + 8.0, 21.0, 7.4, 6.6, Color("#C2305E"))
		_rect(x + 3, 14, x + 4, 25, Color("#E8527E"))
		_rect(x + 11, 14, x + 12, 25, Color("#94204A"))
	_rect(0, 12, 239, 14, GOLD)
	_rect(0, 14, 239, 14, Color("#C98A1E"))
	for b in beams:
		var at := int(b[0])
		var tone: Color = b[2]
		_layer(func() -> void:
			_rect(at - 5, 24, at + 4, 30, Color("#4B4560"))
			_rect(at - 4, 31, at + 3, 32, tone))
	# The mirror ball.
	_rect(119, 14, 120, 40, Color("#8E86A8"))
	_layer(func() -> void:
		_ellipse(120.0, 54.0, 14.0, 14.0, Color("#8C96B8")), DARK)
	for gy in range(7):
		for gx in range(7):
			var x := 106 + gx * 4
			var y := 40 + gy * 4
			if Vector2(float(x) + 2.0 - 120.0, float(y) + 2.0 - 54.0).length() > 13.0:
				continue
			var n := absi(hash(Vector2i(gx * 5 + blink * 3, gy * 11)))
			var d := Vector2(float(x) - 114.0, float(y) - 47.0).length()
			var tone := Color("#E8F0FF") if d < 6.0 else (Color("#B4C0E0") if d < 13.0 else Color("#7480A8"))
			if n % 6 == 0:
				tone = [Color("#FF9CC4"), Color("#98E8FF"), Color("#FFE27A")][n / 6 % 3]
			_rect(x, y, x + 2, y + 2, tone)
	# The floor: glossy boards running towards us, with pools of light.
	for y in range(114, 176):
		for x in range(240):
			var t := float(y - 114) / 62.0
			var along := (float(x) - 119.5) / (0.55 + 0.6 * t)
			var tone := Color("#5A3590") if posmod(floori(along / 14.0), 2) == 0 else Color("#643E9E")
			_put(x, y, tone.lerp(Color("#3E2468"), 0.45 * (1.0 - t)))
	var pools := [Color("#FF7FB8"), Color("#6FE8FF"), Color("#FFE27A"), Color("#8CE06A")]
	for i in range(4):
		var tone: Color = pools[(i + blink * 2) % 4]
		tone.a = 0.28
		_ellipse(48.0 + 48.0 * i, 134.0 if i % 2 == 0 else 152.0, 24.0, 8.0, tone)
		tone.a = 0.25
		_ellipse(48.0 + 48.0 * i, 134.0 if i % 2 == 0 else 152.0, 15.0, 5.0, tone)
	_rect(0, 112, 239, 112, GOLD)
	_rect(0, 113, 239, 114, Color("#1E1034"))
	# Speakers, two high, down both sides.
	for x in [30, 180]:
		for i in range(2):
			_speaker(x, 56 + i * 32, 30, 32, Color("#6FE8FF") if (i + blink) % 2 == 0 else Color("#FF7FB8"), blink)


## A speaker seen from the front: one big cone and a small one.
func _speaker(x: int, y: int, w: int, h: int, ring: Color, blink: int) -> void:
	_layer(func() -> void:
		_rect(x, y, x + w - 1, y + h - 1, Color("#4B4560"))
		_rect(x, y, x + w - 1, y + 1, Color("#7A7296"))
		_rect(x + w - 2, y + 2, x + w - 1, y + h - 1, Color("#37324A")), Color("#15101F"))
	var cx := float(x) + float(w) * 0.5
	var r := float(mini(w, h)) * 0.32 + (0.6 if blink == 1 else 0.0)
	var cy := float(y + h) - r - 3.0
	_ellipse(cx, cy, r, r, ring)
	_ellipse(cx, cy, r - 1.5, r - 1.5, Color("#221C30"))
	_ellipse(cx, cy, r * 0.42, r * 0.42, Color("#5A5474"))
	_ellipse(cx - 1.0, cy - 1.0, r * 0.2, r * 0.2, Color("#9A94B4"))
	_ellipse(cx, float(y) + 5.0, 2.6, 2.6, ring)
	_ellipse(cx, float(y) + 5.0, 1.4, 1.4, Color("#221C30"))


## The board's frame, a solid slab: its top edge all round and its front below.
func _floor(blink: int, _row: int) -> void:
	_slab(0, 0, 183, 187, DARK)
	_slab(1, 1, 182, 178, PURPLE[2])
	_rect(2, 1, 181, 2, PURPLE[3])
	_rect(1, 2, 2, 177, PURPLE[3])
	_rect(181, 3, 182, 177, PURPLE[1])
	_rect(1, 179, 182, 186, PURPLE[0])
	_rect(1, 179, 182, 179, GOLD)
	_rect(1, 180, 182, 180, Color("#C98A1E"))
	_rect(7, 7, 176, 176, DARK)
	for i in range(12):
		var at := 3 + 16 * i
		if i < 11:
			_bulb(at + 8, 3, i, blink)
			_bulb(at + 8, 178, i + 1, blink)
			_bulb(3, at + 8, i + 1, blink)
			_bulb(179, at + 8, i, blink)


func _tile(col: int, row: int) -> void:
	var t: Array = TILES[row]
	if col == 2:  # Its new colour comes up from the middle of the white.
		_slab(1, 1, 22, 22, t[2])
		_slab(1, 1, 21, 20, WHITE)
		_slab(5, 5, 17, 17, t[2])
		_slab(7, 7, 15, 15, t[1])
		return
	var face: Color = t[1] if col == 0 else t[1].lerp(t[2], 0.5)
	_slab(1, 1, 22, 22, t[0] if col == 0 else t[1])
	_slab(1, 1, 21, 20, face)
	_rect(2, 1, 20, 1, t[2] if col == 0 else WHITE)
	_rect(1, 2, 1, 19, t[2] if col == 0 else WHITE)
	# The light on its glass: one clean corner.
	_rect(4, 4, 10, 5, t[2] if col == 0 else WHITE)
	_rect(4, 4, 5, 10, t[2] if col == 0 else WHITE)


func _tile_fx(col: int, _row: int) -> void:
	if col == 2:
		_slab(2, 2, 29, 29, WHITE)
		return
	_slab(0, 0, 31, 31, Color(1.0, 1.0, 1.0, 0.25))
	_slab(2, 2, 29, 29, Color(1.0, 1.0, 1.0, 0.45))
	_slab(4, 4, 27, 27, WHITE)
	if col == 1:
		for p in [[9, 9, 4], [21, 13, 3], [12, 21, 3]]:
			var x := int(p[0])
			var y := int(p[1])
			var r := int(p[2])
			_rect(x - r, y, x + r, y, GOLD)
			_rect(x, y - r, x, y + r, GOLD)
			_rect(x - 1, y - 1, x + 1, y + 1, GOLD)


## A held tile of any size, lit like the held one of tiles.png.
func _lit_slab(b: Array, t: Array) -> void:
	var x0 := int(b[0])
	var y0 := int(b[1])
	var x1 := int(b[2])
	var y1 := int(b[3])
	_slab(x0, y0, x1, y1, t[1])
	_slab(x0, y0, x1 - 1, y1 - 2, t[1].lerp(t[2], 0.5))
	_rect(x0 + 1, y0, x1 - 1, y0, WHITE)
	_rect(x0, y0 + 1, x0, y1 - 3, WHITE)
	_rect(x0 + 3, y0 + 3, x0 + 9, y0 + 4, WHITE)
	_rect(x0 + 3, y0 + 3, x0 + 4, y0 + 9, WHITE)


func _tile_move(col: int, row: int) -> void:
	var t: Array = TILES[row]
	if col < 6:
		_lit_slab([[6, 8, 25, 26], [4, 9, 27, 27], [7, 2, 24, 26], [4, 3, 27, 27], [6, 4, 25, 26], [5, 5, 26, 26]][col], t)
		if col == 2 or col == 3:  # Brightest at the top of its hop.
			for y in range(32):
				for x in range(32):
					if _at(x, y).a > 0.0:
						_put(x, y, Color(1.0, 1.0, 1.0, 0.3))
		return
	if col < 14:
		_lit_slab([5, 5, 26, 26], t)
		var at := 4 + (col - 6) * 8
		for y in range(6, 25):
			for x in range(6, 26):
				var d := x + y - at
				if d >= 0 and d < 5 or d >= 7 and d < 9:
					_put(x, y, Color(1.0, 1.0, 1.0, 0.65))
		return
	var step := col - 14
	if step == 5:  # As in tiles.png, a last glint on its corner.
		_slab(5, 5, 26, 26, t[0])
		_slab(5, 5, 25, 24, t[1])
		_rect(6, 5, 24, 5, WHITE)
		_rect(5, 6, 5, 23, WHITE)
		_rect(8, 8, 14, 9, WHITE)
		_rect(8, 8, 9, 14, WHITE)
		return
	var box: Array = [[5, 5, 26, 26], [5, 5, 26, 26], [5, 5, 26, 26], [4, 4, 27, 27], [4, 4, 27, 27]][step]
	_slab(box[0], box[1], box[2], box[3], t[2])
	_slab(box[0], box[1], int(box[2]) - 1, int(box[3]) - 2, WHITE)
	var r := int([2, 5, 8, 10, 11][step])
	_slab(16 - r - 1, 15 - r, 15 + r + 1, 16 + r, t[2])
	_slab(16 - r + 1, 15 - r + 2, 15 + r - 1, 16 + r - 2, t[1])


## It flashes, then turns over like a card, with its white side up in the end.
func _tile_pop(col: int, row: int) -> void:
	var t: Array = TILES[row]
	var half := float([11, 13, 12, 7, 2, 6, 10, 11][col])
	var tall := float([11, 13, 13, 13, 13, 12, 12, 11][col])
	var glow := float([0.5, 0.7, 0.6, 0.45, 0.35, 0.25, 0.15, 0.0][col])
	for ring in range(3):
		var g := float(ring + 1) * (1.0 + float(mini(col, 3)) * 0.5)
		if glow > 0.0:
			_slab(roundi(20.0 - half - g), roundi(20.0 - tall - g), roundi(19.0 + half + g), roundi(19.0 + tall + g), Color(t[2], glow * 0.45))
	var x0 := roundi(20.0 - half)
	var x1 := roundi(19.0 + half)
	var y0 := roundi(20.0 - tall)
	var y1 := roundi(19.0 + tall)
	_slab(x0, y0, x1, y1, t[2])
	if half > 2.0:
		_slab(x0, y0, x1 - 1, y1 - 2, WHITE)
	if col == 0:
		_slab(x0 + 3, y0 + 3, x1 - 4, y1 - 5, t[2])
		_slab(x0 + 6, y0 + 6, x1 - 7, y1 - 8, WHITE)


func _tile_ring(col: int, row: int) -> void:
	var t: Array = TILES[row]
	var k := float(col) / 7.0
	var r := roundi(lerpf(11.0, 21.0, 1.0 - (1.0 - k) * (1.0 - k)))
	var thick := int([4, 4, 3, 3, 2, 1, 1, 0][col])
	if thick > 0:
		_slab(24 - r, 24 - r, 23 + r, 23 + r, WHITE if col < 2 else Color(t[2], 1.0 - k * 0.8))
		_rect(24 - r + thick, 24 - r + thick, 23 + r - thick, 23 + r - thick, CLEAR)
	for i in range(8):
		var way := Vector2.from_angle(TAU * (float(i) + 0.5) / 8.0 + float(row) * 0.3)
		var far := lerpf(12.0, 22.0 if i % 2 == 0 else 18.0, 1.0 - (1.0 - k) * (1.0 - k))
		var x := roundi(23.5 + way.x * far)
		var y := roundi(23.5 + way.y * far)
		var c: Color = WHITE if i % 2 == 0 else GOLD
		if col < 5:
			_dots([[x - 1, y], [x + 1, y], [x, y - 1], [x, y + 1]], c)
		if col < 7:
			_put(x, y, c)


# --- DJ cats --------------------------------------------------------------------------------------

## The festival ground at dusk, as the DJ sees it: sky, wheel, tents and the lawn for the crowd.
func _field(_col: int, blink: int) -> void:
	var sky := [Color("#2E1A58"), Color("#432268"), Color("#662E7E"), Color("#943C88"), Color("#C65084"), Color("#EE7078"), Color("#FF9A70"), Color("#FFC27A")]
	for y in range(96):
		var b := mini(y / 12, 7)
		_rect(0, y, 239, y, sky[b])
		if y % 12 >= 10 and b < 7:  # One row of dither between two bands.
			for x in range(y % 2, 240, 2):
				_put(x, y, sky[b + 1])
	for p in [[14, 10], [38, 22], [66, 6], [87, 18], [109, 8], [131, 24], [152, 9], [176, 17], [203, 7], [226, 21], [50, 34], [164, 33], [98, 36]]:
		var star := GLOW if (int(p[0]) + blink) % 2 == 0 else Color("#B48AD0")
		_put(p[0], p[1], star)
		if int(p[0]) % 3 == 0:
			_dots([[p[0] - 1, p[1]], [p[0] + 1, p[1]], [p[0], p[1] - 1], [p[0], p[1] + 1]], Color("#8A5AA8"))
	# Hills, far and near.
	for x in range(240):
		_rect(x, 78 + roundi(5.0 * sin(x * 0.035 + 1.0)), x, 100, Color("#7A3A86"))
		_rect(x, 86 + roundi(4.0 * sin(x * 0.05 + 3.0)), x, 100, Color("#5A2E78"))
	_wheel(62, 58, 27, blink)
	_tent(150, 94, 44, 34, Color("#FF6F8E"), Color("#FFF3DC"))
	_tent(192, 96, 34, 26, Color("#48A8F8"), Color("#FFF3DC"))
	_tent(16, 96, 34, 26, Color("#FFC22E"), Color("#FFF3DC"))
	_tent(112, 95, 26, 20, Color("#8CD83C"), Color("#FFF3DC"))
	# The lawn, mown in stripes that get wider towards us.
	var y := 94
	var step := 4
	var i := 0
	while y < 176:
		_rect(0, y, 239, mini(y + step, 176) - 1, Color("#3F8F5A") if i % 2 == 0 else Color("#4BA066"))
		y += step
		step += 2
		i += 1
	_rect(0, 94, 239, 94, Color("#2C6E48"))
	for p in [[36, 112], [70, 128], [104, 108], [128, 140], [160, 118], [186, 134], [206, 108], [52, 146], [92, 152], [176, 152]]:
		_dots([[p[0], p[1]], [p[0] + 2, p[1]], [p[0] + 1, p[1] - 1], [p[0] + 1, p[1] + 1]], WHITE)
		_put(int(p[0]) + 1, p[1], GOLD)
	# Strings of lights between two poles.
	for side in [34, 205]:
		_rect(side, 40, side + 1, 116, Color("#3A2458"))
	for x in range(35, 206):
		var t := (float(x) - 120.0) / 85.0
		_put(x, 58 - roundi(14.0 * t * t), Color("#3A2458"))
		if (x - 35) % 14 == 7:
			_bulb(x, 60 - roundi(14.0 * t * t), (x - 35) / 14, blink)


func _wheel(cx: int, cy: int, r: int, blink: int) -> void:
	var frame := Color("#FFB0C8")
	_stroke([[cx, cy], [cx - 14, 96]], 2.4, Color("#8450BC"))
	_stroke([[cx, cy], [cx + 14, 96]], 2.4, Color("#8450BC"))
	for a in range(360):
		var v := Vector2.from_angle(deg_to_rad(float(a)))
		for rr in [float(r), float(r) - 1.0, float(r) - 7.0]:
			_put(roundi(cx + v.x * rr), roundi(cy + v.y * rr), frame if rr > r - 5.0 else Color("#D9789E"))
	for k in range(8):
		var v := Vector2.from_angle(TAU * (float(k) + 0.5 * blink) / 8.0)
		_stroke([[cx, cy], [cx + v.x * r, cy + v.y * r]], 1.0, Color("#D9789E"))
	for k in range(8):
		var v := Vector2.from_angle(TAU * (float(k) + 0.5 * blink) / 8.0) * float(r)
		var gx := roundi(cx + v.x)
		var gy := roundi(cy + v.y)
		var tone: Color = [Color("#FFC22E"), Color("#48A8F8"), Color("#FF5C9A"), Color("#52D266")][k % 4]
		_slab(gx - 4, gy - 1, gx + 3, gy + 6, DARK)
		_rect(gx - 3, gy, gx + 2, gy + 5, tone)
		_rect(gx - 3, gy, gx + 2, gy + 1, WHITE)
	_ellipse(float(cx), float(cy), 4.0, 4.0, GOLD)


## A striped festival tent, front on: a peaked roof with a scalloped edge over straight walls.
func _tent(x: int, base: int, w: int, h: int, stripe: Color, plain: Color) -> void:
	var wall := h * 2 / 5
	var top := base - h
	var mid := x + w / 2
	_layer(func() -> void:
		for i in range(w):
			var band := i * 6 / w
			_rect(x + i, base - wall, x + i, base, (stripe if band % 2 == 0 else plain).darkened(0.12))
		for y in range(top, base - wall + 1):
			var half := float(y - top) / float(h - wall) * (float(w) * 0.5 + 2.0)
			for px in range(roundi(mid - half), roundi(mid + half)):
				var band := floori((float(px) - mid + half) / (half * 2.0) * 6.0)
				_put(px, y, stripe if band % 2 == 0 else plain)
		_poly([[mid - 5, base + 1], [mid, base - wall + 3], [mid + 5, base + 1]], DARK)
		_rect(mid, top - 7, mid, top, Color("#C98A1E"))
		_poly([[mid + 1, top - 7], [mid + 8, top - 4], [mid + 1, top - 2]], GOLD), Color("#3A1E4C"))


## The stage floor towards the crowd: boards, and four lanes of light, 40 wide from x 40.
func _lanes(_col: int, _row: int) -> void:
	_img.fill(Color("#5A3590"))
	for x in range(0, 240, 10):
		_rect(x, 0, x, 23, Color("#4C2B78"))
	_rect(38, 0, 201, 23, DARK)
	for i in range(4):
		var x := 40 + i * 40
		var t: Array = LANES[i]
		_rect(x, 0, x + 39, 23, Color("#2E1C50").lerp(t[0], 0.16))
		_rect(x + 1, 0, x + 38, 0, Color("#2E1C50").lerp(t[0], 0.34))
		_rect(x, 0, x, 23, Color("#2E1C50").lerp(t[1], 0.5))
		_rect(x + 39, 0, x + 39, 23, Color("#2E1C50").lerp(t[1], 0.5))
	_rect(38, 0, 39, 23, GOLD)
	_rect(200, 0, 201, 23, GOLD)


## The front of the stage, footlights on top. Two monitors stand on it, their backs to the crowd.
func _stage_edge(_col: int, blink: int) -> void:
	_rect(0, 6, 239, 15, PURPLE[1])
	_rect(0, 6, 239, 7, PURPLE[3])
	_rect(0, 5, 239, 5, DARK)
	_rect(0, 14, 239, 15, DARK)
	_rect(0, 12, 239, 13, GOLD)
	for i in range(20):
		_bulb(5 + i * 12, 9, i, blink)


func _beat(col: int, row: int) -> void:
	var t: Array = LANES[row]
	if col == 2:
		t = [Color("#4A3A5C"), Color("#6E5C82"), Color("#8E7CA2")]
	elif col == 1:
		t = [t[1], t[2].lerp(WHITE, 0.6), WHITE]
	_slab(2, 1, 37, 30, DARK)
	_slab(3, 2, 36, 29, t[0])
	_slab(3, 2, 36, 25, t[1])
	_rect(4, 2, 35, 3, t[2])
	_rect(3, 3, 4, 24, t[2])
	_slab(7, 6, 32, 21, t[1].lerp(t[0], 0.3 if col != 1 else 0.0))
	if col != 1:
		_stamp(PAW, 16, 10, t[0])
	_stamp(PAW, 15, 9, WHITE if col != 1 else t[0])
	if col == 2:  # Cracked right through.
		_stroke([[20, 2], [16, 8], [23, 14], [17, 20], [21, 29]], 2.0, DARK)


## The DJ's side of the desk, from above: a groove for the pads, then two decks and the mixer.
func _desk(_col: int, _row: int) -> void:
	_img.fill(Color("#3A3350"))
	_rect(0, 0, 239, 0, DARK)
	_rect(0, 1, 239, 2, Color("#6B6288"))
	_rect(0, 34, 239, 34, Color("#251F36"))
	_rect(0, 35, 239, 35, Color("#5A5274"))
	_slab(37, 4, 202, 31, Color("#1C1628"))
	for x in [66, 174]:  # The two records.
		_layer(func() -> void: _slab(x - 25, 38, x + 24, 78, Color("#565072")), Color("#15101F"))
		_ellipse(float(x), 60.0, 21.0, 19.0, Color("#15101F"))
		_ellipse(float(x), 60.0, 19.5, 17.5, Color("#2C2638"))
		_ellipse(float(x), 60.0, 16.0, 14.4, Color("#15101F"))
		_ellipse(float(x), 60.0, 15.0, 13.4, Color("#2C2638"))
		_ellipse(float(x), 60.0, 8.4, 7.6, Color("#FF5C9A") if x < 120 else Color("#48A8F8"))
		_ellipse(float(x), 60.0, 6.0, 5.2, Color("#FF9CC4") if x < 120 else Color("#98D4FF"))
		_ellipse(float(x), 60.0, 1.8, 1.8, WHITE)
		_poly([[x - 13, 49], [x - 9, 46], [x - 5, 53], [x - 7, 54]], Color("#5E5678"))
	# The mixer: two rows of knobs, two faders and the level lights.
	_layer(func() -> void: _slab(96, 38, 143, 78, Color("#6B6288")), Color("#15101F"))
	for i in range(3):
		var tone: Color = [Color("#FF5C9A"), Color("#FFC22E"), Color("#48A8F8")][i]
		_ellipse(104.0 + i * 16.0, 45.0, 4.0, 4.0, Color("#15101F"))
		_ellipse(104.0 + i * 16.0, 45.0, 3.0, 3.0, tone)
		_rect(103 + i * 16, 42, 104 + i * 16, 44, WHITE)
	for x in [104, 136]:
		_rect(x - 1, 52, x, 71, Color("#15101F"))
		_slab(x - 5, 58 if x == 104 else 63, x + 4, 62 if x == 104 else 67, Color("#D5DCE6"))
		_rect(x - 4, 60 if x == 104 else 65, x + 3, 60 if x == 104 else 65, Color("#7C889B"))
	for i in range(6):
		var tone := Color("#52D266") if i > 2 else (Color("#FFC22E") if i > 0 else Color("#FF5468"))
		_rect(115, 53 + i * 3, 118, 54 + i * 3, tone)
		_rect(121, 53 + i * 3, 124, 54 + i * 3, tone if i > 1 else Color("#2C2638"))


func _pad(col: int, row: int) -> void:
	var t: Array = LANES[row]
	var y := 2 if col == 1 else 0
	if col == 2:
		_slab(0, 0, 39, 23, Color(t[2], 0.5))
		t = [t[1], t[2].lerp(WHITE, 0.55), WHITE]
	_slab(2, 1, 37, 22, DARK)
	_slab(3, 2 + y, 36, 21, t[0])
	_slab(3, 2 + y, 36, 17 + y, t[1] if col != 1 else t[1].lerp(t[0], 0.3))
	_rect(4, 2 + y, 35, 2 + y, t[2])
	_rect(3, 3 + y, 3, 16 + y, t[2])
	if col != 2:
		_stamp(PAW, 15, 6 + y, t[0])
	_stamp(PAW, 15, 5 + y, WHITE if col != 2 else t[0])


func _dj_paw(col: int, _row: int) -> void:
	var c: Dictionary = CATS[col]
	_layer(func() -> void:
		# Short and chubby: it gets wide right behind the paw.
		_poly([[7.5, 12], [25, 12], [27.5, 32], [30.5, 80], [1.5, 80], [4.5, 32]], Color(c["shade"]))
		_poly([[7.5, 12], [22, 12], [23.5, 32], [26, 80], [1.5, 80], [4.5, 32]], Color(c["fur"]))
		if c["style"] == "tabby":
			for y in [24, 30]:
				_rect(6, y, 13, y + 1, Color(c["mark"]))
		elif c["style"] == "calico":
			_ellipse(11.0, 29.0, 4.6, 4.6, Color(c["mark"]))
		_rect(3, 36, 28, 41, Color(c["wear"]))
		_rect(3, 41, 28, 41, Color(c["wear_d"]))
		_ellipse(16.0, 11.4, 12.4, 9.6, Color(c["shade"]))
		_ellipse(15.5, 10.8, 11.4, 9.0, Color(c["belly"]) if c["style"] != "plain" else Color(c["fur"])))
	for x in [11, 19]:  # Its toes.
		_rect(x, 3, x + 1, 8, Color(c["shade"]) if c["style"] == "plain" else Color(c["shade"]).lerp(Color(c["belly"]), 0.3))


# --- Cat band -------------------------------------------------------------------------------------

const ARCH_Y := 120.0


static func _in_arch(x: float, y: float, rx: float, ry: float) -> bool:
	if y >= ARCH_Y:
		return absf(x - 120.0) < rx
	return Vector2((x - 120.0) / rx, (y - ARCH_Y) / ry).length() < 1.0


## The festival's stage from the front: the cat-eared shell, the screen, the deck and its skirt.
func _stage(_col: int, blink: int) -> void:
	for y in range(208):
		_rect(0, y, 239, y, [Color("#1C1440"), Color("#241A50"), Color("#302060"), Color("#40286E"), Color("#523078"), Color("#663880")][mini(y / 28, 5)])
	for p in [[8, 12], [24, 34], [40, 9], [61, 20], [84, 7], [108, 16], [139, 6], [160, 19], [183, 11], [200, 30], [222, 8], [233, 44], [12, 62], [228, 80]]:
		_put(p[0], p[1], GLOW if (int(p[0]) + blink) % 2 == 0 else Color("#9A7AC8"))
	# The ears, behind the shell.
	for s: float in [-1.0, 1.0]:
		_layer(func() -> void:
			_poly([[120 + s * 78, 92], [120 + s * 72, 26], [120 + s * 66, 23], [120 + s * 24, 60]], PURPLE[2 if s < 0.0 else 1])
			_poly([[120 + s * 68, 80], [120 + s * 65, 38], [120 + s * 36, 62]], Color("#FF9DB5")), DARK)
	# The shell.
	_layer(func() -> void:
		for y in range(40, 173):
			for x in range(24, 217):
				if not _in_arch(x + 0.5, y + 0.5, 90.0, 74.0) or _in_arch(x + 0.5, y + 0.5, 70.0, 56.0):
					continue
				var tone := Color("#FF7F8E")
				if not _in_arch(x + 0.5, y + 0.5, 84.0, 68.5):
					tone = PURPLE[2] if x < 120 else PURPLE[1]
				elif not _in_arch(x + 0.5, y + 0.5, 82.0, 66.5):
					tone = Color("#FFE0AC")
				elif _in_arch(x + 0.5, y + 0.5, 72.5, 58.0):
					tone = Color("#C93C64")
				_put(x, y, tone), DARK)
	for i in range(15):
		var a := PI * float(i) / 14.0
		_bulb(roundi(119.5 - 77.0 * cos(a)), roundi(ARCH_Y - 62.0 * sin(a)) - 1, i, blink)
	for i in range(3):
		_bulb(42, 131 + i * 13, i + 1, blink)
		_bulb(196, 131 + i * 13, i + 1, blink)
	# Inside: the back wall with the screen, then the curtains.
	for y in range(60, 173):
		for x in range(48, 192):
			if _in_arch(x + 0.5, y + 0.5, 69.0, 55.0):
				_put(x, y, Color("#341C54") if (x / 6) % 2 == 0 else Color("#3C2160"))
	for y in range(64, 134):
		for x in range(68, 172):
			if not _in_arch(x + 0.5, y + 0.5, 56.0, 52.0):
				continue
			if y > 131 or x < 70 or x > 169 or not _in_arch(x + 0.5, y + 0.5, 54.0, 50.0):
				_put(x, y, DARK)  # The screen's frame.
				continue
			var flame := 118.0 + 6.0 * sin(x * 0.33 + blink * 2.4) + 3.0 * sin(x * 0.8 + blink)
			var tone := Color("#B82A4C") if (y / 3 + blink) % 2 == 0 else Color("#A82448")
			if y > flame + 6.0:
				tone = Color("#FFE27A")
			elif y > flame:
				tone = Color("#FF8A3C")
			_put(x, y, tone)
	for y in range(68, 173):  # The curtains, tied back below the middle.
		for x in range(50, 190):
			if not _in_arch(x + 0.5, y + 0.5, 69.0, 55.0):
				continue
			var off := absf(x + 0.5 - 120.0)
			var open := 46.0 + (10.0 if y > 126 else 10.0 * float(y - 68) / 58.0) + (0.0 if y < 128 else -5.0 * minf(float(y - 128) / 30.0, 1.0))
			if off > open:
				var fold := posmod(floori(off - open), 7)
				_put(x, y, Color("#E8527E") if fold in [2, 3] else (Color("#94204A") if fold in [0, 6] else Color("#C2305E")))
	for s in [-1, 1]:
		_rect(120 + s * 62 - 6, 126, 120 + s * 62 + 5, 128, GOLD)
	# The deck: boards towards the back, a riser for the drums.
	for y in range(144, 173):
		for x in range(50, 190):
			if absf(x + 0.5 - 120.0) < 69.0:
				var along := (float(x) - 119.5) / (0.8 + 0.2 * float(y - 144) / 28.0)
				_put(x, y, Color("#C48A52") if posmod(floori(along), 12) == 0 else Color("#E2A86C").lerp(Color("#B87C4C"), 0.5 * (1.0 - float(y - 144) / 28.0)))
	_rect(51, 143, 188, 143, DARK)
	_layer(func() -> void:
		_poly([[76, 146], [164, 146], [170, 154], [70, 154]], Color("#9A6CD0"))
		_rect(70, 154, 169, 160, PURPLE[1])
		_rect(70, 154, 169, 154, GOLD), DARK)
	# The front of the stage, right across, with the lights along it.
	_rect(0, 172, 239, 172, DARK)
	_rect(0, 173, 239, 175, Color("#F0BE84"))
	_rect(0, 176, 239, 177, GOLD)
	_rect(0, 178, 239, 201, PURPLE[1])
	for x in range(0, 240, 12):
		_rect(x, 178, x + 1, 201, PURPLE[0])
	for i in range(20):
		_bulb(6 + i * 12, 181, i, blink)
	_rect(0, 202, 239, 207, Color("#1E1034"))
	for x in [6, 208]:
		for i in range(2):
			_speaker(x, 108 + i * 32, 26, 32, Color("#FF8A5C"), blink)
	# The badge on top of the arch, facing us here.
	_layer(func() -> void:
		_ellipse(120.0, 51.0, 14.0, 14.0, Color("#C98A1E"))
		_ellipse(120.0, 50.4, 13.4, 13.2, GOLD)
		_ellipse(120.0, 51.0, 10.6, 10.6, PURPLE[1])
		_rect(117, 45, 118, 55, WHITE)
		_rect(125, 45, 126, 53, WHITE)
		_rect(117, 45, 126, 47, WHITE)
		_ellipse(116.0, 55.6, 3.0, 2.4, WHITE)
		_ellipse(124.0, 53.6, 3.0, 2.4, WHITE), DARK)


static func _neck_half(y: float) -> float:
	return lerpf(34.0, 80.0, y / 184.0)


## The strings are at 0 and 0.6 of the half width to each side.
func _neck(_col: int, _row: int) -> void:
	for y in range(184):
		var half := _neck_half(float(y))
		for x in range(180):
			var u := (float(x) + 0.5 - 90.0) / half
			var rim := 3.0 / half
			if absf(u) > 1.0 + rim * 1.6:
				continue
			var tone := Color("#4A2A34") if absf(u) < 0.94 else Color("#5E3840")
			if absf(u) > 1.0 + rim:
				tone = DARK
			elif absf(u) > 1.0:
				tone = GOLD if u < 0.0 else Color("#D99A22")
			else:
				for i in range(3):  # Each string lights up its own lane a little.
					var off := absf(u - (float(i) - 1.0) * 0.6)
					if off < 0.24:
						tone = tone.lerp(STRINGS[i][0], 0.22)
			_put(x, y, tone)
	for y in range(184):
		var half := _neck_half(float(y))
		for i in range(3):
			var x := roundi(90.0 + (float(i) - 1.0) * 0.6 * half)
			var w := 1 if y < 60 else 2
			_rect(x - 1, y, x - 1 + w, y, STRINGS[i][2])
			_rect(x - 1 + w, y, x - 1 + w, y, STRINGS[i][1])


const NOTE_WIDE := [14.0, 18.0, 24.0, 30.0, 36.0]


## A disc lying on the string, thick, with a paw on it once it's near enough to see one.
func _note(col: int, row: int) -> void:
	var t: Array = STRINGS[row]
	var rx: float = NOTE_WIDE[col] * 0.5
	var ry := rx * 0.55
	var deep := 1.0 + float(col)
	var cy := 12.0
	_layer(func() -> void:
		_ellipse(20.0, cy + deep, rx, ry, t[0])
		_rect(ceili(20.0 - rx), int(cy), floori(20.0 + rx) - 1, int(cy + deep), t[0])
		_ellipse(20.0, cy, rx, ry, WHITE)
		_ellipse(20.0, cy, rx - 1.6 - col * 0.3, ry - 1.2 - col * 0.2, t[1]), DARK)
	if col < 3:
		_slab(18 - col / 2, 11, 21 + col / 2, 12 + col / 2, WHITE)
		return
	_ellipse(20.0, 14.0, 4.6 if col == 4 else 3.8, 2.6, WHITE)
	var s := 1 if col == 4 else 0
	for p in [[12 - s, 11], [16 - s, 8 - s], [22 + s, 8 - s], [26 + s, 11]]:
		_rect(p[0], p[1], int(p[0]) + 1 + s, int(p[1]) + 1 + s, WHITE)


func _target(col: int, row: int) -> void:
	var t: Array = STRINGS[row]
	if col == 2:
		_ellipse(24.0, 15.0, 23.5, 14.0, Color(t[2], 0.45))
	_layer(func() -> void:
		_ellipse(24.0, 18.0, 20.0, 11.0, t[0])
		_ellipse(24.0, 15.0, 20.0, 11.0, t[1] if col != 2 else WHITE), DARK)
	if col == 0:
		_ellipse(24.0, 15.4, 15.6, 8.0, DARK)
		_ellipse(24.0, 16.2, 14.6, 6.8, Color("#3A2458"))
		_ellipse(24.0, 16.2, 5.0, 2.4, t[0])
	else:
		_ellipse(24.0, 15.0, 15.0, 7.6, t[0] if col == 1 else t[2])
		_ellipse(24.0, 17.0, 15.0, 7.6, t[1] if col == 1 else WHITE)


# --- Menu -----------------------------------------------------------------------------------------

func _blit(path: String, from: Rect2i, at: Vector2i) -> void:
	_img.blend_rect(Image.load_from_file(ProjectSettings.globalize_path(_dir + path)), from, at)


## Each game in one picture, put together from its own art.
func _menu(_col: int, row: int) -> void:
	match row:
		0:
			_blit("club.png", Rect2i(50, 66, 140, 56), Vector2i(0, 0))
			for i in [0, 2, 1]:
				_blit("dancers.png", Rect2i(80 * [1, 2, 5][i], 80 * [1, 33, 22][i], 80, 64), Vector2i([-16, 30, 74][i], [-2, -4, -2][i]))
			for x in range(6):
				_blit("tiles.png", Rect2i(0, 24 * [0, 2, 1, 3, 0, 2][x], 24, 24), Vector2i(-2 + x * 24, 41))
		1:
			_blit("field.png", Rect2i(50, 48, 140, 56), Vector2i(0, 0))
			for i in range(4):
				_blit("cats.png", Rect2i(64 * [2, 7, 0, 2][i], 72 * [2, 1, 4, 0][i], 64, 60), Vector2i(-11 + i * 33, -3 + 3 * (i % 2)))
			for i in range(4):
				_blit("lanes.png", Rect2i(40 + i * 40, 0, 40, 24), Vector2i(-10 + i * 40, 40))
				_blit("beats.png", Rect2i(0, 32 * i, 40, 32), Vector2i(-10 + i * 40, [46, 38, 44, 40][i]))
			_rect(0, 39, 139, 39, GOLD)
		2:
			_blit("stage.png", Rect2i(50, 76, 140, 56), Vector2i(0, 0))
			_blit("band.png", Rect2i(96, 80, 96, 64), Vector2i(22, -4))
			_blit("band.png", Rect2i(192, 10, 96, 60), Vector2i(-23, 4))
			_blit("band.png", Rect2i(0, 172, 96, 60), Vector2i(66, 2))
	# Rounded corners, so it sits on its card.
	for c in [[0, 0], [139, 0], [0, 55], [139, 55]]:
		var sx := 1 if int(c[0]) == 0 else -1
		var sy := 1 if int(c[1]) == 0 else -1
		for p in [[0, 0], [1, 0], [2, 0], [0, 1], [0, 2], [1, 1]]:
			_put(int(c[0]) + int(p[0]) * sx, int(c[1]) + int(p[1]) * sy, CLEAR)
