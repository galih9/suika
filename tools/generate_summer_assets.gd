extends "res://tools/generate_ski_assets.gd"

## Generates the art of the Summer Melon Island, the fourth grand building (20x20 tiles, all on water).
## Run from the project folder:
##   godot --headless --path . --script res://tools/generate_summer_assets.gd
## It writes to res://assets/merge, or to the folder given with -- --out=/some/folder. With
## -- --only=summer_3.png,summer_lava.png it only draws those.
##
## summer_1.png, summer_2.png  640x470: the building site: a sandbank, then the island with its shells.
## summer_3.png                640x470: the open island by day (the bonfire isn't lit).
## summer_N_depth.png          how near each pixel is (u + v), to put cats behind or in front of things
##                             (see shaders/grand_depth.gdshader).
## summer_3_foam.png           4 steps of the surf round the open island, one below the other.
## night/summer_3.png          what shines on it in the dark.
## summer_lava.png             8 frames of the lava boiling in the crater.
## summer_smoke.png            32 frames of the smoke over the crater, 8 in a row.
## summer_smoke_glow.png       the light of the lava on that smoke, frame by frame.
## summer_lava_light.png       3 sizes of the light round the crater, to add to what's under it.
## summer_dancers.png, summer_ball.png, summer_fire.png, summer_torch.png: see below.

const SUM_W := 640
const SUM_H := 470
const HALF := 80.0

const SAND := [Color("#FCEBB8"), Color("#F8E0A0"), Color("#EFCF88"), Color("#DDB56C"), Color("#C49A58")]
const TURF := [Color("#A9E063"), Color("#98D556"), Color("#7CBF46"), Color("#5A9C38")]
const RIND := [Color("#4FA648"), Color("#3B8C40"), Color("#2C7038"), Color("#1F5530")]  # The dark stripes of a melon.
const RIND_PALE := [Color("#C3EC7C"), Color("#9FDA5E"), Color("#7CC24C"), Color("#5BA23E")]
const RIND_LINE := Color("#173A26")
const FLESH := [Color("#FF8A8F"), Color("#F9566A"), Color("#DB3854")]
const SEED := Color("#4A1626")
const BASALT := [Color("#BFA792"), Color("#9C8578"), Color("#7A6664"), Color("#594B52")]
const LAVA := [Color("#FFF2A8"), Color("#FFC24A"), Color("#FF8B34"), Color("#EE5A2C"), Color("#B8392B")]
const LAVA_STEPS := 8  # Frames of the boiling lava.
const LAVA_AT := Vector2i(297, 120)
const LAVA_SIZE := Vector2i(44, 24)
const SMOKE := [Color("#FBF4F2"), Color("#E3DAE2"), Color("#C3B7C8"), Color("#A093AC")]
const SMOKE_STEPS := 32
const SMOKE_SIZE := Vector2i(96, 128)
const SMOKE_FOOT := Vector2(40.0, 120.0)  # Where it leaves the lava.
const PUFFS := 16
const LIGHT_SIZE := Vector2i(200, 132)
const STRAW := [Color("#FBE08A"), Color("#EDC562"), Color("#D2A144"), Color("#A87830")]
const STRAW_LINE := Color("#5A3A1A")
const CANE := [Color("#EBCB84"), Color("#D3A95E"), Color("#A87E42"), Color("#7C5A30")]
const WHITE_WALL := [Color("#FFF8E8"), Color("#FFF1DC"), Color("#DCCFC4")]
const BLUE := [Color("#5FB4EA"), Color("#3E9BE0"), Color("#2A6FB4")]
const LEAF_1 := [Color("#C6EE86"), Color("#86CE5A"), Color("#52A548"), Color("#35803F"), Color("#1F5A34")]
const LEAF_2 := [Color("#A6E88C"), Color("#5EC06A"), Color("#369A5A"), Color("#23754C"), Color("#174C38")]

const VOLCANO := Vector2(-31.0, -31.0)
const TOP := 166.0
const RIM := 9.0  # Radius of the crater.
## Bubbles that rise in the crater: where, how big they get, and when in the round they do.
const BUBBLES := [[-3.5, -4.0, 2.2, 0.0], [3.0, -5.0, 1.8, 0.4], [-5.5, 1.5, 1.9, 0.62], [0.5, 0.0, 2.6, 0.25], [5.0, 0.5, 1.7, 0.8], [-1.0, 5.0, 2.0, 0.5], [3.5, 4.5, 2.1, 0.1], [-6.0, -2.0, 1.4, 0.35], [0.0, -7.0, 1.5, 0.7]]
const DANCE := Vector2(45.0, -36.0)
const DANCE_R := 14.5
const FIRE_AT := Vector2(42.0, 46.0)
const WAYS := [
	[[-9.0, 46.0], [-5.0, 37.0], [10.0, 36.0], [24.0, 31.0], [36.0, 20.0], [40.0, 4.0], [41.0, -14.0], [43.0, -24.0]],
	[[30.0, 27.0], [38.0, 38.0]],
	[[-9.0, 44.0], [-40.0, 41.0]],
]

## Where light comes from at night (see NIGHT_LIGHTS).
const SUMMER_LIGHTS := [
	[42.0, 46.0, 8.0, 84.0], 
	[31.0, -49.0, 20.0, 34.0], [59.0, -49.0, 20.0, 34.0], [31.0, -23.0, 20.0, 34.0], [59.0, -23.0, 20.0, 34.0], [45.0, -36.0, 4.0, 66.0],
	[29.0, 9.0, 16.0, 40.0], [46.0, -6.0, 14.0, 40.0], [27.0, 20.0, 10.0, 36.0], [24.0, 55.0, 12.0, 36.0], [40.0, 4.0, 2.0, 40.0],
	[-9.0, 41.0, 18.0, 40.0], [-41.0, 40.0, 14.0, 38.0], [-9.0, 77.0, 14.0, 30.0], [-49.0, 77.0, 14.0, 30.0], [-28.0, 46.0, 14.0, 34.0], [-61.0, 26.0, 66.0, 40.0],
	[10.0, 38.0, 14.0, 34.0],
]

var _dir := ""
var _lava_step := 0
var _near: Image  # The depth picture that goes with the one being drawn.


func _init() -> void:
	super()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_dir = arg.substr(6)
	if _dir.is_empty():
		_dir = ProjectSettings.globalize_path("res://assets/merge")
	_c = Vector2(SUM_W * 0.5, SUM_H - SUM_W * 0.25)
	for i in range(3):
		_phase = i + 1
		if _wanted("summer_%d" % _phase):
			var art := _make_summer()
			var surf: Array = range(4).map(_surf_in_sight)
			if _phase < 3:  # The surf only moves once the island is open.
				art.blend_rect(surf[0], Rect2i(0, 0, SUM_W, SUM_H), Vector2i.ZERO)
			else:
				var foam := Image.create(SUM_W, SUM_H * 4, false, Image.FORMAT_RGBA8)
				for step in range(4):
					foam.blit_rect(surf[step], Rect2i(0, 0, SUM_W, SUM_H), Vector2i(0, step * SUM_H))
				_store(foam, "summer_3_foam")
			_store(art, "summer_%d" % _phase)
			_near.convert(Image.FORMAT_L8)
			_store(_near, "summer_%d_depth" % _phase)
	_phase = 3
	for part in [["night/summer_3", _summer_night], ["summer_lava", _make_lava], ["summer_smoke", _make_smoke.bind(false)], ["summer_smoke_glow", _make_smoke.bind(true)], ["summer_lava_light", _make_lava_light], ["summer_fire", _make_fire], ["summer_torch", _make_torch_flames], ["summer_dancers", _make_dancers], ["summer_ball", _make_ball]]:
		if _wanted(part[0]):
			_store((part[1] as Callable).call(), part[0])
	print("Summer Melon Island art written to ", _dir)


func _wanted(file_name: String) -> bool:
	return _only.is_empty() or _only.has(file_name + ".png")


func _store(img: Image, file_name: String) -> void:
	img.save_png(_dir.path_join(file_name + ".png"))


## The surf, but not where something stands in front of it.
func _surf_in_sight(step: int) -> Image:
	var img := _surf(step)
	for y in range(SUM_H):
		for x in range(SUM_W):
			if _near.get_pixel(x, y).r > 0.04:
				img.set_pixel(x, y, CLEAR)
	return img


# --- The lie of the land -----------------------------------------------------------------------

## How far a point is from the edge of a box with round corners: negative inside.
static func _round_box(p: Vector2, half: Vector2, r: float) -> float:
	var q := p.abs() - half + Vector2(r, r)
	return q.max(Vector2.ZERO).length() + minf(maxf(q.x, q.y), 0.0) - r


## How far inland a point is; negative out at sea.
func _inland(u: float, v: float) -> float:
	var p := Vector2(u, v)
	var d := -_round_box(p, Vector2(68.0, 68.0), 34.0)
	d += 3.4 * _rough.get_noise_2d(u * 0.5, v * 0.5) * 2.0 + 1.6 * sin(p.angle() * 7.0 + 0.6)
	if _phase == 1:  # Only a bank of sand so far.
		return minf(d - 15.0 + 9.0 * _rough.get_noise_2d(u * 0.35 + 70.0, v * 0.35), 60.0)
	var bay := _round_box(p - Vector2(-28.0, 74.0), Vector2(25.0, 27.0), 9.0)
	return minf(d, bay + 0.9 * sin(u * 0.5))


## Where the grass starts, measured inland.
func _turf_line(u: float, v: float) -> float:
	var wide := 9.0 + 26.0 * smoothstep(52.0, 84.0, u + v) + 14.0 * smoothstep(38.0, 48.0, u) * smoothstep(-14.0, -4.0, v)
	return wide + 2.2 * sin(u * 0.33 + v * 0.21) + 1.4 * sin(v * 0.5 - u * 0.2)


func _cone_z(u: float, v: float) -> float:
	var p := Vector2(u, v) - VOLCANO
	var a := p.angle()
	var r := p.length()
	var wide := 37.0 + 2.4 * sin(a * 3.0 + 1.0) + 1.8 * sin(a * 8.0 + 2.0)
	if r >= wide:
		return 0.0
	var ridge := 1.0 + 0.10 * sin(a * 11.0 + r * 0.12) + 0.16 * _rough.get_noise_2d(cos(a) * 30.0 + u * 0.4, sin(a) * 30.0 + v * 0.4)
	var k := 1.0 - r / wide
	var z := TOP * pow(k, 1.3) * lerpf(1.0, ridge, smoothstep(0.0, 0.25, k) * smoothstep(7.0, 18.0, r))
	if _phase == 2:
		z = minf(z, 104.0)
		var step := 26.0
		return (floorf(z / step) + smoothstep(0.55, 1.0, fposmod(z, step) / step)) * step
	# Lava boils in the crater, but the rim is closed all round: it never runs out.
	if r < RIM + 1.0:
		var rim := TOP * pow(1.0 - RIM / wide, 1.3)
		return lerpf(TOP * pow(1.0 - RIM / 37.0, 1.3) - 6.0, rim, smoothstep(RIM - 2.0, RIM - 0.6, r))
	return z


func _ground_z(u: float, v: float) -> float:
	var d := _inland(u, v)
	if d <= 0.0:
		return 0.0
	var z := 2.0 * smoothstep(0.0, 5.0, d)
	if _phase == 1:
		return z + 5.0 * smoothstep(16.0, 34.0, d)
	z += 3.0 * smoothstep(0.0, 0.8, d - _turf_line(u, v))
	var hill := _cone_z(u, v)
	return z + hill


static func _speck(u: float, v: float, one_in: int) -> int:
	return posmod(hash(Vector2i(floori(u * 1.3), floori(v * 1.3))), one_in)


func _land_color(u: float, v: float, z: float) -> Color:
	var hill := _cone_z(u, v)
	if hill > 1.2 and _phase > 1:
		return _volcano_color(u, v, z)
	var d := _inland(u, v)
	var p := Vector2(u, v)
	var tile := posmod(floori((u + HALF) / 8.0) + floori((v + HALF) / 8.0), 2)
	if _phase == 1:
		return _wild_sand(u, v, d, tile)
	var turf := d - _turf_line(u, v)
	# The dancing ground: a round mat of woven palm leaves with a border.
	var far := p.distance_to(DANCE)
	if far < DANCE_R and _phase == 3:
		if far > DANCE_R - 0.7:
			return Color("#8A5A30")
		if far > DANCE_R - 2.6:
			return FLESH[1] if fposmod((p - DANCE).angle() / TAU * 28.0, 1.0) < 0.5 else Color("#FFF1DC")
		if far > DANCE_R - 3.2:
			return Color("#8A5A30")
		var a := floori(u / 2.6)
		var b := floori(v / 2.6)
		if posmod(a + b, 2) == 0:
			return CANE[1] if fposmod(u, 1.3) < 0.4 else CANE[0]
		return CANE[1].lightened(0.05) if fposmod(v, 1.3) < 0.4 else CANE[0].lightened(0.12)
	var way := 1e9
	for w in WAYS:
		way = minf(way, _near_path(p, w))
	if way < 3.2 and d > 1.0:
		if _phase == 2:
			return _earth(u, v)
		# Round stepping slabs in sand.
		if way > 2.8:
			return SAND[3]
		var q := Vector2(fposmod(u + 1.7 * float(posmod(floori(v / 3.0), 2)), 3.4) - 1.7, fposmod(v, 3.0) - 1.5)
		if q.length() < 1.35:
			return [Color("#E8DCCB"), Color("#F4EADB"), Color("#D9C9B8")][_speck(floorf((u + 1.7 * float(posmod(floori(v / 3.0), 2))) / 3.4) * 5.0, floorf(v / 3.0) * 5.0, 3)]
		return SAND[2]
	if turf > 0.0:
		if turf < 0.9:
			return TURF[3]
		if _phase == 2:
			var patch := _rough.get_noise_2d(u * 0.8 + 20.0, v * 0.8)
			if patch < 0.12:
				return _earth(u, v)
		var h := _speck(u, v, 47)
		if h == 0:
			return TURF[2]
		if h == 1 and _phase == 3 and _speck(v, u, 3) == 0:
			return [Color("#FFFFFF"), Color("#FF9FC2"), Color("#FFE66B")][_speck(u + 9.0, v, 3)]
		return TURF[tile]
	return _beach(u, v, d, tile)


