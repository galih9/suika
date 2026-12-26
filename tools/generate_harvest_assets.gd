extends "res://tools/generate_festival_assets.gd"

## Generates the art of the Cat Harvest Market, the second grand building (9x9 tiles).
## Run from the project folder:
##   godot --headless --path . --script res://tools/generate_harvest_assets.gd
## Output goes to res://assets/merge/. Files that already exist are left alone, so they can be
## touched up by hand; to draw some again: ... -- --only=harvest_4.png,harvest_4_front.png
## The drawing helpers (boxes, roofs, outlines, cats' heads) are the festival's.
##
## harvest_1.png        288x248: phase 1, the field is cleared; tents, timber and the log for the pole.
## harvest_2.png        288x248: phase 2, paving, foundations and the first shops in bare boards.
## harvest_3.png        288x248: phase 3, every shop has its walls and roof; the pole stands, still bare.
## harvest_4.png        288x248: the whole open market.
## harvest_4_pole.png   288x248: the leaf and flower pole, drawn between the dancers behind and
##                      in front of it.
## harvest_4_front.png  288x248: the stalls along the two front edges, drawn over the dancers.
##
## night/harvest_4*.png What shines on each of those at night: windows, counters, lanterns, little
##                      bulbs, and the light they throw on what is near them.
##
## All share one canvas; the footprint's front corner is on the bottom edge. The site runs
## from -36 to 36 along u and v (8 units to a tile).

const Decor := preload("res://tools/generate_land_decor.gd")

const MARKET_W := 288
const MARKET_H := 248
const PATH_HALF := 5.0
const RING := 17.0  # Radius of the dancing ground.

const BEAM := Color("#7A4A2C")
const BEAM_DARK := Color("#5C3520")
const PLASTER := [Color("#FFF1D6"), Color("#FBE3BC"), Color("#DDB98C")]
const LAWN := [Color("#B5BC5C"), Color("#A7AF50"), Color("#949C42")]
const LEAVES := [Color("#D9432A"), Color("#F0852A"), Color("#FFCB45"), Color("#A8322A")]

const RED := [Color("#FF8A4A"), Color("#EE5130"), Color("#CF3327"), Color("#A32025"), Color("#741523")]
const ORANGE := [Color("#FFD061"), Color("#FF9C35"), Color("#F0701F"), Color("#C64A1B"), Color("#7E2218")]
const GOLD := [Color("#FFF08A"), Color("#FFD545"), Color("#F0B02A"), Color("#C98420"), Color("#8A5418")]
const GREEN := [Color("#C9DE72"), Color("#94BC4A"), Color("#6A9A3A"), Color("#4A7A34"), Color("#2F552A")]


## Colours nothing else uses, so the night picture can tell them apart.
const PANE := [Color("#FFE18B"), Color("#F7C35F")]
const INSIDE := [Color("#6B3E2D"), Color("#5A3227")]
const SHELF := Color("#8A5535")

var _raw := false  # Still being built: bare boards, no awnings, signs or goods.
var _lamps: Array[Vector2] = []  # The lanterns on that picture.
var _bulbs: Array[Vector2] = []  # Little lights that only show at night, on the picture being drawn.
var _bulb_on: Array[Color] = []  # What each of them hangs on: something else there later covers it.


func _init() -> void:
	super()
	_c = Vector2(MARKET_W * 0.5, MARKET_H - MARKET_W * 0.25)
	_save(_make_market_1, "harvest_1.png")
	_save(_make_market_2, "harvest_2.png")
	_save(_make_market_3, "harvest_3.png")
	_save(_make_open, "harvest_4.png")
	_save(_make_pole, "harvest_4_pole.png")
	_save(_make_market_front, "harvest_4_front.png")
	_save(_night_of.bind(_make_open), "night/harvest_4.png")
	_save(_night_of.bind(_make_pole), "night/harvest_4_pole.png")
	_save(_night_of.bind(_make_market_front), "night/harvest_4_front.png")
	print("Harvest market art written to ", DIR)


static func _market_canvas() -> Image:
	return Image.create(MARKET_W, MARKET_H, false, Image.FORMAT_RGBA8)


# --- The three layers --------------------------------------------------------------------------

func _make_open() -> Image:
	var img := _make_market()
	for layer in [_make_pole(), _make_market_front()]:
		img.blend_rect(layer, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ZERO)
	return img


## The ground, the shops along the two back edges and the benches.
func _make_market() -> Image:
	var img := _market_canvas()
	_market_ground(img)
	_c.y -= 3.0  # Everything else stands on the paving.
	# Back corner: the pie bakery, the tallest of the shops.
	_corner_shop(img, -28.0, -28.0, 14.0, 25, [Color("#C9472F"), Color("#A83526")], _pie)
	# Along the upper left edge, open to the right.
	_edge_shop(img, true, -30.0, -13.5, [Color("#E8A02C"), Color("#C67F1E")], [Color("#FFFFFF"), Color("#F2B632")], 0, 1)
	_hay(img, -30.0, -5.8, 0.0)
	_leaf_arch(img, true, -33.5, 0.0)
	_edge_shop(img, true, -30.0, 13.5, [Color("#8A5A8E"), Color("#6C4272")], [Color("#FFF3D8"), Color("#C9472F")], 1, 3)
	# Along the upper right edge, open to the left.
	_edge_shop(img, false, -13.5, -30.0, [Color("#4F8A84"), Color("#3A6C6A")], [Color("#FFF3D8"), Color("#E87A9A")], 2, 4)
	_hay(img, -5.8, -30.0, 0.0)
	_leaf_arch(img, false, 0.0, -33.5)
	_edge_shop(img, false, 13.5, -30.0, [Color("#D9692C"), Color("#B34F20")], [Color("#FFFFFF"), Color("#4F8FC0")], 3, 0)
	# Side corners.
	_corner_shop(img, 28.0, -28.0, 13.0, 23, [Color("#6E9A3E"), Color("#54792F")], _giant_pumpkin)
	_corner_shop(img, -28.0, 28.0, 13.0, 23, [Color("#C9472F"), Color("#A83526")], _giant_apple)
	# Benches round the dancing ground, facing it.
	_bench(img, false, -13.5, -18.0)
	_bench(img, true, -18.0, 14.5)
	_bench(img, false, 14.5, -18.0)
	_pumpkin_pile(img, -19.0, -11.5)
	_lamp(img, 6.8, -19.0)
	_lamp(img, -19.0, 6.8)
	_log_bench(img, 13.0, 14.0)
	_c.y += 3.0
	return img


func _make_market_front() -> Image:
	var img := _market_canvas()
	_c.y -= 3.0
	_kiosk(img, 30.0, -13.5, 9.0, 12.0, [Color("#FFF3D8"), Color("#F2B632")], 4)
	_leaf_arch(img, true, 33.5, 0.0)
	_kiosk(img, 30.0, 13.5, 9.0, 12.0, [Color("#FFF3D8"), Color("#8C5A9E")], 5)
	_kiosk(img, -13.5, 30.0, 12.0, 9.0, [Color("#FFF3D8"), Color("#D9432A")], 6)
	_leaf_arch(img, false, 0.0, 33.5)
	_kiosk(img, 13.5, 30.0, 12.0, 9.0, [Color("#FFF3D8"), Color("#7FA63E")], 7)
	_wagon(img, 28.5, 29.0)
	_c.y += 3.0
	return img


# --- The building site -------------------------------------------------------------------------

## Paints every ground pixel paint(u, v) has a colour for.
func _paint_ground(img: Image, paint: Callable) -> void:
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var q := Vector2(float(x) + 0.5, float(y) + 0.5) - _c
			var col: Color = paint.call((q.x * 0.5 + q.y) * 0.5, (q.y - q.x * 0.5) * 0.5)
			if col.a > 0.0:
				img.set_pixel(x, y, col)


