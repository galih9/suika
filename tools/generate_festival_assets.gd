extends SceneTree

## Generates the art of the Cat Music Festival, the first grand building (8x8 tiles).
## Run from the project folder:
##   godot --headless --path . --script res://tools/generate_festival_assets.gd
## Output goes to res://assets/merge/. Files that already exist are left alone, so they can be
## touched up by hand; to draw some again: ... -- --only=festival_1.png,cat_band.png
##
## festival_1.png  256x224: phase 1, tents and piles of materials on cleared ground.
## festival_2.png  256x224: phase 2, the stage stands in bare wood, with a crane and a scaffold.
## festival_3.png  768x448: the open festival. One column per show (rock, jazz, DJ), two rows of
##                 blinking lights. The band and the dancers are cats of their own, drawn on top.
## festival_3_front.png  256x448: what stands in front of the dancers (gate, sound desk, stalls),
##                 to draw over them. Two rows of blinking lights.
## cat_workers.png 24x20 frames laid out like cats.png, one row per cat. Columns: 0-1 hammering,
##                 2-3 sawing, 4-5 digging, 6-7 painting, 8-11 walking with a plank, 12-13 sitting
##                 idle (no gold left).
## cat_band.png    52x48 frames, standing at (26, 36), one row per cat, two frames per part: singer,
##                 guitar, bass, drums, keyboard, saxophone, double bass, DJ. The game mirrors them.
##
## Same canvases as tools/generate_land_decor.gd: the footprint's front corner is on the bottom edge.
## Positions are in iso units: one tile is 8 units along u (down-right, +x cell) and v (down-left,
## +y cell), and the site runs from -32 to 32 both ways; z is height in px.

const DIR := "res://assets/merge/"
const W := 256
const H := 224

const LINE := Color("#3A2436")
const WOOD_LINE := Color("#40261A")
const WOOD := [Color("#D9A066"), Color("#B97F4A"), Color("#8F5C36")]  # Top, left, right.
const PLY := [Color("#EFCB92"), Color("#DDB173"), Color("#B98A54")]
const STEEL := [Color("#D5DCE6"), Color("#A9B4C4"), Color("#7C889B")]
const CRANE := [Color("#FFDC5A"), Color("#F5B82E"), Color("#CC8A1C")]
const STONE := [Color("#D8D3CB"), Color("#B5AEA6"), Color("#8E8782")]
const CLEAR := Color(0, 0, 0, 0)
const BULBS := [Color("#FFE66B"), Color("#FF7FA8"), Color("#6FD8FF"), Color("#8CE86B")]

# The stage: an arched shell with cat ears, open to the front (v+), with the deck in front of it.
const ARCH_U := -3.0
const ARCH_HALF := 22.0
const ARCH_BACK := -29.0
const ARCH_FRONT := -20.0
const DECK_H := 9

const CAT_W := 24
const CAT_H := 20
const BAND_W := 52
const BAND_H := 48
const BAND_FEET := Vector2(26.0, 36.0)
const CATS := [
	{"fur": "#F2A24A", "mark": "#C8742A", "belly": "#FFE3C2", "collar": "#4FA6E2", "eyes": "#2B2B33", "style": "tabby"},
	{"fur": "#4A4A5C", "mark": "#35353F", "belly": "#5C5C70", "collar": "#F2545B", "eyes": "#FFD84A", "style": "plain"},
	{"fur": "#F4F1EC", "mark": "#D9D2C8", "belly": "#FFFFFF", "collar": "#8CD14A", "eyes": "#3584C2", "style": "plain"},
	{"fur": "#9AA3B0", "mark": "#6F7886", "belly": "#D9DEE5", "collar": "#B76CE0", "eyes": "#2B2B33", "style": "tabby"},
	{"fur": "#F4F1EC", "mark": "#F2A24A", "belly": "#FFFFFF", "collar": "#FFD04A", "eyes": "#2B2B33", "style": "calico"},
]

var _only: PackedStringArray = []
var _c := Vector2(W * 0.5, H - W * 0.25)  # Footprint centre.


func _init() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):
			_only = arg.substr(7).split(",", false)
	_save(_make_phase_1, "festival_1.png")
	_save(_make_phase_2, "festival_2.png")
	_save(_make_phase_3, "festival_3.png")
	_save(_make_phase_3_front, "festival_3_front.png")
	_save(_make_workers, "cat_workers.png")
	_save(_make_band, "cat_band.png")
	print("Festival art written to ", DIR)
	quit()


# --- Helpers -----------------------------------------------------------------------------------

func _save(draw: Callable, file_name: String) -> void:
	if _only.has(file_name) or (_only.is_empty() and not FileAccess.file_exists(DIR + file_name)):
		var img: Image = draw.call()
		var err := img.save_png(ProjectSettings.globalize_path(DIR + file_name))
		if err != OK:
			push_error("Could not save %s (%d)" % [file_name, err])


static func _layer(img: Image) -> Image:
	return Image.create(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)


## Outlines a finished layer and lays it over the picture.
static func _add(img: Image, layer: Image, line: Color) -> void:
	_outline(layer, line)
	img.blend_rect(layer, Rect2i(Vector2i.ZERO, layer.get_size()), Vector2i.ZERO)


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


## Screen position of iso point (u, v) at height z.
func _p(u: float, v: float, z: float = 0.0) -> Vector2:
	return _c + Vector2(2.0 * u - 2.0 * v, u + v - z)



## Draws a line round the outside of everything on the layer.
static func _outline(img: Image, col: Color) -> void:
	var src := img.duplicate() as Image
	var area := img.get_used_rect().grow(1).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			if src.get_pixel(x, y).a > 0.5:
				continue
			for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var n := Vector2i(x, y) + o
				if area.has_point(n) and src.get_pixel(n.x, n.y).a > 0.5:
					img.set_pixel(x, y, col)
					break


## Closes one-pixel gaps between the steps of an extruded edge.
static func _fill_gaps(img: Image) -> void:
	for y in range(img.get_height()):
		for x in range(1, img.get_width() - 1):
			if img.get_pixel(x, y).a < 0.5 and img.get_pixel(x - 1, y).a > 0.5 and img.get_pixel(x + 1, y).a > 0.5:
				img.set_pixel(x, y, img.get_pixel(x - 1, y))


static func _new_canvas() -> Image:
	return Image.create(W, H, false, Image.FORMAT_RGBA8)


## A box standing on ground point (u, v) at height z, ex by ey units across, h px tall. pal: top,
## left, right. top_fn(u, v) may recolour the top, side_fn(on_right, along, up) the two sides.
func _box(img: Image, u: float, v: float, z: float, ex: float, ey: float, h: int, pal: Array, top_fn := Callable(), side_fn := Callable()) -> void:
	var c := _p(u, v, z)
	var reach := ex + ey
	for x in range(maxi(floori(c.x - reach) - 1, 0), mini(ceili(c.x + reach) + 1, img.get_width())):
		var ymin := 1 << 20
		var ymax := -(1 << 20)
		for y in range(floori(c.y - reach * 0.5) - 2, ceili(c.y + reach * 0.5) + 2):
			var q := Vector2(float(x) + 0.5, float(y) + 0.5) - c
			if absf((q.x * 0.5 + q.y) * 0.5) <= ex * 0.5 and absf((q.y - q.x * 0.5) * 0.5) <= ey * 0.5:
				ymin = mini(ymin, y)
				ymax = maxi(ymax, y)
		if ymax < ymin:
			continue
		var qb := Vector2(float(x) + 0.5, float(ymax) + 0.5) - c
		var on_right := ex * 0.5 - (qb.x * 0.5 + qb.y) * 0.5 < ey * 0.5 - (qb.y - qb.x * 0.5) * 0.5
		var along := ex * 0.5 + (qb.x * 0.5 + qb.y) * 0.5
		if on_right:
			along = ey * 0.5 - (qb.y - qb.x * 0.5) * 0.5
		for k in range(h):
			var side: Color = pal[2] if on_right else pal[1]
			if side_fn.is_valid():
				side = side_fn.call(on_right, along, k)
			_put(img, x, ymax - k, side)
		for y in range(ymin, ymax + 1):
			var col: Color = pal[0]
			if top_fn.is_valid():
				var q := Vector2(float(x) + 0.5, float(y) + 0.5) - c
				col = top_fn.call((q.x * 0.5 + q.y) * 0.5 + u, (q.y - q.x * 0.5) * 0.5 + v)
			if col.a > 0.0:
				_put(img, x, y - h, col)


## A box with an outline of its own.
func _obox(img: Image, u: float, v: float, z: float, ex: float, ey: float, h: int, pal: Array, line := WOOD_LINE, top_fn := Callable(), side_fn := Callable()) -> void:
	var one := _layer(img)
	_box(one, u, v, z, ex, ey, h, pal, top_fn, side_fn)
	_add(img, one, line)


## Paints the parallelogram from corner o along ex and ey; paint(s, t) gets 0 to 1 both ways.
static func _panel(img: Image, o: Vector2, ex: Vector2, ey: Vector2, paint: Callable) -> void:
	var det := ex.x * ey.y - ex.y * ey.x
	var area := Rect2(o, Vector2.ZERO).expand(o + ex).expand(o + ey).expand(o + ex + ey)
	for y in range(floori(area.position.y), ceili(area.end.y) + 1):
		for x in range(floori(area.position.x), ceili(area.end.x) + 1):
			var q := Vector2(float(x) + 0.5, float(y) + 0.5) - o
			var s := (q.x * ey.y - q.y * ey.x) / det
			var t := (ex.x * q.y - ex.y * q.x) / det
			if s < 0.0 or s >= 1.0 or t < 0.0 or t >= 1.0:
				continue
			var col: Color = paint.call(s, t)
			if col.a > 0.0:
				_put(img, x, y, col)


## An upright shape pulled from the back to the front, along v (a runs along u) or along u (a runs
## along v). paint(a, z, depth, is_front) gives a pixel of the slice at `depth`, or CLEAR.
func _extrude(img: Image, along_v: bool, from: float, to: float, a0: float, a1: float, z0: int, z1: int, paint: Callable) -> void:
	var d := from
	while d <= to + 0.001:
		var front := d > to - 0.5
		var x0 := _c.x + 2.0 * (a0 - d if along_v else d - a1)
		var x1 := _c.x + 2.0 * (a1 - d if along_v else d - a0)
		for x in range(floori(x0), ceili(x1)):
			var half := (float(x) + 0.5 - _c.x) * 0.5
			var a := half + d if along_v else d - half
			for z in range(z0, z1):
				var col: Color = paint.call(a, float(z), d, front)
				if col.a > 0.0:
					_put(img, x, floori(_c.y + a + d) - z - 1, col)
		d += 0.5


## A round thing standing on (u, v): radius(k) is its half width in px k px up. pal: light, main, dark.
func _lathe(img: Image, u: float, v: float, z: float, h: int, radius: Callable, pal: Array, top := CLEAR, bands := {}) -> void:
	for k in range(h):
		var c := _p(u, v, z + float(k))
		var r: float = radius.call(k)
		for y in range(floori(c.y - r * 0.5), ceili(c.y + r * 0.5) + 1):
			for x in range(floori(c.x - r), ceili(c.x + r)):
				var q := Vector2((float(x) + 0.5 - c.x) / r, (float(y) + 0.5 - c.y) / maxf(r * 0.5, 0.6))
				if q.length() > 1.0:
					continue
				var use: Array = bands.get(k, pal)
				var col: Color = use[0] if q.x < -0.35 else (use[2] if q.x > 0.4 else use[1])
				if k == h - 1 and top.a > 0.0:
					col = top
				_put(img, x, y, col)


