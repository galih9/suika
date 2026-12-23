class_name MergeWeather
extends Node2D

## Weather over the Merge island: light rain, a thunderstorm, a desert storm, snow or falling leaves. It goes with day and
## with night, and stays until another potion or the Clear sky button changes it (SaveManager keeps it).
##
## Kept cheap for phones: all drops (or grains) are one draw, moved by the vertex shader; the change of
## light and the lightning are only the board's and the sky's own colours; the dust is the one layer that
## covers the screen. Splashes on the ground are a few dozen tiny rects.
##
## This node goes over the board and under the HUD. The splashes are a layer inside the board, on the ground.

enum Kind { CLEAR, RAIN, STORM, SAND, SNOW, LEAVES }
## What can be left on the ground where something came down.
enum Land { DROP, RING, SNOW, LEAF }

const RAIN_SHADER := preload("res://shaders/weather_rain.gdshader")
const SAND_SHADER := preload("res://shaders/weather_sand.gdshader")
const DRIFT_SHADER := preload("res://shaders/weather_drift.gdshader")
const DUST_SHADER := preload("res://shaders/weather_dust.gdshader")

## "light" is what the island's colours are multiplied by, "cover" how much of the sky its own colours
## ("top", "bottom", "cloud") hide, "wind" how much faster the clouds go, "splashes" how many come
## down on each tile a second, and "night" what a night does to the colours of what's in the air.
const LOOKS := {
	Kind.RAIN: {
		"light": Color(0.85, 0.91, 0.97), "cover": 0.88, "top": Color("#7C9DB8"), "bottom": Color("#B9D0D6"),
		"cloud": Color("#E2EBEF"), "wind": 1.4, "splashes": 0.7,
	},
	Kind.STORM: {
		"light": Color(0.58, 0.65, 0.8), "cover": 1.0, "top": Color("#343D5C"), "bottom": Color("#697B98"),
		"cloud": Color("#8390AB"), "wind": 4.0, "splashes": 2.2,
	},
	Kind.SAND: {
		"light": Color(1.0, 0.86, 0.66), "cover": 1.0, "top": Color("#C98B4B"), "bottom": Color("#EFCB8C"),
		"cloud": Color("#F7DDAA"), "wind": 7.0, "splashes": 0.0,
		"night": Color(0.58, 0.54, 0.62),
	},
	Kind.SNOW: {
		"light": Color(0.9, 0.95, 1.05), "cover": 0.9, "top": Color("#94ABC8"), "bottom": Color("#DCE6F0"),
		"cloud": Color("#F6FAFF"), "wind": 1.2, "splashes": 0.55, "night": Color(0.8, 0.84, 1.0),
	},
	Kind.LEAVES: {
		"light": Color(1.05, 0.95, 0.82), "cover": 0.8, "top": Color("#E9A766"), "bottom": Color("#FBE6BE"),
		"cloud": Color("#FFF3DC"), "wind": 2.5, "splashes": 0.16, "night": Color(0.62, 0.58, 0.72),
	},
}
const FADE := 1.4  # Seconds for weather to come or go.
const PIXEL := 3.0
const RAIN_DROPS := 150
const STORM_DROPS := 300
const GRAINS := 240
const FLAKES := 210
const LEAVES := 70
const LEAF_TONES: Array[Color] = [Color("#E8642C"), Color("#F2A531"), Color("#C23A2B")]
## The frames of what sails down: # is full colour, + a darker shade. Flakes go from far to near; a leaf
## turns over from one frame to the next.
const FLAKE_SHAPES := [
	[".....", ".....", "..#..", ".....", "....."],
	[".....", ".....", "..##.", "..##.", "....."],
	[".....", "..#..", ".###.", "..#..", "....."],
	["..#..", ".#.#.", "#.#.#", ".#.#.", "..#.."],
]
const LEAF_SHAPES := [
	[".......", "...##..", "..###+.", ".###+#.", ".##+##.", ".#+##..", "+......"],
	[".......", ".......", ".####..", "######.", "+++++++", ".####..", "......."],
	["+......", ".#+##..", ".##+##.", ".###+#.", "..###+.", "...##..", "......."],
	[".......", ".......", ".......", ".#####.", "+++++++", ".......", "......."],
]
const NIGHT_SOFTER := 0.55  # Nights are dark already, so weather takes less light then.
const MAX_SPLASHES := 160
const LAND_LIFE := {Land.DROP: 0.32, Land.RING: 0.32, Land.SNOW: 2.4, Land.LEAF: 5.0}  # Seconds.
const SPLASH := Color(0.88, 0.96, 1.0, 0.75)
## Lightning: seconds between two strikes, how long one lights things up, and what it does to the light.
const STRIKE_GAP := Vector2(5.0, 12.0)
const STRIKE_TIME := 0.7
const BOLT_TIME := 0.3
const STRIKE_LIGHT := Color(1.12, 1.17, 1.32)
const BOLT_BLOCK := 6.0