## Phase 1: a cleared field with a ragged edge. The ring and the paths are marked out with chalk.
func _make_market_1() -> Image:
	var img := _market_canvas()
	_paint_ground(img, func(u: float, v: float) -> Color:
		var far := maxf(absf(u), absf(v)) + maxf(absf(u) + absf(v) - 69.0, 0.0)
		var edge := 34.0 + 1.1 * sin(u * 0.9) + 0.9 * sin(v * 1.3 + 1.0)
		if far > edge:
			return CLEAR
		if far > edge - 1.4:
			return Color("#A97848")
		var r := Vector2(u, v).length()
		if r < 4.4:
			return Color("#6B4226") if r < 3.2 else Color("#8A5C37")
		if absf(r - RING) < 0.55 and fposmod(Vector2(u, v).angle() * 12.0, TAU) < 4.4:
			return Color("#FFF6E4")
		if r > RING and absf(minf(absf(u), absf(v)) - PATH_HALF) < 0.45 and fposmod(maxf(absf(u), absf(v)), 4.0) < 2.6:
			return Color("#FFF6E4")
		return Color("#BB8A56") if minf(absf(u), absf(v)) < 2.4 and fposmod(u * 0.7 + v * 0.7, 5.0) < 4.0 else _earth(u, v))
	# The back corner's plot is roped off, its footings poured.
	_rope(img, [[-32.0, -19.0], [-32.0, -32.0], [-19.0, -32.0]])
	for spot in [[-29.0, -29.0], [-22.0, -29.0], [-29.0, -22.0], [-22.0, -22.0]]:
		_obox(img, spot[0], spot[1], 0.0, 4.0, 4.0, 5, STONE, Color("#4E4A4C"))
	_rope(img, [[-32.0, -18.5], [-18.5, -18.5], [-18.5, -32.0]])
	_logs(img, 13.0, -28.0, 13.0)
	_planks(img, -28.0, 12.0, 7.0, 12.0, 4)
	_tent(img, 27.0, -25.0, 13.0, 14.0, 8.0, 17.0, true, [Color("#FFF3D8"), Color("#E8793A"), Color("#EBD9B8"), Color("#C95A24")], WOOD_LINE)
	_heap(img, -8.0, -6.0, 13.0, 12, [Color("#B98550"), Color("#97663A"), Color("#6F4827")], Color("#4E2F1A"))
	_bricks(img, 16.5, -15.5, 8.0, 6.0, 9)
	_mixer(img, 27.0, -8.5)
	_tent(img, -25.0, 26.0, 14.0, 12.0, 7.0, 16.0, false, [Color("#FFF3D8"), Color("#7FA63E"), Color("#E6E0C4"), Color("#5E822C")], WOOD_LINE)
	_barrel(img, -17.0, 13.5, [Color("#FFD27A"), Color("#E8A02C"), Color("#B87A1C")])
	_barrel(img, -14.5, 17.0, [Color("#FF9A8A"), Color("#E2584E"), Color("#B23A3E")])
	# The tree for the pole, stripped of its bark, on two trestles.
	for u in [-8.0, 8.0]:
		_obox(img, u, 11.0, 0.0, 2.0, 6.0, 5, WOOD)
	_roll(img, false, -14.0, 14.0, 11.0, 5.0, 1.7, [Color("#FFE9C2"), Color("#EFC78C"), Color("#C2935A")], [Color("#D9A066"), Color("#F2CD97")], WOOD_LINE)
	_wheelbarrow(img, 17.0, 1.5)
	_obox(img, 28.5, 10.0, 0.0, 9.0, 9.0, 2, WOOD)
	for i in range(3):
		_obox(img, 28.5, 10.0, 2.0 + float(i) * 3.0, 8.0, 8.0, 2, STONE, Color("#6B6464"))
	_plan_table(img, 13.5, 22.0)
	_crate(img, -8.0, 26.0, 0.0, 6.0)
	_crate(img, -9.0, 32.0, 0.0, 5.0)
	_hay(img, -15.0, 30.5, 0.0)
	_hay(img, 25.0, 24.0, 0.0)
	_hay(img, 25.0, 24.0, 6.0)
	_paw_sign(img, 5.0, 31.5)
	_cone(img, 31.0, 27.0)
	_barrier(img, true, 32.5, -1.0, 9.0)
	return img


## A shop's walls in bare boards, closed, with a sheet over the top until the roof comes.
func _shell(img: Image, u: float, v: float, ex: float, ey: float, wall: int, sheet: Array) -> void:
	_obox(img, u, v, 0.0, ex, ey, wall, PLY, WOOD_LINE, Callable(), func(right: bool, along: float, k: int) -> Color:
		return _boards(right, along, k, ey if right else ex, wall))
	_obox(img, u, v, wall - 3.0, ex + 1.2, ey + 1.2, 5, sheet, Color("#1D4566"), func(uu: float, vv: float) -> Color:
		return Color(sheet[0]).lightened(0.25) if fposmod(uu + vv, 5.0) < 0.8 else sheet[0])


## A finished foundation: a low wall of stones with a floor of planks.
func _footing(img: Image, u: float, v: float, ex: float, ey: float, h: int) -> void:
	_obox(img, u, v, 0.0, ex, ey, h, STONE, Color("#4E4A4C"), func(uu: float, vv: float) -> Color:
			if absf(uu - u) > ex * 0.5 - 1.0 or absf(vv - v) > ey * 0.5 - 1.0:
				return STONE[0]
			return PLY[2] if fposmod(vv - v, 2.0) < 0.5 else PLY[0],
		func(right: bool, along: float, k: int) -> Color:
			var gap := k % 3 == 2 or fposmod(along + float((k / 3) % 2) * 1.5, 3.0) < 0.45
			var col: Color = STONE[2] if right else STONE[1]
			return col.darkened(0.15) if gap else col)


## Phase 2: the ground is level and half paved, the first shops stand in bare boards.
func _make_market_2() -> Image:
	var img := _market_canvas()
	_obox(img, 0.0, 0.0, 0.0, 71.0, 71.0, 3, [Color("#C99A66"), Color("#C08A58"), Color("#96643E")], Color("#5C3A2A"), func(u: float, v: float) -> Color:
		var r := Vector2(u, v).length()
		if r < RING:
			if r > RING - 4.2 and Vector2(u, v).angle() < 0.5:  # The coloured band is three quarters round.
				return _ground_at(u, v)
			return Color("#A89F96") if fposmod(u, 4.0) < 0.5 or fposmod(v, 4.0) < 0.5 else STONE[0]
		if minf(absf(u), absf(v)) < PATH_HALF:
			return _ground_at(u, v) if u < -PATH_HALF or v < -PATH_HALF else Color("#DEC08F")
		return _earth(u, v))
	_c.y -= 3.0
	var blue := [Color("#7FC4F0"), Color("#4C97CC"), Color("#2F6D9E")]
	var green := [Color("#A9CF6A"), Color("#7FA63E"), Color("#5E822C")]
	_shell(img, -28.0, -28.0, 14.0, 14.0, 25, blue)
	_scaffold(img, -30.0, -14.5)
	_shell(img, -13.5, -30.0, 12.0, 9.0, 26, green)
	_footing(img, 13.5, -30.0, 12.0, 9.0, 6)
	_planks(img, 14.0, -30.0, 7.0, 4.0, 3)
	_footing(img, -30.0, 13.5, 9.0, 12.0, 6)
	_crate(img, -30.0, 11.5, 6.0, 5.0)
	_shell(img, 28.0, -28.0, 13.0, 13.0, 23, blue)
	_footing(img, -28.0, 28.0, 13.0, 13.0, 6)
	_bricks(img, -29.0, 26.0, 7.0, 5.0, 8)
	# The stone bed is ready; the pole lies next to it, painted and waiting.
	var bed := _layer(img)
	_lathe(bed, 0.0, 0.0, 0.0, 5, func(_k: int) -> float: return 12.0, STONE, Color("#8A5C37"))
	_add(img, bed, Color("#4E3A34"))
	for u in [-8.0, 8.0]:
		_obox(img, u, 9.5, 0.0, 2.0, 5.0, 5, WOOD)
	_roll(img, false, -15.0, 15.0, 9.5, 5.0, 1.3, [Color("#FFF1D6"), Color("#F6D9A8"), Color("#D9A066")], [Color("#D9A066"), Color("#F2CD97")], WOOD_LINE)
	_mixer(img, -17.0, -14.0)
	_heap(img, -15.0, -20.0, 10.0, 9, [Color("#F6DFA0"), Color("#E6C27A"), Color("#C4995A")], Color("#7A5630"))
	_logs(img, 16.0, -17.0, 9.0)
	_wheelbarrow(img, -20.0, 1.0)
	_pipes(img, 20.0, -9.0, 7.0)
	# The kiosks' floors along the front, with what they'll be built from.
	_footing(img, 30.0, -13.5, 9.0, 12.0, 5)
	_reel(img, 17.0, 17.0, Color("#E8793A"))
	_footing(img, 30.0, 13.5, 9.0, 12.0, 5)
	_crate(img, 30.0, 11.0, 5.0, 6.0)
	_footing(img, -13.5, 30.0, 12.0, 9.0, 5)
	_planks(img, -13.5, 30.0, 9.0, 5.0, 3)
	_footing(img, 13.5, 30.0, 12.0, 9.0, 5)
	_obox(img, 28.5, 29.0, 0.0, 8.0, 8.0, 2, WOOD)
	for i in range(3):
		_obox(img, 28.5, 29.0, 2.0 + float(i) * 3.0, 7.0, 7.0, 2, [Color("#FFE4B0"), Color("#E8793A"), Color("#B9582A")], Color("#5C3A2A"))
	_cone(img, -3.0, 33.5)
	_cone(img, 33.5, -3.0)
	_c.y += 3.0
	return img