## A log or pipe lying along u (its end shows on the right) or along v (its end shows on the left).
func _roll(img: Image, along_v: bool, from: float, to: float, at: float, z: float, r: float, pal: Array, end: Array, line: Color) -> void:
	var one := _layer(img)
	_extrude(one, along_v, from, to, at - r, at + r, int(z), int(z + r * 4.4) + 1, func(a: float, h: float, _d: float, front: bool) -> Color:
		var q := Vector2(a - at, (h + 0.5 - z) / 2.2 - r)
		if q.length() > r:
			return CLEAR
		if front:
			return end[1] if q.length() < r * 0.5 else end[0]
		return pal[0] if q.y > r * 0.45 else (pal[1] if q.y > -r * 0.2 else pal[2]))
	_add(img, one, line)


## A closed ridge tent. The ridge runs along u (door on the right face) or along v (door on the left).
## pal: slope light, slope stripe, gable light, gable stripe. Its back is out of sight.
func _tent(img: Image, u: float, v: float, ex: float, ey: float, wall: float, rise: float, along_v: bool, pal: Array, line: Color) -> void:
	var one := _layer(img)
	var hx := ex * 0.5
	var hy := ey * 0.5
	var up := Vector2(0.0, -wall)
	# Low walls under the slope and the gable.
	var slope_from := _p(u + hx, v + hy) if along_v else _p(u - hx, v + hy)
	var slope_way := _p(0, -hy) - _p(0, hy) if along_v else _p(hx, 0) - _p(-hx, 0)
	var gable_from := _p(u - hx, v + hy) if along_v else _p(u + hx, v + hy)
	var gable_way := _p(hx, 0) - _p(-hx, 0) if along_v else _p(0, -hy) - _p(0, hy)
	var stripes := roundf((ey if along_v else ex) / 2.4)
	var slope := func(s: float, t: float) -> Color:
		var col: Color = pal[1] if int(s * stripes) % 2 == 1 else pal[0]
		return col.lightened(0.18) if t > 0.9 else (col.darkened(0.1) if t < 0.1 else col)
	_panel(one, slope_from, slope_way, up, func(s: float, _t: float) -> Color: return Color(slope.call(s, 0.5)).darkened(0.12))
	_panel(one, gable_from, gable_way, Vector2(0.0, -wall - rise), func(s: float, t: float) -> Color:
		var top := wall / (wall + rise) + (1.0 - absf(s - 0.5) * 2.0) * rise / (wall + rise)
		return (pal[3] if absf(s - 0.5) > 0.36 else pal[2]) if t < top else CLEAR)
	var ridge_from := _p(u, v + hy, wall + rise) if along_v else _p(u - hx, v, wall + rise)
	var eave := _p(u + hx + 0.6, v + hy, wall - 1.0) if along_v else _p(u - hx, v + hy + 0.6, wall - 1.0)
	_panel(one, eave, slope_way, ridge_from - eave, slope)
	_add(img, one, line)
	# The closed door flaps, with the seam between them and one corner folded back.
	var tall := wall + rise * 0.62
	_panel(img, gable_from + gable_way * 0.3, gable_way * 0.4, Vector2(0.0, -tall), func(s: float, t: float) -> Color:
		if t > 1.0 - absf(s - 0.5) * 0.9:
			return CLEAR
		if absf(s - 0.5) < 0.09:
			return line
		if t < 0.42 and absf(s - 0.5) < 0.3 * (1.0 - t / 0.42):
			return Color("#5A3B3F")
		return Color(pal[2]).lightened(0.25) if s < 0.5 else Color(pal[2]).darkened(0.08))
	# A pennant on the ridge.
	var tip := ridge_from if along_v else ridge_from + slope_way
	_flag(img, Vector2(floorf(tip.x), floorf(tip.y)), 7, pal[1])


## A little pennant on a pole standing at a pixel.
static func _flag(img: Image, at: Vector2, h: int, col: Color) -> void:
	var one := _layer(img)
	var x := int(at.x)
	var y := int(at.y)
	_rect(one, x, y - h, x, y, Color("#FFF3D8"))
	for i in range(3):
		_rect(one, x + 1, y - h + i, x + 5 - i * 2, y - h + i, col if i < 2 else col.darkened(0.2))
	_add(img, one, LINE)


## A pointed roof over a square: four slopes, two of them in sight. paint(on_right, along, up) with
## along and up from 0 to 1.
func _hip(img: Image, u: float, v: float, z: float, ex: float, ey: float, h: float, paint: Callable) -> void:
	var tip := _p(u, v, z + h)
	var front := _p(u + ex * 0.5, v + ey * 0.5, z)
	for side in range(2):
		var other := _p(u - ex * 0.5, v + ey * 0.5, z) if side == 0 else _p(u + ex * 0.5, v - ey * 0.5, z)
		var a := other if side == 0 else front
		var b := front if side == 0 else other
		for x in range(floori(a.x), ceili(b.x)):
			for y in range(floori(minf(tip.y, minf(a.y, b.y))), ceili(maxf(a.y, b.y)) + 1):
				var q := Vector2(float(x) + 0.5, float(y) + 0.5)
				var ab := b - a
				var at := tip - a
				var det := ab.x * at.y - ab.y * at.x
				var s := ((q.x - a.x) * at.y - (q.y - a.y) * at.x) / det
				var t := (ab.x * (q.y - a.y) - ab.y * (q.x - a.x)) / det
				if s < 0.0 or t < 0.0 or s + t > 1.0:
					continue
				_put(img, x, y, paint.call(side == 1, s / maxf(1.0 - t, 0.001), t))


## An upright square post in two tones.
static func _post(img: Image, at: Vector2, h: int, pal: Array, line := WOOD_LINE) -> void:
	var one := _layer(img)
	var x := floori(at.x) - 1
	var y := floori(at.y)
	_rect(one, x, y - h, x, y, pal[1])
	_rect(one, x + 1, y - h, x + 1, y, pal[2])
	_rect(one, x, y - h, x + 1, y - h, pal[0])
	_add(img, one, line)


## A hanging string between two points with a bulb or pennant every few px.
static func _string(img: Image, a: Vector2, b: Vector2, sag: float, blink: int, pennants := false) -> void:
	var n := int(absf(b.x - a.x))
	for i in range(n + 1):
		var k := float(i) / float(n)
		var q := a.lerp(b, k) + Vector2(0.0, sag * 4.0 * k * (1.0 - k))
		var x := floori(q.x)
		var y := floori(q.y)
		_put(img, x, y, Color("#4A3550"))
		var gap := 7 if pennants else 6
		if i % gap != 3 or i > n - 2:
			continue
		var col: Color = BULBS[(i / gap) % 4]
		if pennants:
			_rect(img, x - 1, y + 1, x + 1, y + 1, col)
			_rect(img, x - 1, y + 2, x + 1, y + 2, col.darkened(0.08))
			_put(img, x, y + 3, col.darkened(0.15))
		else:
			var lit := (i / gap) % 2 == blink
			_rect(img, x, y + 1, x + 1, y + 2, col if lit else col.darkened(0.38))
			if lit:
				_put(img, x, y + 1, Color("#FFFFFF"))


# --- Ground ------------------------------------------------------------------------------------

## Cleared earth with a ragged edge, so the land's own look shows round it. Phase 2 has it levelled.
func _dirt(img: Image, half: float, level: bool) -> void:
	var one := _layer(img)
	for y in range(H - 130, H):
		for x in range(W):
			var q := Vector2(float(x) + 0.5, float(y) + 0.5) - _c
			var u := (q.x * 0.5 + q.y) * 0.5
			var v := (q.y - q.x * 0.5) * 0.5
			var rag := 1.1 * sin(u * 0.9) + 0.9 * sin(v * 1.3 + 1.0) + 0.5 * sin((u - v) * 0.7)
			var edge := half + (rag if not level else rag * 0.35)
			var far := maxf(absf(u), absf(v))
			var round_off := maxf(absf(u) + absf(v) - half * 1.86, 0.0)
			if far + round_off > edge:
				continue
			var col := Color("#C99A66")
			var h := absi(hash(Vector2i(x / 2, y))) % 97
			if far + round_off > edge - 1.4:
				col = Color("#A97848")
			elif h < 3:
				col = Color("#B5834F")
			elif h < 5:
				col = Color("#DDB381")
			one.set_pixel(x, y, col)
	img.blend_rect(one, Rect2i(0, 0, W, H), Vector2i.ZERO)


## A darker flat patch on the ground, such as a trodden path or a trench.
func _patch(img: Image, u0: float, v0: float, u1: float, v1: float, col: Color, rim := CLEAR) -> void:
	for y in range(H - 130, H):
		for x in range(W):
			var q := Vector2(float(x) + 0.5, float(y) + 0.5) - _c
			var u := (q.x * 0.5 + q.y) * 0.5
			var v := (q.y - q.x * 0.5) * 0.5
			if u < u0 or u > u1 or v < v0 or v > v1:
				continue
			var near := minf(minf(u - u0, u1 - u), minf(v - v0, v1 - v))
			_put(img, x, y, rim if rim.a > 0.0 and near < 0.8 else col)


## Paved plaza over the whole footprint, with a low kerb.
func _plaza(img: Image) -> void:
	var pal := [Color("#F3E3CB"), Color("#CDB08E"), Color("#A98867")]
	_obox(img, 0.0, 0.0, 0.0, 63.0, 63.0, 3, pal, Color("#6B4B3E"), func(u: float, v: float) -> Color:
		if maxf(absf(u), absf(v)) > 30.0:
			return Color("#FFF4E0")
		var gu := fposmod(u, 4.0)
		var gv := fposmod(v, 4.0)
		if gu < 0.5 or gv < 0.5:
			return Color("#DFC8A8")
		var k := posmod(floori(u / 4.0) + floori(v / 4.0), 2)
		return Color("#F6E8D2") if k == 0 else Color("#EDD9BC"))


# --- Building materials ------------------------------------------------------------------------

func _logs(img: Image, u: float, v: float, length: float) -> void:
	for spot in [[-4.0, 0.0], [0.0, 0.0], [4.0, 0.0], [-2.0, 7.0], [2.0, 7.0]]:
		_roll(img, false, u - length * 0.5, u + length * 0.5, v + spot[0], spot[1], 2.0, [Color("#B5784A"), Color("#93592F"), Color("#6E4024")], [Color("#D9A066"), Color("#F2CD97")], WOOD_LINE)


func _pipes(img: Image, u: float, v: float, length: float) -> void:
	for spot in [[-2.0, 0.0], [2.0, 0.0], [0.0, 7.0]]:
		_roll(img, true, v - length * 0.5, v + length * 0.5, u + spot[0], spot[1], 2.0, STEEL, [Color("#C3CCD9"), Color("#465063")], Color("#38404F"))


func _planks(img: Image, u: float, v: float, ex: float, ey: float, layers: int) -> void:
	for i in range(layers):
		var shift := [0.0, 0.5, -0.4, 0.3][i % 4] as float
		_obox(img, u + shift, v, i * 3, ex, ey, 2, PLY if i % 2 == 0 else WOOD, WOOD_LINE, func(_u: float, vv: float) -> Color:
			return Color("#CC9C62") if fposmod(vv - v + ey * 0.5, 2.0) < 0.5 else PLY[0])


func _bricks(img: Image, u: float, v: float, ex: float, ey: float, h: int) -> void:
	_obox(img, u, v, 0.0, ex + 1.0, ey + 1.0, 2, WOOD)
	_obox(img, u, v, 2.0, ex, ey, h, [Color("#EE8A66"), Color("#D0603F"), Color("#A5452F")], Color("#4E1F1A"),
		func(uu: float, vv: float) -> Color:
			var row := floori((vv - v) / 1.5)
			return Color("#C9694A") if fposmod(vv - v, 1.5) < 0.4 or fposmod(uu - u + float(posmod(row, 2)) * 1.5, 3.0) < 0.4 else Color("#EE8A66"),
		func(right: bool, along: float, k: int) -> Color:
			var row := k / 3
			var gap := k % 3 == 2 or fposmod(along + float(row % 2) * 1.5, 3.0) < 0.45
			if gap:
				return Color("#8A3626") if right else Color("#B04C33")
			return Color("#A5452F") if right else Color("#D0603F"))