var _board: MergeBoard
var _sky: CasualBackground
var _kind: int = Kind.CLEAR
var _shown := {Kind.RAIN: 0.0, Kind.STORM: 0.0, Kind.SAND: 0.0, Kind.SNOW: 0.0, Kind.LEAVES: 0.0}  # How much of each there is now.
var _layers := {}  # Kind -> its CanvasItems.
var _materials: Array[ShaderMaterial] = []
var _splash_layer: Node2D
var _splashes: Array[Vector3] = []  # x, y (on the board), age.
var _splash_kinds: Array[int] = []  # The Land of each.
var _splash_due := {}  # Kind -> how many it still owes.
var _bolt_layer: Node2D
var _bolt: Array[Rect2] = []
var _strike_age := STRIKE_TIME
var _next_strike := 2.0
var _thunder_in := -1.0
var _thunder_far := 0.0
var _rng := RandomNumberGenerator.new()


func setup(board: MergeBoard, sky: CasualBackground) -> void:
	_board = board
	_sky = sky
	_rng.randomize()
	var rain := {"tone": Color(0.92, 0.98, 1.0, 0.85), "slant": 0.13, "drop_length": 9.0, "speed": 760.0}
	var storm := {"tone": Color(0.8, 0.9, 1.0, 0.66), "slant": 0.34, "drop_length": 15.0, "speed": 1500.0}
	var sand := {"light_tone": Color("#FFE7B4"), "dark_tone": Color("#A8683A"), "speed": 1050.0}
	var dust := {"thin_tone": Color("#E9B56C", 0.1), "thick_tone": Color("#DDA05A", 0.56), "noise": _dust_noise()}
	var snow := {
		"shapes": _shape_strip(FLAKE_SHAPES), "frame_size": 5.0, "speed": Vector2(26.0, 105.0), "sway": 22.0,
		"tone_a": Color.WHITE, "tone_b": Color("#EAF4FF"), "tone_c": Color.WHITE,
	}
	var leaves := {
		"shapes": _shape_strip(LEAF_SHAPES), "frame_size": 7.0, "speed": Vector2(105.0, 125.0), "sway": 46.0, "spin": 4.5,
		"tone_a": LEAF_TONES[0], "tone_b": LEAF_TONES[1], "tone_c": LEAF_TONES[2],
	}
	_layers = {
		Kind.RAIN: [_new_layer(RAIN_SHADER, rain, RAIN_DROPS)],
		Kind.STORM: [_new_layer(RAIN_SHADER, storm, STORM_DROPS)],
		Kind.SAND: [_new_layer(DUST_SHADER, dust, 0), _new_layer(SAND_SHADER, sand, GRAINS)],
		Kind.SNOW: [_new_layer(DRIFT_SHADER, snow, FLAKES)],
		Kind.LEAVES: [_new_layer(DRIFT_SHADER, leaves, LEAVES)],
	}
	_splash_layer = Node2D.new()
	_splash_layer.draw.connect(_draw_splashes)
	_board.add_ground_layer(_splash_layer)
	_bolt_layer = Node2D.new()
	_bolt_layer.visible = false
	_bolt_layer.draw.connect(_draw_bolt)
	add_child(_bolt_layer)
	_apply()


func amount_of(kind: int) -> float:
	return _shown.get(kind, 0.0)


