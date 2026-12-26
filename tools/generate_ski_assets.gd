extends "res://tools/generate_harvest_assets.gd"

## Generates the art of the Winter Skiing Resort, the third grand building (10x15 tiles).
## Run from the project folder:
##   godot --headless --path . --script res://tools/generate_ski_assets.gd
## Output goes to res://assets/merge/. Files that already exist are left alone, so they can be
## touched up by hand; to draw some again: ... -- --only=ski_5.png,ski_5_front.png
##
## ski_1-4.png      400x360: the building site: cleared ground, the core of the mountain, bare rock, first snow.
## ski_5.png        400x360: the open resort: ground, mountain, lift, huts and lodge.
## ski_5_front.png  400x360: what stands in front of the cats: balcony rail, lift roofs, sign.
## ski_cats.png     40x36 frames, a row per cat: 0-1 gliding, 2 tucked, 3 braking, 4-5 skating.
## ski_chairs.png   28x40 frames: 0 an empty chair, then one per cat, the hook at (14, 1).
## ski_naps.png     40x32 frames, a row per cat: two breaths of a cat asleep on a deck chair.
## cat_outfits.png  24x20 frames: cats.png, cat_actions.png and the rest again, with the cats in winter clothes
##                  (see WARDROBE).
##
## night/ski_5.png and night/ski_5_front.png: what shines on them in the dark.
##
## The footprint's front corner is on the bottom edge. The site runs from -40 to 40 along u and
## from -60 to 60 along v (8 units to a tile).

const SKI_W := 400
const SKI_H := 360

const SNOW := [Color("#FFFFFF"), Color("#EAF3FD"), Color("#CFE1F5"), Color("#A8C6E8"), Color("#7FA3D3")]
const ROCK := [Color("#A9A3B8"), Color("#857E99"), Color("#635C7B"), Color("#4A4462")]
const SNOW_LINE := Color("#3E5C8C")
const LOG := [Color("#D08B52"), Color("#B06D3C"), Color("#82492B")]
const LOG_DARK := Color("#5F321F")
const TRIM := [Color("#E8523F"), Color("#C93A34"), Color("#9C2A30")]

## The mountain's tops: u, v, height, then its flanks as [direction in degrees, how far it reaches].
const PEAKS := [
	[-15.0, -22.0, 192.0, [[0, 35.0], [40, 45.0], [72, 52.0], [105, 50.0], [150, 25.0], [205, 24.0], [255, 35.0], [300, 38.0], [335, 40.0]]],
	[-23.0, 11.0, 96.0, [[10, 24.0], [50, 24.0], [85, 22.0], [130, 16.0], [180, 15.0], [235, 22.0], [310, 30.0]]],
	[1.0, -43.0, 104.0, [[5, 20.0], [50, 26.0], [90, 26.0], [150, 24.0], [210, 22.0], [260, 15.0], [310, 18.0]]],
]
## The run down the mountain: u, v, height.
const RUN := [[-1.0, -14.0, 122.0], [-17.0, 2.0, 100.0], [2.0, 2.0, 72.0], [-13.0, 23.0, 44.0], [5.0, 23.0, 19.0], [2.0, 42.0, 0.0]]
const RUN_HALF := 4.6
## Level spots on the mountain: u, v, radius, height.
const PADS := [[1.0, -19.0, 6.5, 122.0]]
## The lift's masts, from the valley to the top: u, v, height of the arm over the ground there.
const LIFT := [[33.0, -21.0, 22.0], [21.0, -20.3, 34.0], [11.5, -19.6, 32.0], [1.0, -19.0, 20.0]]
const LIFT_HALF := 4.6

const SHEETS := [Color("#7FC4F0"), Color("#4C97CC"), Color("#2F6D9E")]
const TERRACE := 24.0  # Height of the steps the core of the mountain is piled up in.
const CORE := 72.0  # How high it is by then.

## Where light comes from, like LIGHTS: the houses, the tree, both ends of the lift, and lamps all along the run.
const NIGHT_LIGHTS := [
	[14.0, 28.0, 26.0, 46.0], [27.0, 31.0, 22.0, 46.0], [37.0, 20.0, 22.0, 44.0], [37.0, 6.0, 22.0, 40.0], [24.0, 26.0, 48.0, 30.0], [-15.0, -20.0, 200.0, 40.0], [-32.0, 51.5, 40.0, 24.0],
	[-11.0, 47.0, 30.0, 52.0], [-24.0, 51.5, 12.0, 34.0], [-32.0, 58.0, 12.0, 28.0], [28.5, -38.0, 12.0, 34.0], [12.0, 57.0, 8.0, 30.0],
	[33.0, -21.0, 14.0, 34.0], [1.0, -19.0, 134.0, 34.0], [26.0, 47.5, 0.0, 44.0], [37.0, 39.0, 8.0, 22.0],
	[-9.0, -6.0, 112.0, 34.0], [-17.0, 2.0, 100.0, 34.0], [-7.0, 2.0, 86.0, 32.0], [2.0, 2.0, 72.0, 34.0], [-6.0, 13.0, 57.0, 32.0],
	[-13.0, 23.0, 44.0, 34.0], [-3.0, 23.0, 31.0, 32.0], [5.0, 23.0, 19.0, 34.0], [3.0, 34.0, 9.0, 34.0], [2.0, 43.0, 0.0, 34.0],
]

var _phase := 5  # What the resort looks like in this phase; 5 is the open one.
var _rough := FastNoiseLite.new()
var _chips := FastNoiseLite.new()  # Flat patches with straight edges, for rock and snow.


func _init() -> void:
	super()
	_rough.seed = 11
	_rough.frequency = 0.09
	_rough.fractal_octaves = 3
	_chips.seed = 4
	_chips.frequency = 0.085
	_chips.noise_type = FastNoiseLite.TYPE_CELLULAR
	_chips.cellular_return_type = FastNoiseLite.RETURN_CELL_VALUE
	_chips.cellular_jitter = 1.1
	_c = Vector2(SKI_W * 0.5, SKI_H - SKI_W * 0.25)
	for i in range(4):
		_save(_make_site.bind(i + 1), "ski_%d.png" % (i + 1))
	_save(_make_resort, "ski_5.png")
	_save(_make_resort_front, "ski_5_front.png")
	_save(_night_of.bind(_make_resort, NIGHT_LIGHTS), "night/ski_5.png")
	_save(_night_of.bind(_make_resort_front, NIGHT_LIGHTS), "night/ski_5_front.png")
	_save(_make_ski_cats, "ski_cats.png")
	_save(_make_chairs, "ski_chairs.png")
	_save(_make_naps, "ski_naps.png")
	_save(_make_outfits, "cat_outfits.png")
	print("Ski resort art written to ", DIR)


static func _ski_canvas() -> Image:
	return Image.create(SKI_W, SKI_H, false, Image.FORMAT_RGBA8)


# --- The two layers ----------------------------------------------------------------------------

func _make_resort() -> Image:
	var img := _ski_canvas()
	_snow_ground(img)
	_c.y -= 3.0
	for t in [[-36.0, -56.0, 0.7], [-26.0, -57.0, 0.85], [-37.0, -40.0, 0.7]]:
		_pine(img, t[0], t[1], 0.0, t[2])
	_mountain(img)
	_flag_on_top(img)
	_station(img, LIFT[3][0], LIFT[3][1], PADS[0][3], int(LIFT[3][2]) + 4)
	# Pines on the flanks, from the back to the front.
	for t in [
		[14.0, -49.0, 0.6], [21.0, -57.0, 0.8],
		[-34.0, 8.0, 0.55], [-35.0, 18.0, 0.75],
	]:
		_pine(img, t[0], t[1], _height(t[0], t[1]), t[2])
	_a_frame(img, 28.5, -47.0)
	_pine(img, 36.5, -56.5, 0.0, 0.62)
	_station(img, LIFT[0][0], LIFT[0][1], 0.0, int(LIFT[0][2]) + 4)
	_masts(img)
	_station_roof(img, LIFT[3][0], LIFT[3][1], PADS[0][3], int(LIFT[3][2]) + 4)
	_station_roof(img, LIFT[0][0], LIFT[0][1], 0.0, int(LIFT[0][2]) + 4)
	_lodge(img)
	_flags(img)
	_cocoa_hut(img, -32.0, 51.5)
	_party_tree(img, -11.0, 47.0)
	_pond(img, 26.0, 47.5)
	_snowman(img, 37.0, 39.0)
	_c.y += 3.0
	return img


func _make_resort_front() -> Image:
	var img := _ski_canvas()
	_c.y -= 3.0
	_rails(img)
	_sign(img, 12.0, 57.0)
	_station_roof(img, LIFT[3][0], LIFT[3][1], PADS[0][3], int(LIFT[3][2]) + 4)
	_station_roof(img, LIFT[0][0], LIFT[0][1], 0.0, int(LIFT[0][2]) + 4)
	_c.y += 3.0
	return img


# --- The building site --------------------------------------------------------------------------

func _make_site(stage: int) -> Image:
	_phase = stage
	_raw = true
	var img := _ski_canvas()
	match stage:
		1: _cleared_site(img)
		2: _core_site(img)
		3: _rock_site(img)
		4: _snowy_site(img)
	_raw = false
	_phase = 5
	return img


## Bare earth that snow still lies on in places: `snow` from -1 (none) to 1 (everywhere).
func _site_ground(u: float, v: float, snow: float) -> Color:
	var n := _rough.get_noise_2d(u * 0.9 + 40.0, v * 0.9) * 1.8
	if n < snow:
		return SNOW[2] if n > snow - 0.07 else (SNOW[0] if posmod(floori((u + 40.0) / 8.0) + floori((v + 60.0) / 8.0), 2) == 0 else Color("#EEF4FC"))
	return _earth(u, v)


