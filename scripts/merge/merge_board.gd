class_name MergeBoard
extends Node2D

## Merge Mode board: a floating isometric grass island made of checkerboard tiles.
## Items sit on tiles; drag one onto an empty tile to move it, onto a matching item to merge
## both into the next level, or onto a different item to swap places.
## The island is saved in SaveManager; the Store adds bought boxes through add_box_to_save().

signal merged(new_level: int, screen_pos: Vector2)

const TILE_TEXTURES: Array[Texture2D] = [
	preload("res://assets/merge/grass_a.png"),
	preload("res://assets/merge/grass_b.png"),
]
const ITEM_TEXTURES: Array[Texture2D] = [
	preload("res://assets/merge/box_1.png"),
	preload("res://assets/merge/box_2.png"),
	preload("res://assets/merge/box_3.png"),
]

## Source-pixel geometry (see tools/generate_merge_assets.gd).
const TILE_HALF := Vector2(16.0, 8.0)  # Half a tile step on screen: (x, y) per grid unit.
const TILE_ANCHOR := Vector2(16.0, 8.0)  # Tile image pixel that sits on the cell centre.
const ITEM_ANCHOR := Vector2(16.0, 32.0)  # Item image pixel that sits on the cell centre.
const GRID_SIZE := 8

const MAX_LEVEL := 2  # Zero-based: levels 0..2 (three boxes).
const START_ITEMS := [0, 0, 0, 0, 0, 0, 1, 1]

var _item_images: Array[Image] = []
var _cells: Array[Vector2i] = []
var _cell_set := {}
var _items := {}  # Vector2i -> Sprite2D
var _items_layer: Node2D

var _drag_item: Sprite2D
var _drag_from := Vector2i(-1, -1)
var _hover_cell := Vector2i(-1, -1)
var _drag_offset := Vector2.ZERO
var _time := 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for tex in ITEM_TEXTURES:
		_item_images.append(tex.get_image())
	_items_layer = Node2D.new()
	_items_layer.y_sort_enabled = true
	add_child(_items_layer)
	_build_island()
	ensure_island_started()
	_sync_from_save(false)
	SaveManager.merge_items_changed.connect(_on_save_changed)


func _exit_tree() -> void:
	if SaveManager.merge_items_changed.is_connected(_on_save_changed):
		SaveManager.merge_items_changed.disconnect(_on_save_changed)


func _process(delta: float) -> void:
	_time += delta
	if _drag_item != null:
		queue_redraw()  # Pulse the target-tile highlight.


## Island shape: an 8x8 diamond grid with its four tips trimmed so it reads as rounded,
## sorted back-to-front so each tile's dirt sides are hidden by the tiles in front of it,
## leaving them visible only along the island's front edges.
static func island_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var last := GRID_SIZE - 1
	var skip := [Vector2i(0, 0), Vector2i(last, last), Vector2i(last, 0), Vector2i(0, last)]
	for y in range(GRID_SIZE):
		for x in range(GRID_SIZE):
			var c := Vector2i(x, y)
			if c not in skip:
				cells.append(c)
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.x + a.y < b.x + b.y if a.x + a.y != b.x + b.y else a.x < b.x
	)
	return cells


## Free tiles on the saved island.
static func saved_empty_cells() -> Array[Vector2i]:
	var items := SaveManager.get_merge_items()
	var out: Array[Vector2i] = []
	for c in island_cells():
		if not items.has(c):
			out.append(c)
	return out


## Puts a new box of level on a random free tile of the saved island (used by the Store, so
## it works from the menu too). Returns false when the island is full.
static func add_box_to_save(level: int) -> bool:
	ensure_island_started()
	var empty := saved_empty_cells()
	if empty.is_empty():
		return false
	var items := SaveManager.get_merge_items()
	items[empty[randi() % empty.size()]] = clampi(level, 0, MAX_LEVEL)
	SaveManager.set_merge_items(items)
	return true


func _build_island() -> void:
	_cells = island_cells()
	_cell_set.clear()
	for c in _cells:
		_cell_set[c] = true
	queue_redraw()