func _beach(u: float, v: float, d: float, tile: int) -> Color:
	if d < 1.1:
		return SAND[4].lerp(SAND[3], 0.4)
	if d < 2.6 + 0.6 * sin(u * 0.8 + v * 0.5):
		return SAND[3]
	var h := _speck(u, v, 61)
	if h == 0:
		return SAND[3]
	if h == 1 and _speck(v, u, 5) == 0:
		return Color("#FF9A8A")  # A shell.
	# Ripples the wind left.
	if fposmod(u + v * 0.35 + 1.4 * sin(v * 0.28), 9.0) < 0.5 and _rough.get_noise_2d(u, v) > 0.05:
		return SAND[2]
	return SAND[0] if tile == 0 else SAND[1]


func _wild_sand(u: float, v: float, d: float, tile: int) -> Color:
	var n := _rough.get_noise_2d(u * 0.7, v * 0.7 + 30.0)
	if d < 6.0 + n * 14.0:
		return SAND[4].lerp(SAND[3], 0.35) if d < 1.4 else SAND[3]  # Still wet.
	if d > 18.0 and n > 0.22:
		return SAND[2]
	return _beach(u, v, d, tile)


func _volcano_color(u: float, v: float, z: float) -> Color:
	var p := Vector2(u, v) - VOLCANO
	var r := p.length()
	var gu := (_cone_z(u + 1.2, v) - _cone_z(u - 1.2, v)) / 2.4
	var gv := (_cone_z(u, v + 1.2) - _cone_z(u, v - 1.2)) / 2.4
	var n := Vector3(-gu, -gv, 2.4).normalized()
	var at := Vector2((u - v) * 2.0, u + v - z)
	var chip := _chips.get_noise_2d(at.x + at.y * 0.2, at.y * 0.55)
	var light := n.dot(Vector3(-0.42, 0.62, 0.66)) + chip * 0.2
	if _phase == 2:
		if Vector2(gu, gv).length() < 1.0:
			return _earth(u, v)
		return BASALT[0 if light > 0.62 else (1 if light > 0.28 else (2 if light > -0.1 else 3))]
	if r < RIM - 1.7:
		return _lava_color(p)
	var tone := 0 if light > 0.66 else (1 if light > 0.36 else (2 if light > 0.0 else 3))
	# Its foot is green and striped like a melon, rock above, warm round the crater.
	var green := 112.0 + 26.0 * _rough.get_noise_2d(p.angle() * 26.0, 5.0) + 10.0 * chip
	if z < green and r > RIM + 3.0:
		var stripe := fposmod(p.angle() / TAU * 21.0 + 0.13 * sin(z * 0.3) + 0.05 * sin(z * 0.9 + p.angle() * 9.0), 1.0)
		return RIND[tone] if stripe < 0.42 else RIND_PALE[tone]
	# The glow of the lava on the inside of the rim.
	return BASALT[tone].lerp(LAVA[2], 0.45) if r < RIM + 0.4 else BASALT[tone]


## The lava in the crater: bright where it boils, with a darker skin round the edge. `p` is from the middle.
func _lava_color(p: Vector2) -> Color:
	var time := float(_lava_step) / float(LAVA_STEPS)
	for b in BUBBLES:
		var k := fposmod(time + float(b[3]), 1.0)
		var size := float(b[2])
		var q := p - Vector2(b[0], b[1])
		var far := q.length()
		if k < 0.7:  # A dome that swells up, lit from the left.
			var now := size * (0.35 + 0.65 * k / 0.7)
			if far < now:
				if far > now - 0.55:
					return LAVA[3]
				return LAVA[0] if (q - Vector2(-0.3, 0.1) * now).length() < now * 0.45 else LAVA[1]
		elif absf(far - size * (0.9 + 1.6 * (k - 0.7))) < 0.4:  # It has burst: a ring runs out.
			return LAVA[0]
	var skin := sin(p.x * 0.9 + sin(p.y * 0.7 + time * TAU) * 0.9) + sin(p.y * 1.1 - sin(p.x * 0.6 - time * TAU) * 0.8)
	skin += maxf(p.length() - RIM + 4.0, 0.0) * 0.35
	return LAVA[4] if skin > 1.75 else (LAVA[3] if skin > 1.0 else (LAVA[2] if skin > -0.7 else LAVA[1]))


## Every frame of the lava, cut out of the island: the same place in each (its top left corner is LAVA_AT).
func _make_lava() -> Image:
	var sheet := Image.create(LAVA_SIZE.x * LAVA_STEPS, LAVA_SIZE.y, false, Image.FORMAT_RGBA8)
	for step in range(LAVA_STEPS):
		_lava_step = step
		var one := Image.create(SUM_W, SUM_H, false, Image.FORMAT_RGBA8)
		_land(one)
		for y in range(LAVA_SIZE.y):
			for x in range(LAVA_SIZE.x):
				var col := one.get_pixel(LAVA_AT.x + x, LAVA_AT.y + y)
				if _is_any(col, LAVA):
					sheet.set_pixel(step * LAVA_SIZE.x + x, y, col)
	_lava_step = 0
	return sheet


## The island itself, column by column from the front to the back.
func _land(img: Image) -> void:
	var one := _layer(img)
	var ridge := _layer(img)
	for x in range(SUM_W):
		var half := (float(x) + 0.5 - _c.x) * 0.5
		var low := SUM_H
		var s := 160.0
		var hidden := 0
		while s > -160.0:
			var u := (s + half) * 0.5
			var v := (s - half) * 0.5
			s -= 0.5
			if absf(u) > HALF or absf(v) > HALF or _inland(u, v) <= 0.0:
				continue
			var z := _ground_z(u, v)
			var y := floori(_c.y + s - z)
			if y >= low:
				hidden += 1
				continue
			var top := _land_color(u, v, z)
			for yy in range(maxi(y, 0), mini(low, y + 2 + (24 if z > 12.0 else 3))):
				_put(one, x, yy, top if yy < y + 2 or z > 12.0 else (Color("#B98850") if z > 3.0 else SAND[4]))
			if hidden > 4 and z > 30.0:
				_put(ridge, x, low - 1, BASALT[3] if z > 90.0 else RIND[3])
			hidden = 0
			low = y
	one.blend_rect(ridge, Rect2i(0, 0, SUM_W, SUM_H), Vector2i.ZERO)
	_fill_gaps(one)
	# A dark line round the mountain against the sky and the sea, a sandy one round the beach.
	var line := one.duplicate() as Image
	_outline(line, Color("#2E2036"))
	for y in range(SUM_H):
		for x in range(SUM_W):
			if one.get_pixel(x, y).a < 0.5 and line.get_pixel(x, y).a > 0.5:
				var tall := y < _c.y - 20.0 and absf(float(x) - _c.x) < 112.0 and one.get_pixel(x, mini(y + 1, SUM_H - 1)).get_luminance() < 0.62
				line.set_pixel(x, y, Color("#2E2036") if tall else Color("#A67C44"))
	img.blend_rect(line, Rect2i(0, 0, SUM_W, SUM_H), Vector2i.ZERO)


## Clear shallow water in bands; the sea's own tiles show through it.
func _shallows(img: Image) -> void:
	_paint_ground(img, func(u: float, v: float) -> Color:
		if maxf(absf(u), absf(v)) > HALF:
			return CLEAR
		var d := _inland(u, v)
		if d > 1.0:
			return CLEAR
		var dither := 0.7 if posmod(floori((u - v) * 2.0) + floori(u + v), 2) == 0 else -0.7
		d += dither
		# The bay is dredged deeper for the ships.
		if d > -2.6:
			return Color(Color("#C8F7E4"), 0.92)
		if d > -6.0:
			return Color(Color("#94ECE0"), 0.85)
		if d > -10.0:
			return Color(Color("#6FDCE6"), 0.72)
		return Color(Color("#5CCBEC"), 0.5) if d > -13.5 else CLEAR)


## The surf: a broken white line that runs up the beach and back.
func _surf(step: int) -> Image:
	var img := Image.create(SUM_W, SUM_H, false, Image.FORMAT_RGBA8)
	var out: float = [-1.0, -1.9, -2.8, -1.9][step]
	_paint_ground(img, func(u: float, v: float) -> Color:
		if maxf(absf(u), absf(v)) > HALF or _behind_hill(u, v):
			return CLEAR
		var d := _inland(u, v)
		var gap := sin(u * 0.55 + v * 0.8 + float(step) * 0.7) + sin(v * 0.31 - u * 0.4)
		if absf(d - out) < 0.62 and gap > -0.9:
			return Color("#FFFFFF")
		if absf(d - out + 3.8) < 0.42 and gap > 0.5:
			return Color(Color("#EFFFFB"), 0.8)
		return CLEAR)
	return img


## Out of sight behind the volcano.
func _behind_hill(u: float, v: float) -> bool:
	if u + v > -60.0 or _phase == 1:
		return false
	var at := _p(u, v)
	return at.y < SUM_H and _cover != null and _cover.get_pixelv(Vector2i(clampi(int(at.x), 0, SUM_W - 1), clampi(int(at.y), 0, SUM_H - 1))).a > 0.5


var _cover: Image


# --- Putting it together -----------------------------------------------------------------------

func _make_summer() -> Image:
	_raw = _phase < 3
	var img := Image.create(SUM_W, SUM_H, false, Image.FORMAT_RGBA8)
	_near = Image.create(SUM_W, SUM_H, false, Image.FORMAT_RGBA8)
	_near.fill(Color.BLACK)
	_shallows(img)
	_cover = Image.create(SUM_W, SUM_H, false, Image.FORMAT_RGBA8)
	_land(_cover)
	img.blend_rect(_cover, Rect2i(0, 0, SUM_W, SUM_H), Vector2i.ZERO)
	for y in range(SUM_H):  # The mountain hides what's behind it.
		for x in range(SUM_W):
			if _cover.get_pixel(x, y).a > 0.5 and float(y) < _c.y - 40.0 and absf(float(x) - _c.x) < 108.0:
				_near.set_pixel(x, y, _depth_color(-34.0))
	var things: Array = [_site_things, _shell_things, _open_things][_phase - 1].call()
	for i in range(things.size()):
		things[i].append(i)
	things.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] if a[0] != b[0] else a[2] < b[2])
	for t in things:
		var one := _layer(img)
		(t[1] as Callable).call(one)
		var area := one.get_used_rect()
		img.blend_rect(one, area, area.position)
		for y in range(area.position.y, area.end.y):
			for x in range(area.position.x, area.end.x):
				if one.get_pixel(x, y).a > 0.6:
					_near.set_pixel(x, y, _depth_color(t[0]))
	_raw = false
	return img


static func _depth_color(d: float) -> Color:
	var k := clampf((d + 170.0) / 340.0, 0.01, 1.0)
	return Color(k, k, k)


## [depth, draw] for something at (u, v): it's drawn with the ground there as its floor.
func _at(u: float, v: float, draw: Callable, sea := false) -> Array:
	return [u + v, func(img: Image) -> void:
		var z := 0.0 if sea else roundf(_ground_z(u, v))
		_c.y -= z
		draw.call(img)
		_c.y += z]