## Phase 3: walls and roofs are done, still without paint. The pole and the arches stand bare, and
## the signs for the roofs wait beside their shops.
func _make_market_3() -> Image:
	_raw = true
	var img := _make_market()
	var pole := _make_pole()
	img.blend_rect(pole, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ZERO)
	_c.y -= 3.0
	# A ladder against the pole.
	var ladder := _layer(img)
	for side in [0, 7]:
		_line(ladder, _p(6.0, 2.0) + Vector2(side, 0), _p(1.0, 0.0, 70.0) + Vector2(side - 1, 0), PLY[1] if side == 0 else WOOD[1], 1)
	for i in range(12):
		var at := _p(6.0, 2.0).lerp(_p(1.0, 0.0, 70.0) - Vector2(1, 0), (float(i) + 0.7) / 12.4)
		_line(ladder, at, at + Vector2(7, 0), PLY[0], 1)
	_add(img, ladder, WOOD_LINE)
	# Baskets of leaves and flowers, ready to go up.
	for spot in [[-11.0, 1.0, 3], [-5.0, 10.0, 0], [4.0, 11.5, 1]]:
		_obox(img, spot[0], spot[1], 0.0, 3.6, 3.6, 5, WOOD)
		var one := _layer(img)
		var at := _p(spot[0], spot[1], 6.0)
		for i in range(3):
			_bouquet(one, at + Vector2(i * 3 - 3, -(i % 2) * 2), 2.8, spot[2] if i != 1 else 2)
		_add(img, one, Decor.FALL_LINE)
	_giant_pumpkin(img, _p(18.5, -13.0, 5.0))
	_giant_apple(img, _p(-15.0, 21.0, 8.0))
	_c.y += 3.0
	img.blend_rect(_make_market_front(), Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ZERO)
	_raw = false
	return img


# --- Night -------------------------------------------------------------------------------------

## Where light comes from, in iso units with its height, and how far it reaches in px.
const LIGHTS := [
	[0.0, 0.0, 20.0, 62.0], [-19.0, 6.8, 27.0, 34.0], [6.8, -19.0, 27.0, 34.0],
	[-25.0, -13.5, 12.0, 30.0], [-25.0, 13.5, 12.0, 30.0], [-13.5, -25.0, 12.0, 30.0], [13.5, -25.0, 12.0, 30.0],
	[-20.5, -20.5, 12.0, 26.0], [-26.0, 35.0, 12.0, 24.0], [35.0, -26.0, 12.0, 24.0],
	[-33.5, 0.0, 22.0, 24.0], [0.0, -33.5, 22.0, 24.0], [33.5, 0.0, 22.0, 26.0], [0.0, 33.5, 22.0, 26.0],
	[30.0, -7.5, 11.0, 24.0], [-7.5, 30.0, 11.0, 24.0], [35.0, 13.5, 11.0, 26.0], [13.5, 35.0, 11.0, 26.0],
	[35.0, -13.5, 11.0, 24.0], [-13.5, 35.0, 11.0, 24.0], [30.0, 30.0, 14.0, 22.0],
]


## What shines on a picture of the open market, and what its lights fall on. Alpha is how lit it is.
func _night_of(draw: Callable, lights: Array = LIGHTS) -> Image:
	_bulbs.clear()
	_bulb_on.clear()
	_lamps.clear()
	var art: Image = draw.call()
	var out := _layer(art)
	var spots := lights.map(func(l: Array) -> Array: return [_p(l[0], l[1], float(l[2]) + 3.0), l[3]])
	for y in range(art.get_height()):
		for x in range(art.get_width()):
			var c := art.get_pixel(x, y)
			if c.a < 0.5:
				continue
			if _is_any(c, PANE):
				out.set_pixel(x, y, Color("#FFF0A8") if c.is_equal_approx(PANE[0]) else Color("#FFD060"))
				continue
			if _is_any(c, INSIDE) or c.is_equal_approx(SHELF):
				out.set_pixel(x, y, Color("#E89038") if c.is_equal_approx(INSIDE[1]) else (Color("#A8602E") if c.is_equal_approx(SHELF) else Color("#F7B04A")))
				continue
			var light := 0.0
			for s in spots:
				var d := Vector2(float(x) + 0.5 - (s[0] as Vector2).x, (float(y) + 0.5 - (s[0] as Vector2).y) * 1.3).length() / float(s[1])
				light = maxf(light, 1.0 - d)
			# Rings of light with a dithered edge, like the pools on the ground.
			var step := light * 5.0 + (0.25 if (x + y) % 2 == 0 else -0.25)
			var alpha := clampf(roundf(step) / 5.0, 0.0, 0.8)
			if alpha > 0.0:
				var warm := Color(minf(c.r * 1.12 + 0.03, 1.0), minf(c.g * 1.02, 1.0), c.b * 0.82)
				out.set_pixel(x, y, Color(warm, alpha))
	for l in _lamps:
		for y in range(-4, 4):
			for x in range(-4, 4):
				var r := Vector2(float(x) + 0.5, float(y) + 0.5).length()
				if r < 4.0:
					_put(out, int(l.x) + x, int(l.y) + y, Color("#FFF8D0") if r < 2.4 else Color("#FFC95C"))
	for i in range(_bulbs.size()):
		var at := _bulbs[i].floor()
		if _bulb_on[i].a < 0.5 or not art.get_pixelv(Vector2i(at)).is_equal_approx(_bulb_on[i]):
			continue
		var col: Color = [Color("#FFD867"), Color("#FFB45C"), Color("#FFF2B0")][i % 3]
		_rect(out, int(at.x), int(at.y), int(at.x) + 1, int(at.y) + 1, col)
		_put(out, int(at.x), int(at.y), Color("#FFFFF0"))
	return out


func _hang(img: Image, at: Vector2) -> void:
	_bulbs.append(at)
	_bulb_on.append(img.get_pixelv(Vector2i(at.floor())))


static func _is_any(c: Color, of: Array) -> bool:
	return of.any(func(o: Color) -> bool: return c.is_equal_approx(o))


# --- Ground ------------------------------------------------------------------------------------

func _market_ground(img: Image) -> void:
	_obox(img, 0.0, 0.0, 0.0, 71.0, 71.0, 3, [LAWN[0], Color("#C08A58"), Color("#96643E")], Color("#5C3A2A"), _ground_at if not _raw else _bare_ground_at)
	if _raw:
		return
	# Fallen leaves on the lawns, fewer on the paving.
	for i in range(170):
		var u := float(absi(hash(i * 31 + 7)) % 680) / 10.0 - 34.0
		var v := float(absi(hash(i * 57 + 3)) % 680) / 10.0 - 34.0
		var paved := minf(absf(u), absf(v)) < PATH_HALF + 1.0 or Vector2(u, v).length() < RING + 1.0
		if paved and i % 6 != 0:
			continue
		var at := _p(u, v, 3.0).floor()
		var col: Color = LEAVES[i % 4]
		_put(img, int(at.x), int(at.y), col)
		_put(img, int(at.x) + 1, int(at.y), col.lightened(0.15))
		if i % 2 == 0:
			_put(img, int(at.x) + 1, int(at.y) - 1, col)


