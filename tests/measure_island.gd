extends Node
## Measures how heavy the magic word island is: what the scripts cost a frame, and how many pieces the graphics chip
## gets to draw. Not a test, and it never saves. Run it with
##   godot --rendering-method gl_compatibility res://tests/measure_island.tscn
## and once more with --headless for how long the frames take without a graphics chip.

const FRAMES := 40

var _game: Node
var _board: MergeBoard


func _ready() -> void:
	get_window().size = Vector2i(720, 1280)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	OS.low_processor_usage_mode_sleep_usec = 1  # (Without a screen every frame would last 6.9 ms.)
	seed(7)
	SaveManager.start_visit()
	_game = load(SceneManager.HOME_SCENE).instantiate()
	add_child(_game)
	_board = _game.get_node("%MergeBoard")
	await get_tree().process_frame
	await get_tree().process_frame
	var cats := _board.get_customers()
	var from := Time.get_ticks_msec()
	for i in range(1200):  # Two minutes, so the island fills up.
		cats.step(0.1)
	print("two minutes of cats: %d ms, cats: %d (%d customers), items: %d, tiles: %d" % [Time.get_ticks_msec() - from, _board.get_cat_sprites().size(), cats.customer_limit(), _board.get_item_sprites().size(), _board.get_cells().size()])
	await _measure("whole island, day", 0.0, _board._min_zoom)
	await _measure("middle zoom, day", 0.0, 1.0)
	await _measure("close, day", 0.0, 2.0)
	await _measure("whole island, night", 1.0, _board._min_zoom)
	await _measure("close, night", 1.0, 2.0)
	# Whole frames of everything but the drawing itself: run it with --headless for these.
	_look(0.0, 1.0)
	await _frames("standing still", func(_i: int) -> void: pass)
	await _frames("moving the view", func(i: int) -> void: _board.pan_by(Vector2(3.0 if i % 2 == 0 else -3.0, 0.0)))
	await _frames("customers paying", func(_i: int) -> void: SaveManager.add_cash(1))
	var box: Sprite2D = _board.get_item_sprites()[0]
	for item: Sprite2D in _board.get_item_sprites():
		if not MergeBoard.is_max_tier(int(item.get_meta("level"))):
			box = item
	_board._drag_item = box
	_board._drag_from = _board.anchor_of(box)
	await _frames("dragging an item", func(_i: int) -> void: pass)
	_board._drag_item = null
	get_tree().quit()


func _look(night: float, zoom: float) -> void:
	_board.night = night
	_board._pan = Vector2.ZERO
	_board._zoom = zoom
	_board._apply_view()


func _measure(what: String, night: float, zoom: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_look(night, zoom)
	for i in range(4):
		await get_tree().process_frame
	var view := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(view, true)
	var cost := {"cats": 0, "board": 0, "night": 0}
	var calls := 0
	var most := 0
	var draw_cpu := 0.0
	var spike := 0.0
	for i in range(FRAMES):
		var t := Time.get_ticks_usec()
		_board.get_customers()._process(0.016)
		cost["cats"] += Time.get_ticks_usec() - t
		t = Time.get_ticks_usec()
		_board._process(0.016)
		cost["board"] += Time.get_ticks_usec() - t
		if night > 0.0:
			t = Time.get_ticks_usec()
			_board._update_night(0.016)
			cost["night"] += Time.get_ticks_usec() - t
		await RenderingServer.frame_post_draw
		var n := RenderingServer.viewport_get_render_info(view, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_CANVAS, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
		calls += n
		most = maxi(most, n)
		var cpu := RenderingServer.viewport_get_measured_render_time_cpu(view) + RenderingServer.get_frame_setup_time_cpu()
		draw_cpu += cpu
		spike = maxf(spike, cpu)
	print("%-20s draw calls %5d (most %d)  render cpu %.1f ms (most %.1f)  scripts: cats %.2f, board %.2f (night %.2f) ms" % [what, calls / FRAMES, most, draw_cpu / FRAMES, spike, cost["cats"] / 1000.0 / FRAMES, cost["board"] / 1000.0 / FRAMES, cost["night"] / 1000.0 / FRAMES])


func _frames(what: String, each: Callable) -> void:
	await get_tree().process_frame
	var times := PackedFloat32Array()
	for i in range(FRAMES * 3):
		var from := Time.get_ticks_usec()
		each.call(i)
		await get_tree().process_frame
		times.append((Time.get_ticks_usec() - from) / 1000.0)
	times.sort()
	print("%-20s a frame takes %.1f ms, the slowest in twenty %.1f ms" % [what, times[times.size() / 2], times[times.size() * 19 / 20]])