func _open_things() -> Array:
	var out: Array = []
	_jungle(out, 1.0)
	# The huts round the dancing ground.
	out.append(_at(24.0, -56.0, func(i: Image) -> void: _hut(i, 24.0, -56.0, 13.0, 13.0, 25, 25.0, true, FLESH)))
	out.append(_at(23.0, -34.0, func(i: Image) -> void: _hut(i, 23.0, -34.0, 13.0, 15.0, 25, 27.0, true, [GOLD[0], GOLD[1], GOLD[2]])))
	out.append(_at(46.0, -58.0, func(i: Image) -> void: _hut(i, 46.0, -58.0, 15.0, 12.0, 24, 24.0, false, BLUE)))
	for t in [[31.0, -48.0], [59.0, -50.0], [32.0, -21.0], [59.5, -23.0]]:
		out.append(_at(t[0], t[1], func(i: Image) -> void: _torch(i, t[0], t[1])))
	out.append(_at(33.0, -26.0, func(i: Image) -> void: _tiki_drum(i, 34.0, -26.0, 7.0, 13)))
	out.append(_at(33.0, -22.0, func(i: Image) -> void: _tiki_drum(i, 38.0, -22.5, 5.6, 10)))
	# The shops.
	out.append(_at(27.0, -6.0, func(i: Image) -> void: _melon_house(i, 28.0, -6.0)))
	out.append(_at(19.0, 20.0, func(i: Image) -> void: _ice_shop(i, 18.0, 21.0)))
	out.append(_at(17.0, 53.0, func(i: Image) -> void: _fruit_bar(i, 17.0, 53.0)))
	out.append(_at(57.0, -10.0, func(i: Image) -> void: _boards_rack(i, 58.0, -10.0)))
	# The beaches.
	for b in [[67.0, 26.0, 1], [64.0, 37.0, 0]]:
		out.append(_at(b[0], b[1], func(i: Image) -> void: _towel_and_parasol(i, b[0], b[1], b[2])))
	out.append(_at(23.0, 63.0, func(i: Image) -> void: _picture(i, "decor_sandcastle.png", 23.0, 63.0, 40.0)))
	out.append(_at(51.0, 6.0, func(i: Image) -> void: _net(i, 54.0, 6.0)))
	out.append([FIRE_AT.x + FIRE_AT.y, func(i: Image) -> void:
		_c.y -= 2.0
		_fire_pit(i, FIRE_AT.x, FIRE_AT.y)
		_c.y += 2.0])
	for l in [[42.0, 31.5, false], [27.5, 46.0, true]]:
		out.append(_at(l[0], l[1], func(i: Image) -> void: _log_seat(i, l[0], l[1], l[2])))
	# The melon patch, the welcome arch and the dock.
	for m in [[1.0, 27.5, 5.0], [9.0, 28.0, 6.0], [16.0, 26.0, 4.6], [-7.0, 29.0, 4.4], [5.0, 31.5, 4.4], [13.0, 31.0, 5.2]]:
		out.append(_at(m[0], m[1], func(i: Image) -> void: _melon_on_vine(i, m[0], m[1], m[2])))
	out.append(_at(-9.0, 42.0, func(i: Image) -> void: _melon_arch(i, -9.0, 41.0)))
	_dock(out)
	out.append(_at(-61.0, 26.0, func(i: Image) -> void: _lighthouse(i, -61.0, 26.0)))
	return out


## The two arms of the jungle in front of the volcano. `grown` below 1 leaves trees out.
func _jungle(out: Array, grown: float) -> void:
	var spots := [
		# Along the lower left side, from the coast to the tip.
		[-61.0, 4.0, 0], [-52.0, 10.0, 3], [-44.0, 5.0, 1], [-37.0, 12.0, 2], [-29.0, 7.0, 4], [-22.0, 14.0, 0], [-14.0, 8.0, 3], [-6.0, 14.0, 1],
		[-56.0, 17.0, 4], [-47.0, 20.0, 0], [-31.0, 20.0, 3], [-39.0, 23.0, 5], [-15.0, 21.0, 4], [-23.0, 25.0, 5], [-1.0, 20.0, 0],
		# The tip.
		[2.0, 5.0, 4], [6.0, 14.0, 2], [-6.0, 3.0, 5],
		# Along the lower right side, back to the coast.
		[9.0, -4.0, 0], [3.0, -10.0, 3], [10.0, -20.0, 1], [4.0, -25.0, 4], [11.0, -36.0, 3], [5.0, -42.0, 0], [11.0, -50.0, 5], [4.0, -56.0, 2], [12.0, -60.0, 1], [-4.0, -63.0, 0],
		# Behind the volcano and by the huts.
		[-62.0, -14.0, 1], [-14.0, -63.0, 3], [36.0, -63.0, 0], [61.0, -57.0, 1],
	]
	for k in range(spots.size()):
		if float(posmod(k * 7, 10)) / 10.0 >= grown:
			continue
		var s: Array = spots[k]
		out.append(_at(s[0], s[1], func(img: Image) -> void: _plant(img, s[0], s[1], s[2])))
	if grown < 1.0:
		return
	for b in [[-53.0, 27.0, 0], [-34.0, 29.0, 1], [-18.0, 31.0, 0], [18.0, 20.0, 1], [15.0, 6.0, 0], [16.0, -22.0, 1], [16.0, -46.0, 0], [48.0, 26.0, 1], [38.0, -50.0, 1], [36.0, -16.0, 0], [-1.0, 34.0, 1]]:
		out.append(_at(b[0], b[1], func(img: Image) -> void: _blossom_bush(img, b[0], b[1], b[2])))


# --- Plants ------------------------------------------------------------------------------------

var _plants: Array = []


## Kinds 0 to 2 are palms, 3 and 4 leafy trees, 5 a banana plant. Drawn once, on 88x100 pictures with
## the foot at (44, 92).
func _plant(img: Image, u: float, v: float, kind: int) -> void:
	if _plants.is_empty():
		_plants = [
			_palm(62.0, -9.0, 5.0), _palm(52.0, 9.0, -3.0), _palm(70.0, 7.0, -8.0),
			_leafy_tree(1, 4.0, 46.0), _leafy_tree(2, -4.0, 40.0), _banana_plant(),
		]
	var at := _p(u, v).floor()
	_shade(img, at.x, at.y, 13.0, 5.0)
	var pic: Image = _plants[kind]
	img.blend_rect(pic, Rect2i(0, 0, 88, 100), Vector2i(int(at.x) - 44, int(at.y) - 92))


static func _shade(img: Image, x: float, y: float, rx: float, ry: float) -> void:
	_ellipse(img, x, y, rx, ry, Color(0.1, 0.22, 0.2, 0.26))


## A palm like the decoration, in any height: the trunk swings out by `bow` and ends `lean` to the side.
func _palm(tall: float, bow: float, lean: float) -> Image:
	var img := Image.create(88, 100, false, Image.FORMAT_RGBA8)
	var foot := Vector2(44, 92)
	var from := foot + Vector2(lean, -tall + 14.0)
	var trunk := _layer(img)
	var bark := [Color("#DDA468"), Color("#B77A46"), Color("#83502C")]
	Decor._limb(trunk, foot, foot + Vector2(bow, -tall * 0.42), from + Vector2(0, 2), 2.8, 1.4, bark)
	Decor._limb(trunk, foot + Vector2(-1, -2), foot + Vector2(-4, -1), foot + Vector2(-7, 1), 1.8, 0.6, bark)
	Decor._limb(trunk, foot + Vector2(1, -2), foot + Vector2(3, -1), foot + Vector2(6, 1), 1.8, 0.6, bark)
	for y in range(int(from.y) + 4, 89, 4):
		var bend := 0
		for x in range(88):
			if trunk.get_pixel(x, y).a > 0.5:
				_put(trunk, x, y + (1 if bend in [1, 2] else 0), Color("#6B3F22"))
				bend += 1
	_add(img, trunk, Color("#472814"))
	for f in [
		[Vector2(1, -11), Vector2(-11, -16), 2], [Vector2(3, -12), Vector2(14, -14), 2], [Vector2(-10, -13), Vector2(-20, 1), 1], [Vector2(12, -13), Vector2(20, 2), 1],
		[Vector2(-15, -6), Vector2(-17, 14), 0], [Vector2(15, -5), Vector2(16, 15), 0], [Vector2(-5, -5), Vector2(-7, 15), 0], [Vector2(7, -4), Vector2(6, 15), 1],
	]:
		Decor._frond(img, from, from + f[0], from + f[1], f[2])
	var nuts := _layer(img)
	for n in [Vector2(-3, 3), Vector2(3, 3), Vector2(0, 5)]:
		_ball(nuts, from.x + n.x, from.y + n.y, 2.4, 2.4, [Color("#C08552"), Color("#8E5630"), Color("#5F3519")])
	_add(img, nuts, Color("#3A1E10"))
	return img


## A jungle tree: many small clumps of leaves on a curved trunk.
func _leafy_tree(kind: int, lean: float, tall: float) -> Image:
	var img := Image.create(88, 100, false, Image.FORMAT_RGBA8)
	var foot := Vector2(44, 92)
	var wood := _layer(img)
	var top := foot + Vector2(lean * 0.3, -tall * 0.62)
	for side in [-1.0, 1.0]:
		Decor._limb(wood, foot + Vector2(side, -2), foot + Vector2(4.0 * side, -1), foot + Vector2(7.0 * side, 1), 1.6, 0.6, Decor.BARK)
		Decor._limb(wood, top + Vector2(0, 6), top + Vector2(6.0 * side, 1), top + Vector2(10.0 * side, -6), 1.5, 0.8, Decor.BARK)
	Decor._limb(wood, foot, foot + Vector2(lean * 1.6, -tall * 0.34), top, 3.0, 1.8, Decor.BARK)
	_add(img, wood, WOOD_LINE)
	var crown := _layer(img)
	var pal: Array = LEAF_1 if kind == 1 else LEAF_2
	for b in [
		[-14, -22, 6.0], [14, -21, 6.0], [-6, -19, 5.6], [6, -19, 5.6], [-17, -29, 6.4], [17, -28, 6.4], [0, -25, 6.6], [-9, -28, 6.4], [9, -28, 6.4],
		[-13, -36, 6.2], [13, -35, 6.2], [-4, -35, 6.6], [5, -36, 6.6], [-8, -42, 5.8], [8, -42, 5.8], [0, -46, 5.6],
	]:
		Decor._leaf_bunch(crown, foot + Vector2(float(b[0]) + lean * 0.3, float(b[1]) * tall / 46.0), b[2], pal)
	_add(img, crown, RIND_LINE)
	for f in [[-13, -28], [10, -33], [-3, -40], [3, -24], [16, -25]] if kind == 2 else []:
		var at := foot + Vector2(f[0], f[1] * tall / 46.0)
		_stamp(img, [".P.", "PYP", ".P."], int(at.x), int(at.y), {"P": Color("#FF9FC2"), "Y": GOLD[0]})
	return img


## A banana plant: broad leaves in a tuft and one bunch of bananas.
func _banana_plant() -> Image:
	var img := Image.create(88, 100, false, Image.FORMAT_RGBA8)
	var foot := Vector2(44, 92)
	var stem := _layer(img)
	Decor._limb(stem, foot, foot + Vector2(-2, -10), foot + Vector2(0, -22), 3.0, 1.8, [Color("#C9DE72"), Color("#94BC4A"), Color("#6A9A3A")])
	_add(img, stem, RIND_LINE)
	var from := foot + Vector2(0, -21)
	for f in [[Vector2(-6, -16), Vector2(-9, -20), 1], [Vector2(6, -17), Vector2(10, -20), 1], [Vector2(-13, -10), Vector2(-20, 3), 0], [Vector2(13, -10), Vector2(20, 4), 0], [Vector2(-7, -3), Vector2(-11, 11), 0], [Vector2(8, -3), Vector2(12, 11), 0]]:
		var leaf := _layer(img)
		var rib := _layer(img)
		for i in range(101):
			var k := float(i) / 100.0
			var a: Vector2 = from + f[0]
			var b: Vector2 = from + f[1]
			var q := from.lerp(a, k).lerp(a.lerp(b, k), k)
			var w := 4.4 * pow(sin(minf(0.08 + k * 0.95, 1.0) * PI), 0.7) + 0.4
			_ellipse(leaf, q.x, q.y + 0.8, w, w * 0.8, LEAF_1[2 + int(f[2])])
		for i in range(101):
			var k := float(i) / 100.0
			var a: Vector2 = from + f[0]
			var b: Vector2 = from + f[1]
			var q := from.lerp(a, k).lerp(a.lerp(b, k), k)
			var w := 3.4 * pow(sin(minf(0.08 + k * 0.95, 1.0) * PI), 0.7)
			_ellipse(leaf, q.x, q.y - 0.6, w, maxf(w * 0.55, 0.5), LEAF_1[1 + int(f[2])])
			if k < 0.92:
				_put(rib, floori(q.x), floori(q.y), LEAF_1[0])
		_add(img, leaf, RIND_LINE)
		img.blend_rect(rib, Rect2i(0, 0, 88, 100), Vector2i.ZERO)
	var fruit := _layer(img)
	for r in range(3):
		_rect(fruit, 48, 78 + r * 2, 48 + 4 - r, 79 + r * 2, GOLD[1] if r % 2 == 0 else GOLD[0])
	_add(img, fruit, Decor.BANANA_LINE)
	return img


func _blossom_bush(img: Image, u: float, v: float, kind: int) -> void:
	var at := _p(u, v).floor()
	_shade(img, at.x, at.y + 1.0, 10.0, 4.0)
	var one := _layer(img)
	for o in [[-6.0, -4.0, 4.4], [6.0, -4.0, 4.4], [0.0, -7.0, 5.4], [0.0, -3.0, 4.6]]:
		Decor._leaf_bunch(one, at + Vector2(o[0], o[1]), o[2], LEAF_1 if kind == 0 else LEAF_2)
	_add(img, one, RIND_LINE)
	var petal: Color = Color("#FF7FA8") if kind == 0 else Color("#FFF6EA")
	for f in [[-7, -6], [2, -10], [6, -5], [-2, -4]]:
		_stamp(img, [".P.", "PYP", ".P."], int(at.x) + f[0], int(at.y) + f[1], {"P": petal, "Y": GOLD[1]})


# --- Melons ------------------------------------------------------------------------------------

## The colour of a melon's skin at `d` (-1 to 1 both ways) on a ball with `n` stripes to the half.
func _skin(d: Vector2, n: float) -> Color:
	var across := d.x / maxf(sqrt(1.0 - d.y * d.y), 0.05)
	var turn := asin(clampf(across, -1.0, 1.0)) / PI + 0.5
	var stripe := fposmod(turn * n + 0.12 * sin(d.y * 17.0) + 0.05 * sin(d.y * 41.0 + turn * 9.0), 1.0)
	var shade := d.dot(Vector2(0.62, 0.78))
	var tone := 0 if shade < -0.5 else (1 if shade < 0.12 else (2 if shade < 0.62 else 3))
	return RIND[tone] if stripe < 0.44 else RIND_PALE[tone]