static func _ground_at(u: float, v: float) -> Color:
	var r := Vector2(u, v).length()
	if r < RING:
		return _ring_at(u, v, r)
	var near := minf(absf(u), absf(v))
	if near < PATH_HALF:
		if near > PATH_HALF - 0.9:
			return Color("#B9835A")
		# Cobbles in staggered rows along the path.
		var across := u if absf(u) < absf(v) else v
		var along := v if absf(u) < absf(v) else u
		var row := floori(along / 2.5)
		if fposmod(along, 2.5) < 0.5 or fposmod(across + (1.4 if row % 2 != 0 else 0.0), 2.8) < 0.45:
			return Color("#D9BC94")
		return Color("#F7E6C8") if posmod(hash(Vector2i(row, floori(across / 2.8))), 3) > 0 else Color("#EDD5AE")
	if maxf(absf(u), absf(v)) > 34.3:
		return Color("#E8C48E")
	# Lawn, mown in tiles like the island's own land.
	var k := posmod(floori((u + 36.0) / 8.0) + floori((v + 36.0) / 8.0), 2)
	var h := posmod(hash(Vector2i(floori(u * 1.5), floori(v * 1.5))), 23)
	return LAWN[2] if h == 0 else (Color("#C9CF74") if h == 1 else LAWN[k])


## The round dancing ground: rings of stones round a star of leaves in red and gold.
static func _ring_at(u: float, v: float, r: float) -> Color:
	if r > RING - 1.0:
		return Color("#A86A44")
	var turn := fposmod(Vector2(u, v).angle() / TAU, 1.0)
	if r > RING - 3.4:
		var n := turn * 32.0
		if fposmod(n, 1.0) < 0.12:
			return Color("#B9835A")
		return Color("#E8793A") if int(n) % 2 == 0 else Color("#FFD27A")
	if r > RING - 4.2:
		return Color("#B9835A")
	# Eight long leaves pointing out.
	var petal := absf(fposmod(turn * 8.0, 1.0) - 0.5) * 2.0
	var width := sin(clampf((r - 3.0) / 9.4, 0.0, 1.0) * PI) * 0.62
	if petal < width:
		if petal < 0.09:
			return Color("#B5402A") if int(turn * 8.0) % 2 == 0 else Color("#D98A24")
		return Color("#DD6238") if int(turn * 8.0) % 2 == 0 else Color("#F5B548")
	var stone := floori(r / 2.2)
	if fposmod(r, 2.2) < 0.4 or fposmod(turn * (8.0 + float(stone) * 5.0) + float(stone) * 0.4, 1.0) < 0.07:
		return Color("#E2C69C")
	return Color("#FBEBCF")


## Phase 3: the paths are done, the lawns are still earth and the ring has no leaves yet.
static func _bare_ground_at(u: float, v: float) -> Color:
	var r := Vector2(u, v).length()
	if r < RING - 4.2:
		var slab := fposmod(u, 4.0) < 0.5 or fposmod(v, 4.0) < 0.5
		return Color("#D9C6A8") if slab else Color("#F3E3CB")
	if r < RING or minf(absf(u), absf(v)) < PATH_HALF or maxf(absf(u), absf(v)) > 34.3:
		return _ground_at(u, v)
	return _earth(u, v)


static func _earth(u: float, v: float) -> Color:
	var h := posmod(hash(Vector2i(floori(u * 1.5), floori(v * 1.5))), 41)
	return Color("#B5834F") if h == 0 else (Color("#DDB381") if h == 1 else Color("#C99A66"))


# --- Shops -------------------------------------------------------------------------------------

## The goods on the counters: three colours to a shop.
const WARES := [
	[Color("#F5B82E"), Color("#FFD96A"), Color("#D98A1E")],  # Honey.
	[Color("#E0503A"), Color("#F6E8D2"), Color("#B98A5E")],  # Mushrooms.
	[Color("#E87A9A"), Color("#6FB3D8"), Color("#F5C04A")],  # Yarn.
	[Color("#8FB6CE"), Color("#C9DCE6"), Color("#F09A62")],  # Fish.
	[Color("#FFC93A"), Color("#F07A3A"), Color("#FFF3D8")],  # Flowers.
	[Color("#8A4FA6"), Color("#6C3A8A"), Color("#A6C850")],  # Grapes.
	[Color("#E23F35"), Color("#F2B632"), Color("#8DBB45")],  # Apples.
	[Color("#FFD545"), Color("#FFE98A"), Color("#8DBB45")],  # Corn.
]


## A timbered wall with a window in the middle. along runs 0 to long.
static func _timber(right: bool, along: float, k: int, long: float, wall: int, window := true) -> Color:
	var plaster: Color = PLASTER[2] if right else PLASTER[1]
	var beam := BEAM_DARK if right else BEAM
	if k < 4:
		return Color("#9C8C80") if right else Color("#BBAA9A")
	if along < 1.0 or along > long - 1.0 or k == 4 or k >= wall - 2:
		return beam
	if window and absf(along - long * 0.5) < 2.3 and k > 8 and k < 18:
		if absf(along - long * 0.5) > 1.6 or k == 9 or k == 17 or k == 13 or absf(along - long * 0.5) < 0.3:
			return beam
		return PANE[0] if k > 13 else PANE[1]
	return plaster


## A wall of bare boards between posts, with a brace across it.
static func _boards(right: bool, along: float, k: int, long: float, wall: int) -> Color:
	var pal: Array = [PLY[1], WOOD[1], WOOD[2]] if not right else [PLY[2], WOOD[2], BEAM_DARK]
	if along < 1.0 or along > long - 1.0 or k < 2 or k >= wall - 2:
		return pal[1]
	if absf(along / long - float(k) / float(wall)) < 0.07:
		return pal[1]
	return pal[0].darkened(0.12) if k % 4 == 0 else pal[0]


## The open side of a shop: boards, a counter with goods on it, and the lit inside behind them.
## Without wares it's still boarded up.
static func _counter(right: bool, along: float, k: int, long: float, wall: int, wares: int) -> Color:
	if wares < 0:
		return _boards(right, along, k, long, wall)
	if along < 1.0 or along > long - 1.0 or k >= wall - 4:
		return BEAM_DARK if right else BEAM
	if k < 7:
		var board: Color = WOOD[2] if right else WOOD[1]
		return board.darkened(0.16) if fposmod(along, 2.0) < 0.5 else board
	if k < 9:
		return Color("#E8C894") if right else Color("#FFE9C2")
	var q := fposmod(along - 1.0, 1.5)
	if k < 12 and q > 0.3 and (along < long * 0.36 or along > long * 0.68):
		var col: Color = WARES[wares][int((along - 1.0) / 1.5) % 3]
		return col.lightened(0.25) if k == 11 else col
	# Shelves with more goods at the back.
	if k == 15:
		return SHELF
	if k > 15 and k < 18 and q > 0.5:
		return Color(WARES[wares][int((along + 1.0) / 1.5) % 3]).darkened(0.25)
	return INSIDE[0] if k > 12 else INSIDE[1]


## A shop at a back edge with a pitched roof along the edge. to_right: its counter is on the right
## face (the shop stands on the upper left edge), otherwise on the left face.
func _edge_shop(img: Image, to_right: bool, u: float, v: float, roof: Array, stripe: Array, wares: int, keeper: int) -> void:
	var ex := 9.0 if to_right else 12.0
	var ey := 12.0 if to_right else 9.0
	var wall := 26
	_obox(img, u, v, 0.0, ex, ey, wall, [PLASTER[0], PLASTER[1], PLASTER[2]], WOOD_LINE, Callable(), func(right: bool, along: float, k: int) -> Color:
		if right == to_right or _raw:
			return _counter(right, along, k, 12.0 if right == to_right else 9.0, wall, wares if not _raw else -1)
		return _timber(right, along, k, 9.0, wall))
	if _raw:
		_pitched_roof(img, to_right, u, v, wall, ex, ey, 13.0, [PLY[0], PLY[2]])
		return
	# The keeper looks out over the counter.
	var at := _p(u + ex * 0.5, v) if to_right else _p(u, v + ey * 0.5)
	_keeper(img, at + Vector2(-3, -18), keeper, to_right)
	_pitched_roof(img, to_right, u, v, wall, ex, ey, 13.0, roof)
	_awning(img, to_right, u, v, ex, ey, 24.0, stripe)
	var top := _p(u, v, wall + 12)
	match wares:
		0: _beehive(img, top)
		1: _mushroom(img, top)
		2: _yarn_ball(img, top)
		3: _fish(img, top)