func _crate(img: Image, u: float, v: float, z: float, size: float) -> void:
	var h := int(size * 1.7)
	_obox(img, u, v, z, size, size, h, WOOD, WOOD_LINE, func(uu: float, vv: float) -> Color:
			return PLY[0] if maxf(absf(uu - u), absf(vv - v)) > size * 0.5 - 0.8 else WOOD[0],
		func(right: bool, along: float, k: int) -> Color:
			var pal := [PLY[1], WOOD[1]] if not right else [WOOD[1], WOOD[2]]
			var rim := along < 0.9 or along > size - 0.9 or k == 0 or k == h - 1
			var brace := absf(along / size - float(k) / float(h - 1)) < 0.13
			return pal[0] if rim or brace else pal[1])


func _barrel(img: Image, u: float, v: float, pal: Array) -> void:
	var one := _layer(img)
	var ring := [Color(pal[0]).lightened(0.35), Color(pal[1]).lightened(0.35), Color(pal[2]).lightened(0.25)]
	_lathe(one, u, v, 0.0, 11, func(_k: int) -> float: return 4.0, pal, Color(pal[0]).lightened(0.2), {3: ring, 7: ring})
	_add(img, one, LINE)


## A heap of sand or gravel.
func _heap(img: Image, u: float, v: float, r: float, h: int, pal: Array, line: Color) -> void:
	var one := _layer(img)
	_lathe(one, u, v, 0.0, h, func(k: int) -> float: return maxf(r * (1.0 - pow(float(k) / float(h), 1.3)), 1.0), pal)
	var c := _p(u, v)
	for i in range(int(r * 2.0)):
		var at := c + Vector2(float(absi(hash(i * 7 + 3)) % int(r * 1.4)) - r * 0.7, -float(absi(hash(i * 13 + 5)) % int(h * 0.6)))
		if one.get_pixel(int(at.x), int(at.y)).a > 0.5:
			_put(one, int(at.x), int(at.y), pal[2] if i % 2 == 0 else Color(pal[0]).lightened(0.3))
	_add(img, one, line)


func _cone(img: Image, u: float, v: float) -> void:
	var one := _layer(img)
	var at := _p(u, v)
	var x := floori(at.x)
	var y := floori(at.y)
	_rect(one, x - 3, y, x + 2, y, Color("#D8541E"))
	_rect(one, x - 2, y - 2, x + 1, y - 1, Color("#FF8A3C"))
	_rect(one, x - 2, y - 4, x + 1, y - 3, Color("#FFFFFF"))
	_rect(one, x - 1, y - 7, x, y - 5, Color("#FF8A3C"))
	_rect(one, x, y - 7, x, y - 5, Color("#D8541E"))
	_rect(one, x + 1, y - 3, x + 1, y - 1, Color("#D8541E"))
	_put(one, x + 1, y - 3, Color("#D5DCE6"))
	_add(img, one, Color("#6B2A14"))


## A striped barrier along u or v, on two legs.
func _barrier(img: Image, along_v: bool, u: float, v: float, length: float) -> void:
	var a := _p(u, v - length * 0.5) if along_v else _p(u - length * 0.5, v)
	var b := _p(u, v + length * 0.5) if along_v else _p(u + length * 0.5, v)
	_post(img, a, 9, CRANE)
	_post(img, b, 9, CRANE)
	var one := _layer(img)
	var left := a if a.x < b.x else b
	var right := b if a.x < b.x else a
	_panel(one, left + Vector2(-1, -4), right - left + Vector2(2, 0), Vector2(0, -4), func(s: float, t: float) -> Color:
		return Color("#F2584E") if fposmod(s * length * 0.45 + t * 0.4, 1.0) < 0.5 else Color("#FFFFFF"))
	_add(img, one, Color("#5A1E22"))


## A cement mixer: a tilted drum in a yellow frame, on a wheel that lies on its side face.
func _mixer(img: Image, u: float, v: float) -> void:
	for leg in [[1.6, -0.6], [-1.4, 1.8], [2.2, 2.2]]:
		_post(img, _p(u + leg[0], v + leg[1]), 11, CRANE)
	var at := _p(u, v, 13.0)
	var one := _layer(img)
	for i in range(13):
		var k := float(i) / 12.0
		var q := at + Vector2(-6.0 + 12.0 * k, 3.0 - 8.0 * k)
		var r := 5.5 if i < 7 else 5.5 - float(i - 6) * 0.4
		_ball(one, q.x, q.y, r, r, [Color("#FF9A5C"), Color("#F07A3A"), Color("#BC5424")])
	var mouth := at + Vector2(8.0, -7.0)
	_ellipse(one, mouth.x, mouth.y, 2.6, 3.4, Color("#5B5560"))
	_ellipse(one, mouth.x + 0.5, mouth.y + 0.5, 1.6, 2.2, Color("#B5AEA6"))
	_add(img, one, Color("#5A2614"))
	_wheel(img, _p(u - 1.0, v + 2.4, 3.0))


## A wheel on a left face: a narrow, tilted ellipse.
static func _wheel(img: Image, at: Vector2) -> void:
	var one := _layer(img)
	for y in range(-5, 6):
		for x in range(-4, 5):
			var q := Vector2(float(x) + 0.5, float(y) + 0.5 - float(x) * 0.5)
			var d := Vector2(q.x / 3.0, q.y / 4.0).length()
			if d <= 1.0:
				_put(one, floori(at.x) + x, floori(at.y) + y, Color("#C3CCD9") if d < 0.45 else Color("#4A4650"))
	_add(img, one, Color("#2A2430"))


func _wheelbarrow(img: Image, u: float, v: float) -> void:
	var one := _layer(img)
	var a := _p(u - 4.0, v + 1.6, 5.0)
	_line(one, a, a + Vector2(-5.0, -4.0), WOOD[1], 2)
	_rect(one, floori(a.x) + 2, floori(a.y), floori(a.x) + 3, floori(a.y) + 6, STEEL[2])
	_add(img, one, LINE)
	_obox(img, u, v, 5.0, 7.0, 4.6, 5, [Color("#E3C27C"), Color("#4FA88E"), Color("#35806C")], Color("#1E4A40"), func(uu: float, vv: float) -> Color:
		return Color("#7FD0B8") if absf(uu - u) > 2.9 or absf(vv - v) > 1.7 else Color("#E3C27C"))
	_wheel(img, _p(u + 2.6, v + 2.6, 4.0))


## A table with the plans rolled out on it.
func _plan_table(img: Image, u: float, v: float) -> void:
	for leg in [[-3.6, 2.4], [3.6, -2.4], [3.6, 2.4]]:
		_post(img, _p(u + leg[0], v + leg[1]), 6, WOOD)
	_obox(img, u, v, 7.0, 9.0, 6.4, 2, WOOD, WOOD_LINE, func(uu: float, vv: float) -> Color:
		var a := uu - u
		var b := vv - v
		if absf(a) > 3.6 or absf(b) > 2.4:
			return WOOD[0]
		if absf(a) > 3.0 or absf(b) > 1.9:
			return Color("#FFFFFF")
		# The stage's arch in white on blue.
		var ring := Vector2(a, (b - 1.0) * 1.2).length()
		return Color("#FFFFFF") if (b < 1.0 and absf(ring - 2.0) < 0.35) or absf(b - 1.2) < 0.25 else Color("#3F7FD0"))


## The site's sign: a paw print on a board on two posts.
func _paw_sign(img: Image, u: float, v: float) -> void:
	var a := _p(u - 4.0, v)
	var b := _p(u + 4.0, v)
	_post(img, a, 16, WOOD)
	_post(img, b, 16, WOOD)
	var one := _layer(img)
	_panel(one, a + Vector2(-3, -7), b - a + Vector2(6, 0), Vector2(0, -12), func(s: float, t: float) -> Color:
		return Color("#FFF3D8") if s < 0.08 or s > 0.92 or t < 0.1 or t > 0.9 else Color("#F5B82E"))
	_add(img, one, WOOD_LINE)
	var m := (a + b) * 0.5 + Vector2(-4, -17)
	_stamp(img, ["..K.K..", "K.K.K.K", "K.....K", "..KKK..", ".KKKKK.", ".KKKKK."], floori(m.x), floori(m.y), {"K": Color("#5A3420")})


func _reel(img: Image, u: float, v: float, col: Color) -> void:
	var one := _layer(img)
	_lathe(one, u, v, 0.0, 9, func(k: int) -> float: return 6.5 if k < 2 or k > 6 else 4.5, WOOD, WOOD[0], {
		2: [col, col, col.darkened(0.25)], 3: [col.darkened(0.2), col.darkened(0.2), col.darkened(0.4)], 4: [col, col, col.darkened(0.25)], 5: [col.darkened(0.2), col.darkened(0.2), col.darkened(0.4)], 6: [col, col, col.darkened(0.25)]})
	var at := _p(u, v, 8.0)
	_ellipse(one, at.x, at.y, 2.0, 1.0, Color("#5A3420"))
	_add(img, one, WOOD_LINE)


## A stake with a rope to the next one; dots of the rope hang a little.
func _rope(img: Image, spots: Array) -> void:
	for i in range(spots.size()):
		_post(img, _p(spots[i][0], spots[i][1]), 6, [Color("#FFFFFF"), Color("#FF8A3C"), Color("#D8541E")])
		if i == 0:
			continue
		var a := _p(spots[i - 1][0], spots[i - 1][1], 5.0)
		var b := _p(spots[i][0], spots[i][1], 5.0)
		var n := int(absf(b.x - a.x))
		for k in range(2, n - 1):
			var q := a.lerp(b, float(k) / float(n)) + Vector2(0.0, 6.0 * float(k) / float(n) * (1.0 - float(k) / float(n)))
			_put(img, floori(q.x), floori(q.y), Color("#FFF3D8") if k % 4 < 2 else Color("#F2584E"))


# --- Phase 1 -----------------------------------------------------------------------------------

func _make_phase_1() -> Image:
	var img := _new_canvas()
	_dirt(img, 30.0, false)
	# Where the stage will stand: a dug-out bed marked off with stakes, its first footings poured.
	_patch(img, -24.0, -27.0, 14.0, -12.0, Color("#A8774A"), Color("#8A5C37"))
	_rope(img, [[-26.0, -11.0], [-26.0, -28.5], [-6.0, -28.5], [15.5, -28.5]])
	for spot in [[-20.0, -23.0], [-8.0, -23.0], [4.0, -23.0], [-20.0, -15.0], [-8.0, -15.0], [4.0, -15.0]]:
		_obox(img, spot[0], spot[1], 0.0, 4.6, 4.6, 5, STONE, Color("#4E4A4C"))
	_rope(img, [[15.5, -28.5], [15.5, -11.0], [-5.0, -11.0], [-26.0, -11.0]])
	# Trodden paths between the piles.
	_patch(img, -14.0, -6.0, 10.0, -3.0, Color("#BB8A56"))
	_patch(img, -4.0, -6.0, -1.0, 26.0, Color("#BB8A56"))

	# Back right: the foreman's big tent. Left: the tool tent. Front right: the canteen tent.
	_tent(img, 22.5, -20.0, 11.0, 15.0, 8.0, 17.0, true, [Color("#FFF3D8"), Color("#F2843C"), Color("#EBD9B8"), Color("#D96C28")], WOOD_LINE)
	_logs(img, 20.0, -4.0, 14.0)
	_tent(img, -21.0, 1.0, 15.0, 12.0, 7.0, 16.0, false, [Color("#FFF3D8"), Color("#3E9BD0"), Color("#E2D6C2"), Color("#2C76A8")], WOOD_LINE)
	_planks(img, 0.0 - 4.0, 1.5, 11.0, 6.0, 4)
	_mixer(img, 8.0, 1.5)
	_heap(img, 9.5, 11.0, 13.0, 13, [Color("#F6DFA0"), Color("#E6C27A"), Color("#C4995A")], Color("#7A5630"))
	_barrel(img, -27.0, 11.5, [Color("#7FC4F0"), Color("#4C97CC"), Color("#2F6D9E")])
	_barrel(img, -23.5, 12.5, [Color("#FF9A8A"), Color("#E2584E"), Color("#B23A3E")])
	_tent(img, 23.0, 12.0, 12.0, 13.0, 7.0, 15.0, true, [Color("#FFF3D8"), Color("#5CB86A"), Color("#E6E0C4"), Color("#3E8F52")], WOOD_LINE)
	_bricks(img, -13.0, 14.5, 8.0, 6.0, 9)
	_bricks(img, -13.0, 23.0, 8.0, 5.0, 6)
	_crate(img, -25.0, 21.0, 0.0, 6.0)
	_crate(img, -24.0, 27.0, 0.0, 5.0)
	_wheelbarrow(img, 3.0, 17.5)
	_plan_table(img, 14.0, 23.5)
	_pipes(img, 1.5, 25.0, 8.0)
	_cone(img, 23.0, 25.5)
	_cone(img, 25.5, 21.5)
	_barrier(img, false, -12.0, 29.0, 9.0)
	_paw_sign(img, 14.0, 29.5)
	return img


