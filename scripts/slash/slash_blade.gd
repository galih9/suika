class_name SlashBlade
extends Node2D

## Glowing tapered blade ribbon for touch/mouse swipes plus crisp diagonal cut-flash streaks.

const MAX_AGE := 0.16
const MAX_POINTS := 28
const FLASH_LIFE := 0.18
const MIN_POINT_DIST := 6.0


class TrailPoint:
	var pos: Vector2
	var age: float = 0.0


class CutFlash:
	var pos: Vector2
	var dir: Vector2
	var length: float = 180.0
	var color: Color = Color.WHITE
	var age: float = 0.0


class BladeSpark:
	var pos: Vector2
	var vel: Vector2
	var age: float = 0.0
	var life: float = 0.22


var _points: Array[TrailPoint] = []
var _flashes: Array[CutFlash] = []
var _sparks: Array[BladeSpark] = []
var _stroke_active: bool = false


func _ready() -> void:
	set_process(false)


func add_point(pos: Vector2) -> void:
	if _stroke_active and not _points.is_empty():
		var last := _points[_points.size() - 1]
		var delta := pos - last.pos
		if delta.length() < MIN_POINT_DIST:
			return
		if delta.length() > 28.0 and _sparks.size() < 28:
			var sp := BladeSpark.new()
			sp.pos = pos
			sp.vel = delta.normalized().rotated(randf_range(-0.9, 0.9)) * randf_range(70.0, 180.0)
			_sparks.append(sp)
	var tp := TrailPoint.new()
	tp.pos = pos
	_points.append(tp)
	_stroke_active = true
	while _points.size() > MAX_POINTS:
		_points.pop_front()
	set_process(true)
	queue_redraw()


func end_stroke() -> void:
	_stroke_active = false


func add_cut_flash(pos: Vector2, angle: float, length: float, color: Color) -> void:
	var cf := CutFlash.new()
	cf.pos = pos
	cf.dir = Vector2(cos(angle), sin(angle))
	cf.length = maxf(length, 100.0)
	cf.color = color
	_flashes.append(cf)
	set_process(true)
	queue_redraw()


func clear() -> void:
	_points.clear()
	_flashes.clear()
	_sparks.clear()
	_stroke_active = false
	set_process(false)
	queue_redraw()


func _process(delta: float) -> void:
	var i := _points.size() - 1
	while i >= 0:
		_points[i].age += delta
		if _points[i].age >= MAX_AGE:
			_points.remove_at(i)
		i -= 1

	i = _flashes.size() - 1
	while i >= 0:
		_flashes[i].age += delta
		if _flashes[i].age >= FLASH_LIFE:
			_flashes.remove_at(i)
		i -= 1

	i = _sparks.size() - 1
	while i >= 0:
		var sp := _sparks[i]
		sp.age += delta
		if sp.age >= sp.life:
			_sparks.remove_at(i)
		else:
			sp.pos += sp.vel * delta
			sp.vel *= maxf(1.0 - 5.0 * delta, 0.0)
		i -= 1

	if _points.is_empty() and _flashes.is_empty() and _sparks.is_empty():
		set_process(false)
	queue_redraw()


func _draw() -> void:
	for cf: CutFlash in _flashes:
		var t := clampf(cf.age / FLASH_LIFE, 0.0, 1.0)
		var alpha := 1.0 - t * t
		var half_len := cf.length * (0.6 + 0.55 * t) * 0.5
		var w := (1.0 - t) * 9.0
		var p0 := cf.pos - cf.dir * half_len
		var p1 := cf.pos + cf.dir * half_len
		var norm := Vector2(-cf.dir.y, cf.dir.x)
		var poly := PackedVector2Array([
			p0,
			cf.pos + norm * w,
			p1,
			cf.pos - norm * w,
		])
		var glow := cf.color
		glow.a = alpha * 0.85
		draw_colored_polygon(poly, glow)
		var core := PackedVector2Array([
			p0,
			cf.pos + norm * (w * 0.45),
			p1,
			cf.pos - norm * (w * 0.45),
		])
		draw_colored_polygon(core, Color(1.0, 1.0, 1.0, alpha))

	for sp: BladeSpark in _sparks:
		var st := 1.0 - clampf(sp.age / sp.life, 0.0, 1.0)
		var px := floorf(sp.pos.x / 4.0) * 4.0
		var py := floorf(sp.pos.y / 4.0) * 4.0
		draw_rect(Rect2(px, py, 4.0, 4.0), Color(1.0, 0.98, 0.85, st))

	if _points.size() >= 2:
		_draw_ribbon(13.0, Color(0.55, 0.92, 1.0, 0.45))
		_draw_ribbon(6.5, Color(1.0, 1.0, 1.0, 0.96))


func _draw_ribbon(max_half_width: float, base_color: Color) -> void:
	var n := _points.size()
	var left_pts := PackedVector2Array()
	var right_pts := PackedVector2Array()
	var colors := PackedColorArray()

	for i in range(n):
		var p := _points[i]
		var life_t := 1.0 - clampf(p.age / MAX_AGE, 0.0, 1.0)
		var idx_t := float(i) / float(maxi(n - 1, 1))
		var width := max_half_width * life_t * sin(idx_t * PI * 0.85 + 0.15)
		var tangent := Vector2.RIGHT
		if i == 0:
			tangent = (_points[1].pos - p.pos).normalized()
		elif i == n - 1:
			tangent = (p.pos - _points[i - 1].pos).normalized()
		else:
			tangent = (_points[i + 1].pos - _points[i - 1].pos).normalized()
		if tangent.length_squared() < 0.001:
			tangent = Vector2.RIGHT
		var normal := Vector2(-tangent.y, tangent.x)
		left_pts.append(p.pos + normal * width)
		right_pts.append(p.pos - normal * width)
		var col := base_color
		col.a = base_color.a * life_t
		colors.append(col)

	# Build the ribbon as an explicit triangle strip. draw_polygon() triangulates each quad and
	# fails on the self-intersecting or zero-area quads a sharp turn or a tapered end produces.
	var points := PackedVector2Array()
	var point_colors := PackedColorArray()
	for i in range(n):
		points.append(left_pts[i])
		points.append(right_pts[i])
		point_colors.append(colors[i])
		point_colors.append(colors[i])
	var indices := PackedInt32Array()
	for i in range(n - 1):
		var l0 := i * 2
		var r0 := l0 + 1
		var l1 := l0 + 2
		var r1 := l0 + 3
		indices.append_array([l0, l1, r1, l0, r1, r0])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points, point_colors)