## Bounding box of the island (tile tops plus dirt sides) in board-local source pixels.
func get_island_rect() -> Rect2:
	var r := Rect2()
	var first := true
	for c in _cells:
		var tile := Rect2(cell_to_local(c) - TILE_ANCHOR, Vector2(32.0, 28.0))
		r = tile if first else r.merge(tile)
		first = false
	return r


## Size of the island in source pixels (for fitting it to the screen).
func get_island_size() -> Vector2:
	return get_island_rect().size


## Island centre offset from the board origin, in source pixels.
func get_island_center() -> Vector2:
	return get_island_rect().get_center()


## First visit (or first Store purchase): a few free boxes so there's something to merge.
static func ensure_island_started() -> void:
	if SaveManager.is_merge_started():
		return
	var items := {}
	var empty := island_cells()
	empty.shuffle()
	for i in range(mini(START_ITEMS.size(), empty.size())):
		items[empty[i]] = int(START_ITEMS[i])
	SaveManager.set_merge_items(items, false)


## Makes the sprites match the saved island. With nimate, newly added boxes pop in.
func _sync_from_save(animate: bool) -> void:
	_cancel_drag()
	var saved := SaveManager.get_merge_items()
	for cell in _items.keys():
		var item: Sprite2D = _items[cell]
		if not saved.has(cell) or int(saved[cell]) != int(item.get_meta("level")):
			item.queue_free()
			_items.erase(cell)
	for cell in saved.keys():
		var c: Vector2i = cell
		if _items.has(c) or not has_cell(c):
			continue
		var item := _make_item(clampi(int(saved[cell]), 0, MAX_LEVEL), c)
		if animate:
			item.scale = Vector2(0.2, 0.2)
			var tw := item.create_tween()
			tw.tween_property(item, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	queue_redraw()


func _on_save_changed() -> void:
	_sync_from_save(true)


## Writes the current island to the save without echoing back into _on_save_changed.
func _save_board() -> void:
	var out := {}
	for cell in _items.keys():
		out[cell] = int(_items[cell].get_meta("level"))
	SaveManager.set_merge_items(out, false)

func cell_to_local(cell: Vector2i) -> Vector2:
	return Vector2(float(cell.x - cell.y) * TILE_HALF.x, float(cell.x + cell.y) * TILE_HALF.y)


func local_to_cell(p: Vector2) -> Vector2i:
	var a := p.x / TILE_HALF.x
	var b := p.y / TILE_HALF.y
	return Vector2i(roundi((a + b) * 0.5), roundi((b - a) * 0.5))


func has_cell(cell: Vector2i) -> bool:
	return _cell_set.has(cell)


func get_empty_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for c in _cells:
		if not _items.has(c):
			out.append(c)
	return out


func _make_item(level: int, cell: Vector2i) -> Sprite2D:
	var item := Sprite2D.new()
	item.texture = ITEM_TEXTURES[level]
	item.centered = false
	item.offset = -ITEM_ANCHOR
	item.position = cell_to_local(cell)
	item.set_meta("level", level)
	_items_layer.add_child(item)
	_items[cell] = item
	return item


# --- Drawing -----------------------------------------------------------------------------------

func _draw() -> void:
	# Soft shadow under the island so it floats above the sky.
	var rect := get_island_rect()
	draw_set_transform(Vector2(rect.get_center().x, rect.end.y + 14.0), 0.0, Vector2(1.0, 0.22))
	draw_circle(Vector2.ZERO, rect.size.x * 0.34, Color(0.18, 0.3, 0.45, 0.12))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	for c in _cells:
		var tex := TILE_TEXTURES[(c.x + c.y) % 2]
		draw_texture(tex, cell_to_local(c) - TILE_ANCHOR)

	if _drag_item != null and has_cell(_hover_cell):
		var target: Sprite2D = _items.get(_hover_cell)
		var col := Color(1.0, 1.0, 1.0, 0.35 + 0.15 * sin(_time * 10.0))
		if target != null and target != _drag_item and _can_merge(_drag_item, target):
			col = Color(1.0, 0.84, 0.25, 0.55 + 0.2 * sin(_time * 10.0))
		_draw_diamond(cell_to_local(_hover_cell), col)


func _draw_diamond(at: Vector2, col: Color) -> void:
	var pts := PackedVector2Array([
		at + Vector2(0.0, -TILE_HALF.y),
		at + Vector2(TILE_HALF.x, 0.0),
		at + Vector2(0.0, TILE_HALF.y),
		at + Vector2(-TILE_HALF.x, 0.0),
	])
	draw_colored_polygon(pts, col)


# --- Input -------------------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var p := (make_input_local(event) as InputEventMouse).position
		if event.pressed:
			_try_pick(p)
		elif _drag_item != null:
			_drop(p)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _drag_item != null:
		var p := (make_input_local(event) as InputEventMouse).position
		_drag_item.position = p + _drag_offset
		var cell := local_to_cell(p)
		if cell != _hover_cell:
			_hover_cell = cell
			queue_redraw()
		get_viewport().set_input_as_handled()


func _try_pick(p: Vector2) -> void:
	var cell := _pick_cell(p)
	if not _items.has(cell):
		return
	_drag_item = _items[cell]
	_drag_from = cell
	_hover_cell = cell
	# Keep the box's base under the finger, lifted a little so it isn't hidden by it.
	_drag_offset = Vector2(0.0, 4.0)
	_drag_item.z_index = 10
	_drag_item.position = p + _drag_offset
	var tw := _drag_item.create_tween()
	tw.tween_property(_drag_item, "scale", Vector2(1.15, 1.15), 0.1)
	AudioManager.play_pop(1.1)
	queue_redraw()


## Picks the item under the pointer: an item's body extends up from its tile, so test items
## front-to-back against their sprite rect before falling back to the tile under the pointer.
func _pick_cell(p: Vector2) -> Vector2i:
	var cells := _items.keys()
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x + a.y > b.x + b.y)
	for c in cells:
		var item: Sprite2D = _items[c]
		var lp := p - item.position + ITEM_ANCHOR
		if Rect2(Vector2.ZERO, item.texture.get_size()).has_point(lp):
			var img := _item_images[int(item.get_meta("level"))]
			if img == null or img.get_pixelv(Vector2i(lp)).a > 0.5:
				return c
	return local_to_cell(p)