func _melon(img: Image, at: Vector2, rx: float, ry: float, n: float) -> void:
	var one := _layer(img)
	for y in range(floori(at.y - ry) - 1, ceili(at.y + ry) + 1):
		for x in range(floori(at.x - rx) - 1, ceili(at.x + rx) + 1):
			var d := Vector2((float(x) + 0.5 - at.x) / rx, (float(y) + 0.5 - at.y) / ry)
			if d.length() <= 1.0:
				_put(one, x, y, _skin(d, n))
	_add(img, one, RIND_LINE)


func _melon_on_vine(img: Image, u: float, v: float, r: float) -> void:
	var at := _p(u, v).floor()
	for i in range(28):  # The vine creeps along the ground.
		var k := float(i) / 27.0
		var q := at + Vector2(-16.0 + 32.0 * k, 3.0 + 2.6 * sin(k * 9.0 + u) + (k - 0.5) * 8.0)
		_put(img, floori(q.x), floori(q.y), RIND[1])
		if i % 6 == 2:
			var leaf := _layer(img)
			_ellipse(leaf, q.x, q.y - 1.0, 3.0, 2.0, LEAF_1[2])
			_ellipse(leaf, q.x - 0.6, q.y - 1.6, 1.8, 1.0, LEAF_1[1])
			_add(img, leaf, RIND_LINE)
	_melon(img, at + Vector2(0, -r * 0.8), r * 1.25, r, 5.0)


const MELON_R := 13.0  # The melon house: its radius on the ground and its height.
const MELON_H := 47.0


## The hero of the shops: a house in a giant melon that sits on the ground on its broad side. The
## stripes run from the stalk down, and the door, hatch and window follow the curve of the wall.
func _melon_house(img: Image, u: float, v: float) -> void:
	var at := _p(u, v)
	_shade(img, at.x + 4.0, at.y + 3.0, 44.0, 21.0)
	_lathe_line(img, u, v, 0.0, 3, 39.0, WOOD)
	_c.y -= 3.0
	var body := _layer(img)
	for x in range(floori(at.x - MELON_R * 2.9), ceili(at.x + MELON_R * 2.9)):
		var half := (float(x) + 0.5 - at.x) * 0.5
		var low := -1
		var s := MELON_R * 1.5
		while s > -MELON_R * 1.5:
			var p := Vector2(s + half, s - half) * 0.5
			var here := s
			s -= 0.25
			var far := p.length() / MELON_R
			if far > 1.0:
				continue
			var z := MELON_H * pow(1.0 - pow(far, 2.5), 0.4)
			var y := floori(_p(u, v).y + here - z)
			if low < 0:
				low = floori(_p(u, v).y + here) + 1
			for yy in range(y, low):
				_put(body, x, yy, _melon_wall(p.angle(), clampf(z - float(yy - y), 0.0, MELON_H)))
			low = mini(low, y)
	_add(img, body, RIND_LINE if not _raw else WOOD_LINE)
	if not _raw:
		_melon_details(img, u, v)
	_c.y += 3.0


## The wall of the melon at an angle round it (0 faces the lower right, a quarter turn the lower left).
func _melon_wall(a: float, z: float) -> Color:
	var out := pow(1.0 - pow(z / MELON_H, 2.5), 0.4)
	var light := Vector3(cos(a) * out, sin(a) * out, z / MELON_H).normalized().dot(Vector3(-0.42, 0.62, 0.66))
	var tone := 0 if light > 0.82 else (1 if light > 0.45 else (2 if light > 0.0 else 3))
	if _raw:
		if fposmod(z, 15.0) < 2.0 and z < 40.0:
			return WOOD[2]
		var board: Color = PLY[mini(tone, 2)]
		return board.darkened(0.16) if fposmod(a / TAU * 30.0, 1.0) < 0.12 else board
	# A window in front, between the hatch and the door: round at the top, with a white frame.
	var d := (a - PI * 0.25) * MELON_R
	var arch := 25.0 - 0.8 * d * d
	if absf(d) < 2.9 and z > 9.0 and z < arch + 1.5:
		if absf(d) > 2.2 or z < 11.0 or z > arch - 0.6 or absf(d) < 0.3 or absf(z - 17.0) < 0.7:
			return WHITE_WALL[1]
		return PANE[0] if z > 17.0 else PANE[1]
	# The hatch of the shop.
	var h := (a - PI * 0.5) * MELON_R
	if h > -4.0 and h < 6.6 and z > 8.0 and z < 25.0:
		if h < -3.3 or h > 5.9 or z > 23.5:
			return WHITE_WALL[1]
		if absf(z - 19.0) < 0.6:
			return SHELF
		if z > 19.0 and fposmod(h, 2.0) > 0.6:
			return [FLESH[1], GOLD[1], RIND_PALE[1]][posmod(floori(h / 2.0), 3)]
		return INSIDE[0] if z > 13.0 else INSIDE[1]
	var stripe := fposmod(a / TAU * 14.0 + 0.10 * sin(z * 0.62) + 0.04 * sin(z * 1.5 + a * 5.0), 1.0)
	return RIND[tone] if stripe < 0.42 else RIND_PALE[tone]


func _melon_details(img: Image, u: float, v: float) -> void:
	# The counter with slices on it, a cat behind it and an awning over it.
	var cu := u - 1.2
	_keeper(img, _p(cu, v + 11.0) + Vector2(-3, -20), 0, false)
	_obox(img, cu, v + 13.6, -3.0, 12.0, 4.0, 11, [WOOD[0].lightened(0.25), WOOD[1], WOOD[2]], WOOD_LINE, Callable(), func(right: bool, along: float, k: int) -> Color:
		if k > 8:
			return Color("#FFE9C2") if not right else Color("#E8C894")
		return (WOOD[2] if right else WOOD[1]).darkened(0.16 if fposmod(along, 2.0) < 0.5 else 0.0))
	for i in range(2):
		var o := _p(cu - 3.0 + 6.0 * float(i), v + 14.0, 8.0)
		var one := _layer(img)
		_panel(one, o - Vector2(5, 2), _p(2.6, 0) - _p(-2.4, 0), Vector2(0, -6), func(s: float, t: float) -> Color:
			var q := Vector2((s - 0.5) * 2.0, 1.0 - t)
			return CLEAR if absf(q.x) > q.y else (RIND[1] if q.y > 0.8 else (FLESH[0] if q.x < 0.0 else FLESH[1])))
		_add(img, one, Color("#6E1A2E"))
	_awning(img, false, cu, v + 9.5, 13.0, 3.0, 28.0, [FLESH[1], Color("#FFF6EA")])
	# The porch: white walls, a green door, and a slice of melon for a gable.
	var pu := u + 12.6
	_obox(img, pu, v - 2.0, -3.0, 9.0, 9.0, 20, WHITE_WALL, WOOD_LINE, Callable(), func(right: bool, along: float, k: int) -> Color:
		if k < 3:
			return WOOD[2] if right else WOOD[1]
		if right:
			var d := along - 4.5
			if absf(d) < 2.5 and k < 17:
				if absf(d) > 1.9 or k == 16:
					return WOOD_LINE
				if k > 9 and k < 14 and absf(d) < 1.1:
					return PANE[0]
				return GOLD[0] if k == 8 and d > 1.0 else RIND[1]
			return WHITE_WALL[2]
		return WHITE_WALL[1].darkened(0.08) if k % 4 == 0 else WHITE_WALL[1])
	var gable := _layer(img)
	_panel(gable, _p(pu + 4.5, v + 2.5, 17.0), _p(0, -9.0) - _p(0, 0), Vector2(0, -15), func(s: float, t: float) -> Color:
		var edge := 1.0 - absf(s - 0.5) * 2.0 - t
		if edge < 0.0:
			return CLEAR
		if t < 0.13:
			return RIND_PALE[1]
		if t < 0.22:
			return Color("#FFF6EA")
		for q in [Vector2(0.3, 0.33), Vector2(0.5, 0.4), Vector2(0.7, 0.33), Vector2(0.5, 0.66)]:
			if absf(s - q.x) < 0.045 and absf(t - q.y) < 0.075:
				return SEED
		return FLESH[1])
	_add(img, gable, RIND_LINE)
	var roof := _layer(img)
	var ridge := _p(pu - 5.0, v - 2.0, 33.5)
	var eave := _p(pu - 5.0, v + 3.4, 15.5)
	var way := _p(10.6, 0) - _p(0, 0)
	_panel(roof, eave, way, ridge - eave, func(s: float, t: float) -> Color:
		var col: Color = RIND[1] if fposmod(s * 4.0 + 0.1 * sin(t * 14.0), 1.0) < 0.45 else RIND_PALE[1]
		return col.lightened(0.2) if t > 0.9 else (col.darkened(0.14) if t < 0.12 else col))
	_line(roof, ridge + way, _p(pu + 5.6, v - 6.9, 16.5), RIND[2], 2)
	_line(roof, ridge + way, eave + way, RIND[1], 2)
	_add(img, roof, RIND_LINE)
	# The stalk curls on top, over two leaves that lie along the melon.
	var tip := _p(u, v, MELON_H)
	for l in [[-1.0, LEAF_1], [1.0, LEAF_2]]:
		var leaf := _layer(img)
		for i in range(24):
			var k := float(i) / 23.0
			var q := tip + Vector2(float(l[0]) * (2.0 + 17.0 * k), 1.0 + 6.0 * k * k)
			_ellipse(leaf, q.x, q.y, 2.4, 1.0 + 3.2 * sin(PI * minf(k + 0.1, 1.0)), l[1][2])
		for i in range(16):
			var k := float(i) / 18.0
			_put(leaf, floori(tip.x + float(l[0]) * (3.0 + 17.0 * k)), floori(tip.y + 1.0 + 6.0 * k * k), l[1][0])
		_add(img, leaf, RIND_LINE)
	var stalk := _layer(img)
	var green := [Color("#D2F07C"), Color("#8FBF4A"), Color("#5E8A38")]
	Decor._limb(stalk, tip + Vector2(0, 2), tip + Vector2(-1, -8), tip + Vector2(6, -10), 2.4, 1.6, green)
	Decor._limb(stalk, tip + Vector2(6, -10), tip + Vector2(11, -11), tip + Vector2(10, -6), 1.6, 1.0, green)
	_add(img, stalk, RIND_LINE)


## A slice of melon standing on its rind, painted on a slanted panel: s 0 to 1 across, t 0 to 1 up.
static func _slice(s: float, t: float) -> Color:
	var d := Vector2((s - 0.5) * 2.0, 1.0 - t)
	var r := d.length()
	if r > 1.0:
		return CLEAR
	if r > 0.9:
		return RIND[1]
	if r > 0.8:
		return RIND_PALE[0]
	if r > 0.74:
		return Color("#FFF6EA")
	for q in [Vector2(-0.42, 0.22), Vector2(0.0, 0.28), Vector2(0.42, 0.22), Vector2(-0.22, 0.52), Vector2(0.22, 0.52)]:
		if absf(d.x - q.x) < 0.05 and absf(d.y - q.y) < 0.09:
			return SEED
	return FLESH[0] if d.y < 0.12 else FLESH[1]


## The way in from the dock: two posts wound with leaves, a board and a big slice of melon.
func _melon_arch(img: Image, u: float, v: float) -> void:
	for side in [-1.0, 1.0]:
		var at := _p(u + 6.5 * side, v)
		_post(img, at, 34, [CANE[0], CANE[1], CANE[2]], STRAW_LINE)
		for k in range(4, 32, 7):
			_stamp(img, ["GL.", "gGL", ".g."], floori(at.x) - 1, floori(at.y) - k, {"G": LEAF_1[2], "L": LEAF_1[1], "g": LEAF_1[3]})
	_obox(img, u, v, 27.0, 17.0, 1.6, 8, [WOOD[0], WOOD[1], WOOD[2]], WOOD_LINE, Callable(), func(right: bool, along: float, k: int) -> Color:
		if right:
			return WOOD[2]
		if k == 0 or k == 7:
			return WOOD[2]
		# Pennants of colour instead of words.
		return [FLESH[1], Color("#FFF6EA"), RIND_PALE[1]][int(along / 1.42) % 3] if k > 1 and k < 6 and fposmod(along, 1.42) > 0.35 else WOOD[1])
	var one := _layer(img)
	var way := _p(6.5, 0) - _p(-6.5, 0)
	for deep in range(3, -1, -1):  # A little thick.
		_panel(one, _p(u - 6.5, v + 0.8, 36.0) + Vector2(deep, -deep * 0.5), way, Vector2(0, -21), func(s: float, t: float) -> Color:
			var c := _slice(s, 1.0 - t)
			return c if deep == 0 or c.a == 0.0 else RIND[2])
	_add(img, one, RIND_LINE)


# --- Huts and shops ----------------------------------------------------------------------------

