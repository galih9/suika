class_name CasualBackground
extends Control

## Sunny sky gradient with slowly drifting pixel clouds and twinkling pixel sparkles. As `night` goes
## from 0 to 1 it darkens, and the moon and more stars come out.
## Weather can cover it (`cover`) with colours of its own, move the clouds faster and light it up.
## Cheap: a handful of rects per frame, no textures.

const BLOCK := 8.0
const NIGHT_STARS := 46
const COVER_NIGHT := Color(0.3, 0.34, 0.56)  # What night does to the colours of the weather.
const FLASH_COLOR := Color("#DDE4FF")
const CLOUD_NIGHT := Color("#8E9BDC")
## The moon: L light, M shaded.
const MOON := [
	"...LL......",
	"..LM.......",
	".LLM.......",
	"LLM........",
	"LLM........",
	"LLM........",
	"LLLM.......",
	"LLLLM......",
	".LLLLM.....",
	"..LLLLLLM..",
	"...LLLLL...",
]
const MOON_COLORS := {"L": Color("#FFF3C4"), "M": Color("#E3CE94")}
const MOON_AT := Vector2(0.1, 0.27)  # Its corner, as a share of the screen.

@export var top_color: Color = UITheme.SKY_TOP
@export var bottom_color: Color = UITheme.SKY_BOTTOM
@export var cloud_count: int = 6
@export var sparkle_count: int = 14
@export var animate: bool = true

var night := 0.0:
	set(value):
		night = clampf(value, 0.0, 1.0)
		queue_redraw()

## Weather, set by MergeWeather (which redraws nothing: the sky draws itself every frame).
var cover := 0.0
var cover_top := Color.WHITE
var cover_bottom := Color.WHITE
var cover_cloud := Color.WHITE
var wind := 1.0
var flash := 0.0

var _clouds: Array[Dictionary] = []
var _sparkles: Array[Dictionary] = []
var _stars: Array[Vector3] = []  # x, y, and when it twinkles.
var _time: float = 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rng.seed = 7331
	resized.connect(_rebuild)
	_rebuild()
	set_process(animate)


func _rebuild() -> void:
	_clouds.clear()
	_sparkles.clear()
	_stars.clear()
	var w := maxf(size.x, 1.0)
	var h := maxf(size.y, 1.0)
	for i in range(cloud_count):
		_clouds.append({
			"x": _rng.randf_range(-120.0, w),
			"y": _rng.randf_range(h * 0.04, h * 0.92),
			"scale": _rng.randf_range(0.7, 1.5),
			"speed": _rng.randf_range(6.0, 16.0),
			"alpha": _rng.randf_range(0.35, 0.7),
		})
	for i in range(sparkle_count):
		_sparkles.append({
			"x": _rng.randf_range(0.0, w),
			"y": _rng.randf_range(0.0, h),
			"phase": _rng.randf_range(0.0, TAU),
			"speed": _rng.randf_range(1.2, 2.6),
		})
	for i in range(NIGHT_STARS):
		_stars.append(Vector3(_rng.randf_range(0.0, w), _rng.randf_range(0.0, h), _rng.randf_range(0.0, TAU)))
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	var w := size.x
	for c in _clouds:
		c["x"] = float(c["x"]) + float(c["speed"]) * wind * delta
		if float(c["x"]) > w + 40.0:
			c["x"] = -220.0 * float(c["scale"])
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	# Banded gradient (8 steps) reads as pixel-art dithering rather than a smooth blend.
	var bands := 10
	for i in range(bands):
		var t := float(i) / float(bands - 1)
		var y0 := floorf(h * float(i) / float(bands))
		var y1 := floorf(h * float(i + 1) / float(bands)) + 1.0
		draw_rect(Rect2(0.0, y0, w, y1 - y0), _sky_color(t))

	if night > 0.0 and cover < 1.0:
		_draw_night()

	for c in _clouds:
		_draw_cloud(float(c["x"]), float(c["y"]), float(c["scale"]), float(c["alpha"]))

	for s in _sparkles if cover < 1.0 else ([] as Array[Dictionary]):
		var tw := 0.5 + 0.5 * sin(_time * float(s["speed"]) + float(s["phase"]))
		if tw < 0.35:
			continue
		var px := floorf(float(s["x"]) / 4.0) * 4.0
		var py := floorf(float(s["y"]) / 4.0) * 4.0
		var col := Color(1.0, 1.0, 1.0, (0.25 + 0.55 * tw) * (1.0 - cover))
		var arm := 4.0 if tw > 0.8 else 0.0
		draw_rect(Rect2(px, py, 4.0, 4.0), col)
		if arm > 0.0:
			draw_rect(Rect2(px - arm, py, 4.0, 4.0), col)
			draw_rect(Rect2(px + arm, py, 4.0, 4.0), col)
			draw_rect(Rect2(px, py - arm, 4.0, 4.0), col)
			draw_rect(Rect2(px, py + arm, 4.0, 4.0), col)