# --- The stage ---------------------------------------------------------------------------------

static func _arch_out(a: float) -> float:
	return -1.0 if absf(a) >= ARCH_HALF else 28.0 + 46.0 * sqrt(1.0 - pow(a / ARCH_HALF, 2.0))


static func _arch_in(a: float) -> float:
	return -1.0 if absf(a) >= 17.0 else 24.0 + 38.0 * sqrt(1.0 - pow(a / 17.0, 2.0))


## The deck with its shell. show: -1 while it's being built (bare wood), else which show is on.
func _stage(img: Image, show: int, blink: int) -> void:
	var done := show >= 0
	# Deck and, once open, the catwalk down to the dance floor.
	var deck_pal := [Color("#E2A86C"), Color("#6A3F8F"), Color("#4C2B70")] if done else WOOD
	var boards := func(u: float, _v: float) -> Color:
		return deck_pal[0].darkened(0.14) if fposmod(u, 3.0) < 0.5 else deck_pal[0]
	var skirt := func(right: bool, along: float, k: int) -> Color:
		var base: Color = deck_pal[2] if right else deck_pal[1]
		if k >= DECK_H - 2:
			return Color("#FFD04A") if done and not right else (Color("#D99A22") if done else PLY[2 if right else 1])
		if done:
			return Color("#FFE66B") if k == 3 and posmod(floori(along * 2.0), 8) < 2 and (posmod(floori(along / 4.0), 2) == blink) else (base.darkened(0.12) if fposmod(along, 4.0) < 0.6 else base)
		return base.darkened(0.2) if fposmod(along, 4.0) < 0.6 else base
	_obox(img, ARCH_U, -20.0, 0.0, 46.0, 19.0, DECK_H, deck_pal, LINE, boards, skirt)

	# The back wall, whole, behind everything on the deck.
	var wall := _layer(img)
	var glow: Array = [[Color("#5B1F4E"), Color("#7A2A55")], [Color("#1F2F63"), Color("#2C4384")], [Color("#1D3F5E"), Color("#2A2A66")]][maxi(show, 0)]
	_extrude(wall, true, ARCH_BACK, ARCH_BACK, ARCH_U - ARCH_HALF, ARCH_U + ARCH_HALF, DECK_H, 80, func(u: float, z: float, _d: float, _f: bool) -> Color:
		if z >= _arch_out(u - ARCH_U):
			return CLEAR
		if done:
			return glow[0] if fposmod(u, 3.0) < 1.5 else glow[1]
		if fposmod(u, 5.0) < 0.5 or fposmod(z, 13.0) < 1.0:
			return PLY[2]
		return PLY[1])
	img.blend_rect(wall, Rect2i(0, 0, W, H), Vector2i.ZERO)
	if done:
		_screen(img, show, blink)

	# The shell itself, pulled from the back wall to the front arch.
	var shell := _layer(img)
	var roof := [Color("#A06BD6"), Color("#8450BC"), Color("#653A98"), Color("#4C2B78")] if done else [Color("#E8C088"), Color("#D3A468"), Color("#B5854E"), Color("#946A3C")]
	var inner := [Color("#FF9E7A"), Color("#E8708A")] if done else [Color("#C99A60"), Color("#B5854E")]
	_extrude(shell, true, ARCH_BACK, ARCH_FRONT, ARCH_U - ARCH_HALF, ARCH_U + ARCH_HALF, DECK_H, 80, func(u: float, z: float, d: float, front: bool) -> Color:
		var a := u - ARCH_U
		var out := _arch_out(a)
		var hole := _arch_in(a)
		if z >= out or z < hole:
			return CLEAR
		if front:
			# Fascia: a light rim outside, a dark one inside.
			if z > out - 2.5 or absf(a) > ARCH_HALF - 0.8:
				return Color("#FFD9A0") if done else PLY[0]
			if z < hole + 2.0 or (absf(a) < 17.7 and z < 30.0):
				return Color("#D9486E") if done else WOOD[2]
			if done:
				return Color("#FF7F8E")
			# Half of it has had its first coat of paint.
			var joint := fposmod(atan2(z - 26.0, a * 2.2) * 5.0, 1.0) < 0.07
			var painted := a < -3.0 + 1.2 * sin(z * 0.8)
			var col := Color("#FF7F8E") if painted else PLY[1]
			return col.darkened(0.16) if joint else col
		if a < 0.0 and a > -18.6 and z < out - 7.0:
			return inner[0] if fposmod(d, 3.0) < 1.5 else inner[1]
		var shade := 0 if a < -6.0 else (1 if a < 9.0 else (2 if a < 18.0 else 3))
		var col: Color = roof[shade]
		if a > 18.0 and z < 28.0:
			col = roof[3]
		return col.darkened(0.12) if fposmod(d, 3.0) < 0.5 else col)
	_fill_gaps(shell)
	_add(img, shell, LINE)

	# Cat ears on top of the arch.
	for side: float in [-1.0, 1.0]:
		var mid := ARCH_U + side * 12.5
		var foot := _arch_out(side * 12.5) - 7.0
		var ear := _layer(img)
		_extrude(ear, true, ARCH_FRONT - 1.5, ARCH_FRONT + 0.5, mid - 7.0, mid + 7.0, int(foot) - 8, int(foot) + 24, func(u: float, z: float, _d: float, front: bool) -> Color:
			var a := (u - mid) * side
			var low := _arch_out(u - ARCH_U) - 2.0
			var peak := 24.0 - absf(a - 1.2) * 3.4
			var up := z - foot
			if z < low or up > peak or absf(a) > 6.5:
				return CLEAR
			if not front:
				return roof[2] if u > mid else roof[0]
			if up < peak - 6.0 and absf(a - 1.2) < 3.8 and z > low + 3.0:
				return Color("#FFB3C6") if done else PLY[0]
			return roof[1])
		_fill_gaps(ear)
		_add(img, ear, LINE)

	if done:
		# Bulbs all the way round the arch.
		for i in range(19):
			var th := PI * float(i) / 18.0
			_bulb(img, _p(ARCH_U - 19.4 * cos(th), ARCH_FRONT, 26.0 + 42.5 * sin(th)), i, blink)
		for z in [13.0, 20.0]:
			for u in [ARCH_U - 19.4, ARCH_U + 19.4]:
				_bulb(img, _p(u, ARCH_FRONT, z), int(z), blink)
		_badge(img)


## The festival's badge over the middle of the arch: a thick golden coin with a music note, lying flat
## against the front of the arch, so it slants down to the right just like it.
func _badge(img: Image) -> void:
	const Z := 75.0
	# Its stems are two pixels wide, in step with the slope, so they stay straight.
	var note := [
		"....########",
		"....########",
		"....########",
		"....##....##",
		"....##....##",
		"....##....##",
		"..####..####",
		"######.#####",
		"######.#####",
		".####..####.",
	]
	var badge := _layer(img)
	_extrude(badge, true, ARCH_FRONT, ARCH_FRONT + 1.5, ARCH_U - 7.0, ARCH_U + 7.0, int(Z) - 14, int(Z) + 15, func(u: float, z: float, d: float, front: bool) -> Color:
		# The slope goes down a pixel every two: judge each pair as one, or the round edge gets teeth.
		var a := floorf(u + d) + 0.5 - d - ARCH_U
		var up := z + 0.5 - Z
		var r := Vector2(a / 5.7, up / 12.5).length()
		if r >= 1.0:
			return CLEAR
		if not front:
			return Color("#C98A1E") if up > -2.0 else Color("#A66A14")  # The coin's edge.
		if r > 0.78:
			return Color("#FFF0A0") if up - a > 5.0 else (Color("#E8A52A") if up - a < -6.0 else Color("#FFD04A"))
		var col := floori((u + d - floorf(ARCH_U + d)) * 2.0) + 6
		var row := floori(5.0 - up)
		if row >= 0 and row < note.size() and col >= 0 and col < 12 and note[row][col] == "#":
			return Color("#FFFFFF")
		return Color("#6A3F8F"))
	_fill_gaps(badge)
	_add(img, badge, LINE)


static func _bulb(img: Image, at: Vector2, i: int, blink: int) -> void:
	var lit := i % 2 == blink
	var x := floori(at.x)
	var y := floori(at.y)
	_rect(img, x - 1, y - 1, x + 1, y + 1, Color("#FFD04A") if lit else Color("#D9486E"))
	_rect(img, x, y - 1, x, y + 1, Color("#FFF6C0") if lit else Color("#E8909A"))
	_put(img, x, y, Color("#FFFFFF") if lit else Color("#FFC0B0"))


## The big screen on the back wall, one picture per show.
func _screen(img: Image, show: int, blink: int) -> void:
	var o := _p(-19.0, ARCH_BACK + 0.5, 15.0)
	var along := _p(5.0, 0.0) - _p(-19.0, 0.0)
	_panel(img, o + Vector2(-1, 1), along + Vector2(2, 1), Vector2(0, -31), func(_s: float, _t: float) -> Color: return Color("#1B1428"))
	_panel(img, o, along, Vector2(0, -29), func(s: float, t: float) -> Color:
		var x := s * 24.0
		var y := t * 29.0
		if show == 0:  # Rock: a lightning bolt between flames.
			var flame := 7.0 + 4.0 * sin(x * 1.3 + float(blink) * 2.4) + 2.0 * sin(x * 2.9)
			var bolt := (8.0 if y > 17.0 else 10.5) + (y - 17.0) * 0.32
			if absf(x - bolt) < (1.7 if y > 17.0 else 1.9 * (y - 6.0) / 11.0) and y < 27.0:
				return Color("#FFF6C0")
			if y < flame * 0.55:
				return Color("#FFE66B")
			return Color("#FF8A3C") if y < flame else (Color("#C2304E") if blink == 0 else Color("#A3264A"))
		if show == 1:  # Jazz: a crescent moon over the town at night.
			var moon := Vector2((x - 16.0) * 1.7, y - 19.0)
			if moon.length() < 7.0 and (moon - Vector2(3.5, 2.0)).length() > 6.0:
				return Color("#FFF0A0")
			var roof_line: float = [7.0, 11.0, 5.0, 9.0, 13.0, 6.0, 10.0, 8.0][int(x / 3.0) % 8]
			if y < roof_line:
				return Color("#FFD04A") if int(y) % 4 == 2 and (int(x) + blink) % 3 == 1 else Color("#141B40")
			return Color("#FFFFFF") if absi(hash(Vector2i(int(x), int(y) + blink * 40))) % 37 == 0 else Color("#37519C")
		# DJ: an equaliser.
		var bar := int(x / 3.0)
		var level: float = [[11.0, 20.0, 14.0, 25.0, 17.0, 23.0, 9.0, 15.0], [18.0, 12.0, 24.0, 15.0, 26.0, 11.0, 20.0, 8.0]][blink][bar % 8]
		if y < level and fposmod(x, 3.0) > 0.7 and int(y) % 3 != 2:
			return Color("#5CF0C0") if y < 10.0 else (Color("#FFE66B") if y < 18.0 else Color("#FF6FA8"))
		return Color("#1A2450"))
	# Coloured light falling on the boards.
	var spots: Array = [[Color("#FF6A6A"), Color("#FFC24A")], [Color("#7FB0FF"), Color("#FFE08A")], [Color("#5CF0E0"), Color("#FF7FE0")]][show]
	for i in range(4):
		var at := _p(-19.0 + float(i) * 11.0, -14.5, DECK_H)
		var col: Color = spots[(i + blink) % 2]
		for y in range(-4, 5):
			for x in range(-9, 10):
				var q := Vector2i(floori(at.x) + x, floori(at.y) + y)
				if Vector2(float(x) / 9.0, float(y) / 4.0).length() <= 1.0 and img.get_pixel(q.x, q.y).a > 0.5:
					img.set_pixel(q.x, q.y, img.get_pixel(q.x, q.y).lerp(col, 0.5))