## A closed bamboo hut under a thick thatched roof. The door is on the right face or on the left one.
func _hut(img: Image, u: float, v: float, ex: float, ey: float, wall: int, rise: float, door_right: bool, trim: Array) -> void:
	_shade(img, _p(u, v).x + 4.0, _p(u, v).y + 4.0, (ex + ey) * 1.25, (ex + ey) * 0.6)
	if _raw:
		_shell(img, u, v, ex, ey, wall, [trim[0], trim[1], trim[2]])
		return
	_obox(img, u, v, 0.0, ex + 3.0, ey + 3.0, 3, WOOD, WOOD_LINE, func(uu: float, _vv: float) -> Color:
		return WOOD[1] if fposmod(uu, 2.0) < 0.45 else WOOD[0])
	_obox(img, u, v, 3.0, ex, ey, wall, CANE, STRAW_LINE, Callable(), func(right: bool, along: float, k: int) -> Color:
		var long := ey if right else ex
		var d := along - long * 0.5
		if right == door_right:
			if absf(d) < 2.7 and k < 15:
				if absf(d) > 2.1 or k == 14:
					return STRAW_LINE
				if k > 7 and k < 12 and absf(d) < 1.2:
					return PANE[0]
				return trim[2] if right else trim[1]
			if absf(absf(d) - long * 0.36) < 1.2 and k > 6 and k < 14:
				return STRAW_LINE if absf(absf(d) - long * 0.36) > 0.75 or k == 7 or k == 13 else PANE[1]
		elif absf(d) < 3.0 and k > 5 and k < 15:
			if absf(d) > 2.4 or k == 6 or k == 14 or absf(d) < 0.3 or k == 10:
				return STRAW_LINE
			return PANE[0] if k > 10 else PANE[1]
		var tone := 2 if right else 1
		if along < 0.9 or along > long - 0.9:
			return CANE[3]
		if fposmod(along, 1.6) < 0.4:
			return CANE[tone + 1]
		return CANE[tone + 1] if posmod(k + int(along / 1.6) * 3, 8) == 0 else (CANE[tone - 1] if fposmod(along, 1.6) < 0.9 else CANE[tone]))
	_thatch(img, u, v, float(wall) + 1.0, ex + 5.0, ey + 5.0, rise)
	# Flowers along the eaves.
	var z := float(wall) + 1.0
	for side in range(2):
		var a := _p(u - ex * 0.5 - 2.5, v + ey * 0.5 + 2.5, z) if side == 0 else _p(u + ex * 0.5 + 2.5, v + ey * 0.5 + 2.5, z)
		var b := _p(u + ex * 0.5 + 2.5, v + ey * 0.5 + 2.5, z) if side == 0 else _p(u + ex * 0.5 + 2.5, v - ey * 0.5 - 2.5, z)
		_garland(img, a + Vector2(2, 1), b + Vector2(-2, 1), 3.0)
	# A little flag on the tip.
	_flag(img, _p(u, v, float(wall) + rise + 2.0).floor() + Vector2(0, 2), 9, trim[1])


## A pointed roof of straw in shaggy layers.
func _thatch(img: Image, u: float, v: float, z: float, ex: float, ey: float, rise: float) -> void:
	var one := _layer(img)
	var deep := 7.0
	var paint := func(right: bool, along: float, up: float) -> Color:
		var long := (ey if right else ex) * 2.0 * (1.0 - up)
		var stalk := floori((along - 0.5) * long * 0.9)
		var ragged := float(posmod(hash(stalk * 7 + (3 if right else 0)), 5)) * 0.5
		var into := fposmod(up * rise + ragged, deep)
		var tone := 1 if not right else 2
		if into < 1.2:
			return STRAW[3]
		if into > deep - 2.0:
			return STRAW[tone - 1]
		return STRAW[tone + 1] if posmod(hash(stalk * 13 + floori((up * rise + ragged) / deep)), 4) == 0 else STRAW[tone]
	_hip_over(one, u, v, z, ex, ey, rise, paint)
	# The fringe hangs over the wall.
	for side in range(2):
		var a := _p(u - ex * 0.5, v + ey * 0.5, z) if side == 0 else _p(u + ex * 0.5, v + ey * 0.5, z)
		var b := _p(u + ex * 0.5, v + ey * 0.5, z) if side == 0 else _p(u + ex * 0.5, v - ey * 0.5, z)
		for i in range(int(b.x - a.x)):
			var q := a.lerp(b, (float(i) + 0.5) / (b.x - a.x))
			var hang: int = [3, 4, 2, 4, 3, 5, 3, 2, 4][i % 9]
			for k in range(-1, hang):
				_put(one, floori(q.x), floori(q.y) + k, STRAW[(1 if side == 0 else 2) + (1 if k > 1 or i % 4 == 0 else 0)])
	# The ridge in front, and a knot on top.
	var tip := _p(u, v, z + rise)
	_line(one, tip, _p(u + ex * 0.5, v + ey * 0.5, z), STRAW[0], 2)
	_ball(one, tip.x, tip.y, 3.4, 3.0, [STRAW[0], STRAW[1], STRAW[2]])
	_add(img, one, STRAW_LINE)


## A hanging string of flowers.
static func _garland(img: Image, a: Vector2, b: Vector2, sag: float) -> void:
	var n := int(absf(b.x - a.x))
	for i in range(n + 1):
		var k := float(i) / float(maxi(n, 1))
		var wave := fposmod(k * 2.0, 1.0)
		var q := a.lerp(b, k) + Vector2(0.0, sag * 4.0 * wave * (1.0 - wave))
		_put(img, floori(q.x), floori(q.y), LEAF_1[3])
		if i % 5 == 2:
			_rect(img, floori(q.x), floori(q.y), floori(q.x) + 1, floori(q.y) + 1, [Color("#FF7FA8"), Color("#FFF6EA"), GOLD[1]][(i / 5) % 3])


## A booth with one open counter and a cat behind it. goods: three colours.
func _counter_stall(img: Image, u: float, v: float, ex: float, ey: float, wall: int, to_right: bool, goods: Array, stripe: Array, keeper: int) -> void:
	_obox(img, u, v, 0.0, ex, ey, wall, WHITE_WALL, WOOD_LINE, Callable(), func(right: bool, along: float, k: int) -> Color:
		var long := ey if right else ex
		if right != to_right:
			if along < 0.8 or along > long - 0.8:
				return CANE[2]
			var wall_col: Color = WHITE_WALL[2] if right else WHITE_WALL[1]
			return stripe[0] if k < 4 else (wall_col.darkened(0.08) if k % 4 == 0 else wall_col)
		if along < 1.0 or along > long - 1.0 or k >= wall - 3:
			return BEAM_DARK if right else BEAM
		if k < 7:
			var board: Color = WOOD[2] if right else WOOD[1]
			return board.darkened(0.16) if fposmod(along, 2.0) < 0.5 else board
		if k < 9:
			return Color("#E8C894") if right else Color("#FFE9C2")
		var q := fposmod(along - 1.0, 1.6)
		if k < 12 and q > 0.35 and (along < long * 0.34 or along > long * 0.68):
			var col: Color = goods[int((along - 1.0) / 1.6) % 3]
			return col.lightened(0.25) if k == 11 else col
		return INSIDE[0] if k > 12 else INSIDE[1])
	var at := _p(u + ex * 0.5, v) if to_right else _p(u, v + ey * 0.5)
	_keeper(img, at + Vector2(-3, -17), keeper, to_right)
	_awning(img, to_right, u, v, ex, ey, float(wall), stripe)


## Ice cream: a pink and white house with a giant cone on its roof.
func _ice_shop(img: Image, u: float, v: float) -> void:
	_shade(img, _p(u, v).x + 3.0, _p(u, v).y + 3.0, 26.0, 13.0)
	if _raw:
		_shell(img, u, v, 12.0, 13.0, 24, SHEETS)
		return
	var pink := [Color("#FFD3DE"), Color("#FFC2D2"), Color("#E79AB2")]
	_obox(img, u, v, 0.0, 12.0, 13.0, 23, pink, Color("#6E2F4C"), Callable(), func(right: bool, along: float, k: int) -> Color:
		var long := 13.0 if right else 12.0
		if k < 3:
			return Color("#8FD8C8") if not right else Color("#6CB8AA")
		if right:
			if along < 1.0 or along > long - 1.0 or k > 19:
				return Color("#E7DCD8")
			if k < 9:
				return Color("#FFF6EA") if fposmod(along, 2.4) < 1.2 else pink[2]
			if k < 11:
				return Color("#FFF6EA")
			if k < 14 and fposmod(along - 1.0, 1.8) > 0.5 and (along < 4.6 or along > 8.8):
				return [Color("#FFB7C8"), Color("#A9E8CF"), Color("#FFE9A6")][int((along - 1.0) / 1.8) % 3]
			return INSIDE[0] if k > 13 else INSIDE[1]
		var d := along - long * 0.5
		if absf(d) < 2.4 and k < 17:
			if absf(d) > 1.8 or k == 16:
				return Color("#FFF6EA")
			return PANE[0] if k > 9 and k < 15 and absf(d) < 1.1 else Color("#6CC4B4")
		return pink[1] if fposmod(along, 2.4) < 1.2 else pink[0])
	_keeper(img, _p(u + 6.0, v) + Vector2(-3, -19), 2, true)
	_awning(img, true, u, v, 12.0, 13.0, 22.0, [Color("#8FE0CC"), Color("#FFF6EA")])
	_obox(img, u, v, 23.0, 13.6, 14.6, 3, [Color("#FFF6EA"), Color("#F6E4DE"), Color("#D6BFC0")], Color("#6E2F4C"))
	# The cone, standing on its tip in a holder.
	var at := _p(u, v, 26.0).floor()
	_obox(img, u, v, 26.0, 4.0, 4.0, 4, WOOD)
	var cone := _layer(img)
	for k in range(20):
		var half := 2.0 + 7.0 * float(k) / 19.0
		for x in range(floori(-half), ceili(half)):
			var weave := posmod(x + k, 5) == 0 or posmod(x - k, 5) == 0
			_put(cone, int(at.x) + x, int(at.y) - 3 - k, Color("#B9762E") if weave else (Color("#F6C878") if x < 1 else Color("#E2A450")))
	_add(img, cone, Color("#5E3516"))
	for s in [[-4.5, -26.0, 6.2, FLESH], [5.0, -26.0, 6.2, [Color("#C9F5E2"), Color("#96E2C6"), Color("#64BFA0")]], [0.0, -34.0, 6.6, [Color("#FFFFFF"), Color("#FFF1D0"), Color("#E6CFA6")]]]:
		var ball := _layer(img)
		_ball(ball, at.x + float(s[0]), at.y + float(s[1]), s[2], s[2], s[3])
		_add(img, ball, Color("#6E2F4C"))
	for q in [[-7, -27], [-4, -24], [-3, -28]]:
		_put(img, int(at.x) + q[0], int(at.y) + q[1], SEED)
	var cherry := _layer(img)
	_ball(cherry, at.x, at.y - 42.0, 2.6, 2.6, TRIM)
	_add(img, cherry, Color("#5A1626"))


## A round-the-corner bar for coconut and pineapple drinks, under straw.
func _fruit_bar(img: Image, u: float, v: float) -> void:
	_shade(img, _p(u, v).x + 3.0, _p(u, v).y + 3.0, 24.0, 12.0)
	if _raw:
		_shell(img, u, v, 12.0, 12.0, 24, SHEETS)
		return
	var goods := [Color("#A8663A"), GOLD[1], RIND_PALE[1]]
	_obox(img, u, v, 0.0, 11.0, 12.0, 26, CANE, STRAW_LINE, Callable(), func(right: bool, along: float, k: int) -> Color:
		var long := 12.0 if right else 11.0
		if along < 1.0 or along > long - 1.0 or k > 23:
			return CANE[3]
		if k < 7:
			return CANE[3] if fposmod(along, 1.6) < 0.4 else CANE[2 if right else 1]
		if k < 9:
			return CANE[0]
		if k < 12 and fposmod(along - 1.0, 1.7) > 0.4 and (along < long * 0.36 or along > long * 0.66):
			var col: Color = goods[int((along - 1.0) / 1.7) % 3]
			return col.lightened(0.25) if k == 11 else col
		return INSIDE[0] if k > 12 else INSIDE[1])
	_keeper(img, _p(u + 5.5, v) + Vector2(-3, -17), 3, true)
	_keeper(img, _p(u, v + 6.0) + Vector2(-3, -17), 4, false)
	_thatch(img, u, v, 25.0, 15.0, 16.0, 15.0)
	# A pineapple on top.
	var at := _p(u, v, 40.0).floor()
	var one := _layer(img)
	for k in range(15):
		var half := 5.4 * sqrt(maxf(1.0 - pow((float(k) - 7.0) / 8.4, 2.0), 0.0))
		for x in range(floori(-half), ceili(half)):
			var eye := posmod(x + k, 4) == 0 or posmod(x - k, 4) == 0
			_put(one, int(at.x) + x, int(at.y) - k, GOLD[3] if eye else (GOLD[0] if x < -1 else (GOLD[1] if x < 3 else GOLD[2])))
	_add(img, one, GOLD[4])
	var tuft := _layer(img)
	for f in [[-6, -20], [6, -20], [-3, -24], [3, -24], [0, -26]]:
		_line(tuft, at + Vector2(0, -14), at + Vector2(f[0], f[1]), LEAF_1[1 if f[0] <= 0 else 2], 2)
	_add(img, tuft, RIND_LINE)


## A lathed piece with a line round it.
func _lathe_line(img: Image, u: float, v: float, z: float, h: int, r: float, pal: Array) -> void:
	var one := _layer(img)
	_lathe(one, u, v, z, h, func(_k: int) -> float: return r, pal, pal[0])
	_add(img, one, WOOD_LINE)


