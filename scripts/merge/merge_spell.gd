class_name MergeSpell
extends Node2D

## What the Teleportation and Purgatory Potions look like at work on a land: light spreading over its
## tiles from where the potion landed, with beams (teleportation) or flames (purgatory) over them. Only
## for show, the island has changed already. Frees itself when it's done.

const SPREAD := 0.045  # Seconds later for every tile further away.
const TELEPORT_TIME := 0.8  # Seconds each tile is lit.
const PURGATORY_TIME := 1.5
const FLAME_TIME := 1.1
const BEAM := 44.0
const FLAME := 17.0

var _tiles: Array[Dictionary] = []  # From the back to the front: {"at", "delay", "size"}
var _burns := false
var _t := 0.0
var _length := 0.0
var _ground: Node2D


## `cells` are the land's tiles, `from` the one the potion landed on.
func setup(board: MergeBoard, cells: Array[Vector2i], from: Vector2i, burns: bool) -> void:
	_burns = burns
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x + a.y < b.x + b.y)
	for c in cells:
		var delay := delay_of(c, from)
		_tiles.append({"at": board.cell_to_local(c), "delay": delay, "size": randf_range(0.6, 1.25)})
		_length = maxf(_length, delay)
	_length += PURGATORY_TIME if burns else TELEPORT_TIME
	_ground = Node2D.new()
	_ground.draw.connect(_draw_ground)
	board.add_ground_layer(_ground)
	board.add_child(self)  # Over every item.


static func delay_of(cell: Vector2i, from: Vector2i) -> float:
	return SPREAD * Vector2(cell - from).length()


func _exit_tree() -> void:
	if is_instance_valid(_ground):
		_ground.queue_free()


func _process(delta: float) -> void:
	_t += delta
	if _t >= _length:
		queue_free()
		return
	_ground.queue_redraw()
	queue_redraw()


func _draw_ground() -> void:
	var h := MergeBoard.TILE_HALF
	for tile in _tiles:
		var t := _t - float(tile["delay"])
		if t < 0.0:
			continue
		var col: Color
		if _burns:
			col = Color("#FF9A2E").lerp(Color("#4A0716"), minf(t / 0.35, 1.0))
			col.a = 0.85 * clampf((PURGATORY_TIME - t) / 0.6, 0.0, 1.0)
		else:
			col = Color("#E9FFFF").lerp(Color("#39C6F0"), minf(t / 0.3, 1.0))
			col.a = 0.75 * clampf(1.0 - t / TELEPORT_TIME, 0.0, 1.0)
		if col.a <= 0.0:
			continue
		var at: Vector2 = tile["at"]
		_ground.draw_colored_polygon(PackedVector2Array([at - Vector2(0.0, h.y), at + Vector2(h.x, 0.0), at + Vector2(0.0, h.y), at - Vector2(h.x, 0.0)]), col)


func _draw() -> void:
	for tile in _tiles:
		var t := _t - float(tile["delay"])
		if t > 0.0:
			if _burns:
				_draw_flame(tile, t)
			else:
				_draw_beam(tile, t)


func _draw_flame(tile: Dictionary, t: float) -> void:
	if t >= FLAME_TIME:
		return
	var at: Vector2 = (tile["at"] as Vector2).round()
	var step := int(t * 11.0) + int(float(tile["size"]) * 100.0)
	var tall := FLAME * float(tile["size"]) * sin(PI * t / FLAME_TIME)
	# Columns of pixels, tallest in the middle, that jump about: red outside, yellow inside.
	for layer in [[4, 1.0, Color("#B3122E")], [3, 0.72, Color("#F2520A")], [1, 0.45, Color("#FFD23E")]]:
		for x in range(-int(layer[0]), int(layer[0]) + 1):
			var edge := 1.0 - absf(float(x)) / (float(layer[0]) + 1.0)
			var jump := 0.7 + 0.3 * float(posmod(x * 7 + step * 5, 4)) / 3.0
			var high := roundf(tall * float(layer[1]) * edge * jump)
			if high >= 1.0:
				draw_rect(Rect2(at.x + float(x), at.y - high, 1.0, high), layer[2])


func _draw_beam(tile: Dictionary, t: float) -> void:
	if t >= TELEPORT_TIME:
		return
	var at: Vector2 = (tile["at"] as Vector2).round()
	var left := 1.0 - t / TELEPORT_TIME
	var w := MergeBoard.TILE_HALF.x * 0.55 * left
	var high := BEAM * float(tile["size"]) * minf(t / 0.15, 1.0)
	var bottom := Color(0.75, 0.97, 1.0, 0.55 * left)
	var top := Color(0.3, 0.8, 1.0, 0.0)
	draw_polygon(PackedVector2Array([at + Vector2(-w, 0.0), at + Vector2(w, 0.0), at + Vector2(w, -high), at + Vector2(-w, -high)]), PackedColorArray([bottom, bottom, top, top]))
	for i in range(2):
		var up := fposmod(t * 1.6 + float(i) * 0.5 + float(tile["size"]), 1.0)
		draw_rect(Rect2(at.x + float(i * 8 - 4), roundf(at.y - up * BEAM), 1.0, 2.0), Color(1.0, 1.0, 1.0, (1.0 - up) * left))
