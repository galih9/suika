class_name MergeTutorial
extends Control

## First-visit intro to Merge Mode: a small coach card plus a bouncing pointer that walks the
## player through clearing a forest, merging boxes, buying a Juice Table and a Bush, earning from
## customers and expanding the land. Each step finishes when the player actually does it; steps
## that don't apply (no forest left, already owns a stand...) are skipped. Never blocks the game:
## only the card takes input. Finished or skipped once, it doesn't come back.

signal finished

enum Step { WELCOME, CLEAR, MERGE, STAND, BUSH, EARN, EXPAND, DONE }

## The tutorial tops the wallet up to this, so the steps that cost cash can be done straight away
## (one forest, a Juice Table and a Bush).
const STARTER_CASH := 200
const TEXT_KEYS := {
	Step.WELCOME: "tutorial.welcome", Step.CLEAR: "tutorial.clear", Step.MERGE: "tutorial.merge",
	Step.STAND: "tutorial.stand", Step.BUSH: "tutorial.bush", Step.EARN: "tutorial.earn",
	Step.EXPAND: "tutorial.expand", Step.DONE: "tutorial.done",
}

var _game: Node  # The Merge Mode scene (merge_game.gd).
var _board: MergeBoard
var _step: int = -1
var _card: PanelContainer
var _text: Label
var _step_label: Label
var _next_button: Button
var _skip_button: Button
var _time := 0.0
var _forests_at_start := 0
var _store_focused := false
## Step reached this session, so leaving Merge Mode mid-tutorial (say, for the forest's Slash
## challenge) picks up where it left off instead of starting over.
static var resume_step := -1


static func should_run() -> bool:
	return not SaveManager.is_merge_tutorial_done()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS


func setup(game: Node, board: MergeBoard) -> void:
	_game = game
	_board = board


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0.0
	offset_top = 0.0
	offset_right = 0.0
	offset_bottom = 0.0
	_build()
	_board.merged.connect(_on_merged)
	_board.customer_paid.connect(_on_paid)