## A striped parasol whose pole stands at a pixel.
static func _parasol(img: Image, at: Vector2, tall: int, r: float, pal: Array) -> void:
	var pole := _layer(img)
	_rect(pole, int(at.x), int(at.y) - tall, int(at.x), int(at.y), Color.WHITE)
	_rect(pole, int(at.x) + 1, int(at.y) - tall, int(at.x) + 1, int(at.y), Color("#B9C6D2"))
	_add(img, pole, Color("#6B5A4E"))
	var white := [Color("#FFFFFF"), Color("#FFF3E4"), Color("#DCC8B8")]
	var shade := _layer(img)
	var y0 := at.y - float(tall)
	for y in range(int(y0 - r), int(y0 + r)):
		for x in range(int(at.x - r), int(at.x + r) + 2):
			var dx := (float(x) - 0.5 - at.x) / r
			if absf(dx) >= 1.0:
				continue
			var bow := sqrt(1.0 - dx * dx)
			var rim := y0 + r * 0.4 * bow
			var top := y0 - r * 0.74 * bow
			var py := float(y) + 0.5
			if py < top or py > rim:
				continue
			var low := clampf((py - (y0 - r * 0.74)) / (rim - y0 + r * 0.74), 0.05, 1.0)
			var across := clampf(dx / sin(low * PI * 0.5), -1.0, 1.0)
			var panel := clampi(floori((asin(across) / PI + 0.5) * 7.0), 0, 6)
			var use: Array = pal if panel % 2 == 0 else white
			var tone := 0 if panel < 2 else (1 if panel < 5 else 2)
			_put(shade, x, y, use[2] if py > rim - 1.6 and tone < 2 else use[tone])
	_rect(shade, int(at.x), int(y0 - r * 0.74) - 3, int(at.x) + 1, int(y0 - r * 0.74), Color("#FFD84A"))
	_add(img, shade, Color(pal[2]).darkened(0.55))


## A picture from the game, with its footprint's centre at row `foot`.
func _picture(img: Image, file_name: String, u: float, v: float, foot: float) -> void:
	var pic := Image.load_from_file(ProjectSettings.globalize_path("res://assets/merge/" + file_name))
	pic.convert(Image.FORMAT_RGBA8)
	img.blend_rect(pic, Rect2i(Vector2i.ZERO, pic.get_size()), Vector2i(_p(u, v).floor()) - Vector2i(pic.get_width() / 2, int(foot)))


## A towel in the shade. kind 0: pink flesh, 1: green rind.
func _towel_and_parasol(img: Image, u: float, v: float, kind: int) -> void:
	var pal: Array = FLESH if kind == 0 else [RIND_PALE[1], RIND[0], RIND[1]]
	_shade(img, _p(u, v).x, _p(u, v).y, 17.0, 7.0)
	_parasol(img, _p(u - 5.0, v - 3.0).floor(), 30, 18.0, pal)
	_obox(img, u + 1.0, v + 2.0, 0.0, 5.6, 12.0, 1, [Color.WHITE, pal[1], pal[2]], Color(pal[2]).darkened(0.5), func(_u: float, vv: float) -> Color:
		return pal[1] if posmod(floori(vv - v + 6.0), 4) < 2 else Color("#FFF6EA"))
	_obox(img, u + 1.0, v - 2.6, 1.0, 4.4, 2.0, 2, [GOLD[0], GOLD[1], GOLD[2]], GOLD[4])


## Surfboards for hire against a rail.
func _boards_rack(img: Image, u: float, v: float) -> void:
	for i in range(4):
		var at := _p(u, v - 3.6 + float(i) * 2.4)
		var one := _layer(img)
		var pal: Array = [FLESH, BLUE, [GOLD[0], GOLD[1], GOLD[2]], [RIND_PALE[0], RIND_PALE[1], RIND[0]]][i]
		_ball(one, at.x, at.y - 13.0, 3.4, 13.5, pal)
		_rect(one, floori(at.x), floori(at.y) - 25, floori(at.x), floori(at.y) - 2, Color("#FFF6EA"))
		_add(img, one, LINE)
	_obox(img, u + 1.6, v, 0.0, 1.2, 12.0, 6, WOOD)


func _net(img: Image, u: float, v: float) -> void:
	# The court, drawn in the sand.
	for l in [[-9.0, -7.0, 9.0, -7.0], [9.0, -7.0, 9.0, 7.0], [9.0, 7.0, -9.0, 7.0], [-9.0, 7.0, -9.0, -7.0]]:
		_line(img, _p(u + l[0], v + l[1]), _p(u + l[2], v + l[3]), Color("#FFFFFF"), 2)
	_post(img, _p(u, v - 7.5), 25, [TRIM[0], TRIM[0], TRIM[2]])
	var a := _p(u, v + 7.5, 13.0)
	_panel(img, a, _p(0, -7.5) - _p(0, 7.5), Vector2(0, -10), func(s: float, t: float) -> Color:
		if t > 0.86 or t < 0.1:
			return Color("#FFFFFF")
		return Color("#F6EFE6") if int(s * 30.0) % 2 == 0 or int(t * 10.0) % 2 == 0 else CLEAR)
	_post(img, _p(u, v + 7.5), 25, [TRIM[0], TRIM[0], TRIM[2]])


## A carved drum with a cat's face.
func _tiki_drum(img: Image, u: float, v: float, r: float, h: int) -> void:
	var one := _layer(img)
	var bands := {}
	for k in [2, h - 3]:
		bands[k] = [GOLD[0], FLESH[1], FLESH[2]]
	_lathe(one, u, v, 0.0, h, func(k: int) -> float: return r - 1.2 * sin(float(k) / float(h) * PI), [WOOD[0], WOOD[1], WOOD[2]], Color("#FFF1DC"), bands)
	_add(img, one, WOOD_LINE)
	var at := _p(u, v, float(h) * 0.45).floor() + Vector2(0, r * 0.5)
	_stamp(img, ["K..K", "....", ".KK."], int(at.x) - 2, int(at.y) - 2, {"K": WOOD_LINE})


const TORCH_H := 24


func _torch(img: Image, u: float, v: float) -> void:
	var at := _p(u, v).floor()
	_post(img, at, TORCH_H, [CANE[0], CANE[1], CANE[2]], STRAW_LINE)
	var cup := _layer(img)
	for k in range(6):
		_rect(cup, int(at.x) - 2 - k / 3, int(at.y) - TORCH_H - k, int(at.x) + 1 + k / 3, int(at.y) - TORCH_H - k, STRAW[1] if k % 2 == 0 else STRAW[3])
	_add(img, cup, STRAW_LINE)


## The bonfire: a ring of stones, logs laid crosswise in a square, and flames out of the middle.
## step 0 to 3 is burning, -1 is waiting for the night.
func _fire_pit(img: Image, u: float, v: float, step := -1) -> void:
	var at := _p(u, v).floor()
	if step < 0:
		_ellipse(img, at.x, at.y, 31.0, 15.5, SAND[3])
	_ellipse(img, at.x, at.y, 22.0, 11.0, Color("#8A6A50"))
	_ellipse(img, at.x, at.y, 17.0, 8.0, Color("#5E4638") if step < 0 else Color("#C8482A"))
	var bark := [Color("#C08450"), Color("#965E38"), Color("#6C4028")]
	var sawn := [Color("#F7D9AC"), Color("#D9A066")]
	var stone := func(front: bool) -> void:
		for i in range(16):
			var turn := Vector2.from_angle(TAU * (float(i) + 0.5) / 16.0)
			if (turn.y > 0.0) != front:
				continue
			var one := _layer(img)
			var q := at + turn * Vector2(24.0, 12.0)
			_ellipse(one, q.x, q.y - 1.0, 4.0, 3.2, STONE[1])
			_ellipse(one, q.x - 0.8, q.y - 2.0, 2.4, 1.4, STONE[0])
			_rect(one, floori(q.x) - 2, floori(q.y) + 1, floori(q.x) + 1, floori(q.y) + 1, STONE[2])
			_add(img, one, Color("#4E4A4C"))
	stone.call(false)
	var beam := func(along_v: bool, off: float, z: float) -> void:
		var mid := v if along_v else u
		_roll(img, along_v, mid - 5.6, mid + 5.6, (u if along_v else v) + off, z, 1.05, bark, sawn, WOOD_LINE)
	beam.call(false, -3.4, 0.0)
	beam.call(true, -3.4, 4.0)
	beam.call(false, -3.4, 8.0)
	if step < 0:  # Dry twigs, ready to be lit.
		for t in [[-7, -5, 1, -23], [7, -5, -1, -24], [-3, -2, 2, -25], [4, -2, -2, -22]]:
			var twig := _layer(img)
			_line(twig, at + Vector2(t[0], t[1]), at + Vector2(t[2], t[3]), bark[1], 2)
			_add(img, twig, WOOD_LINE)
	else:
		var fire := _layer(img)
		var foot := at + Vector2(0, -3)
		# A tall tongue between two short ones, each flickering in its own time.
		var tongues := [[-7.0, 4.6, 21.0, 1], [7.0, 4.8, 25.0, 3], [0.0, 8.0, 40.0, 0]]
		for shade in [[1.0, 1.0, Color("#F2602E")], [0.74, 0.74, Color("#FF9A2E")], [0.5, 0.5, Color("#FFD84A")], [0.27, 0.28, Color("#FFF6C8")]]:
			for t in tongues:
				_tongue(fire, foot + Vector2(t[0], 0.0), float(t[1]) * float(shade[0]), float(t[2]) * float(shade[1]), step + int(t[3]), shade[2])
		_add(img, fire, Color("#A8321E"))
	beam.call(true, 3.4, 4.0)
	beam.call(false, 3.4, 0.0)
	beam.call(false, 3.4, 8.0)
	stone.call(true)


## One tongue of fire, like those of the campfire.
static func _tongue(img: Image, foot: Vector2, half: float, h: float, step: int, col: Color) -> void:
	var phase := float(step) * PI * 0.5
	var tall := h + 1.8 * sin(phase)
	for i in range(ceili(tall)):
		var k := float(i) / tall
		var w := half * sqrt(1.0 - k) * (0.72 + 1.2 * k * (1.0 - k))
		var x := foot.x + sin(phase + k * 4.0) * 2.8 * k
		_rect(img, floori(x - w), floori(foot.y) - i, maxi(floori(x + w) - 1, floori(x - w)), floori(foot.y) - i, col)


## A fallen trunk to sit on.
func _log_seat(img: Image, u: float, v: float, along_v: bool) -> void:
	var from := (v if along_v else u) - 8.0
	_shade(img, _p(u, v).x, _p(u, v).y + 1.0, 17.0, 7.0)
	_roll(img, along_v, from, from + 16.0, u if along_v else v, 0.0, 1.35, [Color("#C98E58"), Color("#A66F40"), Color("#7F5230")], [Color("#F2CD97"), Color("#D9A066")], WOOD_LINE)


# --- The dock ----------------------------------------------------------------------------------

const QUAY_Z := 6


## A deck on posts in the water.
func _deck(img: Image, u0: float, v0: float, u1: float, v1: float, across: bool) -> void:
	_obox(img, (u0 + u1) * 0.5, (v0 + v1) * 0.5, 0.0, u1 - u0, v1 - v0, QUAY_Z, WOOD, WOOD_LINE, func(u: float, v: float) -> Color:
			if minf(minf(u - u0, u1 - u), minf(v - v0, v1 - v)) < 0.7:
				return Decor.DECK_RIM
			var w := u if across else v
			var board := floori(w / 2.0)
			if fposmod(w, 2.0) < 0.42:
				return Decor.DECK[2]
			return Decor.DECK[posmod(board, 2)],
		func(right: bool, along: float, k: int) -> Color:
			if k > 3:
				return Decor.DECK_SIDE[1 if right else 0]
			if k == 3:
				return WOOD_LINE
			if fposmod(along, 6.0) < 1.6:
				return Decor.DECK_SIDE[1 if right else 0] if k > 0 else Decor.SEA_FOAM
			return Color("#2C86B4") if right else Color("#3698C6"))


## The quay with a hall for the boats, two long piers and a short one. The wide berths are for ships.
func _dock(out: Array) -> void:
	var on_deck := func(u: float, v: float, draw: Callable) -> Array:
		return [u + v, func(img: Image) -> void:
			_c.y -= QUAY_Z
			draw.call(img)
			_c.y += QUAY_Z]
	out.append([-19.0, func(i: Image) -> void: _deck(i, -53.0, 45.0, -3.0, 54.0, true)])
	out.append([1.0, func(i: Image) -> void: _deck(i, -53.0, 54.0, -46.0, 79.0, false)])
	out.append([2.0, func(i: Image) -> void: _deck(i, -32.0, 54.0, -27.0, 68.0, false)])
	out.append([48.0, func(i: Image) -> void: _deck(i, -12.0, 54.0, -5.0, 79.0, false)])
	if _phase < 3:
		return
	out.append(_at(-41.0, 35.0, func(i: Image) -> void: _boat_hall(i, -41.0, 33.0)))
	out.append(on_deck.call(-22.0, 47.0, func(i: Image) -> void:
		_crate(i, -21.0, 47.5, 0.0, 6.0)
		_melon(i, _p(-21.0, 47.5, 9.0), 6.0, 4.8, 5.0)
		_crate(i, -15.0, 47.0, 0.0, 5.0)))
	out.append(on_deck.call(-31.0, 47.0, func(i: Image) -> void: _ring_stand(i, -30.0, 47.0)))
	for l in [[-49.5, 77.5], [-8.5, 77.5], [-29.5, 66.5]]:
		out.append([l[0] + l[1] + 2.0, func(i: Image) -> void:
			_c.y -= QUAY_Z
			_dock_lamp(i, l[0], l[1])
			_c.y += QUAY_Z])
	for m in [[-46.6, 60.0], [-46.6, 70.0], [-11.4, 60.0], [-11.4, 70.0], [-5.6, 62.0], [-5.6, 72.0], [-27.6, 58.0], [-52.4, 64.0]]:
		out.append(on_deck.call(m[0], m[1] + 1.0, func(i: Image) -> void: Decor._post(i, _p(m[0], m[1]), 6)))
	# Banana boats waiting at their berths.
	for b in [[-19.5, 62.0, false], [1.0, 74.0, false]]:
		out.append([b[0] + b[1], func(i: Image) -> void: _moored(i, b[0], b[1])])