func _keeper(img: Image, at: Vector2, cat: int, flip: bool) -> void:
	var p := _cat_palette(CATS[cat])
	var one := Image.create(8, 10, false, Image.FORMAT_RGBA8)
	_cat_head(one, p, 1, 1, "open")
	for x in range(8):  # The counter hides the collar's bell.
		for y in range(8, 10):
			one.set_pixel(x, y, CLEAR)
	if not flip:
		one.flip_x()
	var big := _layer(img)
	big.blit_rect(one, Rect2i(0, 0, 8, 10), Vector2i(at.floor()) + Vector2i(-1, 0))
	img.blend_rect(big, Rect2i(Vector2i.ZERO, big.get_size()), Vector2i.ZERO)


## Shingles in staggered rows.
static func _shingle(s: float, t: float, long: float, tall: float, pal: Array) -> Color:
	var row := floori(t * tall / 3.0)
	if fposmod(t * tall, 3.0) < 1.0:
		return pal[1]
	if fposmod(s * long + float(row % 2) * 1.5, 3.0) < 0.5:
		return Color(pal[1]).lerp(pal[0], 0.4)
	return Color(pal[0]).lightened(0.12) if posmod(floori(s * long / 3.0 + float(row % 2) * 0.5) + row * 2, 5) == 0 else pal[0]


## A pitched roof whose ridge runs along v (along_v) or u: the near slope and the gable end.
func _pitched_roof(img: Image, along_v: bool, u: float, v: float, z: float, ex: float, ey: float, rise: float, pal: Array) -> void:
	var one := _layer(img)
	var hx := ex * 0.5
	var hy := ey * 0.5
	var gable_from := _p(u - hx, v + hy, z) if along_v else _p(u + hx, v + hy, z)
	var gable_way := _p(hx, 0) - _p(-hx, 0) if along_v else _p(0, -hy) - _p(0, hy)
	_panel(one, gable_from, gable_way, Vector2(0.0, -rise), func(s: float, t: float) -> Color:
		if t > 1.0 - absf(s - 0.5) * 2.0:
			return CLEAR
		if absf(s - 0.5) < 0.07 or t < 0.1:
			return BEAM if along_v else BEAM_DARK
		return PLASTER[1] if along_v else PLASTER[2])
	var over := 1.0
	var ridge := _p(u, v + hy + over, z + rise) if along_v else _p(u - hx - over, v, z + rise)
	var eave := _p(u + hx + over, v + hy + over, z - 2.0) if along_v else _p(u - hx - over, v + hy + over, z - 2.0)
	var way := _p(0, -hy - over) - _p(0, hy + over) if along_v else _p(hx + over, 0) - _p(-hx - over, 0)
	var use := pal if not along_v else [Color(pal[0]).darkened(0.08), Color(pal[1]).darkened(0.08)]
	_panel(one, eave, way, ridge - eave, func(s: float, t: float) -> Color:
		return Color(use[0]).lightened(0.3) if t > 0.92 else _shingle(s, t, 13.0, 17.0, use))
	# The board that closes the far slope, on the gable side.
	var tip := ridge if along_v else ridge + way
	var foot := _p(u - hx - over, v + hy + over, z - 2.0) if along_v else _p(u + hx + over, v - hy - over, z - 2.0)
	_line(one, tip, foot, pal[1], 2)
	_add(img, one, WOOD_LINE)


## A striped awning over a counter, with a scalloped edge.
func _awning(img: Image, to_right: bool, u: float, v: float, ex: float, ey: float, z: float, stripe: Array) -> void:
	var one := _layer(img)
	var a := _p(u + ex * 0.5, v + ey * 0.5, z) if to_right else _p(u - ex * 0.5, v + ey * 0.5, z)
	var way := _p(0, -ey) - _p(0, 0) if to_right else _p(ex, 0) - _p(0, 0)
	var out := (_p(2.2, 0) if to_right else _p(0, 2.2)) - _p(0, 0) + Vector2(0, 2.0)
	_panel(one, a, way, out, func(s: float, _t: float) -> Color:
		var col: Color = stripe[int(s * 7.99) % 2]
		return col.darkened(0.1) if to_right else col)
	for i in range(int(absf(way.x))):
		var s := (float(i) + 0.5) / absf(way.x)
		var q := a + out + way * s
		var col: Color = stripe[int(s * 7.99) % 2]
		_put(one, floori(q.x), floori(q.y), col.darkened(0.2))
		if fposmod(s * 8.0, 1.0) > 0.2 and fposmod(s * 8.0, 1.0) < 0.8:
			_put(one, floori(q.x), floori(q.y) + 1, col.darkened(0.2))
	_add(img, one, LINE)


## A square shop on a corner of the site: a door and a window, a pointed roof and a giant sample of
## what it sells on top.
func _corner_shop(img: Image, u: float, v: float, size: float, wall: int, roof: Array, sign: Callable) -> void:
	_obox(img, u, v, 0.0, size, size, wall, PLASTER, WOOD_LINE, Callable(), func(right: bool, along: float, k: int) -> Color:
		if _raw:
			return _boards(right, along, k, size, wall)
		var door := along - size * (0.3 if right else 0.7)
		if absf(door) < 2.1 and k < 16:
			if absf(door) > 1.5 or k == 15:
				return BEAM_DARK
			if k > 9 and k < 14 and absf(door) < 1.0:
				return PANE[0]
			return Color("#A8452E") if right else Color("#C95A3A")
		return _timber(right, along + size * (-0.22 if right else 0.22), k, size, wall) if k > 8 and k < 18 and along > 1.0 and along < size - 1.0 else _timber(right, along, k, size, wall, false))
	# Flower boxes under the windows.
	for right in [false, true] if not _raw else []:
		var at := _p(u + size * 0.5, v - size * 0.22, 8.0) if right else _p(u - size * 0.22, v + size * 0.5, 8.0)
		for i in range(-5, 5):
			var y := floori(at.y + (-0.5 if right else 0.5) * (float(i) + 0.5))
			var x := floori(at.x) + i
			_put(img, x, y - 1, LEAVES[posmod(i, 3)])
			_put(img, x, y, Color("#5E8A38"))
			_put(img, x, y + 1, WOOD[2])
	var one := _layer(img)
	if _raw:
		roof = [PLY[0], PLY[2]]
	_hip(one, u, v, wall - 2.0, size + 2.6, size + 2.6, 15.0, func(right: bool, along: float, up: float) -> Color:
		var pal := roof if not right else [Color(roof[0]).darkened(0.16), Color(roof[1]).darkened(0.16)]
		return Color(pal[0]).lightened(0.25) if (not right and along > 0.96) else _shingle(along * (1.0 - up), up, 17.0, 20.0, pal))
	_add(img, one, WOOD_LINE)
	if not _raw:
		sign.call(img, _p(u, v, wall + 10))


## Like _hip, for a base that is longer one way: the front ridge then leans on screen.
func _hip_over(img: Image, u: float, v: float, z: float, ex: float, ey: float, h: float, paint: Callable) -> void:
	var tip := _p(u, v, z + h)
	var front := _p(u + ex * 0.5, v + ey * 0.5, z)
	var left := _p(u - ex * 0.5, v + ey * 0.5, z)
	var right := _p(u + ex * 0.5, v - ey * 0.5, z)
	for y in range(floori(tip.y), ceili(front.y) + 1):
		for x in range(floori(left.x), ceili(right.x)):
			var q := Vector2(float(x) + 0.5, float(y) + 0.5)
			var on_right := (front - tip).cross(q - tip) < 0.0
			var a := front if on_right else left
			var ab := (right if on_right else front) - a
			var at := tip - a
			var det := ab.cross(at)
			var s := (q - a).cross(at) / det
			var t := ab.cross(q - a) / det
			if s >= -0.02 and t >= 0.0 and s + t <= 1.02:
				_put(img, x, y, paint.call(on_right, clampf(s / maxf(1.0 - t, 0.001), 0.0, 1.0), t))


