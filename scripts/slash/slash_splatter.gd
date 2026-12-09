class_name SlashSplatter
extends Node2D

## Directional pixel-art juice splatters painted onto the clear sky behind thrown fruits.
## Snapped to a 4px grid so splatters look native alongside the 3x/4x pixel-art fruit sprites.

const BLOCK := 4.0
const POP_TIME := 0.09
const HOLD_END := 0.45
const LIFE := 2.4
const PEAK_ALPHA := 0.78
const MAX_SPLATS := 16


class Splat:
	var center: Vector2
	var radius: float = 54.0
	var color: Color = Color.WHITE
	var shade: Color = Color.WHITE
	var highlight: Color = Color.WHITE
	## Lobes: x, y = offset in radius units, z = lobe radius in radius units.
	var lobes: Array[Vector3] = []
	## Directional droplets sprayed along the blade swipe: x, y = offset, z = radius.
	var drops: Array[Vector3] = []
	## Vertical juice drips running down: x = x offset, y = max length, z = speed factor.
	var drips: Array[Vector3] = []
	var age: float = 0.0


var _splats: Array[Splat] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	set_process(false)


func spawn_splat(pos: Vector2, swipe_dir: Vector2, radius: float, palette: PackedColorArray) -> void:
	var dir := swipe_dir.normalized() if swipe_dir.length_squared() > 0.001 else Vector2.RIGHT
	var colors := palette
	if colors.is_empty():
		colors = PackedColorArray([Color("#FF5A7A"), Color("#FF8FB1")])

	var base := colors[0]
	var s := Splat.new()
	s.center = pos
	s.radius = clampf(radius * _rng.randf_range(0.68, 0.92), 34.0, 92.0)
	s.color = Color.from_hsv(base.h, clampf(base.s * 1.18, 0.0, 1.0), clampf(base.v * 1.04, 0.0, 1.0))
	s.shade = s.color.darkened(0.24)
	s.highlight = s.color.lightened(0.42)

	var lobe_count := _rng.randi_range(6, 9)
	for i in range(lobe_count):
		var ang := TAU * float(i) / float(lobe_count) + _rng.randf_range(-0.3, 0.3)
		var ld := Vector2(cos(ang), sin(ang))
		var aligned := absf(ld.dot(dir))
		var dist := _rng.randf_range(0.55, 0.85) + 0.32 * aligned
		s.lobes.append(Vector3(ld.x * dist, ld.y * dist, _rng.randf_range(0.24, 0.42)))

	var drop_count := _rng.randi_range(8, 12)
	for i in range(drop_count):
		var forward := dir if i % 3 != 0 else -dir
		var ang := forward.angle() + _rng.randf_range(-0.65, 0.65)
		var dist := s.radius * _rng.randf_range(1.1, 2.55)
		var r := _rng.randf_range(5.0, 14.0) * (1.35 - dist / (s.radius * 3.1))
		s.drops.append(Vector3(cos(ang) * dist, sin(ang) * dist, maxf(r, 4.0)))

	var drip_count := _rng.randi_range(2, 4)
	for i in range(drip_count):
		var x := _rng.randf_range(-0.55, 0.55) * s.radius
		s.drips.append(Vector3(x, s.radius * _rng.randf_range(0.85, 1.85), _rng.randf_range(0.75, 1.25)))

	_splats.append(s)
	while _splats.size() > MAX_SPLATS:
		_splats.pop_front()
	set_process(true)
	queue_redraw()


func clear() -> void:
	_splats.clear()
	set_process(false)
	queue_redraw()


func get_active_count() -> int:
	return _splats.size()


func _process(delta: float) -> void:
	var i := _splats.size() - 1
	while i >= 0:
		var s := _splats[i]
		s.age += delta
		if s.age >= LIFE:
			_splats.remove_at(i)
		i -= 1
	if _splats.is_empty():
		set_process(false)
	queue_redraw()


static func _snap(v: float) -> float:
	return floorf(v / BLOCK) * BLOCK