## A banana boat lying along v, its bow to the open sea.
func _moored(img: Image, u: float, v: float) -> void:
	var pic := Image.load_from_file(ProjectSettings.globalize_path("res://assets/merge/banana_boat.png")).get_region(Rect2i(0, 0, 48, 36))
	pic.convert(Image.FORMAT_RGBA8)
	pic.flip_x()
	img.blend_rect(pic, Rect2i(0, 0, 48, 36), Vector2i(_p(u, v).floor()) - Vector2i(24, 24))


## The boat hall: white boards, a wide blue door towards the quay, a striped roof with a banana on it.
func _boat_hall(img: Image, u: float, v: float) -> void:
	_shade(img, _p(u, v).x + 4.0, _p(u, v).y + 4.0, 38.0, 18.0)
	var ex := 20.0
	var ey := 13.0
	_obox(img, u, v, 0.0, ex, ey, 24, WHITE_WALL, Decor.SEA_LINE, Callable(), func(right: bool, along: float, k: int) -> Color:
		var long := ey if right else ex
		var d := along - long * 0.5
		if k < 3:
			return BLUE[2] if right else BLUE[1]
		if not right:
			if absf(d + 3.0) < 4.4 and k < 18:  # A double door, shut.
				if absf(d + 3.0) > 3.8 or k == 17 or absf(d + 3.0) < 0.25:
					return BLUE[2]
				return BLUE[0] if (k > 9 and k < 15 and absf(absf(d + 3.0) - 2.0) < 1.1) else BLUE[1]
			if absf(d - 6.0) < 2.4 and k > 7 and k < 17:
				return BLUE[2] if absf(d - 6.0) > 1.8 or k == 8 or k == 16 or absf(d - 6.0) < 0.3 else (PANE[0] if k > 12 else PANE[1])
		elif absf(d) < 3.0 and k > 7 and k < 17:
			return BLUE[2] if absf(d) > 2.4 or k == 8 or k == 16 or absf(d) < 0.3 else (PANE[0] if k > 12 else PANE[1])
		var col: Color = WHITE_WALL[2] if right else WHITE_WALL[1]
		return col.darkened(0.1) if k % 4 == 0 else col)
	# The roof: its ridge runs along u, the near slope faces the quay.
	var hx := ex * 0.5
	var hy := ey * 0.5
	var gable := _layer(img)
	_panel(gable, _p(u + hx, v + hy, 24.0), _p(0, -hy) - _p(0, hy), Vector2(0, -14), func(s: float, t: float) -> Color:
		return WHITE_WALL[2] if t < 1.0 - absf(s - 0.5) * 2.0 else CLEAR)
	_add(img, gable, Decor.SEA_LINE)
	var roof := _layer(img)
	var ridge := _p(u - hx - 1.2, v, 39.0)
	var eave := _p(u - hx - 1.2, v + hy + 1.4, 21.0)
	var way := _p(hx + 1.2, 0) - _p(-hx - 1.2, 0)
	_panel(roof, eave, way, ridge - eave, func(s: float, t: float) -> Color:
		var col: Color = BLUE[1] if int(s * 9.0) % 2 == 0 else WHITE_WALL[0]
		return col.lightened(0.25) if t > 0.9 else (col.darkened(0.13) if t < 0.16 else col))
	_line(roof, ridge + way, _p(u + hx + 1.2, v - hy - 1.2, 22.0), BLUE[2], 3)
	_line(roof, ridge + way, eave + way, BLUE[2], 2)
	_add(img, roof, Decor.SEA_LINE)
	var mid := ridge + way * 0.5
	_rect(img, floori(mid.x) - 5, floori(mid.y) - 7, floori(mid.x) - 4, floori(mid.y) - 1, WOOD[1])
	_rect(img, floori(mid.x) + 4, floori(mid.y) - 7, floori(mid.x) + 5, floori(mid.y) + 2, WOOD[2])
	Decor._banana(img, mid + Vector2(0, -25), 18.0, 0.12 * PI, 0.88 * PI, 5.6)


## Swim rings on a peg board, for cats that set out for home.
func _ring_stand(img: Image, u: float, v: float) -> void:
	_obox(img, u, v, 0.0, 11.0, 1.4, 14, WOOD)
	for i in range(2):
		var at := _p(u - 2.6 + 5.4 * float(i), v + 0.8, 7.0).floor()
		var pal: Array = [Color("#F2584E"), Color("#FFFFFF")] if i == 0 else [RIND[0], Color("#FFF6EA")]
		var one := _layer(img)
		for y in range(-5, 6):
			for x in range(-5, 5):
				var d := Vector2(float(x) + 0.5, float(y) - (float(x) + 0.5) * 0.5)
				if d.length() < 4.8 and d.length() > 1.9:
					_put(one, int(at.x) + x, int(at.y) + y, pal[0 if fposmod(d.angle() / TAU * 4.0 + 0.5, 1.0) < 0.55 else 1])
		_add(img, one, Decor.SEA_LINE)


func _dock_lamp(img: Image, u: float, v: float) -> void:
	var at := _p(u, v).floor()
	_post(img, at, 18, [BLUE[0], BLUE[1], BLUE[2]], Decor.SEA_LINE)
	var one := _layer(img)
	_rect(one, int(at.x) - 3, int(at.y) - 25, int(at.x) + 2, int(at.y) - 20, PANE[0])
	_rect(one, int(at.x) - 4, int(at.y) - 27, int(at.x) + 3, int(at.y) - 26, BLUE[1])
	_rect(one, int(at.x) - 3, int(at.y) - 19, int(at.x) + 2, int(at.y) - 19, BLUE[2])
	_add(img, one, Decor.SEA_LINE)
	_lamps.append(at + Vector2(0, -22))


## A lighthouse in the colours of a melon.
func _lighthouse(img: Image, u: float, v: float) -> void:
	_shade(img, _p(u, v).x + 3.0, _p(u, v).y + 3.0, 21.0, 9.0)
	_lathe_line(img, u, v, 0.0, 5, 17.0, STONE)
	var tower := _layer(img)
	var bands := {}
	for k in range(54):
		bands[k] = FLESH if (k / 11) % 2 == 0 else [Color("#FFFFFF"), Color("#FFF1DC"), Color("#DCC8B8")]
	_lathe(tower, u, v, 5.0, 54, func(k: int) -> float: return 12.6 - 5.0 * float(k) / 54.0, FLESH, CLEAR, bands)
	_add(img, tower, LINE)
	var at := _p(u, v).floor()
	for w in [[2, 12, 7], [2, 34, 5]]:  # Door and window.
		var one := _layer(img)
		_rect(one, int(at.x) + w[0] - 3, int(at.y) - w[1] + 8, int(at.x) + w[0] + 1, int(at.y) - w[1] + 8 + w[2], RIND[1] if w[1] == 12 else PANE[0])
		_add(img, one, LINE)
	_lathe_line(img, u, v, 59.0, 3, 11.0, [RIND_PALE[1], RIND[0], RIND[2]])
	var glass := _layer(img)
	_lathe(glass, u, v, 62.0, 10, func(_k: int) -> float: return 6.0, [PANE[0], PANE[0], PANE[1]])
	_add(img, glass, LINE)
	var cap := _layer(img)
	_lathe(cap, u, v, 72.0, 11, func(k: int) -> float: return maxf(9.0 - 0.85 * float(k), 0.8), [RIND_PALE[1], RIND[0], RIND[2]])
	_add(img, cap, RIND_LINE)
	_lamps.append(at + Vector2(0, -67))


# --- The building site -------------------------------------------------------------------------

## A flat barge, afloat.
func _barge(img: Image, u: float, v: float, ex: float, ey: float) -> void:
	_obox(img, u, v, 0.0, ex, ey, 7, [Color("#B9C0CC"), TRIM[1], TRIM[2]], LINE, func(uu: float, vv: float) -> Color:
			return Color("#8C95A6") if maxf(absf(uu - u) - ex * 0.5, absf(vv - v) - ey * 0.5) > -1.0 else (WOOD[1] if fposmod(uu, 2.0) < 0.45 else WOOD[0]),
		func(right: bool, _along: float, k: int) -> Color:
			return Decor.SEA_FOAM if k == 0 else (Color("#FFF6EA") if k == 5 else (TRIM[2] if right else TRIM[1])))


func _buoy(img: Image, u: float, v: float) -> void:
	var at := _p(u, v).floor()
	_ellipse(img, at.x, at.y + 1.0, 7.0, 3.0, Color(Decor.SEA_FOAM, 0.8))
	var one := _layer(img)
	_ball(one, at.x, at.y - 2.0, 4.0, 4.0, TRIM)
	_rect(one, int(at.x) - 4, int(at.y) - 3, int(at.x) + 3, int(at.y) - 2, Color("#FFF6EA"))
	_rect(one, int(at.x) - 1, int(at.y) - 10, int(at.x), int(at.y) - 6, STEEL[1])
	_rect(one, int(at.x) - 1, int(at.y) - 12, int(at.x), int(at.y) - 11, GOLD[1])
	_add(img, one, LINE)


## A stake with a rag of colour, where something will stand.
func _stake(img: Image, u: float, v: float, col: Color) -> void:
	_flag(img, _p(u, v).floor(), 12, col)


## Phase 1: sand is pumped up from the sea floor, and everything is marked out.
func _site_things() -> Array:
	var out: Array = []
	for b in [[-74.0, -30.0], [-72.0, 30.0], [-40.0, 74.0], [30.0, 74.0], [74.0, 34.0], [74.0, -30.0], [34.0, -74.0], [-30.0, -74.0], [74.0, 74.0]]:
		out.append(_at(b[0], b[1], func(i: Image) -> void: _buoy(i, b[0], b[1]), true))
	# The heap that will be the volcano, with a fence of sheet piles behind.
	var damp := [SAND[2], SAND[3], SAND[4]]
	out.append(_at(-34.0, -30.0, func(i: Image) -> void: _heap(i, -30.0, -30.0, 34.0, 56, BASALT, BASALT[3])))
	out.append(_at(-10.0, -30.0, func(i: Image) -> void: _heap(i, -8.0, -30.0, 14.0, 20, damp, Color("#7E5426"))))
	out.append(_at(-28.0, -6.0, func(i: Image) -> void: _heap(i, -30.0, -5.0, 15.0, 22, damp, Color("#7E5426"))))
	out.append(_at(-6.0, -8.0, func(i: Image) -> void: _plough(i, -6.0, -10.0)))
	# The sand pump at sea, its pipe on floats up to the beach.
	out.append(_at(-25.0, 66.0, func(i: Image) -> void:
		_barge(i, -26.0, 66.0, 22.0, 15.0)
		_c.y -= 7.0
		_cabin(i, -31.0, 65.0)
		_lathe_line(i, -19.0, 65.0, 0.0, 12, 8.0, [CRANE[0], CRANE[1], CRANE[2]])
		_c.y += 7.0, true))
	out.append([10.0, func(i: Image) -> void:
		for k in range(9):
			var v := 57.0 - float(k) * 3.6
			_roll(i, true, v - 3.0, v, -18.0, 1.0 + (float(k) * 0.6 if k > 4 else 0.0), 1.3, STEEL, [STEEL[1], Color("#38404F")], Color("#38404F"))])
	out.append(_at(-18.0, 24.0, func(i: Image) -> void: _heap(i, -18.0, 22.0, 13.0, 14, damp, Color("#7E5426"))))
	# A barge with stone and timber on the other side.
	out.append(_at(68.0, -4.0, func(i: Image) -> void:
		_barge(i, 68.0, -4.0, 15.0, 27.0)
		_c.y -= 7.0
		_logs(i, 67.0, -11.0, 11.0)
		_heap(i, 68.0, 3.0, 6.0, 9, STONE, Color("#4E4A4C"))
		_c.y += 7.0, true))
	# The camp.
	out.append(_at(34.0, -36.0, func(i: Image) -> void: _tent(i, 34.0, -36.0, 16.0, 13.0, 8.0, 18.0, false, [Color("#FFF6EA"), FLESH[1], Color("#E2DCD6"), FLESH[2]], WOOD_LINE)))
	out.append(_at(14.0, -40.0, func(i: Image) -> void: _tent(i, 14.0, -40.0, 14.0, 12.0, 8.0, 17.0, false, [Color("#FFF6EA"), RIND[0], Color("#E2DCD6"), RIND[1]], WOOD_LINE)))
	out.append(_at(44.0, -16.0, func(i: Image) -> void: _plan_table(i, 42.0, -16.0)))
	out.append(_at(20.0, -12.0, func(i: Image) -> void: _planks(i, 20.0, -14.0, 14.0, 8.0, 5)))
	out.append(_at(22.0, 6.0, func(i: Image) -> void: _logs(i, 20.0, 6.0, 15.0)))
	out.append(_at(38.0, 4.0, func(i: Image) -> void: _stones(i, 38.0, 6.0)))
	for c in [[4.0, 24.0, 7.0], [11.0, 28.0, 6.0], [30.0, 24.0, 6.0]]:
		out.append(_at(c[0], c[1], func(i: Image) -> void: _crate(i, c[0], c[1], 0.0, c[2])))
	out.append(_at(26.0, 36.0, func(i: Image) -> void: _wheelbarrow(i, 26.0, 36.0)))
	out.append(_at(38.0, 34.0, func(i: Image) -> void: _paw_sign(i, 38.0, 34.0)))
	for s in [[42.0, 20.0, FLESH[1]], [6.0, 42.0, RIND[0]], [-6.0, 8.0, GOLD[1]], [48.0, -34.0, BLUE[1]], [-40.0, 20.0, GOLD[1]], [10.0, 12.0, FLESH[1]]]:
		out.append(_at(s[0], s[1], func(i: Image) -> void: _stake(i, s[0], s[1], s[2])))
	# The first palm.
	out.append(_at(-46.0, 8.0, func(i: Image) -> void: _plant(i, -46.0, 8.0, 1)))
	return out