## A tower of speakers, cones on both faces in sight.
func _speakers(img: Image, u: float, v: float, z: float, count: int, blink: int, ring: Color) -> void:
	for i in range(count):
		_obox(img, u, v, z + float(i) * 14.0, 7.0, 6.0, 13, [Color("#6B6480"), Color("#4B4560"), Color("#37324A")], Color("#1E1828"))
		for side in range(2):
			var o := _p(u - 3.5, v + 3.0, z + float(i) * 14.0) if side == 0 else _p(u + 3.5, v + 3.0, z + float(i) * 14.0)
			var way := _p(7.0, 0.0) - _p(0.0, 0.0) if side == 0 else _p(0.0, -6.0) - _p(0.0, 0.0)
			var wide := way.x
			_panel(img, o, way, Vector2(0, -13), func(s: float, t: float) -> Color:
				var q := Vector2((s - 0.5) * wide * 1.05, (t - 0.42) * 13.0)
				var d := q.length()
				var r := 4.4 + 0.5 * float(blink)
				if d < 1.5:
					return ring.lightened(0.4)
				if d < r - 1.2:
					return Color("#221C30")
				if d < r:
					return ring if side == 0 else ring.darkened(0.2)
				return CLEAR)


# --- Phase 2 -----------------------------------------------------------------------------------

func _make_phase_2() -> Image:
	var img := _new_canvas()
	_dirt(img, 30.5, true)
	# Paving has started: slabs in front of the stage, the bed of the dance floor in the middle.
	_obox(img, -2.0, -6.5, 0.0, 44.0, 5.0, 1, [Color("#EDD9BC"), Color("#CDB08E"), Color("#A98867")], Color("#8A6A4E"), func(u: float, v: float) -> Color:
		return Color("#D3BA98") if fposmod(u, 4.0) < 0.5 or fposmod(v, 4.0) < 0.5 else Color("#F3E3CB"))
	_obox(img, -4.0, 8.0, 0.0, 33.0, 21.0, 2, STONE, Color("#6B6464"), func(u: float, v: float) -> Color:
		if u < -8.0 and u > -20.0 and v < 18.0 and v > -2.0:  # The first coloured tiles are in.
			if fposmod(u, 4.0) < 0.5 or fposmod(v + 2.0, 4.0) < 0.5:
				return Color("#8E8782")
			return [Color("#F7A8C4"), Color("#A9DDF5"), Color("#FFE79A")][posmod(floori(u / 4.0) + floori((v + 2.0) / 4.0) * 2, 3)]
		return Color("#C6C0B8") if fposmod(u, 8.0) < 0.5 or fposmod(v, 8.0) < 0.5 else STONE[0])

	_stage(img, -1, 0)
	_crane(img, 27.5, -24.0)
	# Plastic sheeting over the freshly built right end of the deck.
	_obox(img, 13.5, -14.5, DECK_H, 8.0, 6.0, 9, [Color("#7FC4F0"), Color("#4C97CC"), Color("#2F6D9E")], Color("#1D4566"), func(u: float, v: float) -> Color:
		return Color("#A6DBFA") if fposmod(u + v, 5.0) < 0.8 else Color("#7FC4F0"))
	_planks(img, -3.0, -13.5, 9.0, 4.0, 2)
	_scaffold(img, -27.0, -15.0)
	for i in range(2):  # Steps up to the deck.
		_obox(img, 6.0, -9.0 + float(i) * 2.4, 0.0, 8.0, 2.4, 6 - i * 3, PLY)

	_reel(img, 24.0, -8.0, Color("#F2584E"))
	_reel(img, 28.0, -2.5, Color("#3E9BD0"))
	# The speakers wait in their crates; one is unpacked already.
	_crate(img, 20.0, 1.0, 0.0, 8.0)
	_crate(img, 20.0, 1.0, 14.0, 6.0)
	_speakers(img, 26.5, 7.0, 0.0, 1, 0, Color("#FFC24A"))
	# A tidy site office: a closed cabin, not a tent any more.
	_cabin(img, 24.0, 19.5)
	_planks(img, -26.0, 1.0, 7.0, 11.0, 3)
	_barrel(img, -27.5, 11.0, [Color("#FFB3C6"), Color("#FF7F8E"), Color("#D9486E")])
	_barrel(img, -24.0, 12.5, [Color("#A06BD6"), Color("#8450BC"), Color("#653A98")])
	_tent(img, -22.0, 23.0, 13.0, 11.0, 6.0, 14.0, false, [Color("#FFF3D8"), Color("#8450BC"), Color("#E6DCEB"), Color("#653A98")], LINE)
	_tile_stack(img, 7.0, 5.0)
	_tile_stack(img, 7.5, 12.0)
	_mixer(img, -6.5, 24.5)
	_wheelbarrow(img, 6.0, 21.5)
	_plan_table(img, 10.0, 27.5)
	_barrier(img, false, 0.0, 30.0, 9.0)
	_cone(img, -8.0, 30.0)
	_cone(img, 28.0, 29.5)
	return img


func _tile_stack(img: Image, u: float, v: float) -> void:
	var cols := [Color("#F7A8C4"), Color("#A9DDF5"), Color("#FFE79A")]
	_obox(img, u, v, 2.0, 6.0, 6.0, 2, WOOD)
	for i in range(3):
		var col: Color = cols[i]
		_obox(img, u, v, 4.0 + float(i) * 3.0, 5.0, 5.0, 2, [col.lightened(0.2), col.darkened(0.1), col.darkened(0.28)], LINE)


## A tower crane: solid faces with sunk panels, an arm over the stage and a load of planks on its hook.
func _crane(img: Image, u: float, v: float) -> void:
	_obox(img, u, v, 0.0, 9.0, 9.0, 5, STONE, Color("#4E4A4C"))
	var lattice := func(right: bool, along: float, k: int) -> Color:
		var base: Color = CRANE[2] if right else CRANE[1]
		if along < 1.2 or along > 3.8 or k % 10 < 3:
			return base
		return Color("#7A4E16") if right else Color("#94621C")
	_obox(img, u, v, 5.0, 5.0, 5.0, 100, CRANE, Color("#4E3010"), Callable(), lattice)
	# The arm goes left over the stage; the counterweight hangs on its short end.
	var arm := func(_right: bool, along: float, k: int) -> Color:
		return CRANE[1] if k < 2 or k > 3 or fposmod(along, 5.0) < 1.5 else Color("#94621C")
	_obox(img, u - 16.0, v, 107.0, 44.0, 3.0, 6, CRANE, Color("#4E3010"), Callable(), arm)
	_obox(img, u + 4.0, v, 99.0, 5.0, 4.6, 10, STONE, Color("#4E4A4C"))
	# The driver's cab, with its window.
	_obox(img, u - 0.5, v + 3.6, 92.0, 6.0, 4.0, 13, [Color("#FFF3D8"), Color("#F2584E"), Color("#C23A3E")], Color("#5A1E22"), Callable(), func(right: bool, along: float, k: int) -> Color:
		if k > 4 and k < 11 and along > 0.9 and along < (3.1 if right else 5.1):
			return Color("#BDEBFA") if along + float(k) * 0.4 < 5.0 else Color("#86D3F2")
		return Color("#C23A3E") if right else Color("#F2584E"))
	# The hook, with a bundle of planks over the arch.
	var from := _p(u - 34.0, v + 1.0, 107.0)
	var x := floori(from.x)
	_rect(img, x, floori(from.y), x, floori(from.y) + 9, Color("#38404F"))
	var load := _layer(img)
	_rect(load, x - 9, floori(from.y) + 14, x + 9, floori(from.y) + 15, PLY[0])
	_rect(load, x - 9, floori(from.y) + 16, x + 9, floori(from.y) + 17, PLY[1])
	_rect(load, x - 9, floori(from.y) + 18, x + 9, floori(from.y) + 18, WOOD[2])
	_add(img, load, WOOD_LINE)
	_line(img, Vector2(x, from.y + 9.0), Vector2(x - 6, from.y + 14.0), Color("#38404F"))
	_line(img, Vector2(x, from.y + 9.0), Vector2(x + 6, from.y + 14.0), Color("#38404F"))


## A scaffold with three plank floors, its far sides closed off with blue sheeting.
func _scaffold(img: Image, u: float, v: float) -> void:
	var sheet := [Color("#6FB6E4"), Color("#5AA5D8")]
	var hx := 4.0
	var hy := 4.5
	var one := _layer(img)
	_panel(one, _p(u - hx, v + hy), _p(0, -hy) - _p(0, hy), Vector2(0, -56), func(s: float, t: float) -> Color:
		return sheet[1].darkened(0.15) if fposmod(t * 4.0, 1.0) < 0.06 else sheet[1 if fposmod(s * 4.0, 1.0) < 0.5 else 0].darkened(0.06))
	_panel(one, _p(u - hx, v - hy), _p(hx, 0) - _p(-hx, 0), Vector2(0, -56), func(s: float, t: float) -> Color:
		return sheet[1].darkened(0.1) if fposmod(t * 4.0, 1.0) < 0.06 else sheet[0 if fposmod(s * 4.0, 1.0) < 0.5 else 1])
	_add(img, one, Color("#1D4566"))
	for z in [0.0, 18.0, 36.0]:
		_obox(img, u, v, z, 8.0, 9.0, 2, PLY, WOOD_LINE, func(_u: float, vv: float) -> Color:
			return PLY[2] if fposmod(vv - v, 3.0) < 0.5 else PLY[0])
	for at in [[-hx, hy], [hx, -hy], [hx, hy]]:
		_post(img, _p(u + at[0], v + at[1]), 56, STEEL, Color("#38404F"))


func _cabin(img: Image, u: float, v: float) -> void:
	_obox(img, u, v, 0.0, 11.0, 14.0, 20, [Color("#F4F1EC"), Color("#6FC2B4"), Color("#4A9A8E")], Color("#1E4A44"), Callable(), func(right: bool, along: float, k: int) -> Color:
		var wall := Color("#4A9A8E") if right else Color("#6FC2B4")
		if k < 2:
			return Color("#7C889B")
		if right and along > 3.0 and along < 11.0 and k > 7 and k < 16:
			return Color("#FFFFFF") if along < 3.7 or along > 10.3 or absf(along - 7.0) < 0.4 or k == 8 or k == 15 else Color("#BDEBFA")
		if not right and along > 5.5 and along < 9.5 and k < 16:
			return Color("#FFD04A") if k == 8 and along > 8.6 else (Color("#FFFFFF") if along < 6.0 or along > 9.0 or k == 15 else Color("#F2843C"))
		return wall.darkened(0.08) if fposmod(along, 2.0) < 0.5 else wall)
	_obox(img, u, v, 20.0, 12.4, 15.4, 3, [Color("#F4F1EC"), Color("#D9D2C8"), Color("#B5AEA6")], Color("#4E4A4C"))


# --- The open festival -------------------------------------------------------------------------