## Changes the weather. With `at_once` it's simply there, for when the island opens.
func show_weather(kind: int, at_once: bool = false) -> void:
	_kind = kind
	if at_once:
		for k in _shown.keys():
			_shown[k] = 1.0 if k == kind else 0.0
	_next_strike = 1.8  # The first one soon, so it's clear what this weather is.
	AudioManager.play_weather(kind)
	_apply()


func _process(delta: float) -> void:
	var busy := _kind != Kind.CLEAR
	for k in _shown.keys():
		busy = busy or _shown[k] > 0.0
		_shown[k] = move_toward(_shown[k], 1.0 if k == _kind else 0.0, delta / FADE)
	if not busy and _strike_age >= STRIKE_TIME and _splashes.is_empty():
		return
	_run_strikes(delta)
	_run_splashes(delta)
	_apply()


## Puts the weather of this moment on the sky, the island and the drops.
func _apply() -> void:
	var flash := _flash()
	var light := Color.WHITE
	var total := 0.0
	var cover := 0.0
	var top := Color(0, 0, 0, 0)
	var bottom := top
	var cloud := top
	var wind := 1.0
	for k in _shown.keys():
		var share: float = _shown[k]
		if share <= 0.0:
			continue
		var look: Dictionary = LOOKS[k]
		light *= Color.WHITE.lerp(look["light"], share * (1.0 - NIGHT_SOFTER * _board.night))
		total += share
		cover += share * float(look["cover"])
		top += (look["top"] as Color) * share
		bottom += (look["bottom"] as Color) * share
		cloud += (look["cloud"] as Color) * share
		wind += share * (float(look["wind"]) - 1.0)
	if total > 0.0:
		_sky.cover_top = top / total
		_sky.cover_bottom = bottom / total
		_sky.cover_cloud = cloud / total
	_sky.cover = minf(cover, 1.0)
	_sky.wind = wind
	_sky.flash = flash
	_board.weather_light = light.lerp(STRIKE_LIGHT, flash)

	# Simplify Mode is for telling items apart, so nothing falls in front of them there.
	var hidden := _board.is_simplify_mode()
	_splash_layer.visible = not hidden
	var area := get_viewport_rect().size if is_inside_tree() else Vector2(720, 1280)
	for k in _layers.keys():
		for layer: Node2D in _layers[k]:
			layer.visible = _shown[k] > 0.0 and not hidden
			if not layer.visible:
				continue
			var m := layer.material as ShaderMaterial
			m.set_shader_parameter("amount", _shown[k])
			m.set_shader_parameter("scroll", _board.position)
			layer.modulate = Color.WHITE.lerp(LOOKS[k].get("night", Color.WHITE), _board.night)
			if layer.get_meta("area", Vector2.ZERO) != area:
				layer.set_meta("area", area)
				m.set_shader_parameter("area", area)
				layer.queue_redraw()


# --- Drops, grains and dust --------------------------------------------------------------------

## A layer of `count` quads for a shader to move about, or with 0 one quad as big as the screen.
func _new_layer(shader: Shader, settings: Dictionary, count: int) -> Node2D:
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("px", PIXEL)
	for key in settings.keys():
		m.set_shader_parameter(key, settings[key])
	var layer := Node2D.new()
	layer.material = m
	layer.visible = false
	layer.draw.connect(_draw_quads.bind(layer, count))
	add_child(layer)
	return layer


func _draw_quads(layer: Node2D, count: int) -> void:
	var area: Vector2 = layer.get_meta("area", Vector2(720, 1280))
	var corners := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var order := PackedInt32Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = 4711
	for i in range(maxi(count, 1)):
		var at := Vector2(rng.randf(), rng.randf())
		var color := Color(rng.randf(), float(i) / float(maxi(count, 1)), 0.0)
		for corner: Vector2 in corners:
			points.append(at if count > 0 else corner * area)
			uvs.append(corner)
			colors.append(color)
		for step in [0, 1, 2, 0, 2, 3]:
			order.append(i * 4 + step)
	RenderingServer.canvas_item_add_triangle_array(layer.get_canvas_item(), order, points, colors, uvs)
	# The shader moves the quads all over the screen, which the engine can't know.
	RenderingServer.canvas_item_set_custom_rect(layer.get_canvas_item(), true, Rect2(Vector2.ZERO, area))