func _drop(p: Vector2) -> void:
	var item := _drag_item
	var from := _drag_from
	var to := local_to_cell(p)
	_drag_item = null
	_hover_cell = Vector2i(-1, -1)
	item.z_index = 0

	if not has_cell(to) or to == from:
		_settle(item, from)
	elif not _items.has(to):
		_items.erase(from)
		_items[to] = item
		_settle(item, to)
		AudioManager.play_drop()
	else:
		var target: Sprite2D = _items[to]
		if _can_merge(item, target):
			_merge(item, from, target, to)
		else:
			# Different items: swap places.
			_items[from] = target
			_items[to] = item
			_settle(item, to)
			_settle(target, from)
			AudioManager.play_drop()
	_save_board()
	queue_redraw()


func _can_merge(a: Sprite2D, b: Sprite2D) -> bool:
	var la := int(a.get_meta("level"))
	return la == int(b.get_meta("level")) and la < MAX_LEVEL


func _merge(item: Sprite2D, from: Vector2i, target: Sprite2D, to: Vector2i) -> void:
	var new_level := int(item.get_meta("level")) + 1
	_items.erase(from)
	_items.erase(to)
	item.queue_free()
	target.queue_free()
	var merged_item := _make_item(new_level, to)
	merged_item.scale = Vector2(1.4, 0.7)
	var tw := merged_item.create_tween()
	tw.tween_property(merged_item, "scale", Vector2(0.85, 1.2), 0.08)
	tw.tween_property(merged_item, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	AudioManager.play_merge(new_level)
	merged.emit(new_level, get_global_transform_with_canvas() * (cell_to_local(to) - Vector2(0.0, 12.0)))


func _settle(item: Sprite2D, cell: Vector2i) -> void:
	var tw := item.create_tween()
	tw.set_parallel(true)
	tw.tween_property(item, "position", cell_to_local(cell), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(item, "scale", Vector2.ONE, 0.12)


func _cancel_drag() -> void:
	if _drag_item != null:
		_drag_item.z_index = 0
		_settle(_drag_item, _drag_from)
	_drag_item = null
	_hover_cell = Vector2i(-1, -1)