## A low kiosk for the front edges, with goods on both sides in sight, under a striped roof.
func _kiosk(img: Image, u: float, v: float, ex: float, ey: float, stripe: Array, wares: int) -> void:
	_obox(img, u, v, 0.0, ex, ey, 20, PLASTER, WOOD_LINE, Callable(), func(right: bool, along: float, k: int) -> Color:
		return _counter(right, along, k, ey if right else ex, 24, wares if not _raw else -1))
	if _raw:
		stripe = [Color("#F6E8D2"), Color("#EBD9B8")]
	var one := _layer(img)
	_hip_over(one, u, v, 18.0, ex + 2.6, ey + 2.6, 10.0, func(right: bool, along: float, up: float) -> Color:
		var n := 8.0 if (ey if right else ex) > 10.0 else 6.0
		var col: Color = stripe[int(along * (n - 0.01)) % 2]
		col = col.darkened(0.14) if right else col
		return col.darkened(0.12) if up < 0.14 else col)
	_add(img, one, LINE)
	if _raw:
		return
	var top := _p(u, v, 29.0)
	match wares:
		4: _sunflower(img, top)
		5: _grapes(img, top)
		6: _apple(img, top, 4.4)
		7: _corn(img, top)


# --- What stands on the roofs ------------------------------------------------------------------

func _pie(img: Image, at: Vector2) -> void:
	var one := _layer(img)
	# The dish, then the crust with its lattice.
	for k in range(6):
		var r := 13.0 + float(k) * 0.5
		_ellipse(one, at.x, at.y + 2.0 - float(k), r, r * 0.5, Color("#D9E2EA") if k > 3 else Color("#A9B8C6"))
	for y in range(-10, 9):
		for x in range(-17, 18):
			var q := Vector2((float(x) + 0.5) / 15.5, (float(y) + 0.5) / 7.75)
			if q.length() > 1.0:
				continue
			var u := (float(x) * 0.5 + float(y)) * 0.5
			var v := (float(y) - float(x) * 0.5) * 0.5
			var col := Color("#C2402E")
			if q.length() > 0.8:
				col = Color("#E8A857") if posmod(floori(q.angle() / TAU * 24.0), 2) == 0 else Color("#F6C67C")
			elif fposmod(u, 3.0) < 1.2 or fposmod(v, 3.0) < 1.2:
				col = Color("#F2BC70")
			_put(one, floori(at.x) + x, floori(at.y) - 5 + y, col)
	_add(img, one, WOOD_LINE)


func _giant_pumpkin(img: Image, at: Vector2) -> void:
	Decor._pumpkin(img, at.x, at.y + 5.0, 14.0, 9.5, [Color("#FFC05A"), Color("#F2842A"), Color("#C95A18")])


func _giant_apple(img: Image, at: Vector2) -> void:
	_apple(img, at + Vector2(0, -3), 9.0)


func _apple(img: Image, at: Vector2, r: float) -> void:
	var one := _layer(img)
	var pal := [Color("#FF8A6A"), Color("#E23F35"), Color("#AE2430")]
	_ball(one, at.x - r * 0.35, at.y, r * 0.8, r * 0.95, [pal[0], pal[1], pal[1]])
	_ball(one, at.x + r * 0.35, at.y, r * 0.8, r * 0.95, [pal[1], pal[1], pal[2]])
	var x := floori(at.x)
	var y := floori(at.y - r)
	_rect(one, x, y - 2, x, y + 1, BEAM_DARK)
	_line(one, Vector2(x + 1, y - 1), Vector2(x + 1 + r * 0.6, y - 3), Color("#7FB040"), 2)
	_rect(one, x - int(r * 0.55), y + int(r * 0.6), x - int(r * 0.55) + 1, y + int(r * 0.6) + 1, Color("#FFD9C8"))
	_add(img, one, Color("#5A1822"))


## A straw beehive for the honey shop: coils that get narrower, with a little door.
func _beehive(img: Image, at: Vector2) -> void:
	var one := _layer(img)
	for k in range(16):
		var coil := k / 3
		var r: float = [7.6, 8.0, 7.6, 6.4, 4.4, 2.0][coil]
		if k % 3 == 2:
			r -= 0.7
		for x in range(floori(at.x - r), ceili(at.x + r)):
			for y in range(floori(at.y - r * 0.5), ceili(at.y + r * 0.5)):
				var q := Vector2((float(x) + 0.5 - at.x) / r, (float(y) + 0.5 - at.y) / (r * 0.5))
				if q.length() > 1.0:
					continue
				var col := Color("#FFDE7A") if q.x < -0.4 else (Color("#D0902C") if q.x > 0.5 else Color("#F2B940"))
				_put(one, x, y + 2 - k, col.darkened(0.22) if k % 3 == 0 else col)
	# The door is on the right, the side the shop faces.
	var x0 := floori(at.x) + 1
	var y0 := floori(at.y) + 1
	_rect(one, x0, y0 - 2, x0 + 3, y0 + 1, BEAM_DARK)
	_rect(one, x0 + 1, y0 - 3, x0 + 2, y0 - 3, BEAM_DARK)
	_add(img, one, WOOD_LINE)
	# Two bees.
	for spot in [Vector2(11, -9), Vector2(-12, -13)]:
		var b: Vector2 = (at + spot).floor()
		_stamp(img, [".WW.", "KYKY", ".YK."], int(b.x), int(b.y), {"W": Color("#FFFFFF"), "K": LINE, "Y": Color("#FFD23E")})


func _mushroom(img: Image, at: Vector2) -> void:
	var one := _layer(img)
	var x := floori(at.x)
	var y := floori(at.y)
	_rect(one, x - 3, y - 6, x + 2, y + 1, Color("#FFF3DC"))
	_rect(one, x + 1, y - 6, x + 2, y + 1, Color("#D9C2A0"))
	for yy in range(-15, -5):
		for xx in range(-9, 9):
			var q := Vector2((float(xx) + 0.5) / 8.6, (float(yy) + 0.5 + 5.0) / (9.0 if yy < -5 else 3.0))
			if q.length() <= 1.0:
				var shade := q.dot(Vector2(0.7, 0.6))
				_put(one, x + xx, y + yy, Color("#F4694E") if shade < -0.55 else (Color("#B52C2C") if shade > 0.25 else Color("#DB4234")))
	for spot in [[-5, -9, 2], [0, -13, 2], [3, -9, 1], [-1, -8, 1]]:
		_rect(one, x + spot[0], y + spot[1], x + spot[0] + spot[2], y + spot[1] + 1, Color("#FFF6E4"))
	_add(img, one, Color("#5A1E22"))


func _yarn_ball(img: Image, at: Vector2) -> void:
	var one := _layer(img)
	var c := at + Vector2(0, -5)
	_ball(one, c.x, c.y, 7.0, 7.0, [Color("#FFB3C6"), Color("#EE7F9F"), Color("#C2557C")])
	for y in range(-7, 7):
		for x in range(-7, 7):
			var q := Vector2(float(x) + 0.5, float(y) + 0.5)
			if q.length() > 6.4:
				continue
			var strand := fposmod(q.x + q.y * 0.5, 4.0) if q.x < q.y * 0.6 else fposmod(q.y - q.x * 0.5, 4.0)
			if strand < 1.0:
				_put(one, floori(c.x) + x, floori(c.y) + y, Color("#A8406A"))
	_add(img, one, Color("#5A2040"))


## A fish lying along the ridge, so it runs down to the right.
func _fish(img: Image, at: Vector2) -> void:
	var one := _layer(img)
	for x in range(-13, 13):
		var a := float(x) + 0.5
		var half := 0.0
		if a > -7.0:
			half = 5.4 * sqrt(maxf(1.0 - pow((a - 2.0) / 9.6, 2.0), 0.0))
		else:
			half = 1.6 + (-7.0 - a) * 0.75
		for y in range(-7, 7):
			var h := float(y) + 0.5
			if absf(h) > half:
				continue
			var col := Color("#8FC0DC") if h < -half * 0.2 else (Color("#DCEBF2") if h > half * 0.35 else Color("#B4D6E6"))
			if a < -7.0:
				col = Color("#6A9EC0")
			elif absf(a - 6.0) < 0.6:
				col = Color("#6A9EC0")
			_put(one, floori(at.x) + x, floori(at.y + a * 0.5) - 5 + y, col)
	_put(one, floori(at.x) + 8, floori(at.y) - 3, LINE)
	_put(one, floori(at.x) + 8, floori(at.y) - 2, LINE)
	_add(img, one, Color("#2C4460"))