## Shapes drawn with characters, as one picture with a frame for each.
static func _shape_strip(shapes: Array) -> Texture2D:
	var size: int = shapes[0].size()
	var img := Image.create(size * shapes.size(), size, false, Image.FORMAT_RGBA8)
	for i in range(shapes.size()):
		for y in range(size):
			for x in range(size):
				var mark: String = shapes[i][y][x]
				if mark != ".":
					img.set_pixel(i * size + x, y, Color.WHITE if mark == "#" else Color(0.68, 0.6, 0.6))
	return ImageTexture.create_from_image(img)


static func _dust_noise() -> Texture2D:
	var noise := FastNoiseLite.new()
	noise.seed = 88
	noise.frequency = 0.028
	noise.fractal_octaves = 3
	return ImageTexture.create_from_image(noise.get_seamless_image(128, 128))


# --- Splashes ----------------------------------------------------------------------------------

func _run_splashes(delta: float) -> void:
	for i in range(_splashes.size() - 1, -1, -1):
		_splashes[i].z += delta
		if _splashes[i].z >= float(LAND_LIFE[_splash_kinds[i]]):
			_splashes.remove_at(i)
			_splash_kinds.remove_at(i)
	if not _board.is_simplify_mode():
		var cells := _board.get_cells()
		var to_screen := _board.get_global_transform_with_canvas()
		var screen := get_viewport_rect()
		for k in _shown.keys():
			var rate := float(LOOKS[k]["splashes"]) * float(_shown[k])
			if rate <= 0.0:
				continue
			var due := minf(float(_splash_due.get(k, 0.0)) + rate * float(cells.size()) * delta, 40.0)
			while due >= 1.0:
				due -= 1.0
				var cell := cells[_rng.randi_range(0, cells.size() - 1)]
				var u := _rng.randf_range(-0.45, 0.45)
				var v := _rng.randf_range(-0.45, 0.45)
				var at := _board.cell_to_local(cell) + Vector2((u - v) * MergeBoard.TILE_HALF.x, (u + v) * MergeBoard.TILE_HALF.y)
				var kind := _landing(k, _board.is_water(cell))
				if kind >= 0 and _splashes.size() < MAX_SPLASHES and screen.has_point(to_screen * at):
					at = at.floor()
					_splashes.append(Vector3(at.x, at.y, 0.0))
					_splash_kinds.append(kind)
			_splash_due[k] = due
	_splash_layer.queue_redraw()


## What it leaves when it comes down, or -1 for nothing (snow is gone at once on water).
static func _landing(kind: int, on_water: bool) -> int:
	match kind:
		Kind.SNOW: return -1 if on_water else Land.SNOW
		Kind.LEAVES: return Land.LEAF
	return Land.RING if on_water else Land.DROP


## On land a drop bounces up in two bits; on water it leaves a ring. Snow and leaves lie there for a while.
func _draw_splashes() -> void:
	for i in range(_splashes.size()):
		var s := _splashes[i]
		var kind := _splash_kinds[i]
		var age := s.z / float(LAND_LIFE[kind])
		if kind == Land.SNOW:
			var white := Color(1.0, 1.0, 1.0, 0.9 * minf((1.0 - age) * 2.0, 1.0))
			_splash_layer.draw_rect(Rect2(s.x, s.y, 2.0 + float(posmod(int(s.x), 2)), 1.0), white)
			continue
		if kind == Land.LEAF:
			var leaf: Color = LEAF_TONES[posmod(int(s.x + s.y), LEAF_TONES.size())]
			leaf.a = minf((1.0 - age) * 3.0, 1.0)
			_splash_layer.draw_rect(Rect2(s.x, s.y, 3.0, 1.0), leaf)
			_splash_layer.draw_rect(Rect2(s.x + 1.0, s.y - 1.0, 2.0, 1.0), leaf.lightened(0.15))
			continue
		var step := int(age * 3.0)
		var color := Color(SPLASH, SPLASH.a * (1.0 - 0.28 * float(step)))
		if kind == Land.RING:
			var r := 1.0 + float(step)
			_splash_layer.draw_rect(Rect2(s.x - r, s.y - r * 0.5 - 0.5, r * 2.0, 1.0), color)
			_splash_layer.draw_rect(Rect2(s.x - r, s.y + r * 0.5 + 0.5, r * 2.0, 1.0), color)
			_splash_layer.draw_rect(Rect2(s.x - r - 1.0, s.y - r * 0.5 + 0.5, 1.0, r), color)
			_splash_layer.draw_rect(Rect2(s.x + r, s.y - r * 0.5 + 0.5, 1.0, r), color)
		elif step == 0:
			_splash_layer.draw_rect(Rect2(s.x, s.y - 1.0, 1.0, 2.0), color)
		else:
			var out := float(step)
			_splash_layer.draw_rect(Rect2(s.x - out, s.y - out, 1.0, 1.0), color)
			_splash_layer.draw_rect(Rect2(s.x + out, s.y - out, 1.0, 1.0), color)
			if step == 1:
				_splash_layer.draw_rect(Rect2(s.x, s.y, 1.0, 1.0), color)