func _make_phase_3() -> Image:
	var sheet := Image.create(W * 3, H * 2, false, Image.FORMAT_RGBA8)
	for show in range(3):
		for blink in range(2):
			sheet.blit_rect(_festival(show, blink), Rect2i(0, 0, W, H), Vector2i(show * W, blink * H))
	return sheet


func _festival(show: int, blink: int) -> Image:
	var img := _new_canvas()
	_plaza(img)
	_c.y -= 3.0  # Everything else stands on the paving.
	_stage(img, show, blink)
	# The catwalk, down the middle.
	_obox(img, ARCH_U, -7.6, 0.0, 9.0, 6.4, DECK_H, [Color("#FF9FB4"), Color("#6A3F8F"), Color("#4C2B70")], LINE, func(u: float, _v: float) -> Color:
		return Color("#FFD04A") if absf(u - ARCH_U) > 3.6 else Color("#FF9FB4"), func(right: bool, _along: float, k: int) -> Color:
		return (Color("#D99A22") if right else Color("#FFD04A")) if k >= DECK_H - 2 else (Color("#4C2B70") if right else Color("#6A3F8F")))
	var ring: Color = [Color("#FF7F5C"), Color("#FFD04A"), Color("#5CF0E0")][show]
	_speakers(img, -28.0, -14.0, 0.0, 3, blink, ring)
	# Backstage: the band's own tent.
	_tent(img, 26.0, -23.0, 9.0, 13.0, 8.0, 15.0, true, [Color("#FFF3D8"), Color("#FF7F8E"), Color("#F0DCCB"), Color("#D9486E")], LINE)
	_speakers(img, 23.5, -11.0, 0.0, 3, blink, ring)

	# The dance floor, lit from below.
	var lights: Array = [
		[Color("#FF6F6F"), Color("#FFB347"), Color("#FFE66B"), Color("#FF8FB8")],
		[Color("#6F9BFF"), Color("#B58CFF"), Color("#FFE08A"), Color("#7FD6E8")],
		[Color("#FF6FD0"), Color("#5CF0E0"), Color("#9B7BFF"), Color("#C8F56B")]][show]
	_obox(img, -4.0, 9.0, 0.0, 33.6, 21.6, 2, [Color("#4B3A66"), Color("#6A5490"), Color("#4B3A66")], LINE, func(u: float, v: float) -> Color:
		var a := u + 20.0
		var b := v + 1.0
		if a < 0.0 or a > 32.0 or b < 0.0 or b > 20.0 or fposmod(a, 4.0) < 0.5 or fposmod(b, 4.0) < 0.5:
			return Color("#5A4680")
		var i := floori(a / 4.0)
		var j := floori(b / 4.0)
		var col: Color = lights[posmod(i + j * 3 + blink * (1 + j % 2), 4)]
		return col if posmod(i + j + blink, 2) == 0 else col.lightened(0.42))

	# Blankets and balloons along the left, under a string of lights.
	_light_pole(img, Vector2(-24.0, -4.0))
	_blanket(img, -27.0, 1.0, Color("#F2584E"))
	_blanket(img, -27.0, 14.0, Color("#3E9BD0"))
	_balloons(img, -28.5, 21.0)
	_string(img, _p(-24.0, -4.0, 37.0), _p(-24.0, 22.5, 37.0), 6.0, blink)
	_c.y += 3.0
	return img


func _make_phase_3_front() -> Image:
	var sheet := Image.create(W, H * 2, false, Image.FORMAT_RGBA8)
	for blink in range(2):
		var img := _new_canvas()
		_c.y -= 3.0
		# Food and souvenirs along the right.
		_stall(img, 25.5, 0.0, [Color("#FFFFFF"), Color("#FF9A3C")], 0)
		_stall(img, 25.5, 14.0, [Color("#FFFFFF"), Color("#FF7FA8")], 1)
		_sound_desk(img, -14.0, 26.5)
		_light_pole(img, Vector2(-24.0, 22.5))
		_light_pole(img, Vector2(16.0, 22.5))
		_planter(img, -26.0, 29.0, 8.0, 3.6)
		_gate(img, 6.0, 29.5, blink)
		_planter(img, 23.0, 29.0, 8.0, 3.6)
		_planter(img, 29.0, 24.5, 3.6, 7.0)
		_c.y += 3.0
		sheet.blit_rect(img, Rect2i(0, 0, W, H), Vector2i(0, blink * H))
	return sheet


func _light_pole(img: Image, at: Vector2) -> void:
	_obox(img, at.x, at.y, 0.0, 3.4, 3.4, 3, STONE, LINE)
	_post(img, _p(at.x, at.y, 3.0), 35, [Color("#FFD04A"), Color("#8450BC"), Color("#5C3490")], LINE)
	var tip := _p(at.x, at.y, 41.0)
	var one := _layer(img)
	_ball(one, tip.x, tip.y, 3.0, 3.0, [Color("#FFF6C0"), Color("#FFE66B"), Color("#F5B82E")])
	_add(img, one, LINE)


## A closed kiosk with a counter on each side in sight, under a striped pointed roof.
func _stall(img: Image, u: float, v: float, stripe: Array, wares: int) -> void:
	var pal := [WOOD[0], Color("#FFE9CC"), Color("#E2BF98")]
	_obox(img, u, v, 0.0, 9.0, 10.0, 21, pal, WOOD_LINE, Callable(), func(right: bool, along: float, k: int) -> Color:
		var long := 10.0 if right else 9.0
		if k < 8:
			return (WOOD[2] if right else WOOD[1]) if fposmod(along, 2.0) > 0.5 else Color(WOOD[2]).darkened(0.1 if right else 0.0)
		if k < 10:
			return Color("#FFF6E0") if not right else Color("#DCC8A8")
		if along < 1.0 or along > long - 1.0:
			return pal[2] if right else pal[1]
		# Wares lined up on the counter in front of the shelf.
		var q := fposmod(along - 1.0, 2.6)
		if k < 14 and q > 0.5 and q < 2.3:
			var i := int((along - 1.0) / 2.6)
			return ([Color("#FFB03A"), Color("#FF6A6A"), Color("#8CD14A")] if wares == 0 else [Color("#B76CE0"), Color("#4FA6E2"), Color("#FFD04A")])[i % 3] if k < 13 else Color("#FFFFFF")
		return Color("#7A4B3A") if k != 17 else Color("#A66F40"))
	var roof := _layer(img)
	_hip(roof, u, v, 19.0, 12.6, 13.6, 17.0, func(right: bool, along: float, up: float) -> Color:
		var col: Color = stripe[int(along * 5.99) % 2]
		col = col.darkened(0.14) if right else col
		return col.darkened(0.1) if up < 0.12 else col)
	_add(img, roof, LINE)
	var tip := _p(u, v, 40.0)
	var one := _layer(img)
	if wares == 0:  # An orange on the juice stall, a cat's head on the souvenir stall.
		_ball(one, tip.x, tip.y, 5.0, 5.0, [Color("#FFD07A"), Color("#FF9A2C"), Color("#D8741A")])
		_rect(one, int(tip.x), int(tip.y) - 7, int(tip.x) + 3, int(tip.y) - 6, Color("#5CB04A"))
	else:
		_ball(one, tip.x, tip.y, 5.0, 4.6, [Color("#FFFFFF"), Color("#FFF1F4"), Color("#EBCFD8")])
		_stamp(one, ["P.......P", "PP.....PP", "PPP...PPP", ".........", "..K...K..", "....R...."], int(tip.x) - 4, int(tip.y) - 6, {"P": Color("#FF9FB4"), "K": LINE, "R": Color("#D9486E")})
	_add(img, one, LINE)


func _blanket(img: Image, u: float, v: float, col: Color) -> void:
	_obox(img, u, v, 0.0, 7.0, 9.0, 1, [col, col.darkened(0.2), col.darkened(0.35)], LINE, func(uu: float, vv: float) -> Color:
		var k := posmod(floori((uu - u) / 1.5), 2) + posmod(floori((vv - v) / 1.5), 2)
		return [Color("#FFFFFF"), col.lightened(0.4), col][k])
	# A basket and a slice of melon.
	_obox(img, u - 1.6, v - 2.6, 1.0, 2.2, 2.8, 3, [Color("#F6E8D2"), WOOD[1], WOOD[2]])
	var at := _p(u + 0.6, v + 2.0, 1.0)
	_stamp(img, ["..K..", ".KRK.", "KRRRK", "GGGGG"], floori(at.x) - 2, floori(at.y) - 3, {"K": Color("#8E2430"), "R": Color("#FF6A6A"), "G": Color("#4FA342")})


func _balloons(img: Image, u: float, v: float) -> void:
	var foot := _p(u, v)
	_crate(img, u, v, 0.0, 3.4)
	var top := foot + Vector2(0, -6)
	var spots := [[Vector2(-6, -24), 0], [Vector2(6, -26), 1], [Vector2(0, -33), 2], [Vector2(0, -21), 3]]
	for s in spots:
		_line(img, top, top + s[0] + Vector2(0, 5), Color("#6B5468"))
	for s in spots:
		var col: Color = BULBS[s[1]]
		var at: Vector2 = top + s[0]
		var one := _layer(img)
		_ball(one, at.x, at.y, 4.0, 4.8, [col.lightened(0.35), col, col.darkened(0.2)])
		_put(one, int(at.x), int(at.y) + 5, col.darkened(0.2))
		_add(img, one, LINE)


## The sound desk, facing the stage.
func _sound_desk(img: Image, u: float, v: float) -> void:
	_obox(img, u, v, 0.0, 12.0, 5.0, 10, [Color("#4B4560"), Color("#6A3F8F"), Color("#4C2B70")], LINE, func(uu: float, vv: float) -> Color:
		var a := fposmod(uu - u, 1.5)
		if absf(vv - v) < 1.8 and a < 0.8:
			var i := posmod(floori((uu - u) / 1.5) * 2 + floori((vv - v) / 1.0), 5)
			return [Color("#5CF0C0"), Color("#FFE66B"), Color("#FF6FA8"), Color("#8E86A8"), Color("#8E86A8")][i]
		return Color("#4B4560"), func(right: bool, along: float, k: int) -> Color:
		var base := Color("#4C2B70") if right else Color("#6A3F8F")
		return Color("#FFD04A") if k == 9 else (base.darkened(0.12) if fposmod(along, 3.0) < 0.5 else base))


func _planter(img: Image, u: float, v: float, ex: float, ey: float) -> void:
	_obox(img, u, v, 0.0, ex, ey, 4, [Color("#5CBF4A"), WOOD[1], WOOD[2]])
	_obox(img, u, v, 4.0, ex - 0.8, ey - 0.8, 3, [Color("#6CC64F"), Color("#4FA342"), Color("#3A8438")], Color("#1F4A24"), func(uu: float, vv: float) -> Color:
		var i := posmod(floori(uu * 1.3) * 3 + floori(vv * 1.3) * 5, 7)
		return Color("#FF8DB5") if i == 0 else (Color("#FFE66B") if i == 3 else (Color("#FFFFFF") if i == 5 else Color("#6CC64F"))))


## The way in: two striped pillars and a banner with paw prints.
func _gate(img: Image, u: float, v: float, blink: int) -> void:
	for at in [u - 9.0, u + 9.0]:
		_obox(img, at, v, 0.0, 3.6, 3.6, 27, [Color("#FFD04A"), Color("#FF7F8E"), Color("#D9486E")], LINE, Callable(), func(right: bool, along: float, k: int) -> Color:
			var white := fposmod(float(k) + along * 1.6, 8.0) < 4.0
			return (Color("#E2D2D6") if right else Color("#FFFFFF")) if white else (Color("#D9486E") if right else Color("#FF7F8E")))
	var one := _layer(img)
	var a := _p(u - 9.0, v + 1.8, 17.0)
	var way := _p(u + 9.0, v + 1.8, 17.0) - a
	_panel(one, a, way, Vector2(0, -12), func(_s: float, t: float) -> Color:
		return Color("#FFD04A") if t < 0.12 or t > 0.88 else Color("#6A3F8F"))
	_add(img, one, LINE)
	for i in range(3):
		var at := a + way * (0.22 + 0.28 * float(i)) + Vector2(-3, -9)
		_stamp(img, ["..W.W..", "W.W.W.W", "W.....W", "..WWW..", ".WWWWW.", ".WWWWW."], floori(at.x), floori(at.y), {"W": Color("#FFFFFF") if (i + blink) % 2 == 0 else Color("#FFB3C6")})
	for at in [u - 9.0, u + 9.0]:
		var ball := _layer(img)
		var tip := _p(at, v, 30.0)
		_ball(ball, tip.x, tip.y, 3.6, 3.6, [Color("#FFF6C0"), Color("#FFD04A"), Color("#E8A52A")])
		_add(img, ball, LINE)