## The level site of the later phases.
func _site_floor(img: Image, snow: float, paths: bool) -> void:
	_obox(img, 0.0, 0.0, 0.0, 79.0, 119.0, 3, [Color("#C99A66"), Color("#C08A58"), Color("#96643E")], Color("#5C3A2A"), func(u: float, v: float) -> Color:
		var p := Vector2(u, v)
		var d := minf(minf(_near_path(p, PATHS[0]), _near_path(p, PATHS[1])), _near_path(p, PATHS[2]))
		if paths and d < 3.4:
			return _path_at(u, v, d)
		if d < 3.0:
			return Color("#DEC08F")
		return _site_ground(u, v, snow))


## Phase 1: the snow is pushed aside, the mountain marked out with chalk.
func _cleared_site(img: Image) -> void:
	_paint_ground(img, func(u: float, v: float) -> Color:
		var far := maxf(absf(u), absf(v) - 20.0) + maxf(absf(u) + absf(v) - 92.0, 0.0)
		var edge := 38.0 + 1.0 * sin(u * 0.45) + 0.9 * sin(v * 0.6 + 1.0)
		if far > edge:
			return CLEAR
		if far > edge - 4.6:  # The bank of snow round it.
			return SNOW[2] if far > edge - 1.2 else (SNOW[0] if far > edge - 3.4 else SNOW[3])
		var top := _rise(u, v)
		if top > 0.0 and top < 4.5:
			return Color("#FFF6E4")
		if maxf(absf(u - LODGE_U) * 1.3, absf(v - LODGE_V)) < 13.8 and maxf(absf(u - LODGE_U) * 1.3, absf(v - LODGE_V)) > 12.8:
			return Color("#FFF6E4")
		return _site_ground(u, v, -0.55))
	for t in [[-30.0, -50.0, 0.7], [-21.0, -53.0, 0.85], [-34.0, -36.0, 0.7]]:
		_pine(img, t[0], t[1], 0.0, t[2])
	_cabin(img, 26.0, -46.0)
	_tent(img, 4.0, -48.0, 14.0, 12.0, 8.0, 17.0, false, [Color("#FFF6EA"), TRIM[0], Color("#E2DCD6"), TRIM[2]], WOOD_LINE)
	# The first loads of rock and earth.
	_heap(img, -22.0, -20.0, 17.0, 24, ROCK, ROCK[3])
	_heap(img, -5.0, -24.0, 14.0, 17, [Color("#C89A6C"), Color("#A4764C"), Color("#7A5436")], Color("#4E2F1A"))
	_heap(img, -18.0, 0.0, 12.0, 13, ROCK, ROCK[3])
	_plough(img, 3.0, -5.0)
	_reel(img, 29.0, -24.0, STEEL[1])
	_reel(img, 31.0, -12.0, STEEL[1])
	_logs(img, 23.0, 8.0, 15.0)
	_planks(img, 24.0, 21.0, 12.0, 7.0, 4)
	_tent(img, -26.0, 28.0, 12.0, 14.0, 8.0, 16.0, true, [Color("#FFF6EA"), Color("#4386C6"), Color("#DCE2EA"), Color("#2D619C")], WOOD_LINE)
	_barrel(img, -14.0, 22.0, [Color("#FFD27A"), Color("#E8A02C"), Color("#B87A1C")])
	_barrel(img, -11.0, 26.0, [Color("#8FCBF2"), Color("#4386C6"), Color("#2D619C")])
	_mixer(img, 5.0, 24.0)
	_plan_table(img, 6.0, 39.0)
	_stones(img, 30.0, 36.0)
	_wheelbarrow(img, 19.0, 37.0)
	_crate(img, -27.0, 45.0, 0.0, 7.0)
	_crate(img, -19.0, 48.0, 0.0, 6.0)
	_crate(img, -27.0, 45.0, 13.0, 5.0)
	_paw_sign(img, 11.0, 51.0)
	_cone(img, -6.0, 52.0)
	_cone(img, 24.0, 49.0)
	_barrier(img, true, 35.0, 22.0, 10.0)


## Phase 2: the core of the mountain goes up step by step, and the foundations are laid.
func _core_site(img: Image) -> void:
	_site_floor(img, -0.4, false)
	_c.y -= 3.0
	for t in [[-36.0, -56.0, 0.7], [-26.0, -57.0, 0.85], [-37.0, -40.0, 0.7]]:
		_pine(img, t[0], t[1], 0.0, t[2])
	_mountain(img)
	_footing(img, 28.5, -49.0, 12.0, 14.0, 5)
	_planks_on(img, 28.5, -49.0, 5.0, 8.0, 5.0, 3)
	_crane(img, 33.0, -33.0)
	_footing(img, LIFT[0][0], LIFT[0][1] + 5.0, 10.0, 12.0, 4)
	_obox(img, LIFT[0][0], LIFT[0][1] + 5.0, 4.0, 3.0, 3.0, 12, [Color("#6FB2E6"), Color("#4386C6"), Color("#2D619C")], LINE)
	_footing(img, LODGE_U, LODGE_V, LODGE_X, LODGE_Y, 8)
	_planks_on(img, LODGE_U - 3.0, LODGE_V - 6.0, 8.0, 10.0, 7.0, 3)
	_c.y -= 8.0
	_bricks(img, LODGE_U + 4.0, LODGE_V + 7.0, 7.0, 5.0, 8)
	_c.y += 8.0
	_logs(img, -1.0, 47.0, 14.0)
	_heap(img, 9.0, 35.0, 8.0, 9, ROCK, ROCK[3])
	_pond(img, 26.0, 47.5)
	_footing(img, -31.0, 47.0, 14.0, 12.0, 5)
	_crate(img, -21.0, 38.0, 0.0, 6.0)
	_mixer(img, -16.0, 46.0)
	_wheelbarrow(img, -14.0, 55.0)
	_cone(img, 4.0, 57.0)
	_cone(img, 13.0, 57.0)
	_barrier(img, true, 38.0, 37.0, 10.0)
	_c.y += 3.0


## Phase 3: the whole mountain in bare rock, with the run cut into it. The houses stand in boards,
## under sheets.
func _rock_site(img: Image) -> void:
	_site_floor(img, -0.3, false)
	_c.y -= 3.0
	for t in [[-36.0, -56.0, 0.7], [-26.0, -57.0, 0.85], [-37.0, -40.0, 0.7]]:
		_pine(img, t[0], t[1], 0.0, t[2])
	_mountain(img)
	_c.y -= PADS[0][3]
	_shell(img, LIFT[3][0], LIFT[3][1], 10.0, 11.0, 18, SHEETS)
	_c.y += PADS[0][3]
	_shell(img, 28.5, -47.0, 12.0, 14.0, 18, [Color("#A9CF6A"), Color("#7FA63E"), Color("#5E822C")])
	_masts(img, false)
	_station(img, LIFT[0][0], LIFT[0][1], 0.0, int(LIFT[0][2]) + 4)
	_lodge(img)
	_scaffold(img, 19.0, 32.0)
	_planks(img, 30.0, 32.0, 9.0, 6.0, 4)
	_logs(img, 1.0, 47.0, 10.0)
	_pond(img, 26.0, 47.5)
	_shell(img, -32.0, 51.5, 13.0, 11.0, 16, SHEETS)
	_mixer(img, -19.0, 46.0)
	_heap(img, -10.0, 51.0, 7.0, 8, [Color("#F6DFA0"), Color("#E6C27A"), Color("#C4995A")], Color("#7A5630"))
	_wheelbarrow(img, 9.0, 54.0)
	_cone(img, -4.0, 57.5)
	_c.y += 3.0


## Phase 4: roofs and cables are up, still without paint, and the snow cannons are at work.
func _snowy_site(img: Image) -> void:
	_site_floor(img, 0.12, true)
	_c.y -= 3.0
	for t in [[-36.0, -56.0, 0.7], [-26.0, -57.0, 0.85], [-37.0, -40.0, 0.7]]:
		_pine(img, t[0], t[1], 0.0, t[2])
	_mountain(img)
	_station(img, LIFT[3][0], LIFT[3][1], PADS[0][3], int(LIFT[3][2]) + 4)
	for t in [[14.0, -49.0, 0.6], [21.0, -57.0, 0.8], [-34.0, 8.0, 0.55], [-35.0, 18.0, 0.75]]:
		_pine(img, t[0], t[1], _height(t[0], t[1]), t[2])
	_a_frame(img, 28.5, -47.0)
	_station(img, LIFT[0][0], LIFT[0][1], 0.0, int(LIFT[0][2]) + 4)
	_masts(img)
	_station_roof(img, LIFT[3][0], LIFT[3][1], PADS[0][3], int(LIFT[3][2]) + 4)
	_station_roof(img, LIFT[0][0], LIFT[0][1], 0.0, int(LIFT[0][2]) + 4)
	_lodge(img)
	_rails(img)
	_cocoa_hut(img, -32.0, 51.5)
	_pine(img, -11.0, 47.0, 0.0, 1.35)
	_pond(img, 26.0, 47.5)
	_snow_cannon(img, -1.0, 48.0)
	# The mug for the hut's roof, on a pallet.
	_obox(img, -17.0, 55.0, 0.0, 9.0, 7.0, 2, WOOD)
	_mug(img, _p(-17.0, 55.0, 3.0).floor())
	_crate(img, 7.0, 57.0, 0.0, 5.0)
	_crate(img, 36.0, 34.0, 0.0, 6.0)
	_c.y += 3.0


## Planks on top of something.
func _planks_on(img: Image, u: float, v: float, z: float, ex: float, ey: float, layers: int) -> void:
	_c.y -= z
	_planks(img, u, v, ex, ey, layers)
	_c.y += z


## Three pallets' worth of cut stone.
func _stones(img: Image, u: float, v: float) -> void:
	_obox(img, u, v, 0.0, 9.0, 9.0, 2, WOOD)
	for i in range(3):
		_obox(img, u, v, 2.0 + float(i) * 4.0, 8.0, 8.0, 3, STONE, Color("#6B6464"))