func _build() -> void:
	_card = PanelContainer.new()
	_card.mouse_filter = Control.MOUSE_FILTER_STOP
	_card.add_theme_stylebox_override("panel", UITheme.make_card_style(UITheme.CARD_WHITE, UITheme.CARD_SHADOW, 26, 22, 18, 8))
	add_child(_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	_card.add_child(col)

	_step_label = UITheme.make_label("", 18, UITheme.BLUE_SHADOW, true)
	col.add_child(_step_label)

	_text = UITheme.make_label("", 23, UITheme.TEXT_DARK, true)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(560.0, 0.0)
	col.add_child(_text)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	col.add_child(row)

	_skip_button = Button.new()
	_skip_button.custom_minimum_size = Vector2(150.0, 58.0)
	_skip_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_secondary_button(_skip_button, 20, 22)
	_skip_button.pressed.connect(func() -> void:
		AudioManager.play_click()
		finish()
	)
	row.add_child(_skip_button)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(spacer)

	_next_button = Button.new()
	_next_button.custom_minimum_size = Vector2(180.0, 58.0)
	_next_button.focus_mode = Control.FOCUS_NONE
	UITheme.style_blue_button(_next_button, 20, 24)
	_next_button.pressed.connect(func() -> void:
		AudioManager.play_click()
		_advance()
	)
	row.add_child(_next_button)


## Starts from the first step (tops up cash so the paid steps can be done).
func start() -> void:
	if resume_step > Step.WELCOME:
		_go(resume_step)
		return
	var cash := SaveManager.get_cash()
	if cash < STARTER_CASH:
		SaveManager.add_cash(STARTER_CASH - cash)
	_go(Step.WELCOME)


func get_step() -> int:
	return _step


func finish() -> void:
	SaveManager.set_merge_tutorial_done(true)
	_step = -1
	resume_step = -1
	_game._store_modal.set_bottom_room(0.0)
	_game._potion_modal.set_bottom_room(0.0)
	finished.emit()
	queue_free()


func _advance() -> void:
	if _step == Step.DONE:
		finish()
		return
	_go(_step + 1)


func _go(step: int) -> void:
	# Skip what doesn't apply to this island.
	while step < Step.DONE and _skips(step):
		step += 1
	_step = step
	resume_step = step
	_store_focused = false
	_forests_at_start = _count(MergeBoard.FOREST)
	_step_label.text = Loc.t("tutorial.step", [step + 1, Step.DONE + 1])
	refresh_language()
	if step > Step.WELCOME:
		AudioManager.play_toast(true)
	# Pop the card in.
	_card.pivot_offset = _card.size * 0.5
	_card.scale = Vector2(0.9, 0.9)
	var tw := create_tween()
	tw.tween_property(_card, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _skips(step: int) -> bool:
	match step:
		Step.CLEAR:
			return _count(MergeBoard.FOREST) == 0
		Step.MERGE:
			return _merge_pair().is_empty()
		Step.STAND:
			return _has_stand()
		Step.BUSH:
			return _has_bush()
	return false


func refresh_language() -> void:
	if _step < 0:
		return
	var key: String = TEXT_KEYS[_step]
	if _step in [Step.STAND, Step.BUSH, Step.EARN] and _store_open():
		key = "tutorial.close_store" if _step == Step.EARN or _in_stash() else key
	elif _step in [Step.STAND, Step.BUSH] and _in_stash():
		key = "tutorial.place"
	_text.text = Loc.t(key)
	_skip_button.text = Loc.t("tutorial.skip")
	_skip_button.visible = _step != Step.DONE
	# Steps the player finishes by doing something have no Next button, except earning (it can
	# take a few seconds for the first customer to arrive).
	_next_button.visible = _step in [Step.WELCOME, Step.EARN, Step.DONE]
	_next_button.text = Loc.t("tutorial.got_it" if _step == Step.DONE else "tutorial.next")


func _process(delta: float) -> void:
	if _step < 0 or _board == null:
		return
	_time += delta
	match _step:
		Step.CLEAR:
			if _count(MergeBoard.FOREST) < _forests_at_start:
				_advance()
		Step.STAND:
			if _has_stand():
				_advance()
		Step.BUSH:
			if _has_bush():
				_advance()
		Step.EXPAND:
			if _board.is_expand_mode():
				_advance()
	if _step in [Step.STAND, Step.BUSH] and _store_open() and not _store_focused:
		_store_focused = true
		_game._store_modal.focus_item(MergeBoard.JUICE_STAND if _step == Step.STAND else MergeBoard.BUSH)
	if _step in [Step.STAND, Step.BUSH, Step.EARN]:
		refresh_language()
	_place_card()
	queue_redraw()


func _on_merged(_new_level: int, _screen_pos: Vector2) -> void:
	if _step == Step.MERGE:
		_advance()


func _on_paid(_amount: int, _screen_pos: Vector2) -> void:
	if _step == Step.EARN:
		_advance()


# --- Where to point ----------------------------------------------------------------------------

## Points the finger should go to: one point (tap it) or two (drag from the first to the second).
## Empty: nothing to point at.
func _targets() -> Array[Vector2]:
	var out: Array[Vector2] = []
	var modal_open: bool = _store_open() or _game._forest_modal.is_open() or _game._juice_modal.is_open() or _game._settings_modal.is_open() or _game._language_modal.is_open() or _game._skin_modal.is_open() or _game._leaderboard_modal.is_open() or _game._power_up_modal.is_open() or _game._potion_modal.is_open() or _game._box_modal.is_open() or _game._cloud_modal.is_open() or _game._level_modal.is_open()
	match _step:
		Step.CLEAR:
			if _game._forest_modal.is_open():
				out.append(_center_of(_game._forest_modal._pay_button))
			elif not modal_open:
				var f := _nearest_forest()
				if f != MergeBoard.NO_CELL:
					out.append(_board_point(f, MergeBoard.FOREST, 18.0))
		Step.MERGE:
			if not modal_open:
				var pair := _merge_pair()
				if not pair.is_empty():
					out.append(_board_point(pair[0], int(_board._items[pair[0]].get_meta("level")), 10.0))  # Grab point (see _grabbable).
					out.append(_board_point(pair[1], int(_board._items[pair[1]].get_meta("level")), 10.0))
		Step.STAND, Step.BUSH:
			if _store_open():
				if _in_stash():
					out.append(_center_of(_game._store_modal.get_done_button()))
				else:
					var b: Button = _game._store_modal.get_buy_button(_buy_target())
					if b != null and b.is_visible_in_tree():
						out.append(_center_of(b))
			elif not modal_open:
				var sb: Button = _game.get_stash_button(_buy_target()) if _in_stash() else null
				out.append(_center_of(sb if sb != null and sb.is_visible_in_tree() else _game._store_button))
		Step.EARN:
			if _store_open():
				out.append(_center_of(_game._store_modal.get_done_button()))
			elif not modal_open:
				var s := _first_stand()
				if s != MergeBoard.NO_CELL:
					out.append(_board_point(s, int(_board._items[s].get_meta("level")), 24.0))
		Step.EXPAND:
			if not modal_open:
				out.append(_center_of(_game._expand_button))
	return out


func _draw() -> void:
	var targets := _targets()
	if targets.is_empty():
		return
	var at := targets[0]
	if targets.size() > 1:
		# Drag hint: glide from the first item to the second, then start over.
		var k := fmod(_time, 1.6) / 1.6
		at = targets[0].lerp(targets[1], smoothstep(0.15, 0.75, k))
		draw_dashed_line(targets[0], targets[1], Color(1, 1, 1, 0.8), 4.0, 10.0)
	var pulse := 0.5 + 0.5 * sin(_time * 6.0)
	draw_arc(at, 30.0 + 10.0 * pulse, 0.0, TAU, 40, Color(1.0, 0.86, 0.3, 0.9 - 0.5 * pulse), 6.0)
	# A chunky arrow bobbing above the spot (below it when the spot is near the top).
	var up := at.y < size.y * 0.2
	var dir := -1.0 if up else 1.0
	var tip := at - Vector2(0.0, dir * (40.0 + 10.0 * sin(_time * 5.0)))
	var w := 26.0
	var head := PackedVector2Array([tip, tip + Vector2(-w, -dir * w), tip + Vector2(w, -dir * w)])
	var stem := PackedVector2Array([
		tip + Vector2(-w * 0.45, -dir * w), tip + Vector2(w * 0.45, -dir * w),
		tip + Vector2(w * 0.45, -dir * w * 2.4), tip + Vector2(-w * 0.45, -dir * w * 2.4),
	])
	var outline := UITheme.OUTLINE_DARK
	for poly in [head, stem]:
		var grown := Geometry2D.offset_polygon(poly, 4.0)
		if not grown.is_empty():
			draw_colored_polygon(grown[0], outline)
	draw_colored_polygon(stem, UITheme.GOLD)
	draw_colored_polygon(head, UITheme.GOLD)


## Keeps the card on screen, out of the way of what the pointer shows.
func _place_card() -> void:
	var view := size
	_card.size = Vector2(minf(620.0, view.x - 40.0), 0.0)
	_card.reset_size()
	var w := minf(620.0, view.x - 40.0)
	var h := _card.size.y
	var targets := _targets()
	var y := view.y - h - 150.0  # Above the Store / Expand buttons.
	# A wide screen is short: the open shop moves up, so this doesn't cover its buttons.
	_game._store_modal.set_bottom_room(h + 12.0 if _store_open() else 0.0)
	_game._potion_modal.set_bottom_room(h + 12.0 if _game._potion_modal.is_open() else 0.0)
	if _store_open() or _game._potion_modal.is_open():
		y = view.y - h - 12.0
	elif not targets.is_empty() and targets[0].y > view.y * 0.55:
		y = view.y * 0.2
	_card.position = Vector2((view.x - w) * 0.5, clampf(y, 12.0, view.y - h - 12.0))
	_card.size.x = w


# --- Island helpers ----------------------------------------------------------------------------

## What the Store step asks to buy.
func _buy_target() -> int:
	return MergeBoard.JUICE_STAND if _step == Step.STAND else MergeBoard.BUSH


## The item this step asks for is bought and waiting in the stash.
func _in_stash() -> bool:
	return _step in [Step.STAND, Step.BUSH] and SaveManager.get_stash().has(_buy_target())


func _count(item_id: int) -> int:
	return SaveManager.get_merge_items().values().count(item_id)


func _has_bush() -> bool:
	return SaveManager.get_merge_items().values().any(func(id: Variant) -> bool: return MergeBoard.is_bush(int(id)))


func _has_stand() -> bool:
	for id in SaveManager.get_merge_items().values():
		if MergeBoard.is_juice_stand(int(id)):
			return true
	return false


func _first_stand() -> Vector2i:
	for a in _board._items.keys():
		if MergeBoard.is_juice_stand(int(_board._items[a].get_meta("level"))):
			return a
	return MergeBoard.NO_CELL


## The forest closest to the middle of the first plot (next to the starting clearing).
func _nearest_forest() -> Vector2i:
	var best := MergeBoard.NO_CELL
	var best_d := INF
	var mid := Vector2(3.5, 3.5)
	for a in _board._items.keys():
		if int(_board._items[a].get_meta("level")) == MergeBoard.FOREST:
			var d := (Vector2(a) + Vector2.ONE * 0.5).distance_to(mid)
			if d < best_d:
				best_d = d
				best = a
	return best


## Two items that can merge right now (anchors), or empty. Prefers ones not hidden behind trees,
## so the one the finger points at can really be grabbed there.
func _merge_pair() -> Array:
	var fallback: Array = []
	var seen := {}  # id -> anchors so far
	for a in _board._items.keys():
		var id := int(_board._items[a].get_meta("level"))
		if MergeBoard.is_fixed(id) or MergeBoard.is_max_tier(id):
			continue
		for b in seen.get(id, []):
			if not _board._can_merge(_board._items[a], _board._items[b]):
				continue
			if _grabbable(a):
				return [a, b]
			if _grabbable(b):
				return [b, a]
			if fallback.is_empty():
				fallback = [a, b]
		if not seen.has(id):
			seen[id] = []
		seen[id].append(a)
	return fallback


func _grabbable(anchor: Vector2i) -> bool:
	var id := int(_board._items[anchor].get_meta("level"))
	return _board._pick_cell(_board.footprint_center(anchor, id) - Vector2(0.0, 10.0)) == anchor


func _store_open() -> bool:
	return _game._store_modal.is_open()


func _board_point(anchor: Vector2i, item_id: int, lift: float) -> Vector2:
	var canvas := _board.get_global_transform_with_canvas() * (_board.footprint_center(anchor, item_id) - Vector2(0.0, lift))
	return get_global_transform_with_canvas().affine_inverse() * canvas


func _center_of(c: Control) -> Vector2:
	if c == null:
		return Vector2.ZERO
	return get_global_transform_with_canvas().affine_inverse() * (c.get_global_transform_with_canvas() * (c.size * 0.5))