# --- Cats --------------------------------------------------------------------------------------

func _cat_palette(c: Dictionary) -> Dictionary:
	var fur := Color(c["fur"])
	return {
		"fur": fur, "dark": fur.darkened(0.22), "mark": Color(c["mark"]), "belly": Color(c["belly"]),
		"eyes": Color(c["eyes"]), "collar": Color(c["collar"]), "pink": Color("#FF9DB5"), "style": String(c["style"]),
	}


## A cat on all fours facing right. walk = 0..3 (step of the walk cycle) or -1 standing still;
## away = seen from behind (walking up the screen); head_down lowers the head to drink.
func _cat_walk(img: Image, p: Dictionary, walk: int, away: bool, head_down: int) -> void:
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


## This cat's stripes or patches, from (x, y) on its back.
func _cat_marks(img: Image, p: Dictionary, x: int, y: int) -> void:
	match String(p["style"]):
		"tabby":
			for i in range(3):
				_rect(img, x + i * 2, y + i / 2, x + i * 2, y + 1 + i / 2, p["mark"])
		"calico":
			_rect(img, x, y, x + 2, y + 1, p["mark"])
			_rect(img, x + 5, y + 1, x + 6, y + 2, Color("#3A3A48"))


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



## Outlines a drawn cat and lays it over a soft shadow at its feet.
static func _finish(img: Image, feet: Vector2, ink := Color("#2A1F1A")) -> Image:
	_outline(img, ink)
	var out := _layer(img)
	for y in range(out.get_height()):
		for x in range(out.get_width()):
			if Vector2((float(x) + 0.5 - feet.x) / 8.5, (float(y) + 0.5 - feet.y) / 2.2).length() <= 1.0:
				out.set_pixel(x, y, Color(0.16, 0.2, 0.3, 0.28))
	out.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ZERO)
	return out


## Standing on the hind legs, without front legs. (x, y) moves it from its place in a 24x20 frame.
func _upright(img: Image, p: Dictionary, x: int, y: int, eyes: String, nod := 0) -> void:
	var fur: Color = p["fur"]
	_rect(img, x + 7, y + 13, x + 8, y + 13, fur)
	_rect(img, x + 6, y + 10, x + 6, y + 13, fur)
	_put(img, x + 6, y + 9, p["mark"] if p["style"] != "plain" else fur)
	_rect(img, x + 9, y + 9, x + 14, y + 14, fur)
	_rect(img, x + 11, y + 10, x + 13, y + 13, p["belly"])
	_rect(img, x + 9, y + 15, x + 10, y + 16, fur)
	_rect(img, x + 13, y + 15, x + 14, y + 16, fur)
	_cat_head(img, p, x + 9, y + 3 + nod, eyes)


## A yellow hard hat between the ears of a head at (hx, hy).
static func _hat(img: Image, hx: int, hy: int) -> void:
	for x in [hx, hx + 5]:  # Ears, a little taller so they show beside it.
		_put(img, x, hy - 2, img.get_pixel(x, hy - 1))
	_rect(img, hx + 1, hy - 1, hx + 4, hy - 1, Color("#FFE27A"))
	_rect(img, hx + 1, hy, hx + 4, hy, Color("#FFC92E"))
	_rect(img, hx, hy + 1, hx + 6, hy + 1, Color("#E89A1C"))


func _make_workers() -> Image:
	var sheet := Image.create(CAT_W * 14, CAT_H * CATS.size(), false, Image.FORMAT_RGBA8)
	for row in range(CATS.size()):
		for col in range(14):
			var img := Image.create(CAT_W, CAT_H, false, Image.FORMAT_RGBA8)
			_worker(img, _cat_palette(CATS[row]), col)
			sheet.blit_rect(_finish(img, Vector2(12, 17)), Rect2i(0, 0, CAT_W, CAT_H), Vector2i(col * CAT_W, row * CAT_H))
	return sheet


func _worker(img: Image, p: Dictionary, col: int) -> void:
	var fur: Color = p["fur"]
	var pad: Color = Color(p["belly"]).lightened(0.25)
	var second := col % 2 == 1
	if col >= 8 and col < 12:
		_cat_walk(img, p, col - 8, false, 0)
		_hat(img, 14, 3)
		_rect(img, 2, 7, 13, 7, PLY[0])  # A plank across its back.
		_rect(img, 2, 8, 13, 8, WOOD[1])
		return
	if col >= 12:
		_cat_sit_body(img, p, 0 if not second else 1, false, false)
		_cat_head(img, p, 12, 4, "open" if not second else "shut")
		_hat(img, 12, 4)
		return
	_upright(img, p, -3, 0, "open" if not second else "shut", 1 if second else 0)
	_hat(img, 6, 4 if second else 3)
	match col / 2:
		0:  # Hammer: up over the head, then down on the nail.
			if not second:
				_line(img, Vector2(13, 8), Vector2(17, 4), WOOD[0])
				_line(img, Vector2(11, 10), Vector2(12, 9), fur, 2)
				_rect(img, 16, 1, 19, 3, STEEL[1])
				_rect(img, 16, 1, 19, 1, STEEL[0])
			else:
				_rect(img, 13, 12, 18, 12, WOOD[0])
				_rect(img, 11, 11, 12, 12, fur)
				_rect(img, 18, 11, 20, 14, STEEL[1])
				_rect(img, 18, 11, 20, 11, STEEL[0])
		1:  # Saw, pushed out and pulled back.
			var out := 1 if second else 0
			_rect(img, 11, 11, 11 + out, 12, fur)
			_rect(img, 12 + out, 10, 13 + out, 13, Color("#F2584E"))
			for i in range(6):
				_rect(img, 14 + out + i, 11 + i / 3, 14 + out + i, 13, STEEL[0] if i % 2 == 0 else STEEL[1])
		2:  # Shovel: into the ground, then up with a load.
			if not second:
				_line(img, Vector2(12, 8), Vector2(18, 14), WOOD[0])
				_rect(img, 17, 14, 20, 16, STEEL[1])
				_rect(img, 11, 10, 12, 11, fur)
				_rect(img, 13, 10, 14, 11, pad)
			else:
				_line(img, Vector2(10, 14), Vector2(17, 8), WOOD[0])
				_rect(img, 17, 6, 21, 8, STEEL[1])
				_rect(img, 18, 4, 20, 5, Color("#C99A66"))
				_rect(img, 11, 11, 12, 12, fur)
				_rect(img, 13, 10, 14, 11, pad)
		3:  # Paint roller, up and down.
			var y := 10 if second else 3
			_line(img, Vector2(13, 12 if second else 9), Vector2(17, y + 5), STEEL[2])
			_line(img, Vector2(11, 10), Vector2(12, 11 if second else 9), fur, 2)
			_rect(img, 17, y + 1, 17, y + 5, STEEL[2])
			_rect(img, 18, y - 1, 20, y + 2, Color("#FF7F8E"))
			_rect(img, 18, y - 1, 18, y + 2, Color("#FFC0C8"))


func _make_band() -> Image:
	var sheet := Image.create(BAND_W * 16, BAND_H * CATS.size(), false, Image.FORMAT_RGBA8)
	for row in range(CATS.size()):
		for col in range(16):
			var frame := Image.create(BAND_W, BAND_H, false, Image.FORMAT_RGBA8)
			var part := col / 2
			if part == 3 or part == 4 or part == 7:
				_big_player(frame, _cat_palette(CATS[row]), part, col % 2)
			else:
				# The others only need a small frame, with their feet at (16, 24).
				var img := Image.create(32, 28, false, Image.FORMAT_RGBA8)
				_player(img, _cat_palette(CATS[row]), part, col % 2)
				frame.blit_rect(_finish(img, Vector2(16, 24)), Rect2i(0, 0, 32, 28), Vector2i(10, 12))
			sheet.blit_rect(frame, Rect2i(0, 0, BAND_W, BAND_H), Vector2i(col * BAND_W, row * BAND_H))
	return sheet