## A little orange snow plough, its blade down towards the lower left.
func _plough(img: Image, u: float, v: float) -> void:
	var rubber := [Color("#5B5866"), Color("#4A4754"), Color("#383540")]
	for side in [-3.6, 3.6]:
		_obox(img, u + side, v, 0.0, 2.6, 13.0, 5, rubber, LINE, Callable(), func(right: bool, along: float, k: int) -> Color:
			if right:
				return Color("#7C889B") if k > 0 and k < 4 and fposmod(along, 3.2) < 1.8 else rubber[2]
			return rubber[1])
	var paint := [Color("#FF9A5C"), Color("#F07A3A"), Color("#BC5424")]
	_obox(img, u, v, 4.0, 8.6, 12.0, 6, paint, Color("#5A2614"))
	_obox(img, u, v - 2.0, 10.0, 7.6, 6.0, 10, paint, Color("#5A2614"), Callable(), func(right: bool, along: float, k: int) -> Color:
		var long := 6.0 if right else 7.6
		if k > 2 and k < 9 and along > 0.8 and along < long - 0.8:
			return Color("#86D3F2") if right else Color("#BDEBFA")
		return paint[2] if right else paint[1])
	_obox(img, u, v - 2.0, 20.0, 8.4, 6.8, 2, [Color("#FFF6EA"), Color("#E2DCD6"), Color("#B5AEA6")], LINE)
	_obox(img, u, v + 9.0, 0.0, 13.0, 1.6, 7, STEEL, Color("#38404F"))


## A snow cannon: a barrel on a post, blowing snow up the slope.
func _snow_cannon(img: Image, u: float, v: float) -> void:
	_obox(img, u, v, 0.0, 5.0, 5.0, 2, STEEL, Color("#38404F"))
	_obox(img, u, v, 2.0, 1.4, 1.4, 6, STEEL, Color("#38404F"))
	var one := _layer(img)
	var at := _p(u, v, 11.0)
	for i in range(12):
		var q := at + Vector2(-4.0 + float(i) * 0.7, 3.0 - float(i) * 0.6)
		_ball(one, q.x, q.y, 4.4, 4.4, [Color("#8FCBF2"), Color("#4386C6"), Color("#2D619C")])
	_ellipse(one, at.x + 5.6, at.y - 5.0, 2.6, 3.4, Color("#E6F3FF"))
	_add(img, one, LINE)
	for i in range(150):
		var k := pow(float(i) / 150.0, 0.8)
		var spread := float(absi(hash(i * 31 + 5)) % 200 - 100) / 100.0
		var q := at + Vector2(9.0 + 34.0 * k, -8.0 - 34.0 * k + 20.0 * k * k + spread * (1.0 + 9.0 * k))
		_rect(img, floori(q.x), floori(q.y), floori(q.x) + (1 if i % 3 == 0 else 0), floori(q.y) + (1 if i % 3 == 0 else 0), SNOW[0] if i % 4 else SNOW[2])


# --- Ground ------------------------------------------------------------------------------------

const PATHS := [
	[[-4.0, 60.0], [-4.0, 56.0], [5.0, 51.0], [14.0, 42.0], [21.0, 35.5], [24.0, 27.0]],
	[[41.0, -10.0], [35.0, -11.0], [38.5, -20.0], [38.5, -47.0]],
	[[-4.0, 56.0], [-22.0, 55.5]],
]


static func _near_path(p: Vector2, way: Array) -> float:
	var best := 1e9
	for i in range(way.size() - 1):
		var a := Vector2(way[i][0], way[i][1])
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, Vector2(way[i + 1][0], way[i + 1][1]))))
	return best


static func _path_at(u: float, v: float, d: float) -> Color:
	if d > 2.7:
		return Color("#B9C3DA")
	var row := floori(v / 2.4)
	if fposmod(v, 2.4) < 0.5 or fposmod(u + float(posmod(row, 2)) * 1.4, 2.8) < 0.45:
		return Color("#B7AEB4")
	return [Color("#E3DCD8"), Color("#D3CACA"), Color("#F0EBE8")][posmod(hash(Vector2i(row, floori((u + float(posmod(row, 2)) * 1.4) / 2.8))), 3)]


func _snow_ground(img: Image) -> void:
	_obox(img, 0.0, 0.0, 0.0, 79.0, 119.0, 3, [SNOW[0], Color("#BFD6EE"), Color("#92B1DA")], SNOW_LINE, func(u: float, v: float) -> Color:
		var p := Vector2(u, v)
		var d := minf(minf(_near_path(p, PATHS[0]), _near_path(p, PATHS[1])), _near_path(p, PATHS[2]))
		if d < 3.4:
			return _path_at(u, v, d)
		var k := posmod(floori((u + 40.0) / 8.0) + floori((v + 60.0) / 8.0), 2)
		var h := posmod(hash(Vector2i(floori(u), floori(v * 0.5))), 41)
		if h == 0:
			return SNOW[2]
		return SNOW[0] if k == 0 else Color("#EEF4FC"))


# --- Mountain ----------------------------------------------------------------------------------

## The bare mountain, before the run is cut into it.
func _rise(u: float, v: float) -> float:
	var p := Vector2(u + _rough.get_noise_2d(u * 1.3, v * 1.3) * 4.4, v + _rough.get_noise_2d(u * 1.3 + 90.0, v * 1.3) * 4.4)
	var best := 0.0
	for peak in PEAKS:
		var d := p - Vector2(peak[0], peak[1])
		var far := 0.0
		for flank in peak[3]:
			far = maxf(far, d.dot(Vector2.from_angle(deg_to_rad(flank[0]))) / float(flank[1]))
		if far < 1.0:
			best = maxf(best, float(peak[2]) * pow(1.0 - far, 1.1))
	return best


