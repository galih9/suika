class_name MergeLand
extends Node2D

## The tiles of the island. Every plot is a picture of its own that the graphics chip keeps, so moving the view,
## dragging an item or a wave on the water draws no tile again, and plots that aren't on screen cost nothing.
## Water has a picture for each step of its waves, of which one is shown.

static var _grass: Texture2D

var _board: MergeBoard
var _plots := {}  # Plot -> {"looks": what it was drawn from, "waves": its pictures (one if it isn't water)}
var _step := 0


func _init(board: MergeBoard) -> void:
	_board = board


## The two grass tiles side by side: tiles of one texture are drawn in one go.
static func grass() -> Texture2D:
	if _grass == null:
		var size := Vector2i(MergeBoard.TILE_SIZE)
		var both := Image.create(size.x * 2, size.y, false, Image.FORMAT_RGBA8)
		for i in range(2):
			both.blit_rect(MergeRings._readable(MergeBoard.TILE_TEXTURES[i]), Rect2i(Vector2i.ZERO, size), Vector2i(i * size.x, 0))
		_grass = ImageTexture.create_from_image(both)
	return _grass


## The island has other plots now.
func rebuild(plots: Array[Vector2i]) -> void:
	for child in get_children():
		child.queue_free()
	_plots = {}
	var sorted := plots.duplicate()
	# Back to front, like the tiles in them, so the plots in front hide the dirt sides of those behind.
	sorted.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.x + a.y < b.x + b.y if a.x + a.y != b.x + b.y else a.x < b.x
	)
	for plot: Vector2i in sorted:
		var cells := MergeBoard.plot_cells(plot)
		cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
			return a.x + a.y < b.x + b.y if a.x + a.y != b.x + b.y else a.x < b.x
		)
		var waves: Array[Node2D] = []
		for i in range(MergeBoard.WATER_STEPS):
			var wave := Node2D.new()
			wave.draw.connect(_draw_plot.bind(wave, cells, i))
			add_child(wave)
			waves.append(wave)
		_plots[plot] = {"looks": [], "waves": waves}


## Draws the plots again that look different from before.
func refresh() -> void:
	for plot: Vector2i in _plots:
		var known: Dictionary = _plots[plot]
		var looks := _board.shown_looks(plot)
		if looks == known["looks"]:
			continue
		known["looks"] = looks
		var is_wavy := _has_waves(looks)
		for i in range(MergeBoard.WATER_STEPS):
			var wave: Node2D = known["waves"][i]
			wave.visible = i == (_step if is_wavy else 0)
			if is_wavy or i == 0:
				wave.queue_redraw()


func show_wave(step: int) -> void:
	_step = step
	for known: Dictionary in _plots.values():
		if _has_waves(known["looks"]):
			for i in range(MergeBoard.WATER_STEPS):
				(known["waves"][i] as Node2D).visible = i == step


## While a potion spreads, the old look counts too.
static func _has_waves(looks: Array) -> bool:
	return not looks.is_empty() and (looks[0] == MergeBoard.Land.WATER or looks[1] == MergeBoard.Land.WATER)


func _draw_plot(wave: Node2D, cells: Array[Vector2i], step: int) -> void:
	for c in cells:
		_board.draw_tile(wave, c, step)