## The cats that play behind something big: drums, keyboard and DJ desk. Those stand square to the
## stage, their front to the audience, with the cat behind them. They're drawn the way they look in
## the game, in iso units from the spot on stage, and mirrored at the end (the game mirrors them back).
func _big_player(img: Image, p: Dictionary, part: int, beat: int) -> void:
	var stage_centre := _c
	_c = BAND_FEET
	var ink := Color("#2A1F1A")
	var fur: Color = p["fur"]
	var pad: Color = Color(p["belly"]).lightened(0.25)

	# The cat faces the audience, so it is drawn mirrored too. (x, y): the middle of its feet.
	var feet := (_p(0.0, -4.0, 3.0) if part == 3 else _p(0.0, -3.5)).round()
	var cat := Image.create(BAND_W, BAND_H, false, Image.FORMAT_RGBA8)
	var bob := beat if part == 7 else 0
	var hx := int(feet.x) - 3
	var hy := int(feet.y) - 16
	_rect(cat, hx, hy + 6, hx + 5, hy + 12, fur)
	_rect(cat, hx + 1, hy + 8, hx + 3, hy + 11, p["belly"])
	_rect(cat, hx, hy + 13, hx + 1, hy + 14, fur)
	_rect(cat, hx + 4, hy + 13, hx + 5, hy + 14, fur)
	_rect(cat, hx + 7, hy + 9, hx + 8, hy + 12, fur)  # Tail.
	_rect(cat, hx + 6, hy + 12, hx + 7, hy + 12, fur)
	var head := Image.create(BAND_W, BAND_H, false, Image.FORMAT_RGBA8)
	var eyes: String = [["smile", "open"], ["shut", "smile"], ["smile", "shut"]][{3: 0, 4: 1, 7: 2}[part]][beat]
	_cat_head(head, p, BAND_W - 1 - hx - 5, hy + bob, eyes)
	if part == 7:
		# Headphones.
		var x := BAND_W - 1 - hx - 5
		_rect(head, x - 1, hy + 3 + bob, x, hy + 5 + bob, Color("#FF6FA8"))
		_rect(head, x + 5, hy + 3 + bob, x + 6, hy + 5 + bob, Color("#FF6FA8"))
		_rect(head, x + 1, hy - 1 + bob, x + 4, hy - 1 + bob, Color("#4B4560"))
	head.flip_x()
	cat.blend_rect(head, Rect2i(0, 0, BAND_W, BAND_H), Vector2i.ZERO)

	_ground_shadow(img, part)
	match part:
		3:
			_drum_stand(img, -6.5, -1.5, 13.0 - beat, ink)
			var stool := _layer(img)
			_lathe(stool, 0.0, -4.0, 0.0, 4, func(k: int) -> float: return 4.0 if k > 1 else 1.5, [STEEL[1], Color("#4B4560"), Color("#2F2A42")], Color("#6B6480"))
			_add(img, stool, ink)
		4:
			var legs := _layer(img)
			for at: Vector2 in [Vector2(-3.8, -1.2), Vector2(3.8, -1.2), Vector2(-3.8, 1.2), Vector2(3.8, 1.2)]:
				var foot := _p(at.x, at.y).floor()
				_rect(legs, int(foot.x), int(foot.y) - 9, int(foot.x), int(foot.y), STEEL[1] if at.y > 0.0 else STEEL[2])
			_add(img, legs, ink)
	_add(img, cat, ink)

	var right := Vector2(hx + 5, hy + 8)
	var left := Vector2(hx, hy + 8)
	match part:
		3:
			_drum(img, 4.6, 0.0, 0.0, 9, 4.2, ink)  # Floor tom.
			_drum_stand(img, 8.0, -0.5, 12.0 + beat, ink)
			_kick_drum(img, 0.0, 1.5, 3.5, ink)
			_drum(img, -1.7, 1.4, 11.0, 4, 3.2, ink)
			_drum(img, 1.7, 1.4, 11.0, 4, 3.2, ink)
			# Sticks in turn: one up, one down on a drum.
			var hit := [_p(-1.4, 0.8, 15.5), _p(4.2, -0.5, 10.0)]
			var up := [left + Vector2(-5.0, -7.0), right + Vector2(4.0, -7.0)]
			for i in range(2):
				var arm: Vector2 = (left if i == 0 else right) + Vector2(-1.0 if i == 0 else 1.0, 0.0)
				var raised := i == beat
				var hand := arm + Vector2((-1.0 if i == 0 else 1.0), -3.0 if raised else 1.0)
				var stick := _layer(img)
				_line(stick, hand, up[i] if raised else hit[i], PLY[0])
				_add(img, stick, ink)
				_rect(img, int(hand.x), int(minf(arm.y, hand.y)), int(hand.x) + 1, int(maxf(arm.y, hand.y)), fur)
				_rect(img, int(hand.x), int(hand.y), int(hand.x) + 1, int(hand.y), pad)
		4:
			var keys := func(u: float, v: float) -> Color:
				if v < -0.6 or absf(u) > 4.6:
					return Color("#5E5878")
				return Color("#2A1F1A") if v < 0.9 and posmod(floori(u * 2.0), 3) == 0 else Color("#FFFFFF")
			_obox(img, 0.0, 0.0, 7.0, 10.0, 4.0, 3, [Color("#FFFFFF"), Color("#4B4560"), Color("#332D48")], ink, keys)
			_reach(img, left, _p(0.4, -0.3, 10.0 + beat), fur, pad)
			_reach(img, right, _p(3.2, -0.3, 11.0 - beat), fur, pad)
		7:
			var deck := func(u: float, v: float) -> Color:
				for at: float in [-2.7, 2.7]:
					var far := Vector2(u - at, v - 1.5).length()
					if far < 0.5:
						return Color("#FF7FE0")
					if far < 1.75:
						# A glint going round on each record.
						var turn := posmod(floori(atan2(v - 1.5, u - at) / (PI / 2.0)) + beat, 4)
						return Color("#6B6480") if turn == 0 else Color("#1E1828")
				if absf(u) < 0.5:
					return Color("#5CF0E0") if posmod(floori(v * 2.0), 2) == beat else Color("#4B4560")
				return Color("#8A82A4")
			var lights := func(on_right: bool, along: float, k: int) -> Color:
				if k == 8:
					return Color("#A89FC4") if not on_right else Color("#6B6480")
				if on_right:
					return Color("#2A2146")
				var bar := floori(along)
				var tall: int = [2, 5, 3, 6][(bar + beat * 2) % 4]
				if fposmod(along, 1.0) < 0.5 or k < 1 or k > tall or along > 9.4:
					return Color("#3A2F5C")
				return Color("#5CF0E0") if bar % 2 == 0 else Color("#FF7FE0")
			_obox(img, 0.0, 1.5, 0.0, 10.0, 4.6, 9, [Color("#8A82A4"), Color("#3A2F5C"), Color("#2A2146")], ink, deck, lights)
			_reach(img, right, _p(2.4, 0.4, 9.0), fur, pad)
			if beat == 1:
				_rect(img, hx - 3, hy + 4, hx - 1, hy + 9, ink)
				_rect(img, hx - 2, hy + 5, hx - 1, hy + 8, fur)
				_rect(img, hx - 2, hy + 4, hx - 1, hy + 5, pad)
				_rect(img, hx, hy + 7, hx, hy + 8, fur)
			else:
				_reach(img, left, _p(-0.9, 0.4, 9.0), fur, pad)
	img.flip_x()
	_c = stage_centre


## An arm from the shoulder to whatever the paw is on.
static func _reach(img: Image, from: Vector2, to: Vector2, fur: Color, pad: Color) -> void:
	_line(img, from, to, fur, 2)
	_rect(img, floori(to.x), floori(to.y), floori(to.x) + 1, floori(to.y) + 1, pad)


## A soft shadow with the same slant as the thing standing on it.
func _ground_shadow(img: Image, part: int) -> void:
	var half: Vector2 = {3: Vector2(6.6, 4.6), 4: Vector2(5.4, 2.6), 7: Vector2(5.8, 5.0)}[part]
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var q := Vector2(float(x) + 0.5, float(y) + 0.5) - _c
			if absf((q.x * 0.5 + q.y) * 0.5) < half.x and absf((q.y - q.x * 0.5) * 0.5) < half.y:
				img.set_pixel(x, y, Color(0.16, 0.2, 0.3, 0.28))


## A cymbal on its stand, `z` px up.
func _drum_stand(img: Image, u: float, v: float, z: float, ink: Color) -> void:
	var one := _layer(img)
	var foot := _p(u, v)
	var top := _p(u, v, z)
	_rect(one, floori(foot.x), floori(top.y), floori(foot.x), floori(foot.y), STEEL[1])
	_ellipse(one, top.x + 0.5, top.y, 5.0, 2.4, Color("#FFD04A"))
	_ellipse(one, top.x - 0.5, top.y - 0.5, 2.6, 1.1, Color("#FFF0A0"))
	_put(one, floori(top.x), floori(top.y) - 1, Color("#C8861C"))
	_add(img, one, ink)


## An upright drum, r px in radius, seen from above like everything on the island.
func _drum(img: Image, u: float, v: float, z: float, h: int, r: float, ink: Color) -> void:
	var one := _layer(img)
	var chrome := [STEEL[0], STEEL[1], STEEL[2]]
	_lathe(one, u, v, z, h, func(_k: int) -> float: return r, [Color("#F2584E"), Color("#D13A48"), Color("#962436")], Color("#FFF3D8"), {0: chrome, h - 2: chrome})
	_add(img, one, ink)


## The big drum: it lies on its side with its skin, and the band's cat face, to the audience.
func _kick_drum(img: Image, u: float, from: float, to: float, ink: Color) -> void:
	const R := 3.3  # Half as wide in iso units...
	const RZ := 7.0  # ...as this looks high in px.
	var one := _layer(img)
	var face := ["K....K", "KK..KK", "KKKKKK", "K.KK.K", "KKKKKK", ".KKKK."]
	_extrude(one, true, from, to, u - 5.0, u + 5.0, 0, 17, func(at: float, z: float, d: float, front: bool) -> Color:
		var a := floorf(at + d) + 0.5 - d - u  # In pairs, as in _badge.
		var up := z + 0.5 - RZ
		var far := Vector2(a / R, up / RZ).length()
		if far >= 1.0:
			return CLEAR
		if not front:
			return Color("#D13A48") if up > 0.0 else Color("#962436")
		if far > 0.8:
			return Color("#FF8A7A") if up - a > 0.0 else Color("#F2584E")
		var col := floori((at + d - floorf(u + d)) * 2.0) + 2
		var row := floori(3.0 - up)
		if row >= 0 and row < 6 and col >= 0 and col < 6 and face[row][col] == "K":
			return Color("#8450BC")
		return Color("#FFF3D8"))
	_fill_gaps(one)
	_add(img, one, ink)


## The players on their own two feet, in a 32x28 frame.
func _player(img: Image, p: Dictionary, part: int, beat: int) -> void:
	var fur: Color = p["fur"]
	var pad: Color = Color(p["belly"]).lightened(0.25)
	var ink := Color("#2A1F1A")
	match part:
		0:  # Singer at the microphone, one paw in the air on the beat.
			_upright(img, p, 2, 7, "smile" if beat == 0 else "shut")
			_rect(img, 14, 15, 15, 15 + beat, Color("#8E2430"))
			_rect(img, 21, 15, 21, 23, STEEL[1])
			_rect(img, 19, 24, 23, 24, STEEL[2])
			_rect(img, 20, 13, 22, 14, Color("#4A4650"))
			_put(img, 20, 13, STEEL[0])
			_rect(img, 17, 17, 20, 18, fur)
			_rect(img, 20, 17, 20, 18, pad)
			if beat == 1:
				_rect(img, 9, 15, 10, 18, fur)
				_rect(img, 9, 14, 10, 15, pad)
			else:
				_rect(img, 9, 17, 10, 20, fur)
				_rect(img, 9, 20, 10, 20, pad)
		1, 2:  # Guitar and bass, across the tummy.
			var body: Array = [Color("#FF6A5C"), Color("#C2303E")] if part == 1 else [Color("#5CB8F5"), Color("#2C6DB0")]
			_upright(img, p, 2, 7 - beat, "shut" if beat == 1 else "smile")
			var y := 20 - beat
			var one := Image.create(32, 28, false, Image.FORMAT_RGBA8)
			var far := 25 if part == 1 else 27
			_line(one, Vector2(16, y - 1), Vector2(far, y - 7), WOOD[0], 2)
			_rect(one, far, y - 9, far + 1, y - 7, body[1])
			_ellipse(one, 12.0, float(y), 3.6, 3.2, body[0])
			_ellipse(one, 16.0, float(y) - 1.0, 2.6, 2.6, body[0])
			_rect(one, 10, y + 2, 14, y + 2, body[1])
			_rect(one, 13, y - 1, 15, y, Color("#FFF3D8"))
			_add(img, one, ink)
			_rect(img, 13, y - 3 + beat * 2, 14, y - 2 + beat * 2, pad)
			_rect(img, 20, y - 5, 21, y - 3, fur)
			_rect(img, 20, y - 6, 21, y - 6, pad)
		5:  # Saxophone, swung up on the beat.
			_upright(img, p, 1, 7, "shut", 0)
			var sax := _layer(img)
			var up := beat * 2
			var gold := [Color("#FFE27A"), Color("#F5B82E"), Color("#C8861C")]
			_rect(sax, 16, 15, 18, 15, gold[1])
			_line(sax, Vector2(18, 15), Vector2(20 + beat, 21 - up), gold[1], 2)
			_rect(sax, 20 + beat, 21 - up, 24 + beat, 22 - up, gold[2])
			_rect(sax, 24 + beat, 17 - up, 25 + beat, 21 - up, gold[1])
			_rect(sax, 23 + beat, 16 - up, 27 + beat, 17 - up, gold[0])
			_add(img, sax, ink)
			_rect(img, 15, 18, 18, 19, fur)
			_rect(img, 18, 18, 19, 19, pad)
		6:  # Double bass, taller than the cat.
			_upright(img, p, -2, 7, "shut" if beat == 0 else "open")
			var bass := _layer(img)
			_rect(bass, 19, 3, 20, 14, Color("#5A3420"))
			_rect(bass, 18, 2, 21, 3, Color("#8F5C36"))
			_ellipse(bass, 20.0, 14.0, 3.6, 3.0, Color("#D98A44"))
			_ellipse(bass, 20.0, 19.5, 5.0, 4.4, Color("#D98A44"))
			_rect(bass, 23, 17, 24, 22, Color("#AE6428"))
			_rect(bass, 19, 12, 20, 18, Color("#5A3420"))
			_put(bass, 17, 18, Color("#5A3420"))
			_put(bass, 22, 18, Color("#5A3420"))
			_rect(bass, 18, 21, 21, 21, Color("#5A3420"))
			_add(img, bass, ink)
			_line(img, Vector2(14, 16), Vector2(17, 13 + beat), fur, 2)
			_rect(img, 18, 12 + beat, 19, 13 + beat, pad)
			_rect(img, 13, 17 + beat, 17, 18 + beat, fur)
			_rect(img, 17, 17 + beat, 18, 18 + beat, pad)