func _draw() -> void:
	for s: Splat in _splats:
		var t := clampf(s.age / LIFE, 0.0, 1.0)
		var pop := clampf(s.age / POP_TIME, 0.0, 1.0)
		var grow := (1.0 + 0.16 * sin(pop * PI)) * lerpf(0.35, 1.0, pop)
		var alpha := PEAK_ALPHA if t < HOLD_END else lerpf(PEAK_ALPHA, 0.0, (t - HOLD_END) / (1.0 - HOLD_END))
		var dither := 0
		if t > 0.74:
			dither = 2
		elif t > 0.56:
			dither = 1

		var col := Color(s.color.r, s.color.g, s.color.b, alpha)
		var shade := Color(s.shade.r, s.shade.g, s.shade.b, alpha)
		var hi := Color(s.highlight.r, s.highlight.g, s.highlight.b, alpha)

		var drip_t := clampf((s.age - POP_TIME) / 1.1, 0.0, 1.0)
		for d: Vector3 in s.drips:
			var length := d.y * drip_t * d.z
			if length <= BLOCK:
				continue
			var x := _snap(s.center.x + d.x)
			var top := _snap(s.center.y + s.radius * 0.45)
			_block_rect(Rect2(x, top, BLOCK * 2.0, _snap(length)), shade, dither)
			_pixel_disc(Vector2(x + BLOCK, top + length), BLOCK * 1.4, col, dither)

		var r := s.radius * grow
		_pixel_disc(s.center, r * 0.78 + BLOCK, shade, dither)
		for l: Vector3 in s.lobes:
			_pixel_disc(s.center + Vector2(l.x, l.y) * r, l.z * r + BLOCK, shade, dither)
		_pixel_disc(s.center, r * 0.78, col, dither)
		for l: Vector3 in s.lobes:
			_pixel_disc(s.center + Vector2(l.x, l.y) * r, l.z * r, col, dither)
		_pixel_disc(s.center + Vector2(-r * 0.22, -r * 0.24), r * 0.18, hi, dither)

		var fly := lerpf(0.45, 1.0, pop)
		for p: Vector3 in s.drops:
			var c := s.center + Vector2(p.x, p.y) * fly
			_pixel_disc(c, p.z * grow, col, dither)
			if p.z > 8.0:
				_pixel_disc(c + Vector2(-p.z * 0.25, -p.z * 0.25), p.z * 0.35, hi, dither)


func _pixel_disc(center: Vector2, radius: float, col: Color, dither: int) -> void:
	if radius < BLOCK * 0.5:
		return
	var rows := int(ceilf(radius / BLOCK))
	var cy := _snap(center.y)
	for iy in range(-rows, rows):
		var yc := (float(iy) + 0.5) * BLOCK
		var half_sq := radius * radius - yc * yc
		if half_sq <= 0.0:
			continue
		var half := _snap(sqrt(half_sq) + BLOCK * 0.5)
		if half <= 0.0:
			continue
		var y := cy + float(iy) * BLOCK
		var x0 := _snap(center.x - half)
		var width := half * 2.0
		if dither == 0:
			draw_rect(Rect2(x0, y, width, BLOCK), col)
		else:
			_block_rect(Rect2(x0, y, width, BLOCK), col, dither)


func _block_rect(rect: Rect2, col: Color, dither: int) -> void:
	if dither == 0:
		draw_rect(rect, col)
		return
	var nx := int(rect.size.x / BLOCK)
	var ny := maxi(int(rect.size.y / BLOCK), 1)
	for by in range(ny):
		for bx in range(nx):
			var gx := int(rect.position.x / BLOCK) + bx
			var gy := int(rect.position.y / BLOCK) + by
			if dither == 2 and posmod(gx + gy, 2) == 0:
				continue
			if dither == 1 and posmod(gx * 3 + gy * 5, 4) == 0:
				continue
			draw_rect(Rect2(rect.position.x + float(bx) * BLOCK, rect.position.y + float(by) * BLOCK, BLOCK, BLOCK), col)