func _sunflower(img: Image, at: Vector2) -> void:
	var one := _layer(img)
	Decor._leaf_bunch(one, at + Vector2(0, 1), 5.0, GREEN)
	for spot in [Vector2(-4, -2), Vector2(4, -1), Vector2(0, -5)]:
		var c: Vector2 = (at + spot).floor()
		_rect(one, int(c.x) - 2, int(c.y) - 1, int(c.x) + 2, int(c.y) + 1, Color("#FFD23E"))
		_rect(one, int(c.x) - 1, int(c.y) - 2, int(c.x) + 1, int(c.y) + 2, Color("#FFD23E"))
		_rect(one, int(c.x) - 1, int(c.y), int(c.x) + 1, int(c.y), Color("#8A4F24"))
		_rect(one, int(c.x), int(c.y) - 1, int(c.x), int(c.y) + 1, Color("#8A4F24"))
	_add(img, one, Color("#3E4A20"))


func _grapes(img: Image, at: Vector2) -> void:
	var one := _layer(img)
	for spot in [Vector2(-4, -6), Vector2(0, -7), Vector2(4, -6), Vector2(-2, -3), Vector2(2, -3), Vector2(0, 0)]:
		_ball(one, at.x + spot.x, at.y + spot.y, 2.5, 2.5, [Color("#C08ADC"), Color("#8A4FA6"), Color("#5E3080")])
	_rect(one, floori(at.x), floori(at.y) - 12, floori(at.x), floori(at.y) - 9, BEAM_DARK)
	_rect(one, floori(at.x) + 1, floori(at.y) - 11, floori(at.x) + 4, floori(at.y) - 10, Color("#8DBB45"))
	_add(img, one, Color("#33184A"))


func _corn(img: Image, at: Vector2) -> void:
	var one := _layer(img)
	var x := floori(at.x)
	var y := floori(at.y)
	for k in range(14):
		var half := 3 if k < 9 else (2 if k < 12 else 1)
		for i in range(-half, half):
			_put(one, x + i, y + 1 - k, Color("#FFF08A") if posmod(i + k, 2) == 0 else Color("#F5BE32"))
	_stamp(one, ["L.......", "LL.....D", "LL.....D", "LLL...DD", "LLL...DD", ".LLL.DDD", ".LLLDDD.", "..LLDD.."], x - 4, y - 5, {"L": Color("#A6CC58"), "D": Color("#6A9A3A")})
	_add(img, one, Color("#3E4A20"))


# --- Round the market --------------------------------------------------------------------------

## A bunch of leaves with a couple of flowers in it.
static func _bouquet(img: Image, at: Vector2, r: float, i: int) -> void:
	Decor._leaf_bunch(img, at, r, [ORANGE, RED, GOLD, GREEN][i % 4])


static func _flower(img: Image, at: Vector2, i: int) -> void:
	var x := floori(at.x)
	var y := floori(at.y)
	var col: Color = [Color("#FFFFFF"), Color("#FFB0C4"), Color("#FFE25A")][i % 3]
	for o in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]:
		_put(img, x + o.x, y + o.y, col)
	_put(img, x, y, Color("#E8932A") if i % 3 != 2 else Color("#A8542A"))


## The way in: an arch of autumn leaves across a path. The path runs along u (across_v) or v.
func _leaf_arch(img: Image, across_v: bool, u: float, v: float) -> void:
	if _raw:
		for i in range(13):  # Only the bent lath it will grow on.
			var a := PI * float(i) / 12.0
			var b := PI * float(i + 1) / 12.0
			if i < 12:
				var from := Vector2(-6.4 * cos(a), 9.0 + 23.0 * sin(a))
				var to := Vector2(-6.4 * cos(b), 9.0 + 23.0 * sin(b))
				var lath := _layer(img)
				_line(lath, _p(u, v + from.x, from.y) if across_v else _p(u + from.x, v, from.y), _p(u, v + to.x, to.y) if across_v else _p(u + to.x, v, to.y), WOOD[1], 2)
				_add(img, lath, WOOD_LINE)
		for a in [-6.4, 6.4]:
			_obox(img, u if across_v else u + a as float, v + a as float if across_v else v, 0.0, 3.2, 3.2, 8, WOOD)
		return
	var one := _layer(img)
	var n := 15
	var spots: Array[Vector2] = []
	for i in range(n):
		var turn := PI * float(i) / float(n - 1)
		var a := -6.4 * cos(turn)
		spots.append(_p(u, v + a, 9.0 + 23.0 * sin(turn)) if across_v else _p(u + a, v, 9.0 + 23.0 * sin(turn)))
		_bouquet(one, spots[i], 3.8, [0, 1, 3, 0, 2, 1][i % 6])
	var feet := _layer(img)
	for a in [-6.4, 6.4]:
		var fu := u if across_v else u + a as float
		var fv := v + a as float if across_v else v
		_obox(feet, fu, fv, 0.0, 3.2, 3.2, 8, WOOD)
	img.blend_rect(feet, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ZERO)
	_add(img, one, Decor.FALL_LINE)
	for i in range(1, n, 3):
		_flower(img, spots[i], i / 3)
	for i in range(0, n, 2):
		_hang(img, spots[i])


func _hay(img: Image, u: float, v: float, z: float) -> void:
	_obox(img, u, v, z, 4.6, 3.4, 6, [Color("#FFE08A"), Color("#EFC058"), Color("#C9963C")], Color("#6E4A1E"),
		func(uu: float, vv: float) -> Color: return Color("#F2CC6A") if posmod(floori(uu * 2.0) * 3 + floori(vv * 2.0), 4) == 0 else Color("#FFE08A"),
		func(right: bool, along: float, k: int) -> Color:
			var band := absf(fposmod(along, 2.4) - 1.2) < 0.25
			var col := Color("#C9963C") if right else Color("#EFC058")
			return Color("#A8452E") if band else (col.darkened(0.1) if (k + int(along * 2.0)) % 3 == 0 else col))


## Pumpkins for sale, piled up on a bed of straw.
func _pumpkin_pile(img: Image, u: float, v: float) -> void:
	_obox(img, u, v, 0.0, 6.4, 7.4, 2, [Color("#FFE08A"), Color("#EFC058"), Color("#C9963C")], Color("#6E4A1E"))
	var at := _p(u, v, 2.0)
	Decor._pumpkin(img, at.x + 1.0, at.y - 1.0, 7.0, 5.6, [Color("#FFC05A"), Color("#F2842A"), Color("#C95A18")])
	Decor._pumpkin(img, at.x - 7.0, at.y + 1.5, 4.6, 3.8, [Color("#FFFFFF"), Color("#F4E6C6"), Color("#CDB58A")])
	Decor._pumpkin(img, at.x + 3.0, at.y + 4.5, 4.4, 3.6, [Color("#C5E07A"), Color("#8DB24A"), Color("#5E8230")])


## A bench with its back to the shops. along_v: it runs along v and faces right, otherwise along u
## and faces left.
func _bench(img: Image, along_v: bool, u: float, v: float) -> void:
	var ex := 3.4 if along_v else 10.0
	var ey := 10.0 if along_v else 3.4
	for s in [-1.0, 1.0]:
		var lu := u if along_v else u + 3.8 * s as float
		var lv := v + 3.8 * s as float if along_v else v
		_obox(img, lu, lv, 0.0, 1.6 if not along_v else 2.6, 1.6 if along_v else 2.6, 3, [BEAM, BEAM, BEAM_DARK])
	var bu := u - 2.0 if along_v else u
	var bv := v if along_v else v - 2.0
	_obox(img, bu, bv, 3.0, 1.0 if along_v else ex, ey if along_v else 1.0, 8, WOOD, WOOD_LINE, Callable(), func(right: bool, along: float, k: int) -> Color:
		if right != along_v:
			return WOOD[2]
		var gap := k == 5
		return BEAM_DARK if gap else (WOOD[1] if right else WOOD[0]))
	_obox(img, u, v, 3.0, ex, ey, 2, [Color("#EDBE85"), WOOD[1], WOOD[2]], WOOD_LINE, func(uu: float, vv: float) -> Color:
		var q := uu - u if along_v else vv - v
		return Color("#B97F4A") if absf(q) < 0.3 else Color("#EDBE85"))


## A split log on two stumps, for the front, where a back would hide who sits on it.
func _log_bench(img: Image, u: float, v: float) -> void:
	for s in [-1.0, 1.0]:
		_obox(img, u + 3.4 * s, v, 0.0, 2.2, 2.6, 3, [BEAM, BEAM, BEAM_DARK])
	_obox(img, u, v, 3.0, 10.0, 3.6, 3, [Color("#EDBE85"), Color("#93592F"), Color("#D9A066")], WOOD_LINE, func(_uu: float, vv: float) -> Color:
		return Color("#DDA768") if absf(vv - v) < 0.3 else Color("#EDBE85"))