## [how far from the middle of the run, its height there].
static func _on_run(p: Vector2) -> Vector2:
	var out := Vector2(1e9, 0.0)
	for i in range(RUN.size() - 1):
		var a := Vector2(RUN[i][0], RUN[i][1])
		var b := Vector2(RUN[i + 1][0], RUN[i + 1][1])
		var k := clampf((p - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
		var d := p.distance_to(a.lerp(b, k))
		if d < out.x:
			out = Vector2(d, lerpf(RUN[i][2], RUN[i + 1][2], k))
	return out


func _height(u: float, v: float) -> float:
	var z := _rise(u, v)
	if _phase < 3:
		z = minf(z, CORE)
		return (floorf(z / TERRACE) + smoothstep(0.6, 1.0, fposmod(z, TERRACE) / TERRACE)) * TERRACE
	var p := Vector2(u, v)
	for pad in PADS:
		var d := p.distance_to(Vector2(pad[0], pad[1])) - float(pad[2])
		z = lerpf(pad[3], z, smoothstep(0.0, 4.0, d))
	var run := _on_run(p)
	# Where the ground falls away beside the run, it does so more gently.
	var bank := 4.0 + clampf((run.y - z) * 0.4, 0.0, 6.0)
	return lerpf(run.y, z, smoothstep(RUN_HALF, RUN_HALF + bank, run.x))


func _mountain_color(u: float, v: float, z: float) -> Color:
	var gu := (_height(u + 1.5, v) - _height(u - 1.5, v)) / 3.0
	var gv := (_height(u, v + 1.5) - _height(u, v - 1.5)) / 3.0
	var n := Vector3(-gu, -gv, 2.4).normalized()
	var light := n.dot(Vector3(-0.42, 0.62, 0.66))
	if _phase < 5:
		var bare := _bare_mountain(u, v, z, Vector2(gu, gv).length(), light)
		if bare.a > 0.0:
			return bare
	var run := _on_run(Vector2(u, v))
	if run.x < RUN_HALF:
		# Groomed snow: fine tracks along the run.
		if run.x > RUN_HALF - 0.7:
			return SNOW[2]
		return SNOW[1] if fposmod(run.x, 1.6) < 0.45 else SNOW[0]
	# Chips of rock and snow, twice as tall as wide, leaning down the slope.
	var at := Vector2((u - v) * 2.0, u + v - z)
	var chip := _chips.get_noise_2d(at.x + at.y * 0.22, at.y * 0.5)
	light += chip * 0.2
	var step := 0 if light > 0.76 else (1 if light > 0.52 else (2 if light > 0.22 else (3 if light > -0.2 else 4)))
	# Bare rock below the snow cap; none beside the run or low down.
	var steep := Vector2(gu, gv).length()
	var mask := _rough.get_noise_2d(at.x * 0.5, at.y * 0.25)
	var cap := 128.0 + 60.0 * mask
	var foot := 30.0 + 30.0 * _rough.get_noise_2d(at.x * 0.8 + 300.0, 0.0)
	if z > foot and z < cap and steep > 1.7 and run.x > RUN_HALF + 1.2 and chip * 0.5 + mask + 0.12 > 0.0:
		return ROCK[0 if light > 0.6 else (1 if light > 0.25 else (2 if light > -0.12 else 3))]
	return SNOW[step]


## The mountain while it's being built: earth on the level parts, rock on the steep ones. CLEAR where
## the snow already lies.
func _bare_mountain(u: float, v: float, z: float, steep: float, light: float) -> Color:
	var run := _on_run(Vector2(u, v))
	var at := Vector2((u - v) * 2.0, u + v - z)
	if _phase == 4 and z > 74.0 + 46.0 * _rough.get_noise_2d(at.x * 0.5, at.y * 0.5) - (26.0 if run.x < RUN_HALF else 0.0):
		return CLEAR
	if _phase > 2 and run.x < RUN_HALF:
		if run.x > RUN_HALF - 0.7:
			return Color("#94704C")
		return Color("#B98E60") if fposmod(run.x, 1.6) < 0.45 else Color("#CFA675")
	if steep < (0.9 if _phase == 2 else 0.6):
		var h := posmod(hash(Vector2i(floori(u * 1.5), floori(v * 1.5))), 23)
		return Color("#A07850") if h == 0 else (Color("#D6B083") if h == 1 else Color("#BF946A"))
	light += _chips.get_noise_2d(at.x + at.y * 0.22, at.y * 0.5) * 0.3
	return ROCK[0 if light > 0.62 else (1 if light > 0.28 else (2 if light > -0.1 else 3))]


func _mountain(img: Image) -> void:
	var one := _layer(img)
	var ridge := _layer(img)
	for x in range(SKI_W):
		var half := (float(x) + 0.5 - _c.x) * 0.5
		var low := SKI_H
		var hidden := 0
		var s := 100.0
		while s > -100.0:
			var u := (s + half) * 0.5
			var v := (s - half) * 0.5
			s -= 0.5
			if absf(u) > 39.0 or absf(v) > 59.0:
				continue
			var z := _height(u, v)
			if z < (0.8 if absf(u) < 30.0 else 5.0):  # No crumbs along the edge of the site.
				continue
			var y := floori(_c.y + s - z)
			if y >= low:
				hidden += 1
				continue
			var foot := y + (14 if _phase == 5 else ceili(z) + 1)
			for yy in range(y, mini(low, foot) if low == SKI_H else low):
				_put(one, x, yy, _mountain_color(u, v, z - float(yy - y)))
			if hidden > 5 and low < SKI_H and z > 40.0:
				ridge.set_pixel(x, clampi(low - 1, 0, SKI_H - 1), Color("#6D8FC4") if _phase == 5 else ROCK[3])
			hidden = 0
			low = y
	one.blend_rect(ridge, Rect2i(0, 0, SKI_W, SKI_H), Vector2i.ZERO)
	_fill_gaps(one)
	# A firm line against the sky, a soft one where it meets the snow on the ground.
	var line := one.duplicate() as Image
	_outline(line, SNOW_LINE if _phase > 3 else ROCK[3])
	for y in range(SKI_H if _phase == 5 else 0):
		for x in range(SKI_W):
			if one.get_pixel(x, y).a < 0.5 and line.get_pixel(x, y).a > 0.5 and absf((float(x) - _c.x) * 0.5 + float(y) - _c.y) < 86.0 and absf(float(y) - _c.y - (float(x) - _c.x) * 0.5) < 126.0:
				line.set_pixel(x, y, SNOW[2])
	img.blend_rect(line, Rect2i(0, 0, SKI_W, SKI_H), Vector2i.ZERO)


const PINE_LOW := 3.0  # How much lower the boughs hang than on the decoration.


## A pine under snow, like the decoration, in any size.
func _pine(img: Image, u: float, v: float, z: float, size: float) -> void:
	var at := _p(u, v, z).floor()
	# It grows out of a lump of snow, which hides the foot of the trunk; its lowest boughs hang just over it.
	var foot := _layer(img)
	_ellipse(foot, at.x + 0.5, at.y + 0.5, 11.0 * size, 4.6 * size, SNOW[3])
	_ellipse(foot, at.x - 0.5, at.y - 0.5, 9.6 * size, 3.6 * size, SNOW[1])
	img.blend_rect(foot, Rect2i(0, 0, SKI_W, SKI_H), Vector2i.ZERO)
	var wood := _layer(img)
	var thick := maxi(roundi(1.8 * size), 1)
	_rect(wood, int(at.x) - thick, int(at.y) - roundi(9.0 * size), int(at.x) + thick, int(at.y) - 1, Decor.BARK[1])
	_rect(wood, int(at.x) + thick, int(at.y) - roundi(9.0 * size), int(at.x) + thick, int(at.y) - 1, Decor.BARK[2])
	_add(img, wood, WOOD_LINE)
	_ellipse(img, at.x + 0.5, at.y + 0.5, 4.6 * size, 1.9 * size, SNOW[0])
	var tree := _layer(img)
	for b in [
		[-9.0, -11.5, 5.0], [9.0, -11.0, 5.0], [-3.5, -9.5, 5.0], [4.0, -9.5, 5.0],
		[-8.0, -18.0, 4.6], [8.0, -17.5, 4.6], [0.0, -16.0, 5.4],
		[-6.0, -26.0, 4.2], [6.0, -25.5, 4.2], [0.0, -24.0, 4.8],
		[-4.0, -33.5, 3.6], [4.0, -33.0, 3.6], [0.0, -32.0, 4.0],
		[0.0, -40.0, 3.4], [0.0, -45.5, 2.2],
	]:
		Decor._snow_bough(tree, at + Vector2(b[0], b[1] + PINE_LOW) * size, maxf(float(b[2]) * size, 2.0))
	_add(img, tree, Color("#123F41"))


# --- Snow on roofs -----------------------------------------------------------------------------

## A thick white roof whose ridge runs along v, with its gable open to the left face. front(s, t)
## paints the gable.
func _snow_roof(img: Image, u: float, v: float, z: float, ex: float, ey: float, rise: float, over: float, front: Callable) -> void:
	var one := _layer(img)
	var hx := ex * 0.5
	var hy := ey * 0.5
	_panel(one, _p(u - hx, v + hy, z), _p(hx, 0) - _p(-hx, 0), Vector2(0.0, -rise), func(s: float, t: float) -> Color:
		return CLEAR if t > 1.0 - absf(s - 0.5) * 2.0 else front.call(s, t))
	_add(img, one, WOOD_LINE)
	var drop := rise * over / hx
	var ridge := _p(u, v + hy + over, z + rise)
	var right := _p(u + hx + over, v + hy + over, z - drop)
	var left := _p(u - hx - over, v + hy + over, z - drop)
	var way := _p(0, -hy - over * 2.0) - _p(0, hy)
	# Boards first, then the snow a few px higher.
	var wood := _layer(img)
	_panel(wood, right, way, ridge - right, func(s: float, t: float) -> Color:
		if not _raw:
			return LOG[2]
		return PLY[2].darkened(0.14) if fposmod(t * rise, 4.0) < 1.0 or fposmod(s * 3.0 + float(int(t * rise / 4.0) % 2) * 0.5, 1.0) < 0.02 else PLY[2])
	for k in range(3):
		_line(wood, ridge + Vector2(0, k), left + Vector2(0, k), LOG[1] if k < 2 else LOG_DARK, 1)
		_line(wood, ridge + Vector2(0, k), right + Vector2(0, k), LOG[1] if k < 2 else LOG_DARK, 1)
	_add(img, wood, WOOD_LINE)
	if _raw:
		return
	var snow := _layer(img)
	var up := Vector2(0, -4)
	_panel(snow, right + up, way, ridge - right, func(s: float, t: float) -> Color:
		if t > 0.9:
			return SNOW[0]
		if t < 0.1:
			return SNOW[3]
		var h := sin(s * 9.0) * 0.05 + sin(s * 23.0) * 0.02
		return SNOW[1] if t > 0.62 + h else SNOW[2])
	for k in range(4):
		_line(snow, ridge + up + Vector2(0, k), left + up + Vector2(0, k), SNOW[0] if k < 3 else SNOW[2], 1)
		_line(snow, ridge + up + Vector2(0, k), right + up + Vector2(0, k), SNOW[0] if k < 2 else SNOW[2], 1)
	# The eave's lumps and icicles.
	for i in range(int(absf(way.x))):
		var q := right + up + way * ((float(i) + 0.5) / absf(way.x))
		var hang: int = [3, 4, 5, 4, 3, 3, 6, 4][i % 8]
		for k in range(hang):
			_put(snow, floori(q.x), floori(q.y) + k, SNOW[2] if k < 3 else SNOW[3])
	_add(img, snow, SNOW_LINE)


## A flat snow cap on anything square.
func _snow_cap(img: Image, u: float, v: float, z: float, ex: float, ey: float, h := 2) -> void:
	if not _raw:
		_obox(img, u, v, z, ex, ey, h, [SNOW[0], SNOW[1], SNOW[3]], SNOW_LINE)


## Logs laid on each other, with posts at the ends.
static func _logs_wall(right: bool, along: float, k: int, long: float) -> Color:
	if along < 1.0 or along > long - 1.0:
		return LOG_DARK if right else LOG[2]
	var pal: Color = LOG[1] if right else LOG[0]
	return pal.darkened(0.22) if k % 4 == 0 else (pal.lightened(0.1) if k % 4 == 3 else pal)


## A warm window with a frame and a snowy sill, or CLEAR outside it. d is measured from its middle.
## While it's being built there are boards nailed over it.
func _window(d: float, k: int, half: float, k0: int, k1: int) -> Color:
	if absf(d) > half or k < k0 or k > k1:
		return CLEAR
	if _raw:
		return PLY[2].darkened(0.2) if (k - k0) % 4 == 3 else PLY[1]
	if k == k0:
		return SNOW[0]
	if absf(d) > half - 0.55 or k == k1 or k == k0 + 1 or absf(d) < 0.3:
		return LOG_DARK
	return PANE[0] if k > (k0 + k1) / 2 else PANE[1]


# --- The lodge ---------------------------------------------------------------------------------

const LODGE_U := 24.0
const LODGE_V := 13.0
const LODGE_X := 20.0  # Wide, along u.
const LODGE_Y := 26.0  # Long, along v.
const DECK := 18  # Height of the balcony.
const DECK_OUT := 5.5


func _lodge(img: Image) -> void:
	var u := LODGE_U
	var v := LODGE_V
	# Ground floor in stone, with the door under the balcony.
	_obox(img, u, v, 0.0, LODGE_X, LODGE_Y, DECK, STONE, Color("#4E4A4C"), Callable(), func(right: bool, along: float, k: int) -> Color:
		var long := LODGE_Y if right else LODGE_X
		var d := along - long * 0.5
		if not right:
			if absf(d) < 2.8 and k < 13:
				if _raw:
					return PLY[2].darkened(0.2) if k % 4 == 3 else PLY[1]
				if absf(d) > 2.2 or k == 12 or absf(d) < 0.25:
					return LOG_DARK
				return PANE[0] if k > 6 and k < 11 and absf(d) > 0.8 and absf(d) < 1.8 else TRIM[1]
			var w := _window(absf(d) - 6.0, k, 1.8, 4, 11)
			if w.a > 0.0:
				return w
		else:
			for m in [-9.0, 0.0, 9.0]:
				var w := _window(d - float(m), k, 2.4, 4, 11)
				if w.a > 0.0:
					return w
		var col: Color = STONE[2] if right else STONE[1]
		return col.darkened(0.16) if k % 4 == 3 or fposmod(along + float((k / 4) % 2) * 1.6, 3.2) < 0.45 else col)
	# Balcony round the two sides in sight, on posts.
	for spot in [[15.5, 30.5], [23.0, 30.5], [38.5, 30.5], [38.5, 20.0], [38.5, 10.0], [38.5, 1.0]]:
		_post(img, _p(spot[0], spot[1]), DECK, LOG)
	_obox(img, u + DECK_OUT * 0.5, v + DECK_OUT * 0.5, DECK, LODGE_X + DECK_OUT, LODGE_Y + DECK_OUT, 2, LOG, WOOD_LINE, func(_u: float, vv: float) -> Color:
		return LOG[1] if fposmod(vv, 2.0) < 0.45 else Color("#DDA06A"))
	# Upper floor in logs.
	var z := float(DECK + 2)
	_obox(img, u, v, z, LODGE_X, LODGE_Y, 18, LOG, WOOD_LINE, Callable(), func(right: bool, along: float, k: int) -> Color:
		var long := LODGE_Y if right else LODGE_X
		var d := along - long * 0.5
		for m in ([-9.0, 0.0, 9.0] if right else [-5.0, 5.0]):
			var w := _window(d - float(m), k, 2.6, 2, 14)
			if w.a > 0.0:
				return w if _raw or k > 3 or absf(d - float(m)) > 2.0 else LOG_DARK
			if not _raw and absf(absf(d - float(m)) - 3.2) < 0.55 and k > 2 and k < 15:
				return TRIM[2] if right else TRIM[0]  # Shutters.
		return _logs_wall(right, along, k, long))
	if _phase == 3:
		_obox(img, u, v, z + 15.0, LODGE_X + 1.2, LODGE_Y + 1.2, 5, SHEETS, Color("#1D4566"), func(uu: float, vv: float) -> Color:
			return SHEETS[0].lightened(0.25) if fposmod(uu + vv, 5.0) < 0.8 else SHEETS[0])
		return
	_snow_roof(img, u, v, z + 18.0, LODGE_X, LODGE_Y, 25.0, 1.6, func(s: float, t: float) -> Color:
		# A round window under the ridge.
		var q := Vector2((s - 0.45) * 20.0, t * 25.0 / 2.0 - 4.4)
		if q.length() < 2.9 and not _raw:
			return LOG_DARK if q.length() > 2.2 or absf(q.x) < 0.3 or absf(q.y) < 0.3 else PANE[0 if q.y > 0.0 else 1]
		if t < 0.08:
			return LOG_DARK
		return LOG[1] if fposmod(s * 20.0, 2.0) < 0.5 else LOG[0])
	# Chimney.
	_obox(img, u + 4.5, v + 4.0, z + 22.0, 4.0, 4.0, 20, STONE, Color("#4E4A4C"), Callable(), func(right: bool, along: float, k: int) -> Color:
		var col: Color = STONE[2] if right else STONE[1]
		return col.darkened(0.16) if k % 4 == 3 or fposmod(along + float((k / 4) % 2), 2.0) < 0.4 else col)
	_snow_cap(img, u + 4.5, v + 4.0, z + 42.0, 4.8, 4.8)


## The balcony's rail, drawn over the cats that sleep behind it.
func _rails(img: Image) -> void:
	var z := float(DECK + 2)
	var left := LODGE_U - LODGE_X * 0.5
	var right := LODGE_U + LODGE_X * 0.5 + DECK_OUT
	var back := LODGE_V - LODGE_Y * 0.5
	var front := LODGE_V + LODGE_Y * 0.5 + DECK_OUT
	for side in range(2):
		var a := _p(left, front, z) if side == 0 else _p(right, front, z)
		var b := _p(right, front, z) if side == 0 else _p(right, back, z)
		var pal: Color = LOG[0] if side == 0 else LOG[1]
		var one := _layer(img)
		for i in range(int(b.x - a.x)):
			var q := a + (b - a) * ((float(i) + 0.5) / (b.x - a.x))
			var x := floori(q.x)
			var y := floori(q.y)
			_put(one, x, y - 1, pal)
			_put(one, x, y - 6, pal)
			_put(one, x, y - 7, SNOW[0] if side == 0 else SNOW[1])
			if i % 4 < 2:
				for k in range(2, 6):
					_put(one, x, y - k, pal.darkened(0.12))
		_add(img, one, WOOD_LINE)
		if _raw:
			continue
		# Fairy lights along the rail.
		for i in range(3, int(b.x - a.x), 6):
			var q := (a + (b - a) * ((float(i) + 0.5) / (b.x - a.x))).floor()
			_rect(img, int(q.x), int(q.y) + 1, int(q.x) + 1, int(q.y) + 2, BULBS[(i / 6) % 4])
			_hang(img, q + Vector2(0, 1))


# --- The lift ----------------------------------------------------------------------------------

func _cable_at(k: float, side: float) -> Vector2:
	var n := LIFT.size() - 1
	var i := mini(int(k * n), n - 1)
	var a: Array = LIFT[i]
	var b: Array = LIFT[i + 1]
	var f := k * n - float(i)
	var sag := 3.0 * 4.0 * f * (1.0 - f)
	return _p(lerpf(a[0], b[0], f), lerpf(a[1], b[1], f) + side * LIFT_HALF, lerpf(_height(a[0], a[1]) + float(a[2]), _height(b[0], b[1]) + float(b[2]), f) - sag)


func _masts(img: Image, cable := true) -> void:
	for side in ([-1.0, 1.0] if cable else []):
		for i in range(200):
			_line(img, _cable_at(float(i) / 200.0, side), _cable_at(float(i + 1) / 200.0, side), Color("#3B3F5C"))
	for i in range(LIFT.size() - 2, 0, -1):
		var m: Array = LIFT[i]
		var z := _height(m[0], m[1])
		_obox(img, m[0], m[1], z - 3.0, 3.0, 3.0, 4, STONE, Color("#4E4A4C"))
		_obox(img, m[0], m[1], z + 1.0, 1.4, 1.4, int(m[2]), [Color("#6FB2E6"), Color("#4386C6"), Color("#2D619C")], LINE)
		_obox(img, m[0], m[1], z + float(m[2]), 1.6, LIFT_HALF * 2.0 + 2.0, 2, TRIM, LINE)
		_snow_cap(img, m[0], m[1], z + float(m[2]) + 2.0, 1.2, LIFT_HALF * 2.0 + 1.4, 1)


## The big wheel the cable runs round, lying flat on one stout post.
func _station(img: Image, u: float, v: float, z: float, tall: int) -> void:
	_obox(img, u, v, z, 10.0, 12.0, 2, [Color("#E3DCD8"), Color("#B9B2B4"), Color("#8E8782")], Color("#4E4A4C"))
	_obox(img, u, v, z + 2.0, 3.0, 3.0, tall - 6, [Color("#6FB2E6"), Color("#4386C6"), Color("#2D619C")], LINE)
	var wheel := _layer(img)
	var at := _p(u, v, z + float(tall) - 4.0)
	_ellipse(wheel, at.x, at.y + 2.0, 10.0, 5.0, STEEL[2])
	_ellipse(wheel, at.x, at.y, 10.0, 5.0, STEEL[1])
	_ellipse(wheel, at.x, at.y, 7.0, 3.5, Color("#565E78"))
	_ellipse(wheel, at.x, at.y, 3.0, 1.5, STEEL[0])
	_add(img, wheel, LINE)


## Its roof, over the ends of the cable.
func _station_roof(img: Image, u: float, v: float, z: float, tall: int) -> void:
	if _raw:
		_obox(img, u, v, z + float(tall) - 1.0, 10.0, 12.0, 5, PLY, WOOD_LINE, func(_u: float, vv: float) -> Color:
			return PLY[2] if fposmod(vv - v, 3.0) < 0.5 else PLY[0])
		return
	_obox(img, u, v, z + float(tall) - 1.0, 10.0, 12.0, 5, TRIM, LINE, Callable(), func(right: bool, along: float, k: int) -> Color:
		if k == 4:
			return TRIM[2] if right else TRIM[1]
		return (Color("#D9D3CE") if right else Color("#FFF6EA")) if fposmod(along, 4.0) < 2.0 else (TRIM[1] if right else TRIM[0]))
	_snow_cap(img, u, v, z + float(tall) + 4.0, 10.4, 12.4, 3)


func _flag_on_top(img: Image) -> void:
	var peak: Array = PEAKS[0]
	var best := Vector2(0, 1e9)
	for i in range(-12, 13):
		for j in range(-12, 13):
			var u := float(peak[0]) + float(i) * 0.5
			var v := float(peak[1]) + float(j) * 0.5
			var q := _p(u, v, _height(u, v))
			if q.y < best.y:
				best = q
	var at := best.floor() + Vector2(0, 3)
	var one := _layer(img)
	_rect(one, int(at.x), int(at.y) - 20, int(at.x) + 1, int(at.y), LOG[1])
	for i in range(10):
		_rect(one, int(at.x) + 2 + i, int(at.y) - 20 + i / 3, int(at.x) + 2 + i, int(at.y) - 11 + i / 4, TRIM[0] if i % 5 < 3 else TRIM[1])
	_add(img, one, LINE)
	_stamp(img, ["W.W.W", ".....", ".WWW.", ".WWW."], int(at.x) + 4, int(at.y) - 17, {"W": Color.WHITE})


# --- Smaller buildings -------------------------------------------------------------------------

## The ski hire: an A-shaped cabin with its roof down to the ground.
func _a_frame(img: Image, u: float, v: float) -> void:
	# Drawn with its front on the left face, then mirrored, so u and v change places.
	var one := _layer(img)
	var keep := _c
	_c.x = float(SKI_W) - _c.x
	_snow_roof(one, v, u, 1.0, 14.0, 12.0, 36.0, 1.0, func(s: float, t: float) -> Color:
		var d := (s - 0.5) * 14.0
		var k := int(t * 36.0)
		if _raw and absf(d) < 1.9 and (k < 12 or k > 14 and k < 23):
			return PLY[2].darkened(0.2) if k % 4 == 3 else PLY[1]
		if absf(d) < 1.9 and k < 12:
			return LOG_DARK if absf(d) > 1.4 or k == 11 else (PANE[0] if k > 5 and k < 10 and absf(d) < 0.9 else TRIM[1])
		if k > 14 and k < 23 and absf(d) < 2.0:
			return LOG_DARK if absf(d) > 1.5 or k == 15 or k == 22 or absf(d) < 0.3 else PANE[0]
		return _logs_wall(true, 5.0, k, 14.0))
	_c = keep
	one.flip_x()
	img.blend_rect(one, Rect2i(0, 0, SKI_W, SKI_H), Vector2i.ZERO)
	# Skis for hire beside the door.
	for i in range(0 if _raw else 3):
		var at := _p(u + 8.0, v + 5.6 - float(i) * 1.1).floor()
		var ski := _layer(img)
		_rect(ski, int(at.x), int(at.y) - 11, int(at.x) + 1, int(at.y), [Color("#3F8FD0"), Color("#F5B82E"), Color("#6DBE5A")][i])
		_add(img, ski, LINE)


## The cocoa hut, with a giant mug on its roof.
func _cocoa_hut(img: Image, u: float, v: float) -> void:
	_obox(img, u, v, 0.0, 14.0, 12.0, 20, LOG, WOOD_LINE, Callable(), func(right: bool, along: float, k: int) -> Color:
		var long := 12.0 if right else 14.0
		if right:
			var d := along - long * 0.5
			if absf(d) < 4.4 and k > 6 and k < 17:
				if _raw:
					return PLY[2].darkened(0.2) if k % 4 == 3 else PLY[2]
				if k < 9:
					return SNOW[1]
				if absf(d) > 3.9 or k == 16:
					return LOG_DARK
				if k < 12 and fposmod(along, 2.0) > 0.6:
					return [Color("#E8523F"), Color("#FFFFFF"), Color("#5FA8DC")][int(along / 2.0) % 3]
				return INSIDE[0]
		else:
			var w := _window(along - long * 0.5, k, 2.8, 6, 15)
			if w.a > 0.0:
				return w
		return _logs_wall(right, along, k, long))
	var at := _p(u + 7.0, v - 0.6)
	if not _raw:
		_keeper(img, at + Vector2(-3, -17), 4, true)
	var roof := _layer(img)
	_hip_over(roof, u, v, 18.0, 17.0, 15.0, 17.0, func(right: bool, _along: float, up: float) -> Color:
		if _raw:
			return (PLY[2] if right else PLY[1]).darkened(0.14 if fposmod(up * 17.0, 4.0) < 1.0 else 0.0)
		if up < 0.12:
			return SNOW[3]
		return SNOW[2] if right else (SNOW[0] if up > 0.3 else SNOW[1]))
	_add(img, roof, SNOW_LINE if not _raw else WOOD_LINE)
	if not _raw:
		_mug(img, _p(u, v, 29.0).floor())


func _mug(img: Image, top: Vector2) -> void:
	var mug := _layer(img)
	# Handle, cup, cocoa, marshmallows.
	_ellipse(mug, top.x + 10.0, top.y - 8.0, 5.0, 5.5, TRIM[1])
	_ellipse(mug, top.x + 10.0, top.y - 8.0, 2.4, 3.0, SNOW[2])
	for k in range(16):
		var y := int(top.y) - k
		for x in range(-9, 9):
			var bow := roundi(3.0 * sqrt(1.0 - pow((float(x) + 0.5) / 9.0, 2.0)))
			var col: Color = TRIM[0] if x < -3 else (TRIM[1] if x < 4 else TRIM[2])
			if k > 5 and k < 10:
				col = Color("#FFF6EA") if (x + k) % 4 < 2 else col
			_put(mug, int(top.x) + x, y + bow - 1, col)
	_ellipse(mug, top.x, top.y - 16.0, 9.0, 3.6, Color("#FFF6EA"))
	_ellipse(mug, top.x, top.y - 16.0, 7.4, 2.6, Color("#7A452C"))
	_add(img, mug, LINE)
	for m in [[-4, -19], [1, -18], [-1, -21]]:
		var one := _layer(img)
		_rect(one, int(top.x) + m[0], int(top.y) + m[1], int(top.x) + m[0] + 3, int(top.y) + m[1] + 2, Color("#FFFFFF"))
		_rect(one, int(top.x) + m[0], int(top.y) + m[1] + 2, int(top.x) + m[0] + 3, int(top.y) + m[1] + 2, Color("#F6D3DC"))
		_add(img, one, Color("#8A5A5E"))


func _pond(img: Image, u: float, v: float) -> void:
	var at := _p(u, v)
	var one := _layer(img)
	if _raw:  # A pit with a ring of stones; later there's water in it.
		_ellipse(one, at.x, at.y, 31.0, 14.5, STONE[0])
		_ellipse(one, at.x, at.y + 1.0, 28.0, 12.6, Color("#7A5233"))
		_ellipse(one, at.x, at.y + 3.0, 26.0, 10.6, Color("#94673F") if _phase < 4 else Color("#5B9CCB"))
		_add(img, one, Color("#5C3A2A"))
		for i in range(26):
			var turn := Vector2.from_angle(TAU * float(i) / 26.0)
			_line(img, at + turn * Vector2(28.0, 12.6), at + turn * Vector2(31.0, 14.5), STONE[2])
		return
	_ellipse(one, at.x, at.y, 31.0, 14.5, SNOW[0])
	_ellipse(one, at.x, at.y + 1.0, 28.0, 12.6, SNOW[3])
	_ellipse(one, at.x, at.y + 2.0, 27.0, 11.7, Color("#9FD8F4"))
	_add(img, one, Color("#8FB2DC"))
	for l in [[-18, -2, 10], [-6, 6, 14], [6, -5, 12], [10, 4, 9]]:
		_line(img, at + Vector2(l[0], l[1]), at + Vector2(l[0] + l[2], l[1] - l[2] * 0.5), Color("#CFF0FD"))
		_line(img, at + Vector2(l[0] + 3, l[1]), at + Vector2(l[0] + l[2], l[1] - l[2] * 0.5 + 2), Color("#CFF0FD"))
	# Curves the skaters left.
	for i in range(60):
		var k := float(i) / 60.0 * TAU
		if i % 6 < 4:
			_put(img, floori(at.x + 15.0 * sin(k)), floori(at.y + 2.0 + 5.0 * sin(k * 2.0)), Color("#EAFAFF"))


## Little flags beside the run, red on one side and blue on the other.
func _flags(img: Image) -> void:
	for i in range(RUN.size() - 1):
		var a := Vector2(RUN[i][0], RUN[i][1])
		var b := Vector2(RUN[i + 1][0], RUN[i + 1][1])
		var side := (b - a).normalized().orthogonal() * (RUN_HALF - 0.2)
		if side.x + side.y > 0.0:
			side = -side  # Behind the run, where they hide nobody.
		for k in [0.3, 0.7]:
			var p := a.lerp(b, k) + side
			_flag(img, _p(p.x, p.y, lerpf(RUN[i][2], RUN[i + 1][2], k)).floor(), 8, TRIM[0] if i % 2 == 0 else Color("#3F8FD0"))


## A big pine with baubles, lights and a star.
func _party_tree(img: Image, u: float, v: float) -> void:
	_pine(img, u, v, 0.0, 1.35)
	var at := (_p(u, v) + Vector2(0.0, PINE_LOW * 1.35)).floor()
	for g in [[-15, 13, -17, 5], [-12, 11, -29, 4], [-8, 8, -41, 3]]:
		_string(img, at + Vector2(g[0], g[2]), at + Vector2(g[1], g[2] - 2), g[3], 0)
		var n: int = g[1] - g[0]
		for i in range(3, n - 1, 6):
			var k := float(i) / float(n)
			_hang(img, (at + Vector2(g[0], g[2]).lerp(Vector2(g[1], g[2] - 2), k) + Vector2(0.0, float(g[3]) * 4.0 * k * (1.0 - k) + 1.0)).floor())
	for b in [[-9, -12, 0], [2, -10, 1], [11, -13, 2], [-4, -23, 2], [8, -25, 0], [-8, -34, 1], [3, -37, 0], [-1, -49, 2]]:
		var one := _layer(img)
		var col: Color = [TRIM[0], GOLD[1], Color("#4C9BE0")][b[2]]
		_rect(one, int(at.x) + b[0], int(at.y) + b[1], int(at.x) + b[0] + 1, int(at.y) + b[1] + 1, col)
		_put(one, int(at.x) + b[0], int(at.y) + b[1], col.lightened(0.5))
		_add(img, one, Color("#123F41"))
	var star := _layer(img)
	_stamp(star, ["...L...", "...L...", ".LLYYY.", "..LYY..", ".LY.YY.", ".L...Y."], int(at.x) - 3, int(at.y) - 69, {"L": GOLD[0], "Y": GOLD[1]})
	_add(img, star, GOLD[4])
	_lamps.append(at + Vector2(0, -67))
	# Presents in the snow round its foot.
	for g in [[4.5, -4.0, 4.0, 5, 0], [-4.0, 5.0, 4.4, 5, 1], [1.5, 6.0, 3.4, 4, 2], [6.0, 2.5, 3.6, 6, 3]]:
		var wrap: Array = [[TRIM[0], TRIM[1], TRIM[2]], [Color("#6FB2E6"), Color("#4386C6"), Color("#2D619C")], [GOLD[0], GOLD[1], GOLD[2]], [Color("#7CC98A"), Color("#4FAE6A"), Color("#3B8C56")]][g[4]]
		var bow: Color = Color("#FFF6EA") if g[4] != 2 else TRIM[0]
		var mid := Vector2(u + float(g[0]), v + float(g[1]))
		var wide: float = g[2]
		_obox(img, mid.x, mid.y, 0.0, wide, wide, g[3], wrap, LINE, func(uu: float, vv: float) -> Color:
				return bow if absf(uu - mid.x) < 0.5 or absf(vv - mid.y) < 0.5 else wrap[0],
			func(right: bool, along: float, _k: int) -> Color:
				return bow.darkened(0.12 if right else 0.0) if absf(along - wide * 0.5) < 0.5 else wrap[2 if right else 1])


## The resort's name board beside the way in: a paw print between two snowflakes.
func _sign(img: Image, u: float, v: float) -> void:
	for d in [-6.5, 6.5]:
		_obox(img, u + d, v, 0.0, 2.0, 2.0, 15, LOG, WOOD_LINE)
	_obox(img, u, v + 0.5, 3.0, 15.0, 1.6, 11, LOG, WOOD_LINE, Callable(), func(right: bool, along: float, k: int) -> Color:
		if right:
			return TRIM[2]
		if k == 0 or k == 10 or along < 0.6 or along > 14.4:
			return Color("#FFF6EA")
		var d := Vector2((along - 7.5) * 2.0, float(k) - 4.0)
		if d.length() < 2.1 or (k == 7 and absf(absf(d.x) - 1.5) < 0.8) or (k == 6 and absf(absf(d.x) - 3.5) < 0.6):
			return Color("#FFFFFF")
		var f := Vector2(absf(along - 7.5) * 2.0 - 10.0, float(k) - 5.0)
		if (absf(f.x) < 0.6 or absf(f.y) < 0.5 or absf(absf(f.x) - absf(f.y)) < 0.4) and maxf(absf(f.x), absf(f.y)) < 2.6:
			return Color("#CFE6FA")
		return TRIM[0])
	_snow_cap(img, u, v, 15.0, 16.0, 3.0, 3)


func _snowman(img: Image, u: float, v: float) -> void:
	var at := _p(u, v).floor()
	var one := _layer(img)
	var pal := [SNOW[0], SNOW[0], SNOW[2]]
	_ball(one, at.x, at.y - 5.0, 7.0, 6.0, pal)
	_ball(one, at.x, at.y - 14.0, 5.0, 5.0, pal)
	_add(img, one, SNOW_LINE)
	var x := int(at.x)
	var y := int(at.y)
	# Cat ears, a scarf, a face.
	one = _layer(img)
	_rect(one, x - 5, y - 20, x - 3, y - 18, SNOW[0])
	_rect(one, x + 2, y - 20, x + 4, y - 18, SNOW[2])
	_add(img, one, SNOW_LINE)
	_rect(img, x - 4, y - 18, x + 3, y - 17, SNOW[0])
	_rect(img, x - 4, y - 11, x + 3, y - 10, Color("#4FAE6A"))
	_rect(img, x + 2, y - 9, x + 3, y - 6, Color("#3B8C56"))
	_rect(img, x - 3, y - 15, x - 2, y - 14, LINE)
	_rect(img, x + 1, y - 15, x + 2, y - 14, LINE)
	_rect(img, x - 1, y - 13, x + 1, y - 13, Color("#F08A3A"))
	_put(img, x - 1, y - 6, LINE)
	_put(img, x - 1, y - 3, LINE)


# --- Cats --------------------------------------------------------------------------------------

const KNITS := [
	[Color("#D9413B"), Color("#FFF6EA")], [Color("#3F8FD0"), Color("#FFE27A")], [Color("#3E9B62"), Color("#FFF6EA")],
	[Color("#F0A32E"), Color("#D9413B")], [Color("#8C5CC4"), Color("#FFD0E4")],
]


## A Santa hat on a head at (hx, hy); its tip hangs back to the left.
static func _santa_hat(img: Image, hx: int, hy: int) -> void:
	_rect(img, hx + 1, hy - 3, hx + 4, hy - 3, TRIM[0])
	_rect(img, hx - 1, hy - 2, hx + 4, hy - 2, TRIM[0])
	_rect(img, hx + 1, hy - 1, hx + 4, hy - 1, TRIM[1])
	_put(img, hx - 1, hy - 1, TRIM[1])
	_rect(img, hx - 2, hy, hx - 1, hy + 1, Color.WHITE)
	_rect(img, hx, hy, hx + 5, hy + 1, Color.WHITE)
	_rect(img, hx, hy + 1, hx + 5, hy + 1, SNOW[2])


static func _bobble_hat(img: Image, hx: int, hy: int, knit: Array) -> void:
	_rect(img, hx + 2, hy - 3, hx + 3, hy - 2, knit[1])
	_rect(img, hx + 1, hy - 1, hx + 4, hy - 1, knit[0])
	_rect(img, hx, hy, hx + 5, hy, knit[0])
	_rect(img, hx, hy + 1, hx + 5, hy + 1, knit[1])


## Knits a jumper over a sitting cat. Call it before the head is drawn, and _roll_neck after it.
static func _jumper_sitting(img: Image, knit: Array) -> void:
	var edge := Color(knit[0]).darkened(0.24)
	for y in range(9, 16):
		for x in range(8, 18):
			if img.get_pixel(x, y).a < 0.5 or (y == 15 and x < 14):
				continue
			var col: Color = knit[1] if y == 13 and x % 2 == 0 and x < 14 else knit[0]
			img.set_pixel(x, y, edge if y == (15 if x > 13 else 14) or (x == 14 and y > 12) else col)


static func _roll_neck(img: Image, hx: int, hy: int, knit: Array) -> void:
	_rect(img, hx, hy + 6, hx + 5, hy + 6, Color(knit[0]).lightened(0.16))
	_rect(img, hx, hy + 7, hx + 5, hy + 7, Color(knit[0]).darkened(0.24))


## The sheets the island's cats are drawn from, and how the cat holds itself in each of their columns:
## w on all fours, s sitting, u upright, l curled up, r on its back, t stretching or leaping, h only a head.
const WARDROBE := [
	["cats", "wwwwwwwwwwsslw"], ["cat_actions", "ssssssssssssss"], ["cat_meals", "ssssssswwuusss"],
	["cat_play", "lltttttsswwwsr"], ["cat_orchard", "uuuuuuuuuuuuuu"], ["cat_fun", "hhhsuuuuuurrss"],
]
const INK := Color("#2A1F1A")


## Every pose of the island's cats once more, dressed for winter: first in a jumper, then in a Santa
## hat, then in both. It's drawn over the sheets as they are, so it follows any change made to them.
func _make_outfits() -> Image:
	var tall := CAT_H * CATS.size()
	var out := Image.create(CAT_W * 14, tall * WARDROBE.size() * 3, false, Image.FORMAT_RGBA8)
	for look in range(3):
		for i in range(WARDROBE.size()):
			var sheet := Image.load_from_file(ProjectSettings.globalize_path(DIR + WARDROBE[i][0] + ".png"))
			sheet.convert(Image.FORMAT_RGBA8)
			for col in range(14):
				var first := sheet.get_region(Rect2i(col * CAT_W, 0, CAT_W, CAT_H))
				for row in range(CATS.size()):
					var img := sheet.get_region(Rect2i(col * CAT_W, row * CAT_H, CAT_W, CAT_H))
					if look != 1:
						_knit(img, first, WARDROBE[i][1][col], KNITS[row])
					if look != 0:
						_put_on_hat(img)
					out.blit_rect(img, Rect2i(0, 0, CAT_W, CAT_H), Vector2i(col * CAT_W, (look * WARDROBE.size() + i) * tall + row * CAT_H))
	return out


## Knits a jumper over a cat, up to a roll neck right under the chin. `first` is the same pose of the first
## cat, whose colours tell its body from its collar and from what it holds. Neck, hem and cuffs are in the
## jumper's own colour, so they never pass for fur.
func _knit(img: Image, first: Image, pose: String, knit: Array) -> void:
	if pose == "h":
		return
	var p := _cat_palette(CATS[0])
	var neck := Rect2i()  # Where its collar is.
	for y in range(CAT_H):
		for x in range(CAT_W):
			if _same(first.get_pixel(x, y), p["collar"]):
				neck = Rect2i(x, y, 1, 1) if not neck.has_area() else neck.merge(Rect2i(x, y, 1, 1))
	var head := _head_of(first)
	if pose == "l":
		neck = Rect2i(13, 13, 5, 1)
	elif not neck.has_area():  # Hidden behind its head.
		neck = Rect2i(head.x + 1, head.y + 6, 4, 1)
	var fur := [p["fur"], p["dark"], p["mark"], p["belly"], Color("#FFD84A")]
	var on := {}
	for y in range(CAT_H):
		for x in range(6 if pose == "l" else 8, CAT_W):
			var c := first.get_pixel(x, y)
			if c.a < 0.9 or not fur.any(_same.bind(c)):
				continue
			if y < neck.position.y and x >= neck.position.x - (1 if pose != "u" else 2):
				continue  # The head, and paws held up beside it.
			if y == neck.position.y and x > neck.end.x:
				continue
			var low := 15
			match pose:
				"w": low = 15 if x > 13 and x < 18 else 12
				"s": low = 15 if x > 13 else 14
				"u": low = neck.position.y + (5 if neck.position.y > 6 else 4)
				"l": low = 14
				"r": low = 15
				"t": low = 14
			if y <= low:
				on[Vector2i(x, y)] = true
	var edge := Color(knit[0]).darkened(0.24)
	var band := neck.position.y + (2 if pose == "w" else 3)
	for at: Vector2i in on:
		var below := at + Vector2i(0, 1)
		var hem := not on.has(below) and not _same(first.get_pixelv(below), INK) or at.x == 8 and pose != "l"
		var dot := at.y == band and at.x % 2 == 0 and at.x < 14
		img.set_pixelv(at, edge if hem else (knit[1] if dot else knit[0]))
	for x in range(neck.position.x - 1, neck.end.x + 1):
		for k in range(2):
			var at := Vector2i(x, neck.position.y + k)
			if first.get_pixelv(at).a > 0.9 and not _same(first.get_pixelv(at), INK):
				img.set_pixelv(at, Color(knit[0]).lightened(0.16) if k == 0 else edge)


static func _same(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) < 0.02


static func _is_ink(img: Image, x: int, y: int) -> bool:
	return x >= 0 and x < CAT_W and img.get_pixel(x, y).a > 0.9 and _same(img.get_pixel(x, y), INK)


## Where a cat's head begins: its left ear, one row below the tip. Found by the line between the ears.
static func _head_of(img: Image) -> Vector2i:
	for y in range(CAT_H):
		for x in range(CAT_W - 6):
			for wide in [5, 4]:  # A head lying down is a little narrower.
				if _is_ink(img, x - 1, y) and not _is_ink(img, x, y) and not _is_ink(img, x + wide, y) and _is_ink(img, x + wide + 1, y) \
						and range(1, wide).all(func(k: int) -> bool: return _is_ink(img, x + k, y)):
					return Vector2i(x, y + 1)
	# One ear turned aside: go by the other one.
	for y in range(CAT_H):
		for x in range(CAT_W - 6):
			if _is_ink(img, x - 1, y) and not _is_ink(img, x, y) and range(1, 5).all(func(k: int) -> bool: return _is_ink(img, x + k, y)):
				return Vector2i(x, y + 1)
	return Vector2i(-1, -1)


func _put_on_hat(img: Image) -> void:
	var at := _head_of(img)
	if at.x < 0:
		return
	var hat := _layer(img)
	_santa_hat(hat, at.x, at.y)
	var line := hat.duplicate() as Image
	_outline(line, INK)
	for y in range(CAT_H):
		for x in range(CAT_W):
			if hat.get_pixel(x, y).a > 0.5:
				img.set_pixel(x, y, hat.get_pixel(x, y))
			elif line.get_pixel(x, y).a > 0.5 and img.get_pixel(x, y).a < 0.9:
				img.set_pixel(x, y, INK)


## Skiing down to the right. The feet are at (19, 27).
func _make_ski_cats() -> Image:
	var sheet := Image.create(40 * 6, 36 * CATS.size(), false, Image.FORMAT_RGBA8)
	for row in range(CATS.size()):
		for col in range(6):
			var img := Image.create(40, 36, false, Image.FORMAT_RGBA8)
			_skier(img, _cat_palette(CATS[row]), row, col)
			sheet.blit_rect(img, Rect2i(0, 0, 40, 36), Vector2i(col * 40, row * 36))
	return sheet


## One ski with its tip turned up, from its tail at (x, y).
func _ski(img: Image, x: int, y: int, col: Color, flat: bool) -> void:
	var one := _layer(img)
	for i in range(21):
		var yy := y + (i / 2 if not flat else i / 5)
		_rect(one, x + i, yy, x + i, yy + 1, col)
		_put(one, x + i, yy, col.lightened(0.25))
	var end := y + (10 if not flat else 4)
	_rect(one, x + 21, end - 1, x + 21, end, col)
	_rect(one, x + 22, end - 2, x + 22, end - 1, col)
	_add(img, one, LINE)


func _skier(img: Image, p: Dictionary, row: int, col: int) -> void:
	var fur: Color = p["fur"]
	var knit: Array = KNITS[(row + 1) % 5]
	var ski: Color = [TRIM[0], GOLD[1], Color("#3F8FD0"), Color("#6DBE5A"), Color("#E87AB0")][row]
	var skate := col >= 4
	var scarf: Color = knit[1] if row != 4 else Color("#3E9B62")  # Cream would pass for fur on a white cat.
	var duck: int = [0, 1, 2, 1, 0, 0][col]
	var x := 13
	var y := 8 + duck
	if not skate:
		_ski(img, 12, 20 if col != 3 else 23, ski.darkened(0.28), col == 3)
	var body := _layer(img)
	for pt in [Vector2i(3, 13), Vector2i(2, 13), Vector2i(1, 12), Vector2i(0, 11), Vector2i(0, 10)]:
		_put(body, x + pt.x, y + pt.y, fur)
	# Legs, jumper, head, scarf.
	var trousers := Color("#3C4A78")
	_rect(body, x + 4, y + 12, x + 9, y + 14, trousers)
	_rect(body, x + 4, y + 13, x + 5, 25, trousers.darkened(0.2))
	_rect(body, x + 8, y + 13, x + 9, 25 if col != 5 else 22, trousers)
	_rect(body, x + 4, y + 7, x + 9, y + 12, knit[0])
	_rect(body, x + 4, y + 10, x + 9, y + 10, knit[1])
	_rect(body, x + 4, y + 7, x + 4, y + 12, knit[0].darkened(0.18))
	_cat_head(body, p, x + 5, y, "smile" if col == 2 or col == 5 else "open")
	_rect(body, x + 5, y + 6, x + 10, y + 7, scarf)
	var wave := col % 2
	_rect(body, x + 2, y + 7, x + 4, y + 7, scarf)
	_rect(body, x, y + 6 + wave, x + 1, y + 7 + wave, scarf)
	if row % 2 == 0:
		_santa_hat(body, x + 5, y)
	else:
		_bobble_hat(body, x + 5, y, knit)
	_add(img, body, Color("#2A1F1A"))
	var poles := Color("#4A4F68")
	if skate:
		_rect(img, x + 10, y + 9, x + 12, y + 10, fur)
		_rect(img, x + 3, 26, x + 7, 26, STEEL[1])
		_rect(img, x + 7, 26 if col == 4 else 23, x + 11, 26 if col == 4 else 23, STEEL[1])
		return
	_ski(img, 7, 22 if col != 3 else 25, ski, col == 3)
	match col:
		2: _line(img, Vector2(x + 9, y + 11), Vector2(x - 4, y + 8), poles)
		3: _line(img, Vector2(x + 13, y + 9), Vector2(x + 17, y + 17), poles)
		_: _line(img, Vector2(x + 13, y + 9), Vector2(x + 11 - col * 3, y + 18), poles)
	_rect(img, x + 8, y + 10, x + (12 if col != 2 else 9), y + 11, knit[0].darkened(0.18))
	_rect(img, x + (12 if col != 2 else 9), y + 9, x + (13 if col != 2 else 10), y + 11, fur)


## Chairs of the lift; every other passenger wears a Santa hat.
func _make_chairs() -> Image:
	var sheet := Image.create(28 * 6, 40, false, Image.FORMAT_RGBA8)
	var keep := _c
	for col in range(6):
		var img := Image.create(28, 40, false, Image.FORMAT_RGBA8)
		_c = Vector2(14, 34)
		var bar := _layer(img)
		_rect(bar, 13, 0, 14, 11, STEEL[1])
		for end in [_p(0.0, 2.6, 2.0), _p(0.0, -2.6, 2.0)]:
			var side := floori(end.x)
			var turn := 12 if side < 14 else 9
			_line(bar, Vector2(13, 11), Vector2(side, turn + 3), STEEL[1])
			_rect(bar, side, turn + 3, side, floori(end.y), STEEL[1])
		_obox(img, 0.0, 0.0, 0.0, 4.0, 5.6, 2, [Color("#6FB2E6"), Color("#4386C6"), Color("#2D619C")], LINE)
		_add(img, bar, LINE)
		if col > 0:
			var p := _cat_palette(CATS[col - 1])
			var cat := Image.create(CAT_W, CAT_H, false, Image.FORMAT_RGBA8)
			_cat_sit_body(cat, p, 1, false, false)
			_jumper_sitting(cat, KNITS[(col + 2) % 5])
			_cat_head(cat, p, 12, 4, "smile" if col % 2 == 0 else "open")
			_roll_neck(cat, 12, 4, KNITS[(col + 2) % 5])
			if col % 2 == 1:
				_santa_hat(cat, 12, 4)
			else:
				_bobble_hat(cat, 12, 4, KNITS[(col + 2) % 5])
			_outline(cat, Color("#2A1F1A"))
			cat.flip_x()  # Up the mountain is to the left.
			img.blend_rect(cat, Rect2i(0, 0, CAT_W, CAT_H), Vector2i(1, 14))
		sheet.blit_rect(img, Rect2i(0, 0, 28, 40), Vector2i(col * 28, 0))
	_c = keep
	return sheet


## Cats asleep under a blanket on a deck chair that lies along u. The chair's middle is at (20, 26).
func _make_naps() -> Image:
	var sheet := Image.create(80, 32 * CATS.size(), false, Image.FORMAT_RGBA8)
	var keep := _c
	for row in range(CATS.size()):
		for col in range(2):
			var img := Image.create(40, 32, false, Image.FORMAT_RGBA8)
			_c = Vector2(20, 25)
			_obox(img, 0.0, 0.0, 1.0, 9.0, 5.0, 2, [Color("#FFF6EA"), LOG[0], LOG[1]], WOOD_LINE)
			var p := _cat_palette(CATS[row])
			var knit: Array = KNITS[(row + 3) % 5]
			var one := _layer(img)
			# The body is a round hump under the blanket, one px higher when breathing in.
			_ball(one, 16.0, 19.0 - col * 0.5, 7.5, 4.6 + col * 0.5, [knit[0].lightened(0.14), knit[0], knit[0].darkened(0.16)])
			for x in range(9, 24, 4):
				for y in range(12, 25):
					if one.get_pixel(x, y).a > 0.5:
						one.set_pixel(x, y, knit[1])
			_add(img, one, Color("#2A1F1A"))
			var head := _layer(img)
			_cat_head(head, p, 20, 16, "shut")
			if row % 2 == 1:
				_santa_hat(head, 20, 16)
			_add(img, head, Color("#2A1F1A"))
			sheet.blit_rect(img, Rect2i(0, 0, 40, 32), Vector2i(col * 40, row * 32))
	_c = keep
	return sheet