## The sky at height `t` (0 is the top of the screen).
func _sky_color(t: float) -> Color:
	var sky := top_color.lerp(bottom_color, t).lerp(UITheme.SKY_NIGHT_TOP.lerp(UITheme.SKY_NIGHT_BOTTOM, t), night)
	if cover > 0.0:
		sky = sky.lerp(_by_night(cover_top.lerp(cover_bottom, t)), cover)
	return sky.lerp(FLASH_COLOR, flash * 0.6)


func _by_night(color: Color) -> Color:
	return color.lerp(color * COVER_NIGHT, night)


## Small steady stars and the moon, which rises into place. The clouds pass in front.
func _draw_night() -> void:
	var clear := night * (1.0 - cover)
	for star in _stars:
		var at := (Vector2(star.x, star.y) / 4.0).floor() * 4.0
		draw_rect(Rect2(at, Vector2(4.0, 4.0)), Color(0.86, 0.9, 1.0, clear * (0.55 + 0.25 * sin(_time + star.z))))
	var corner := ((size * MOON_AT + Vector2(0.0, 80.0 * (1.0 - night))) / BLOCK).floor() * BLOCK
	for y in range(MOON.size()):
		var row := String(MOON[y])
		for x in range(row.length()):
			if MOON_COLORS.has(row[x]):
				draw_rect(Rect2(corner + Vector2(x, y) * BLOCK, Vector2(BLOCK, BLOCK)), Color(MOON_COLORS[row[x]], clear))


## A blocky cloud: three overlapping pixel circles on a flat base.
func _draw_cloud(x: float, y: float, s: float, alpha: float) -> void:
	# Opaque colour (sky blended toward white) so overlapping blobs don't double up.
	var t := clampf(y / maxf(size.y, 1.0), 0.0, 1.0)
	var white := Color.WHITE.lerp(CLOUD_NIGHT, night).lerp(_by_night(cover_cloud), cover)
	var col := _sky_color(t).lerp(white, alpha * (1.0 - 0.35 * night))
	var base_y := floorf(y / BLOCK) * BLOCK
	var bx := floorf(x / BLOCK) * BLOCK
	_pixel_disc(bx + 40.0 * s, base_y - 4.0 * s, 26.0 * s, col)
	_pixel_disc(bx + 88.0 * s, base_y - 18.0 * s, 36.0 * s, col)
	_pixel_disc(bx + 140.0 * s, base_y - 2.0 * s, 24.0 * s, col)
	draw_rect(Rect2(bx + 16.0 * s, base_y, 150.0 * s, BLOCK * 2.0), col)


## Filled circle made of BLOCK-sized rows (one rect per row, so it stays cheap).
func _pixel_disc(cx: float, cy: float, r: float, col: Color) -> void:
	var rows := int(ceilf(r / BLOCK))
	for iy in range(-rows, rows):
		var yc := (float(iy) + 0.5) * BLOCK
		var half_sq := r * r - yc * yc
		if half_sq <= 0.0:
			continue
		var half := floorf(sqrt(half_sq) / BLOCK) * BLOCK
		if half <= 0.0:
			continue
		var top := floorf((cy + float(iy) * BLOCK) / BLOCK) * BLOCK
		draw_rect(Rect2(floorf((cx - half) / BLOCK) * BLOCK, top, half * 2.0, BLOCK), col)