## Phase 2: the island has its shape, the volcano goes up in steps, and every house stands boarded up
## under its sheet.
func _shell_things() -> Array:
	var out: Array = []
	_jungle(out, 0.45)
	out.append(_at(24.0, -56.0, func(i: Image) -> void: _hut(i, 24.0, -56.0, 13.0, 13.0, 25, 25.0, true, FLESH)))
	out.append(_at(23.0, -34.0, func(i: Image) -> void: _hut(i, 23.0, -34.0, 13.0, 15.0, 25, 27.0, true, [GOLD[0], GOLD[1], GOLD[2]])))
	out.append(_at(46.0, -58.0, func(i: Image) -> void: _hut(i, 46.0, -58.0, 15.0, 12.0, 24, 24.0, false, BLUE)))
	out.append(_at(27.0, -6.0, func(i: Image) -> void: _melon_house(i, 28.0, -6.0)))
	out.append(_at(19.0, 20.0, func(i: Image) -> void: _ice_shop(i, 18.0, 21.0)))
	out.append(_at(17.0, 53.0, func(i: Image) -> void: _fruit_bar(i, 17.0, 53.0)))
	out.append(_at(-41.0, 35.0, func(i: Image) -> void: _shell(i, -41.0, 33.0, 20.0, 13.0, 26, BLUE)))
	out.append(_at(-61.0, 26.0, func(i: Image) -> void:
		_lathe_line(i, -61.0, 26.0, 0.0, 5, 17.0, STONE)
		_lathe_line(i, -61.0, 26.0, 5.0, 24, 12.0, STONE)
		_lathe_line(i, -61.0, 26.0, 29.0, 3, 13.0, PLY)))
	out.append(_at(3.0, -3.0, func(i: Image) -> void: _crane(i, 3.0, -3.0)))
	out.append(_at(45.0, -36.0, func(i: Image) -> void:
		_planks(i, 40.0, -38.0, 14.0, 9.0, 4)
		_heap(i, 52.0, -28.0, 8.0, 10, [SAND[1], SAND[3], SAND[4]], Color("#7E5426"))))
	out.append(_at(40.0, 6.0, func(i: Image) -> void: _mixer(i, 40.0, 4.0)))
	out.append(_at(44.0, 24.0, func(i: Image) -> void: _stones(i, 44.0, 22.0)))
	out.append(_at(12.0, 34.0, func(i: Image) -> void: _logs(i, 10.0, 34.0, 16.0)))
	out.append(_at(-7.0, 32.0, func(i: Image) -> void: _wheelbarrow(i, -7.0, 32.0)))
	out.append(_at(54.0, 2.0, func(i: Image) -> void: _paw_sign(i, 54.0, 2.0)))
	out.append(_at(36.0, 44.0, func(i: Image) -> void: _tent(i, 38.0, 44.0, 13.0, 15.0, 8.0, 17.0, true, [Color("#FFF6EA"), RIND[0], Color("#E2DCD6"), RIND[1]], WOOD_LINE)))
	for c in [[54.0, 34.0], [58.0, 14.0], [40.0, -16.0], [0.0, 46.0]]:
		out.append(_at(c[0], c[1], func(i: Image) -> void: _cone(i, c[0], c[1])))
	_dock(out)
	out.append([-14.0, func(i: Image) -> void:
		_c.y -= QUAY_Z
		_crate(i, -21.0, 48.0, 0.0, 6.0)
		_crate(i, -14.0, 48.0, 0.0, 7.0)
		_barrel(i, -31.0, 48.0, BLUE)
		_c.y += QUAY_Z])
	out.append(_at(14.0, 74.0, func(i: Image) -> void:
		_barge(i, 14.0, 75.0, 24.0, 10.0)
		_c.y -= 7.0
		_logs(i, 9.0, 75.0, 9.0)
		_crate(i, 20.0, 75.0, 0.0, 6.0)
		_c.y += 7.0, true))
	return out


# --- Smoke and light over the crater ------------------------------------------------------------

## Ordered dither: whether a pixel is on for an amount from 0 to 1.
static func _dots(x: int, y: int, amount: float) -> bool:
	const ORDER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
	return amount > (float(ORDER[posmod(y, 4) * 4 + posmod(x, 4)]) + 0.5) / 16.0


## Round puffs that swell while they rise and drift off, and melt away at the top. The puffs that left last are
## in front. With `glow` only the light of the lava on them, on the side that faces down.
func _make_smoke(glow: bool) -> Image:
	var sheet := Image.create(SMOKE_SIZE.x * 8, SMOKE_SIZE.y * SMOKE_STEPS / 8, false, Image.FORMAT_RGBA8)
	for step in range(SMOKE_STEPS):
		var puffs := []
		for i in range(PUFFS):
			var k := fposmod(float(step) / float(SMOKE_STEPS) + float(i) / float(PUFFS), 1.0)
			var side := sin(float(i) * 2.4)
			var at := SMOKE_FOOT + Vector2(side * (4.0 + 10.0 * k) + 26.0 * k * k + 2.0 * sin(k * 5.0 + float(i)), -98.0 * pow(k, 0.85))
			var r := (5.0 + 9.0 * sqrt(k) + 2.5 * cos(float(i) * 1.7) * k) * minf(1.0, (1.0 - k) * 2.6) * minf(1.0, k * 20.0)
			puffs.append([k, at, r])
			# A smaller lump on its side, so that it isn't a plain ball.
			puffs.append([k + 0.001, at + Vector2(-signf(side) * r * 0.75, r * 0.3), r * 0.62])
		puffs.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		var corner := Vector2i(step % 8, step / 8) * SMOKE_SIZE
		for y in range(SMOKE_SIZE.y):
			for x in range(SMOKE_SIZE.x):
				for puff in puffs:
					var q := (Vector2(x, y) + Vector2(0.5, 0.5) - (puff[1] as Vector2)) / maxf(puff[2], 0.01)
					if q.length() >= 1.0 or float(puff[2]) < 1.2:
						continue
					var col := CLEAR
					if glow:
						var up := (SMOKE_FOOT.y - float(y)) / 84.0
						var warm := (0.62 + 0.75 * q.y - 0.25 * q.x) * (1.0 - up) * 1.25
						if _dots(x, y, (warm - 0.62) * 3.0):
							col = LAVA[1]
						elif _dots(x, y, (warm - 0.3) * 3.0):
							col = LAVA[2]
						elif _dots(x, y, (warm - 0.08) * 3.0):
							col = Color(LAVA[3], 0.55)
					else:
						var light := -q.x * 0.55 - q.y * 0.75
						col = SMOKE[0 if light > 0.42 else (1 if light > -0.05 else (2 if light > -0.55 else 3))]
					sheet.set_pixelv(corner + Vector2i(x, y), col)
					break
	return sheet


## The light that hangs round the crater, in rings of dots, a little wider in each frame.
func _make_lava_light() -> Image:
	var sheet := Image.create(LIGHT_SIZE.x * 3, LIGHT_SIZE.y, false, Image.FORMAT_RGBA8)
	for step in range(3):
		for y in range(LIGHT_SIZE.y):
			for x in range(LIGHT_SIZE.x):
				var q := (Vector2(x, y) + Vector2(0.5, 0.5) - Vector2(LIGHT_SIZE) * 0.5) / (Vector2(LIGHT_SIZE) * 0.5)
				var near := (1.0 - q.length() / (0.88 + 0.06 * float(step))) * 4.0
				if near <= 0.0:
					continue
				var ring := floorf(near) + (1.0 if _dots(x, y, fposmod(near, 1.0)) else 0.0)
				if ring > 0.0:
					sheet.set_pixel(step * LIGHT_SIZE.x + x, y, Color(LAVA[3].lerp(LAVA[2], ring / 4.0), 0.15 * ring))
	return sheet


# --- Night and flames --------------------------------------------------------------------------

func _summer_night() -> Image:
	var out := _night_of(_make_summer, SUMMER_LIGHTS)
	return out


## Licking flames: tongues on a wide foot, yellow inside, orange outside.
static func _flames(img: Image, at: Vector2, wide: float, tall: float, step: int) -> void:
	for layer in [[1.0, 1.0, Color("#E8452E")], [0.8, 0.84, Color("#FF7A2E")], [0.58, 0.62, Color("#FFB23E")], [0.34, 0.38, Color("#FFF0A0")]]:
		for x in range(floori(-wide), ceili(wide) + 1):
			var k := (float(x) + 0.5) / (wide * float(layer[0]))
			if absf(k) >= 1.0:
				continue
			var turn := float(step) * TAU / 4.0
			var tongue := 0.66 + 0.34 * sin(k * 7.0 + turn) * cos(k * 3.0 - turn)
			var up := tall * float(layer[1]) * pow(1.0 - absf(k), 0.75) * tongue
			var sway := sin(turn + 1.0) * 1.6
			for y in range(int(up)):
				_put(img, floori(at.x + float(x) + sway * float(y) / tall), int(at.y) - y, layer[2])


func _make_fire() -> Image:
	var sheet := Image.create(288, 72, false, Image.FORMAT_RGBA8)
	var keep := _c
	_c = Vector2(36, 54)
	for step in range(4):
		var one := Image.create(72, 72, false, Image.FORMAT_RGBA8)
		_fire_pit(one, 0.0, 0.0, step)
		for s in range(6):  # Sparks.
			var k := fposmod(float(step) / 4.0 + float(s) * 0.37, 1.0)
			_put(one, 36 + roundi(13.0 * sin(float(s) * 2.3 + k * 2.0)), 26 - int(k * 25.0), Color("#FFD867"))
		sheet.blit_rect(one, Rect2i(0, 0, 72, 72), Vector2i(step * 72, 0))
	_c = keep
	return sheet


## The dance steps of cat_fun.png, with a garland of flowers instead of the collar.
func _make_dancers() -> Image:
	const COLLARS := [Color("#4FA6E2"), Color("#F2545B"), Color("#8CD14A"), Color("#B76CE0"), Color("#FFD04A")]
	const PETALS := [Color("#FF7FA8"), Color("#FFF6EA"), Color("#FFD545")]
	var cats := Image.load_from_file(ProjectSettings.globalize_path("res://assets/merge/cat_fun.png"))
	cats.convert(Image.FORMAT_RGBA8)
	var sheet := cats.get_region(Rect2i(4 * 24, 0, 4 * 24, 5 * 20))
	for row in range(5):
		for column in range(4):
			var collar := Rect2i()
			for y in range(20):
				for x in range(24):
					if sheet.get_pixel(column * 24 + x, row * 20 + y).is_equal_approx(COLLARS[row]):
						var dot := Rect2i(x, y, 1, 1)
						collar = dot if collar.size.x == 0 else collar.merge(dot)
			if collar.size.x == 0:
				continue
			for i in range(collar.size.x + 2):
				var low := 0 if i == 0 or i == collar.size.x + 1 else 1
				for d in range(2):
					var at := Vector2i(clampi(collar.position.x - 1 + i, 0, 23), clampi(collar.end.y - 2 + low + d, 0, 19))
					sheet.set_pixelv(Vector2i(column * 24, row * 20) + at, PETALS[(i + d) % 3])
	return sheet


## A melon to play volleyball with: 4 frames of 8x8, turning.
func _make_ball() -> Image:
	var sheet := Image.create(32, 8, false, Image.FORMAT_RGBA8)
	for step in range(4):
		for y in range(8):
			for x in range(8):
				var q := Vector2(float(x) - 3.5, float(y) - 3.5)
				if q.length() < 4.1:
					var stripe := posmod(x + y + step, 4) < 2
					sheet.set_pixel(step * 8 + x, y, RIND_LINE if q.length() > 3.1 else (RIND[1] if stripe else RIND_PALE[0]))
	return sheet


func _make_torch_flames() -> Image:
	var sheet := Image.create(48, 16, false, Image.FORMAT_RGBA8)
	for step in range(4):
		var one := Image.create(12, 16, false, Image.FORMAT_RGBA8)
		_flames(one, Vector2(6, 14), 3.6, 13.0, step)
		sheet.blit_rect(one, Rect2i(0, 0, 12, 16), Vector2i(step * 12, 0))
	return sheet