# --- Lightning ---------------------------------------------------------------------------------

func _run_strikes(delta: float) -> void:
	_strike_age += delta
	if _bolt_layer.visible and _strike_age > BOLT_TIME:
		_bolt_layer.visible = false
	if _thunder_in >= 0.0:
		_thunder_in -= delta
		if _thunder_in < 0.0:
			AudioManager.play_thunder(_thunder_far)
	if _kind != Kind.STORM or _shown[Kind.STORM] < 1.0:
		return
	_next_strike -= delta
	if _next_strike <= 0.0:
		strike()


## One lightning strike: a bolt from the top of the screen, the light of it, and thunder a moment later.
func strike() -> void:
	_next_strike = _rng.randf_range(STRIKE_GAP.x, STRIKE_GAP.y)
	_strike_age = 0.0
	_thunder_far = _rng.randf()
	_thunder_in = lerpf(0.25, 1.1, _thunder_far)
	var area := get_viewport_rect().size
	_bolt.clear()
	# To the left or right, so it isn't in front of the middle of the island.
	var side := -1.0 if _rng.randf() < 0.5 else 1.0
	_grow_bolt(Vector2(area.x * (0.5 + side * _rng.randf_range(0.2, 0.4)), 0.0), area.y * _rng.randf_range(0.3, 0.42), 2.0)
	_bolt_layer.visible = not _board.is_simplify_mode()
	_bolt_layer.queue_redraw()


func _grow_bolt(from: Vector2, down: float, width: float) -> void:
	var at := (from / BOLT_BLOCK).floor() * BOLT_BLOCK
	var end := at.y + down
	var lean := _rng.randf_range(-0.6, 0.6)
	while at.y < end:
		var tall := BOLT_BLOCK * float(_rng.randi_range(2, 5))
		_bolt.append(Rect2(at, Vector2(BOLT_BLOCK * width, tall)))
		at.y += tall
		var shift := float(roundi(_rng.randf_range(-3.0, 3.0) + lean)) * BOLT_BLOCK
		# A flat piece joins this one to the next.
		_bolt.append(Rect2(Vector2(minf(at.x, at.x + shift), at.y - BOLT_BLOCK), Vector2(absf(shift) + BOLT_BLOCK * width, BOLT_BLOCK)))
		at.x += shift
		if width > 1.0 and _rng.randf() < 0.22:
			_grow_bolt(at, (end - at.y) * 0.5, 1.0)


func _draw_bolt() -> void:
	for r in _bolt:
		_bolt_layer.draw_rect(r.grow(BOLT_BLOCK), Color(0.62, 0.7, 1.0, 0.3))
	for r in _bolt:
		_bolt_layer.draw_rect(r, Color("#FFFCE8"))


## How bright the strike still is: up, a dip, up once more and out. Two soft beats, never a strobe.
func _flash() -> float:
	if _strike_age >= STRIKE_TIME:
		return 0.0
	if _strike_age < 0.07:
		return 0.8
	if _strike_age < 0.15:
		return 0.35
	return 0.7 * pow(1.0 - (_strike_age - 0.15) / (STRIKE_TIME - 0.15), 2.0)