## A lamp post with a pumpkin lantern hanging over a little heap of leaves.
func _lamp(img: Image, u: float, v: float) -> void:
	if _raw:
		return
	var foot := _p(u, v)
	var heap := _layer(img)
	_bouquet(heap, foot + Vector2(-2, 0), 3.0, 0)
	_bouquet(heap, foot + Vector2(3, 1), 2.6, 1)
	_post(img, foot, 25, [BEAM, BEAM, BEAM_DARK])
	_add(img, heap, Decor.FALL_LINE)
	var one := _layer(img)
	var at := foot + Vector2(0, -27)
	_lamps.append(at.floor())
	_ball(one, at.x, at.y, 4.0, 3.6, [Color("#FFE88A"), Color("#FFB23E"), Color("#E87A24")])
	_rect(one, floori(at.x) - 1, floori(at.y) - 1, floori(at.x), floori(at.y) + 1, Color("#FFF6C0"))
	_rect(one, floori(at.x), floori(at.y) - 5, floori(at.x), floori(at.y) - 4, Color("#6E9A34"))
	_add(img, one, Decor.FALL_LINE)


## A farm wagon heaped with pumpkins: the shop on the front corner, kept low so the dancers show.
func _wagon(img: Image, u: float, v: float) -> void:
	_obox(img, u, v, 5.0, 13.0, 9.0, 8, WOOD, WOOD_LINE, func(uu: float, vv: float) -> Color:
			return WOOD[0] if absf(uu - u) > 5.6 or absf(vv - v) > 3.6 else Color("#EFC058"),
		func(right: bool, along: float, k: int) -> Color:
			var col: Color = Color("#A83526") if right else Color("#C9472F")
			if k == 7 or k == 0:
				return WOOD[1] if right else WOOD[0]
			return col.darkened(0.18) if k == 4 or fposmod(along, 4.4) < 0.5 else col)
	var pal := [[Color("#FFC05A"), Color("#F2842A"), Color("#C95A18")], [Color("#FFFFFF"), Color("#F4E6C6"), Color("#CDB58A")], [Color("#FFD061"), Color("#F0A02A"), Color("#C27A1E")]]
	for p in [[-3.6, -2.0, 6.0, 4.8, 0], [2.0, -2.4, 5.4, 4.4, 2], [-4.0, 2.2, 5.0, 4.0, 1], [0.6, 1.8, 6.4, 5.2, 0], [4.4, 1.8, 4.6, 3.8, 1]]:
		var at := _p(u + p[0], v + p[1], 12.0)
		Decor._pumpkin(img, at.x, at.y + 1.0, p[2], p[3], pal[p[4]])
	_cart_wheel(img, _p(u - 3.8, v + 5.0, 5.0))
	_cart_wheel(img, _p(u + 3.8, v + 5.0, 5.0))


## A spoked wheel lying on a left face.
static func _cart_wheel(img: Image, at: Vector2) -> void:
	var one := _layer(img)
	for y in range(-9, 10):
		for x in range(-5, 5):
			var q := Vector2(float(x) + 0.5, float(y) + 0.5 - (float(x) + 0.5) * 0.5)
			var d := Vector2(q.x / 4.6, q.y / 5.6).length()
			if d > 1.0:
				continue
			var spoke := absf(q.x) < 0.7 or absf(q.y) < 0.7
			_put(one, floori(at.x) + x, floori(at.y) + y, WOOD[1] if d > 0.68 else (Color("#FFD061") if d < 0.25 else (WOOD[0] if spoke else BEAM_DARK)))
	_add(img, one, WOOD_LINE)


# --- The pole ----------------------------------------------------------------------------------

## A simple midsummer pole: wound with leaves, a crossbar along u with a wreath on each end, flowers.
func _make_pole() -> Image:
	var img := _market_canvas()
	_c.y -= 3.0
	# A round bed of flowers at its foot.
	var bed := _layer(img)
	_lathe(bed, 0.0, 0.0, 0.0, 5, func(_k: int) -> float: return 12.0, STONE, Color("#7A9A44"))
	_add(img, bed, Color("#4E3A34"))
	var plants := _layer(img)
	for i in range(9 if not _raw else 0):
		var a := TAU * float(i) / 9.0 + 0.2
		_bouquet(plants, _p(0, 0, 6.0) + Vector2(cos(a) * 8.0, sin(a) * 3.4), 3.2, [3, 0, 3, 1, 3, 2][i % 6])
	_add(img, plants, Decor.FALL_LINE)
	_post(img, _p(0, 0, 5.0), 118, [Color("#F6D9A8"), Color("#D9A066"), Color("#9A6238")])
	# The crossbar.
	var z := 104.0
	var bar := _layer(img)
	_line(bar, _p(-12.5, 0.0, z), _p(12.5, 0.0, z), WOOD[0], 1)
	_line(bar, _p(-12.5, 0.0, z - 1.0), _p(12.5, 0.0, z - 1.0), WOOD[1], 1)
	_line(bar, _p(-12.5, 0.0, z - 2.0), _p(12.5, 0.0, z - 2.0), WOOD[2], 1)
	_add(img, bar, WOOD_LINE)
	# A wreath hangs from each end, in the plane of the bar.
	for s in [-1.0, 1.0]:
		if _raw:
			var hoop := _layer(img)
			for i in range(24):
				var a := TAU * float(i) / 24.0
				var b := TAU * float(i + 1) / 24.0
				_line(hoop, _p(s * 11.0 + cos(a) * 4.0, 0.0, z - 11.0 + sin(a) * 8.0), _p(s * 11.0 + cos(b) * 4.0, 0.0, z - 11.0 + sin(b) * 8.0), PLY[1], 2)
			_add(img, hoop, WOOD_LINE)
			continue
		var one := _layer(img)
		var spots: Array[Vector2] = []
		for i in range(16):
			var a := TAU * float(i) / 16.0
			spots.append(_p(s * 11.0 + cos(a) * 4.0, 0.0, z - 11.0 + sin(a) * 8.0))
			_bouquet(one, spots[i], 2.0, 0 if i % 8 == 5 else 3)
		_add(img, one, Color("#23401F"))
		for i in range(1, 16, 3):
			_flower(img, spots[i], i)
		for i in range(0, 16, 2):
			_hang(img, spots[i])
	if _raw:
		_c.y += 3.0
		return img
	# Leaves wind all the way up the pole and along the bar.
	var leaf := _layer(img)
	for i in range(27):
		_bouquet(leaf, _p(0, 0, 9.0 + float(i) * 4.0) + Vector2([-1.2, 0.0, 1.2, 0.0][i % 4], 0), 3.2, [3, 3, 3, 0, 3, 3, 3, 1][i % 8])
	for i in range(11):
		_bouquet(leaf, _p(lerpf(-12.0, 12.0, float(i) / 10.0), 0.0, z), 2.2, 3)
	_add(img, leaf, Color("#23401F"))
	for i in range(9):
		_flower(img, _p(0, 0, 15.0 + float(i) * 10.0) + Vector2([-2, 1, 0][i % 3], 0), i)
	for i in range(21):  # A string of lights winds down between the flowers.
		_hang(img, _p(0, 0, 12.0 + float(i) * 5.0) + Vector2(roundf(sin(float(i) * 1.1) * 3.0), 0))
	for a in [-10.5, -6.5, -2.5, 2.5, 6.5, 10.5]:
		_hang(img, _p(a, 0.0, z - 1.0))
	for a in [-9.0, -4.5, 4.5, 9.0]:
		_flower(img, _p(a, 0.0, z), int(absf(a)))
	# A crown of leaves and flowers on the top.
	var top := _layer(img)
	var tip := _p(0, 0, 122.0)
	for spot in [[Vector2(-5, 2), 0], [Vector2(5, 2), 1], [Vector2(0, -3), 2], [Vector2(0, 3), 3]]:
		_bouquet(top, tip + spot[0], 4.6, spot[1])
	_add(img, top, Decor.FALL_LINE)
	for spot in [Vector2(-4, 0), Vector2(4, 1), Vector2(0, -4)]:
		_flower(img, tip + spot, int(spot.x) + 4)
	_c.y += 3.0
	return img
